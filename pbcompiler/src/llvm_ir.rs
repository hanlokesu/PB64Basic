// =====================================================================
// Modified by the hanlokesu/PB64Basic fork (https://github.com/hanlokesu/PB64Basic).
// Derived from benstopics/powerbasilisk (https://github.com/benstopics/powerbasilisk), Apache-2.0.
// See LICENSE for the full license terms.
// =====================================================================
//! Type-safe LLVM IR text builder.
//!
//! Generates LLVM IR (.ll) text that can be compiled by `clang`.
//! This avoids requiring LLVM development libraries (llvm-sys/inkwell)
//! while producing identical native code output.

use std::collections::HashSet;
use std::fmt::Write;

/// LLVM IR types
#[derive(Debug, Clone, PartialEq)]
pub enum IrType {
    I1,
    I8,
    I16,
    I32,
    I64,
    Float,
    Double,
    /// x87 80-bit extended precision (`x86_fp80`).  PB `EXT` maps here so
    /// arithmetic and comparisons keep the full 64-bit significand instead
    /// of being rounded through a 53-bit double.
    X86Fp80,
    /// The 10-byte storage image of an `EXT` value.  LLVM's `x86_fp80`
    /// alloc size is 16, but PBWin packs EXT fields and array elements at
    /// exactly 10 bytes.  Struct/union storage uses this type; arithmetic
    /// still loads/stores `x86_fp80` with align 2 through an opaque pointer.
    ExtBytes,
    /// Storage image for a *global scalar* `EXT`.  PBWin gives consecutive
    /// global EXT variables a 12-byte stride: the 10-byte value plus two
    /// bytes of padding to the next 4-byte boundary.  All globals of this
    /// type are emitted into the same `.bss` section so the linker cannot
    /// insert its default 16-byte per-section alignment between them.
    ExtGlobalBytes,
    Void,
    Ptr,                       // opaque pointer (LLVM 17+ default)
    Array(usize, Box<IrType>), // [N x T]
    Struct(String),            // named struct reference (%MyType)
}

impl std::fmt::Display for IrType {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            IrType::I1 => write!(f, "i1"),
            IrType::I8 => write!(f, "i8"),
            IrType::I16 => write!(f, "i16"),
            IrType::I32 => write!(f, "i32"),
            IrType::I64 => write!(f, "i64"),
            IrType::Float => write!(f, "float"),
            IrType::Double => write!(f, "double"),
            IrType::X86Fp80 => write!(f, "x86_fp80"),
            IrType::ExtBytes => write!(f, "[10 x i8]"),
            IrType::ExtGlobalBytes => write!(f, "[12 x i8]"),
            IrType::Void => write!(f, "void"),
            IrType::Ptr => write!(f, "ptr"),
            IrType::Array(count, elem_ty) => write!(f, "[{} x {}]", count, elem_ty),
            IrType::Struct(name) => write!(f, "%{}", name),
        }
    }
}

impl IrType {
    pub fn is_float(&self) -> bool {
        matches!(self, IrType::Float | IrType::Double | IrType::X86Fp80)
    }

    pub fn is_int(&self) -> bool {
        matches!(
            self,
            IrType::I1 | IrType::I8 | IrType::I16 | IrType::I32 | IrType::I64
        )
    }

    #[allow(dead_code)]
    pub fn is_array(&self) -> bool {
        matches!(self, IrType::Array(..))
    }

    #[allow(dead_code)]
    pub fn is_struct(&self) -> bool {
        matches!(self, IrType::Struct(..))
    }

    pub fn bit_width(&self) -> u32 {
        match self {
            IrType::I1 => 1,
            IrType::I8 => 8,
            IrType::I16 => 16,
            IrType::I32 => 32,
            IrType::I64 => 64,
            IrType::Float => 32,
            IrType::Double => 64,
            IrType::X86Fp80 => 80,
            IrType::ExtBytes | IrType::ExtGlobalBytes => 80,
            _ => 0,
        }
    }

    pub fn zero_literal(&self) -> String {
        match self {
            IrType::I1 | IrType::I8 | IrType::I16 | IrType::I32 | IrType::I64 => "0".to_string(),
            IrType::Ptr => "null".to_string(),
            IrType::Float => "0.0".to_string(),
            IrType::Double => "0.0".to_string(),
            IrType::X86Fp80 => "0xK00000000000000000000".to_string(),
            _ => "zeroinitializer".to_string(),
        }
    }
}

/// A named SSA value with its type.
#[derive(Debug, Clone)]
pub struct Val {
    pub name: String,
    pub ty: IrType,
}

impl Val {
    pub fn new(name: impl Into<String>, ty: IrType) -> Self {
        Val {
            name: name.into(),
            ty,
        }
    }

    /// Format as typed operand: `i32 %x`
    pub fn typed(&self) -> String {
        format!("{} {}", self.ty, self.name)
    }
}

/// Builds LLVM IR module text.
pub struct ModuleBuilder {
    /// Target triple
    target_triple: String,
    /// Global declarations (appear at top of module)
    globals: String,
    /// Function definitions
    functions: String,
    /// String constant counter
    str_counter: usize,
    /// Track declared external functions to avoid duplicates
    declared: HashSet<String>,
    /// Track emitted global variable names to avoid duplicate definitions
    global_names: HashSet<String>,
}

impl ModuleBuilder {
    pub fn new(target_triple: &str) -> Self {
        ModuleBuilder {
            target_triple: target_triple.to_string(),
            globals: String::new(),
            declared: HashSet::new(),
            global_names: HashSet::new(),
            functions: String::new(),
            str_counter: 0,
        }
    }

    /// Whether this module targets a 32-bit architecture.
    pub fn is_32bit(&self) -> bool {
        self.target_triple.starts_with("i686") || self.target_triple.starts_with("i386")
    }

    /// Whether x87 inline assembly is valid for this target.  Android/AArch64
    /// must never receive the Windows x87 setup or EXT helper instructions.
    pub fn is_x86(&self) -> bool {
        self.target_triple.starts_with("i686")
            || self.target_triple.starts_with("i386")
            || self.target_triple.starts_with("x86_64")
    }

    /// Declare an external function.
    pub fn declare_function(
        &mut self,
        name: &str,
        ret: &IrType,
        params: &[IrType],
        variadic: bool,
    ) {
        if !self.declared.insert(name.to_string()) {
            return; // already declared
        }
        let params_str: Vec<String> = params.iter().map(|t| t.to_string()).collect();
        let mut sig = params_str.join(", ");
        if variadic {
            if !sig.is_empty() {
                sig.push_str(", ");
            }
            sig.push_str("...");
        }
        writeln!(
            self.globals,
            "declare {} @{}({})",
            ret,
            llvm_ident(name),
            sig
        )
        .unwrap();
    }

    /// Declare an external (non-dllimport) stdcall function, resolved at link
    /// time from a `#LINK` object. On 32-bit targets `x86_stdcallcc` makes clang
    /// emit the `_name@N` decoration; on 64-bit there is a single convention,
    /// so the plain declaration is used.
    pub fn declare_external_stdcall(&mut self, name: &str, ret: &IrType, params: &[IrType]) {
        if !self.declared.insert(name.to_string()) {
            return; // already declared
        }
        let params_str: Vec<String> = params.iter().map(|t| t.to_string()).collect();
        let id = llvm_ident(name);
        if self.is_32bit() {
            writeln!(
                self.globals,
                "declare x86_stdcallcc {} @{}({})",
                ret,
                id,
                params_str.join(", ")
            )
            .unwrap();
        } else {
            writeln!(
                self.globals,
                "declare {} @{}({})",
                ret,
                id,
                params_str.join(", ")
            )
            .unwrap();
        }
    }

    /// Declare an external global variable.
    pub fn declare_external_global(&mut self, name: &str, ty: &IrType) {
        writeln!(self.globals, "@{} = external global {}", name, ty).unwrap();
    }

    /// Declare a dllimport function (from an external DLL).
    /// On 32-bit targets, uses x86_stdcallcc (Windows API convention).
    pub fn declare_dllimport(&mut self, name: &str, ret: &IrType, params: &[IrType]) {
        if !self.declared.insert(name.to_string()) {
            return; // already declared
        }
        let params_str: Vec<String> = params.iter().map(|t| t.to_string()).collect();
        if self.is_32bit() {
            writeln!(
                self.globals,
                "declare dllimport x86_stdcallcc {} @{}({})",
                ret,
                name,
                params_str.join(", ")
            )
            .unwrap();
        } else {
            writeln!(
                self.globals,
                "declare dllimport {} @{}({})",
                ret,
                name,
                params_str.join(", ")
            )
            .unwrap();
        }
    }

    /// Declare a dllimport function with cdecl convention (for C runtime and external DLLs).
    pub fn declare_dllimport_cdecl(&mut self, name: &str, ret: &IrType, params: &[IrType]) {
        if !self.declared.insert(name.to_string()) {
            return; // already declared
        }
        let params_str: Vec<String> = params.iter().map(|t| t.to_string()).collect();
        writeln!(
            self.globals,
            "declare dllimport {} @{}({})",
            ret,
            name,
            params_str.join(", ")
        )
        .unwrap();
    }

    /// Declare an LLVM intrinsic.
    pub fn declare_intrinsic(&mut self, name: &str, ret: &IrType, params: &[IrType]) {
        self.declare_function(name, ret, params, false);
    }

    /// Define a named struct type: `%name = type { field_types... }`
    pub fn define_struct_type(&mut self, name: &str, field_types: &[IrType]) {
        let fields_str: Vec<String> = field_types.iter().map(|t| t.to_string()).collect();
        writeln!(
            self.globals,
            "%{} = type {{ {} }}",
            name,
            fields_str.join(", ")
        )
        .unwrap();
    }

    /// Define a PACKED named struct: `<{ ... }>`. All fields are placed on a
    /// 1-byte boundary with no automatic ABI padding, so codegen can control
    /// exact member offsets (CHW TYPE BYTE/WORD/DWORD/QWORD alignment).
    pub fn define_packed_struct_type(&mut self, name: &str, field_types: &[IrType]) {
        let fields_str: Vec<String> = field_types.iter().map(|t| t.to_string()).collect();
        writeln!(
            self.globals,
            "%{} = type <{{ {} }}>",
            name,
            fields_str.join(", ")
        )
        .unwrap();
    }

    /// Add a global variable.
    pub fn add_global(&mut self, name: &str, ty: &IrType, init: &str) {
        if !self.global_names.insert(name.to_string()) {
            return;
        }
        // PBWin10 lays consecutive global EXT variables 12 bytes apart:
        // a 10-byte image aligned on a 4-byte boundary (2 bytes padding).
        // `-fdata-sections` otherwise gives every global its own `.bss`
        // section and the linker aligns each one to 16, so global EXT scalars
        // share an explicit `.bss` section to preserve the 12-byte stride.
        let align = match ty {
            IrType::ExtGlobalBytes => ", align 4, section \".bss\"",
            IrType::ExtBytes => ", align 4",
            IrType::Array(_, elem) if matches!(**elem, IrType::ExtBytes) => ", align 4",
            _ => "",
        };
        writeln!(self.globals, "@{} = global {} {}{}", name, ty, init, align).unwrap();
    }

    /// Add a read-only byte-array constant (ASMDATA block).
    /// Emits `@name = private constant [N x i8] c"\xx\xx..."` — a packed,
    /// unaligned, never-terminated byte blob usable via CODEPTR(name).
    pub fn add_byte_array_global(&mut self, name: &str, bytes: &[u8]) {
        let mut esc = String::new();
        for &b in bytes {
            esc.push_str(&format!("\\{:02X}", b));
        }
        writeln!(
            self.globals,
            "@{} = private constant [{} x i8] c\"{}\"",
            name,
            bytes.len(),
            esc
        )
        .unwrap();
    }

    /// Add a thread-local global variable (THREADED TLS storage).
    pub fn add_global_thread_local(&mut self, name: &str, ty: &IrType, init: &str) {
        writeln!(
            self.globals,
            "@{} = thread_local global {} {}",
            name, ty, init
        )
        .unwrap();
    }

    /// Add a global variable with dllexport attribute.
    pub fn add_global_exported(&mut self, name: &str, ty: &IrType, init: &str) {
        writeln!(self.globals, "@{} = dllexport global {} {}", name, ty, init).unwrap();
    }

    /// Add a global string constant with a BSTR-style 4-byte length prefix.
    /// Returns a GEP constant-expression string pointing at the payload.
    pub fn add_string_constant(&mut self, value: &str) -> (String, usize) {
        let name = format!(".str.{}", self.str_counter);
        self.str_counter += 1;
        let bytes = ansi_bytes(value);
        let n = bytes.len(); // payload byte count (no terminator)
        let escaped = llvm_escape_bytes(&bytes);
        let n0 = n & 0xFF;
        let n1 = (n >> 8) & 0xFF;
        let n2 = (n >> 16) & 0xFF;
        let n3 = (n >> 24) & 0xFF;
        writeln!(
            self.globals,
            "@{} = private unnamed_addr constant [{} x i8] c\"\\{:02X}\\{:02X}\\{:02X}\\{:02X}{}\\00\"",
            name, n + 5, n0, n1, n2, n3, escaped
        )
        .unwrap();
        // Payload starts 4 bytes in (right after the length prefix)
        (
            format!(
                "getelementptr ([{} x i8], ptr @{}, i64 0, i64 4)",
                n + 5,
                name
            ),
            n,
        )
    }

    /// Emit a private constant byte array in .rdata and return a GEP constant
    /// expression pointing at its first byte.  Used by CODEPTR(label): the
    /// 32-bit COFF backend miscompiles `blockaddress` (it emits 1), so the
    /// bytes that follow a code label are materialised here instead.
    pub fn add_bytes_global(&mut self, bytes: &[u8]) -> String {
        let name = format!(".bytes.{}", self.str_counter);
        self.str_counter += 1;
        let escaped: String = bytes.iter().map(|b| format!("\\{:02X}", b)).collect();
        writeln!(
            self.globals,
            "@{} = private unnamed_addr constant [{} x i8] c\"{}\", align 4",
            name,
            bytes.len(),
            escaped
        )
        .unwrap();
        format!("@{}", name)
    }

    /// Create a WIDE (UTF-16) string constant in the standard COM BSTR
    /// layout: 4-byte LE byte count (UTF-16 payload, no terminator) +
    /// UTF-16LE payload + 2 NUL bytes (batch280).  The returned value is a
    /// GEP pointer to the payload (skips the 4-byte prefix), exactly like
    /// the ANSI BSTR constants.
    pub fn add_wstring_constant(&mut self, value: &str) -> (String, usize) {
        let name = format!(".wstr.{}", self.str_counter);
        self.str_counter += 1;
        let mut bytes: Vec<u8> = Vec::new();
        for u in value.encode_utf16() {
            bytes.push((u & 0xFF) as u8);
            bytes.push((u >> 8) as u8);
        }
        let n = bytes.len(); // payload byte count (UTF-16, no terminator)
        let mut escaped = String::new();
        for b in &bytes {
            match *b {
                b'\\' => escaped.push_str("\\5C"),
                b'"' => escaped.push_str("\\22"),
                0x20..=0x7E => escaped.push(*b as char),
                _ => {
                    write!(escaped, "\\{:02X}", b).unwrap();
                }
            }
        }
        let n0 = n & 0xFF;
        let n1 = (n >> 8) & 0xFF;
        let n2 = (n >> 16) & 0xFF;
        let n3 = (n >> 24) & 0xFF;
        writeln!(
            self.globals,
            "@{} = private unnamed_addr constant [{} x i8] c\"\\{:02X}\\{:02X}\\{:02X}\\{:02X}{}\\00\\00\"",
            name, n + 6, n0, n1, n2, n3, escaped
        )
        .unwrap();
        (
            format!(
                "getelementptr ([{} x i8], ptr @{}, i64 0, i64 4)",
                n + 6,
                name
            ),
            n,
        )
    }

    /// Create a new function builder. Call `finish()` and pass result to `add_function_body()`.
    pub fn create_function_builder(
        &self,
        name: &str,
        ret: &IrType,
        params: &[(String, IrType)],
    ) -> FunctionBuilder {
        FunctionBuilder::new(name, ret, params, false, false)
    }

    /// Create a function builder with optional dllexport attribute.
    pub fn create_function_builder_ex(
        &self,
        name: &str,
        ret: &IrType,
        params: &[(String, IrType)],
        export: bool,
    ) -> FunctionBuilder {
        FunctionBuilder::new(name, ret, params, export, false)
    }

    /// Create a function builder with optional dllexport and an explicit i686
    /// x86_stdcallcc calling convention.  On x86_64 the convention flag must
    /// stay false (the platform has a single convention).
    pub fn create_function_builder_ex_cc(
        &self,
        name: &str,
        ret: &IrType,
        params: &[(String, IrType)],
        export: bool,
        is_stdcall: bool,
    ) -> FunctionBuilder {
        FunctionBuilder::new(name, ret, params, export, is_stdcall)
    }

    /// Add a completed function body to the module.
    pub fn add_function_body(&mut self, body: String) {
        self.functions.push_str(&body);
    }

    /// Emit the complete module as LLVM IR text.
    pub fn emit(&self) -> String {
        let mut out = String::new();
        writeln!(out, "; Generated by PB64Basic").unwrap();
        if self.is_32bit() {
            writeln!(out, "target datalayout = \"e-m:x-p:32:32-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32-a:0:32-S32\"").unwrap();
        }
        writeln!(out, "target triple = \"{}\"", self.target_triple).unwrap();
        writeln!(out).unwrap();
        /* Arithmetic overflow checks call LLVM intrinsics; LLVM requires an
        explicit declaration (newer clang rejects implicit intrinsics). */
        writeln!(
            out,
            "declare {{ i32, i1 }} @llvm.sadd.with.overflow.i32(i32, i32)"
        )
        .unwrap();
        writeln!(
            out,
            "declare {{ i32, i1 }} @llvm.ssub.with.overflow.i32(i32, i32)"
        )
        .unwrap();
        writeln!(
            out,
            "declare {{ i32, i1 }} @llvm.smul.with.overflow.i32(i32, i32)"
        )
        .unwrap();
        writeln!(
            out,
            "declare {{ i64, i1 }} @llvm.sadd.with.overflow.i64(i64, i64)"
        )
        .unwrap();
        writeln!(
            out,
            "declare {{ i64, i1 }} @llvm.ssub.with.overflow.i64(i64, i64)"
        )
        .unwrap();
        writeln!(
            out,
            "declare {{ i64, i1 }} @llvm.smul.with.overflow.i64(i64, i64)"
        )
        .unwrap();
        writeln!(out).unwrap();
        out.push_str(&self.globals);
        writeln!(out).unwrap();
        out.push_str(&self.functions);
        out
    }
}

/// Builds a single LLVM IR function.
/// State for a THREADSAFE procedure's lock guard.  When active, every `ret`
/// inside the function is redirected (store + branch) to a single exit block
/// that releases the SRW lock before performing the real return, so the lock
/// is correctly released on every return path, including EXIT FUNCTION.
pub struct ExitGuard {
    /// Optional operand name of the global SRWLOCK (e.g. "@foo.lock").
    lock_name: Option<String>,
    /// Save/restore the statement-temporary string arena around this call.
    temp_guard: bool,
    /// Unified exit block label.
    exit_label: String,
    /// Entry-block alloca that holds the value to return (None for void).
    exit_slot: Option<String>,
    /// Function return type.
    ret_ty: IrType,
}

pub struct FunctionBuilder {
    body: String,
    /// Alloca instructions — always emitted in the entry block
    allocas: String,
    /// Procedure-entry stores for LOCAL scalar initial values.  PBWin10
    /// initialises a LOCAL once on procedure entry, even when its declaration
    /// appears inside a loop or conditional; emitting the store at the
    /// declaration text reset it on every iteration (1119 `Local fps` inside
    /// PlotThread's Do loop lost its displayed text after the first pass).
    entry_stores: String,
    /// Byte offset in `body` right after "entry:\n" — where allocas get inserted
    entry_end_pos: usize,
    /// SSA register counter
    reg_counter: usize,
    /// Basic block label counter
    label_counter: usize,
    /// Current basic block label (for tracking)
    pub current_label: String,
    /// Whether the current block has been terminated
    terminated: bool,
    /// Optional THREADSAFE lock / temporary-string arena exit guard.
    exit_guard: Option<ExitGuard>,
    /// Emit the `noinline` attribute on the definition header.
    noinline: bool,
    /// Emit `internal` linkage so helper functions in separately linked
    /// objects (SLL + host) do not collide at link time.
    internal: bool,
}

impl FunctionBuilder {
    fn new(
        name: &str,
        ret: &IrType,
        params: &[(String, IrType)],
        export: bool,
        is_stdcall: bool,
    ) -> Self {
        let params_str: Vec<String> = params
            .iter()
            .map(|(n, t)| format!("{} %{}", t, n))
            .collect();
        let export_attr = if export { "dllexport " } else { "" };
        let cc = if is_stdcall { "x86_stdcallcc " } else { "" };
        let header = format!(
            "define {}{}{} @{}({}) {{\n",
            export_attr,
            cc,
            ret,
            name,
            params_str.join(", ")
        );
        let mut fb = FunctionBuilder {
            body: header,
            allocas: String::new(),
            entry_stores: String::new(),
            entry_end_pos: 0,
            reg_counter: 0,
            label_counter: 0,
            current_label: "entry".to_string(),
            terminated: false,
            exit_guard: None,
            noinline: false,
            internal: false,
        };
        writeln!(fb.body, "entry:").unwrap();
        fb.entry_end_pos = fb.body.len();
        fb
    }

    /// Finish building and return the function IR text.
    /// Inserts all alloca instructions into the entry block.
    pub fn finish(mut self) -> String {
        if !self.allocas.is_empty() || !self.entry_stores.is_empty() {
            let mut entry = self.allocas;
            entry.push_str(&self.entry_stores);
            self.body.insert_str(self.entry_end_pos, &entry);
        }
        if self.internal {
            if let Some(pos) = self.body.find("define ") {
                self.body.insert_str(pos + "define ".len(), "internal ");
            }
        }
        if self.noinline {
            if let Some(pos) = self.body.find(" {\n") {
                self.body.insert_str(pos, " noinline");
            }
        }
        self.body.push_str("}\n\n");
        self.body
    }

    /// Mark the function `noinline`.  A function whose body merges a PB
    /// label into an inline-asm block must not be inlined: the optimizer
    /// copies the asm text into the caller and leaves the original body,
    /// which makes clang report the inline-asm label as already defined.
    pub fn set_noinline(&mut self) {
        self.noinline = true;
    }

    /// Mark the function `internal`, giving each object its own private copy.
    pub fn set_internal(&mut self) {
        self.internal = true;
    }

    /// Get a fresh SSA register name.
    pub fn next_reg(&mut self) -> String {
        let r = format!("%r{}", self.reg_counter);
        self.reg_counter += 1;
        r
    }

    /// Get a fresh label name.
    pub fn next_label(&mut self, prefix: &str) -> String {
        let l = format!("{}.{}", prefix, self.label_counter);
        self.label_counter += 1;
        l
    }

    /// Whether the current block has a terminator.
    pub fn is_terminated(&self) -> bool {
        self.terminated
    }

    /// Append a raw IR instruction line (e.g. inline assembly).
    pub fn raw_line(&mut self, line: &str) {
        writeln!(self.body, "  {}", line).unwrap();
    }

    /// Emit a label (starts a new basic block).
    pub fn label(&mut self, name: &str) {
        writeln!(self.body, "{}:", name).unwrap();
        self.current_label = name.to_string();
        self.terminated = false;
    }

    // ===== Memory =====

    /// `%r = alloca ty` — always emitted in the entry block.
    pub fn alloca(&mut self, ty: &IrType) -> Val {
        let r = self.next_reg();
        /* PB EXT is a packed 10-byte x87 value.  An `alloca x86_fp80`
        reserves 16 bytes because LLVM's ABI alignment is 16, which would
        make VARPTR/array strides disagree with PBWin.  Keep the value's
        in-memory representation exactly 10 bytes and use unaligned
        load/store in the helpers below. */
        if matches!(ty, IrType::X86Fp80) {
            writeln!(self.allocas, "  {} = alloca [10 x i8], align 2", r).unwrap();
        } else {
            writeln!(self.allocas, "  {} = alloca {}", r, ty).unwrap();
        }
        Val::new(r, IrType::Ptr)
    }

    /// `store ty %val, ptr %ptr`
    pub fn store(&mut self, val: &Val, ptr: &Val) {
        if matches!(val.ty, IrType::X86Fp80) {
            writeln!(
                self.body,
                "  store {}, ptr {}, align 2",
                val.typed(),
                ptr.name
            )
            .unwrap();
        } else {
            writeln!(self.body, "  store {}, ptr {}", val.typed(), ptr.name).unwrap();
        }
    }

    /// Initialise a LOCAL slot in the procedure entry block instead of at the
    /// textual declaration.  PBWin10 gives a LOCAL one initial value per
    /// procedure call; a declaration inside a loop/conditional must not reset
    /// the variable on every iteration/execution.
    pub fn store_entry(&mut self, val: &Val, ptr: &Val) {
        if matches!(val.ty, IrType::X86Fp80) {
            writeln!(
                self.entry_stores,
                "  store {}, ptr {}, align 2",
                val.typed(),
                ptr.name
            )
            .unwrap();
        } else {
            writeln!(
                self.entry_stores,
                "  store {}, ptr {}",
                val.typed(),
                ptr.name
            )
            .unwrap();
        }
    }

    /// `%r = load ty, ptr %ptr`
    pub fn load(&mut self, ty: &IrType, ptr: &Val) -> Val {
        let r = self.next_reg();
        if matches!(ty, IrType::X86Fp80) {
            writeln!(
                self.body,
                "  {} = load {}, ptr {}, align 2",
                r, ty, ptr.name
            )
            .unwrap();
        } else {
            writeln!(self.body, "  {} = load {}, ptr {}", r, ty, ptr.name).unwrap();
        }
        Val::new(r, ty.clone())
    }

    /// `%r = getelementptr [N x T], ptr %base, i32 0, i32 %idx`
    ///
    /// Deliberately not `inbounds`: an `ARRAY REDIM` backing buffer is a heap
    /// block whose live element count may exceed the compile-time `N` used for
    /// the GEP type.  The address computation is still correct; dropping
    /// `inbounds` keeps LLVM from treating the runtime growth as UB.
    pub fn gep_array(&mut self, array_ty: &IrType, base: &Val, index: &Val) -> Val {
        // PB EXT arrays are exactly 10 bytes per element (verified against
        // PBWin10: VARPTR(a(1)) - VARPTR(a(0)) = 10).  LLVM's x86_fp80 type is
        // 16 bytes with 16-byte alignment, so typed array GEPs would stride 16.
        // Emit the element address as a byte GEP at the PB stride instead; the
        // backing alloca stays oversized, which is harmless.
        if let IrType::Array(_, elem) = array_ty {
            if matches!(**elem, IrType::X86Fp80) {
                let stride = self.const_i32(10);
                let off = self.mul(index, &stride);
                return self.gep_byte(base, &off);
            }
        }
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = getelementptr {}, ptr {}, i32 0, i32 {}",
            r, array_ty, base.name, index.name
        )
        .unwrap();
        Val::new(r, IrType::Ptr)
    }

    /// `%r = getelementptr inbounds %StructName, ptr %base, i32 0, i32 field_idx`
    pub fn gep_struct(&mut self, struct_name: &str, base: &Val, field_idx: usize) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = getelementptr inbounds %{}, ptr {}, i32 0, i32 {}",
            r, struct_name, base.name, field_idx
        )
        .unwrap();
        Val::new(r, IrType::Ptr)
    }

    /// `%r = getelementptr i8, ptr %base, i32 %offset`
    pub fn gep_byte(&mut self, base: &Val, offset: &Val) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = getelementptr i8, ptr {}, i32 {}",
            r, base.name, offset.name
        )
        .unwrap();
        Val::new(r, IrType::Ptr)
    }

    /// `%r = ptrtoint ptr %val to i32` (32-bit target)
    pub fn ptrtoint(&mut self, val: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = ptrtoint ptr {} to i32", r, val.name).unwrap();
        Val::new(r, IrType::I32)
    }

    /// 64-bit pointer→int (full x64 address, for VARPTR/STRPTR)
    pub fn ptrtoint64(&mut self, val: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = ptrtoint ptr {} to i64", r, val.name).unwrap();
        Val::new(r, IrType::I64)
    }

    /// Pointer→int at the target's native pointer width.
    /// 32-bit target → `ptrtoint ... to i32` (4 bytes); 64-bit → `to i64`.
    /// A hard-coded i64 on a 32-bit target is pushed as 8 bytes in the
    /// x86 stdcall frame, shifting every later argument and crashing the
    /// callee (WriteFile's BYVAL STRPTR was the 0xC0000005 on i686).
    pub fn ptrtoint_native(&mut self, val: &Val, is_32bit: bool) -> Val {
        if is_32bit {
            self.ptrtoint(val)
        } else {
            self.ptrtoint64(val)
        }
    }

    /// Convert an integer to a pointer.  Windows x64 USER/GDI handles are
    /// 32-bit values whose upper half is the sign extension of bit 31
    /// (measured: `BeginPaint` returns 0xFFFFFFFFD6011371).  LLVM's
    /// `inttoptr i32` zero-extends, which turns such a handle into an
    /// unrelated 0x00000000D6011371 value: `WindowFromDC` then returns 0
    /// and the window background is never painted (HelloWin white client).
    /// Sign-extend first so the handle round-trips exactly.  Genuine 32-bit
    /// addresses below 2 GB are unchanged; x64 user addresses that need bit
    /// 31 are never represented by an `i32` in this compiler.
    pub fn inttoptr(&mut self, val: &Val) -> Val {
        // Already a pointer: `inttoptr ptr to ptr` is not a legal cast and
        // clang rejects the module outright ("invalid cast opcode for cast
        // from 'ptr' to 'ptr'").  Returning the value unchanged is also the
        // correct semantics -- the callers only want a `ptr`.  Batch19 0861
        // hit this through `DIM w(..) AS WORD AT pBuffer`, where the AT
        // operand is already a BYTE PTR.
        if matches!(val.ty, IrType::Ptr) {
            return val.clone();
        }
        let src = match &val.ty {
            IrType::I32 | IrType::I16 | IrType::I8 => {
                let ext = self.next_reg();
                writeln!(self.body, "  {} = sext {} {} to i64", ext, val.ty, val.name).unwrap();
                Val::new(ext, IrType::I64)
            }
            _ => val.clone(),
        };
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = inttoptr {} {} to ptr",
            r, src.ty, src.name
        )
        .unwrap();
        Val::new(r, IrType::Ptr)
    }

    // ===== Integer arithmetic =====

    pub fn add(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = add {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn sub(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = sub {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn mul(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = mul {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn sdiv(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = sdiv {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn srem(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = srem {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn and(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = and {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn or(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = or {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn shl(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = shl {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn lshr(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = lshr {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    /// Arithmetic (sign-preserving) shift right, used for SBIT sign extension.
    pub fn sar(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = ashr {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn xor(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = xor {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    /// Integer negation: `sub 0, %val`
    pub fn neg(&mut self, val: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = sub {} 0, {}", r, val.ty, val.name).unwrap();
        Val::new(r, val.ty.clone())
    }

    /// Bitwise NOT: `xor %val, -1`
    pub fn not(&mut self, val: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = xor {} {}, -1", r, val.ty, val.name).unwrap();
        Val::new(r, val.ty.clone())
    }

    // ===== Float arithmetic =====

    pub fn fadd(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = fadd {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn fsub(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = fsub {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn fmul(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = fmul {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn fdiv(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = fdiv {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn frem(&mut self, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = frem {} {}, {}", r, a.ty, a.name, b.name).unwrap();
        Val::new(r, a.ty.clone())
    }

    pub fn fneg(&mut self, val: &Val) -> Val {
        let r = self.next_reg();
        writeln!(self.body, "  {} = fneg {} {}", r, val.ty, val.name).unwrap();
        Val::new(r, val.ty.clone())
    }

    // ===== Comparisons =====

    /// Integer comparison. Returns i1.
    pub fn icmp(&mut self, pred: &str, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = icmp {} {} {}, {}",
            r, pred, a.ty, a.name, b.name
        )
        .unwrap();
        Val::new(r, IrType::I1)
    }

    /// Float comparison. Returns i1.
    pub fn fcmp(&mut self, pred: &str, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = fcmp {} {} {}, {}",
            r, pred, a.ty, a.name, b.name
        )
        .unwrap();
        Val::new(r, IrType::I1)
    }

    // ===== Conversions =====

    /// Sign-extend integer to wider type.
    pub fn sext(&mut self, val: &Val, to: &IrType) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = sext {} {} to {}",
            r, val.ty, val.name, to
        )
        .unwrap();
        Val::new(r, to.clone())
    }

    /// Truncate integer to narrower type.
    pub fn trunc(&mut self, val: &Val, to: &IrType) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = trunc {} {} to {}",
            r, val.ty, val.name, to
        )
        .unwrap();
        Val::new(r, to.clone())
    }

    /// Float extend (e.g. float → double).
    pub fn fpext(&mut self, val: &Val, to: &IrType) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = fpext {} {} to {}",
            r, val.ty, val.name, to
        )
        .unwrap();
        Val::new(r, to.clone())
    }

    /// Float truncate (e.g. double → float).
    pub fn fptrunc(&mut self, val: &Val, to: &IrType) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = fptrunc {} {} to {}",
            r, val.ty, val.name, to
        )
        .unwrap();
        Val::new(r, to.clone())
    }

    /// Signed int to float.
    pub fn sitofp(&mut self, val: &Val, to: &IrType) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = sitofp {} {} to {}",
            r, val.ty, val.name, to
        )
        .unwrap();
        Val::new(r, to.clone())
    }

    /// Unsigned int to float (PB WORD is unsigned, batch 285).
    pub fn uitofp(&mut self, val: &Val, to: &IrType) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = uitofp {} {} to {}",
            r, val.ty, val.name, to
        )
        .unwrap();
        Val::new(r, to.clone())
    }

    /// Float to signed int.
    pub fn fptosi(&mut self, val: &Val, to: &IrType) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = fptosi {} {} to {}",
            r, val.ty, val.name, to
        )
        .unwrap();
        Val::new(r, to.clone())
    }

    /// Float to signed int using the current FP rounding mode (round half to
    /// even), which is what PowerBASIC uses for implicit float-to-integer
    /// assignments and argument conversions.  LLVM `fptosi` truncates toward
    /// zero and therefore loses the half-way rounding (HitGame's
    /// `(h - 230) / 2 - 5` produced 63 instead of PBWin's 64).
    pub fn fptosi_round(&mut self, val: &Val, to: &IrType) -> Val {
        if matches!(val.ty, IrType::X86Fp80) {
            let narrowed = self.fptrunc(val, &IrType::Double);
            return self.fptosi_round(&narrowed, to);
        }
        let native = if to.bit_width() > 32 {
            IrType::I64
        } else {
            IrType::I32
        };
        let name = match (val.ty.clone(), native.clone()) {
            (IrType::Double, IrType::I32) => "llvm.lrint.i32.f64",
            (IrType::Double, IrType::I64) => "llvm.llrint.i64.f64",
            (IrType::Float, IrType::I32) => "llvm.lrint.i32.f32",
            (IrType::Float, IrType::I64) => "llvm.llrint.i64.f32",
            _ => return self.fptosi(val, to),
        };
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = call {} @{}({})",
            r,
            native,
            name,
            val.typed()
        )
        .unwrap();
        let rounded = Val::new(r, native.clone());
        if &native == to {
            rounded
        } else {
            self.trunc(&rounded, to)
        }
    }

    /// Zero-extend i1 to wider integer.
    pub fn zext(&mut self, val: &Val, to: &IrType) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = zext {} {} to {}",
            r, val.ty, val.name, to
        )
        .unwrap();
        Val::new(r, to.clone())
    }

    // ===== Select =====

    /// `%r = select i1 %cond, ty %a, ty %b`
    pub fn select(&mut self, cond: &Val, a: &Val, b: &Val) -> Val {
        let r = self.next_reg();
        writeln!(
            self.body,
            "  {} = select i1 {}, {} {}, {} {}",
            r, cond.name, a.ty, a.name, b.ty, b.name
        )
        .unwrap();
        Val::new(r, a.ty.clone())
    }

    // ===== Control flow =====

    /// Unconditional branch.
    pub fn br(&mut self, label: &str) {
        if !self.terminated {
            writeln!(self.body, "  br label %{}", label).unwrap();
            self.terminated = true;
        }
    }

    /// Emit a noreturn call to pb_raise_error(code) followed by unreachable.
    pub fn raise_error(&mut self, code: i32) {
        writeln!(
            self.body,
            "  call void @pb_raise_error(i32 {}) noreturn",
            code
        )
        .unwrap();
        writeln!(self.body, "  unreachable").unwrap();
        self.terminated = true;
    }

    /// Conditional branch.
    pub fn condbr(&mut self, cond: &Val, then_label: &str, else_label: &str) {
        if !self.terminated {
            writeln!(
                self.body,
                "  br i1 {}, label %{}, label %{}",
                cond.name, then_label, else_label
            )
            .unwrap();
            self.terminated = true;
        }
    }

    /// Return void.
    pub fn ret_void(&mut self) {
        if self.terminated {
            return;
        }
        if let Some(guard) = &self.exit_guard {
            // Unified exit block releases the lock / restores the string arena.
            let label = guard.exit_label.clone();
            writeln!(self.body, "  br label %{}", label).unwrap();
            self.terminated = true;
        } else {
            writeln!(self.body, "  ret void").unwrap();
            self.terminated = true;
        }
    }

    /// Return a value.
    pub fn ret(&mut self, val: &Val) {
        if self.terminated {
            return;
        }
        if let Some(ExitGuard {
            ref exit_label,
            exit_slot: Some(ref slot),
            ..
        }) = self.exit_guard
        {
            // Unified exit: store the value, then branch to the epilogue.
            writeln!(self.body, "  store {} {}, ptr {}", val.ty, val.name, slot).unwrap();
            writeln!(self.body, "  br label %{}", exit_label).unwrap();
            self.terminated = true;
        } else {
            writeln!(self.body, "  ret {} {}", val.ty, val.name).unwrap();
            self.terminated = true;
        }
    }

    /// Enable the unified exit guard.  `lock_name` adds a THREADSAFE SRW lock
    /// around the procedure; `temp_guard` saves/restores the statement-scoped
    /// temporary string arena so a callee's `pb_str_tmp_reset()` cannot clobber
    /// temporary arguments still in use by its caller (and nested calls unwind
    /// cleanly).  Must be called at the start of the function; every return
    /// path then jumps to a single exit block.
    pub fn begin_exit_guard(&mut self, lock_name: Option<&str>, temp_guard: bool, ret_ty: &IrType) {
        if lock_name.is_none() && !temp_guard {
            return;
        }
        // Return-value slot in the entry block (non-void only).
        let exit_slot = if matches!(ret_ty, IrType::Void) {
            None
        } else {
            let r = format!("%r{}", self.reg_counter);
            self.reg_counter += 1;
            writeln!(self.allocas, "  {} = alloca {}", r, ret_ty).unwrap();
            Some(r)
        };
        let exit_label = self.next_label("exit.guard");
        if temp_guard {
            writeln!(self.body, "  call void @pb_str_tmp_enter()").unwrap();
        }
        if let Some(lock) = lock_name {
            writeln!(self.body, "  call void @pb_threadsafe_enter(ptr {})", lock).unwrap();
        }
        self.exit_guard = Some(ExitGuard {
            lock_name: lock_name.map(|s| s.to_string()),
            temp_guard,
            exit_label,
            exit_slot,
            ret_ty: ret_ty.clone(),
        });
    }

    /// Emit the unified exit block: release the lock, restore the temporary
    /// string arena, then perform the real return.  Called once after all
    /// function logic has been emitted.
    pub fn end_exit_guard(&mut self) {
        let guard = match self.exit_guard.take() {
            Some(g) => g,
            None => return,
        };
        // Safety net: if the current block is still open, branch into the exit
        // block so it stays reachable.
        if !self.terminated {
            writeln!(self.body, "  br label %{}", guard.exit_label).unwrap();
            self.terminated = true;
        }
        // Exit block.
        writeln!(self.body, "{}:", guard.exit_label).unwrap();
        if guard.temp_guard {
            writeln!(self.body, "  call void @pb_str_tmp_leave()").unwrap();
        }
        if let Some(ref lock) = guard.lock_name {
            writeln!(self.body, "  call void @pb_threadsafe_leave(ptr {})", lock).unwrap();
        }
        match guard.exit_slot {
            Some(slot) => {
                let r = self.next_reg();
                writeln!(self.body, "  {} = load {}, ptr {}", r, guard.ret_ty, slot).unwrap();
                writeln!(self.body, "  ret {} {}", guard.ret_ty, r).unwrap();
            }
            None => {
                writeln!(self.body, "  ret void").unwrap();
            }
        }
    }

    /// Switch dispatch: branch to one of several labels based on an integer value.
    /// `switch i32 %val, label %default [ i32 1, label %L1  i32 2, label %L2 ... ]`
    pub fn switch(&mut self, val: &Val, default_label: &str, cases: &[(i32, String)]) {
        if !self.terminated {
            let cases_str: Vec<String> = cases
                .iter()
                .map(|(n, lbl)| format!("    i32 {}, label %{}", n, lbl))
                .collect();
            writeln!(
                self.body,
                "  switch i32 {}, label %{} [\n{}\n  ]",
                val.name,
                default_label,
                cases_str.join("\n")
            )
            .unwrap();
            self.terminated = true;
        }
    }

    // ===== Function calls =====

    /// Call a void function.
    pub fn call_void(&mut self, name: &str, args: &[Val]) {
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.body,
            "  call void @{}({})",
            llvm_ident(name),
            args_str.join(", ")
        )
        .unwrap();
    }

    /// Queue a void call in the procedure entry block (for deferred local
    /// initialization, matching `store_entry`).
    pub fn call_void_entry(&mut self, name: &str, args: &[Val]) {
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.entry_stores,
            "  call void @{}({})",
            llvm_ident(name),
            args_str.join(", ")
        )
        .unwrap();
    }

    /// Call a void function through an indirect pointer (CALL DWORD).
    pub fn call_indirect_void(&mut self, target: &Val, args: &[Val]) {
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.body,
            "  call void {}({})",
            target.name,
            args_str.join(", ")
        )
        .unwrap();
    }

    /// Call a function through an indirect pointer (CALL DWORD ... TO result).
    pub fn call_indirect(&mut self, ret_ty: &IrType, target: &Val, args: &[Val]) -> Val {
        let r = self.next_reg();
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.body,
            "  {} = call {} {}({})",
            r,
            ret_ty,
            target.name,
            args_str.join(", ")
        )
        .unwrap();
        Val::new(r, ret_ty.clone())
    }

    /// Indirect x86 stdcall call (CALL DWORD ... USING <stdcall proto>).
    /// The callee pops its arguments; emitting a cdecl call for a stdcall
    /// target leaves the caller's stack short and crashes at the next
    /// return (batch174_test on i686).
    pub fn call_indirect_stdcall(&mut self, ret_ty: &IrType, target: &Val, args: &[Val]) -> Val {
        let r = self.next_reg();
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.body,
            "  {} = call x86_stdcallcc {} {}({})",
            r,
            ret_ty,
            target.name,
            args_str.join(", ")
        )
        .unwrap();
        Val::new(r, ret_ty.clone())
    }

    /// Indirect void x86 stdcall call.
    pub fn call_indirect_void_stdcall(&mut self, target: &Val, args: &[Val]) {
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.body,
            "  call x86_stdcallcc void {}({})",
            target.name,
            args_str.join(", ")
        )
        .unwrap();
    }

    /// Call a void function with x86_stdcallcc convention (Win32 API on 32-bit).
    pub fn call_void_stdcall(&mut self, name: &str, args: &[Val]) {
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.body,
            "  call x86_stdcallcc void @{}({})",
            llvm_ident(name),
            args_str.join(", ")
        )
        .unwrap();
    }

    /// Call a function that returns a value.
    pub fn call(&mut self, ret_ty: &IrType, name: &str, args: &[Val]) -> Val {
        let r = self.next_reg();
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.body,
            "  {} = call {} @{}({})",
            r,
            ret_ty,
            llvm_ident(name),
            args_str.join(", ")
        )
        .unwrap();
        Val::new(r, ret_ty.clone())
    }

    /// Call a function with x86_stdcallcc convention that returns a value.
    pub fn call_stdcall(&mut self, ret_ty: &IrType, name: &str, args: &[Val]) -> Val {
        let r = self.next_reg();
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        writeln!(
            self.body,
            "  {} = call x86_stdcallcc {} @{}({})",
            r,
            ret_ty,
            llvm_ident(name),
            args_str.join(", ")
        )
        .unwrap();
        Val::new(r, ret_ty.clone())
    }

    /// Call a variadic function with explicit fixed parameter types.
    pub fn call_variadic_with_sig(
        &mut self,
        ret_ty: &IrType,
        name: &str,
        args: &[Val],
        fixed_types: &[IrType],
    ) -> Val {
        let r = self.next_reg();
        let args_str: Vec<String> = args.iter().map(|a| a.typed()).collect();
        let fixed_str: Vec<String> = fixed_types.iter().map(|t| t.to_string()).collect();
        writeln!(
            self.body,
            "  {} = call {} ({}, ...) @{}({})",
            r,
            ret_ty,
            fixed_str.join(", "),
            name,
            args_str.join(", ")
        )
        .unwrap();
        Val::new(r, ret_ty.clone())
    }

    // ===== Constants =====

    pub fn const_i32(&self, val: i32) -> Val {
        Val::new(val.to_string(), IrType::I32)
    }

    #[allow(dead_code)]
    pub fn const_i64(&self, val: i64) -> Val {
        Val::new(val.to_string(), IrType::I64)
    }

    #[allow(dead_code)]
    pub fn const_i16(&self, val: i16) -> Val {
        Val::new(val.to_string(), IrType::I16)
    }

    pub fn const_i1(&self, val: bool) -> Val {
        Val::new(if val { "1" } else { "0" }, IrType::I1)
    }

    pub fn const_f64(&self, val: f64) -> Val {
        // LLVM IR requires hex float for exact representation
        Val::new(format_f64_hex(val), IrType::Double)
    }

    #[allow(dead_code)]
    pub fn const_f32(&self, val: f32) -> Val {
        Val::new(format_f64_hex(val as f64), IrType::Float)
    }

    pub fn const_i8(&self, val: u8) -> Val {
        Val::new(val.to_string(), IrType::I8)
    }

    /// Integer constant whose type matches a target integer IR type. Used by
    /// bit-field access so the shift amount / mask share the container type
    /// (LLVM requires both operands of a shift to have the same type).
    pub fn const_int(&self, ty: &IrType, val: i64) -> Val {
        match ty {
            IrType::I8 => self.const_i8(val as u8),
            IrType::I16 => self.const_i16(val as i16),
            IrType::I32 => self.const_i32(val as i32),
            IrType::I64 => self.const_i64(val),
            _ => self.const_i32(val as i32),
        }
    }

    pub fn const_null_ptr(&self) -> Val {
        Val::new("null", IrType::Ptr)
    }

    // ===== Inline comment =====

    #[allow(dead_code)]
    pub fn comment(&mut self, text: &str) {
        writeln!(self.body, "  ; {}", text).unwrap();
    }
}

/// Format f64 as LLVM IR hex float literal.
/// LLVM IR uses `0xHHHHHHHHHHHHHHHH` format for exact IEEE 754 representation.
fn format_f64_hex(val: f64) -> String {
    if val == 0.0 {
        return "0.0".to_string();
    }
    // For simple values, use decimal
    if val == val.floor() && val.abs() < 1e15 {
        return format!("{:.1}", val);
    }
    // Use hex representation for exact floats
    let bits = val.to_bits();
    format!("0x{:016X}", bits)
}

/// Escape a string for LLVM IR constant.
fn ansi_bytes(s: &str) -> Vec<u8> {
    // PB ANSI literals are byte strings.  Code points up to U+00FF stand for
    // the original source byte (the preprocessor's Latin-1 fallback), while
    // genuinely wider characters keep their UTF-8 encoding.
    //
    // The lexer can also hand us a UTF-8 byte pair decoded as two Latin-1
    // chars (source byte 0xBA arrives as U+00C2 U+00BA).  Collapse such a
    // pair back to the single original byte so ANSI controls and GDI see the
    // same byte string as PBWin ("Record Nº" must stay one 0xBA byte, not
    // the two-byte sequence C2 BA).
    let mut out = Vec::with_capacity(s.len());
    let chars: Vec<char> = s.chars().collect();
    let mut i = 0usize;
    while i < chars.len() {
        let c = chars[i];
        let u = c as u32;
        if (0xC2..=0xDF).contains(&u) && i + 1 < chars.len() {
            let n = chars[i + 1] as u32;
            if (0x80..=0xBF).contains(&n) {
                // C2 BA is UTF-8 for U+00BA; the original ANSI byte is the
                // payload byte BA (similarly C3 A9 → E9 for é).
                out.push(n as u8);
                i += 2;
                continue;
            }
        }
        if u <= 0xFF {
            out.push(u as u8);
        } else {
            let mut buf = [0u8; 4];
            out.extend_from_slice(c.encode_utf8(&mut buf).as_bytes());
        }
        i += 1;
    }
    out
}

fn llvm_escape_bytes(bytes: &[u8]) -> String {
    let mut out = String::new();
    for &b in bytes {
        match b {
            b'\\' => out.push_str("\\5C"),
            b'"' => out.push_str("\\22"),
            b'\n' => out.push_str("\\0A"),
            b'\r' => out.push_str("\\0D"),
            b'\t' => out.push_str("\\09"),
            0x20..=0x7E => out.push(b as char),
            _ => {
                write!(out, "\\{:02X}", b).unwrap();
            }
        }
    }
    out
}

/// Whether `c` may start an unquoted LLVM identifier: `[-a-zA-Z$._]`.
fn is_ident_start(c: char) -> bool {
    c == '-' || c == '$' || c == '.' || c == '_' || c.is_ascii_alphabetic()
}

/// Whether `c` may continue an unquoted LLVM identifier: start set plus digits.
fn is_ident_continue(c: char) -> bool {
    is_ident_start(c) || c.is_ascii_digit()
}

/// Render a name as an LLVM identifier (the part written after the leading
/// `@`/`%`), quoting it when it contains characters outside the unquoted
/// identifier set.
///
/// Unquoted identifiers match `[-a-zA-Z$._][-a-zA-Z$._0-9]*`. A name such as
/// `sum@4` or one containing a space must be emitted quoted as `"..."`, with
/// double quotes and backslashes escaped as hex. Ordinary names are returned
/// unchanged, so this never alters the output of existing valid identifiers.
pub fn llvm_ident(name: &str) -> String {
    let mut chars = name.chars();
    let valid =
        matches!(chars.next(), Some(c) if is_ident_start(c)) && chars.all(is_ident_continue);
    if valid {
        return name.to_string();
    }
    let mut out = String::with_capacity(name.len() + 2);
    out.push('"');
    for c in name.chars() {
        match c {
            '"' => out.push_str("\\22"),
            '\\' => out.push_str("\\5C"),
            _ => out.push(c),
        }
    }
    out.push('"');
    out
}
