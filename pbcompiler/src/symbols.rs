use std::collections::HashMap;

use crate::llvm_ir::IrType;
use pb::ast::PbType;

/// Information about a declared variable.
#[derive(Clone)]
pub struct VarInfo {
    /// LLVM IR name for the pointer (e.g., `%r3` for local alloca, `@CASH` for global)
    pub ptr_name: String,
    /// LLVM IR type of the value
    pub ir_type: IrType,
    /// PB type for semantic operations
    pub pb_type: PbType,
}

/// Information about a declared array.
#[allow(dead_code)]
#[derive(Clone)]
pub struct ArrayInfo {
    /// LLVM name (`@CASH` for global, `%r5` for local alloca)
    pub ptr_name: String,
    /// Full array type (`[1601 x double]`)
    pub array_ir_type: IrType,
    /// Element type (`double`)
    pub elem_ir_type: IrType,
    /// PB type of elements
    pub pb_type: PbType,
    /// (lower_bound, count) per dimension
    pub dims: Vec<(i64, i64)>,
    /// Total number of elements (product of all counts)
    pub total_elements: usize,
    /// CHW `REDIM ... AT address`: ptr_name is a slot that holds the runtime
    /// base pointer (inttoptr of the address expression); element access must
    /// load it before GEP rather than GEP on the slot itself.
    pub indirect_base: bool,
    /// CHW `DIM/REDIM ... AT address` absolute array: `ptr_name` is a slot
    /// holding the runtime base pointer, but unlike a THREADED array it is a
    /// plain element block, not a per-thread descriptor.  Kept separate from
    /// `indirect_base` because THREADED arrays also use an indirect slot.
    pub absolute_base: bool,
    /// `ARRAY REDIM INCR/DECR` backing: ptr_name holds a runtime descriptor
    /// whose data buffer can be realloc'd without changing the LLVM array type.
    pub dynamic: bool,
    /// PowerBASIC arrays are column-major (first subscript varies fastest);
    /// set for REDIM/DIM ... AT overlays so aliased pixel buffers match PBWin.
    pub column_major: bool,
}

/// Tracks variables during codegen.
pub struct SymbolTable {
    locals: HashMap<String, VarInfo>,
    globals: HashMap<String, VarInfo>,
    local_arrays: HashMap<String, ArrayInfo>,
    global_arrays: HashMap<String, ArrayInfo>,
}

impl SymbolTable {
    pub fn new() -> Self {
        SymbolTable {
            locals: HashMap::new(),
            globals: HashMap::new(),
            local_arrays: HashMap::new(),
            global_arrays: HashMap::new(),
        }
    }

    pub fn insert_local(
        &mut self,
        name: String,
        ptr_name: String,
        ir_type: IrType,
        pb_type: PbType,
    ) {
        self.locals.insert(
            name,
            VarInfo {
                ptr_name,
                ir_type,
                pb_type,
            },
        );
    }

    pub fn insert_global(&mut self, name: String, ir_type: IrType, pb_type: PbType) {
        let ptr_name = format!("@{}", name);
        self.globals.insert(
            name,
            VarInfo {
                ptr_name,
                ir_type,
                pb_type,
            },
        );
    }

    /// Insert a global variable with an explicit pointer name (e.g., a constant GEP expression).
    pub fn insert_global_with_ptr(
        &mut self,
        name: String,
        ptr_name: String,
        ir_type: IrType,
        pb_type: PbType,
    ) {
        self.globals.insert(
            name,
            VarInfo {
                ptr_name,
                ir_type,
                pb_type,
            },
        );
    }

    pub fn insert_local_array(&mut self, name: String, info: ArrayInfo) {
        self.local_arrays.insert(name, info);
    }

    pub fn insert_global_array(&mut self, name: String, info: ArrayInfo) {
        self.global_arrays.insert(name, info);
    }

    pub fn has_global_array(&self, name: &str) -> bool {
        self.global_arrays.contains_key(name)
    }

    pub fn has_global(&self, name: &str) -> bool {
        self.globals.contains_key(name)
    }

    /// Look up a variable — locals first, then globals.
    pub fn lookup(&self, name: &str) -> Option<&VarInfo> {
        self.locals.get(name).or_else(|| self.globals.get(name))
    }

    /// Look up an array — local arrays first, then global arrays.
    pub fn lookup_array(&self, name: &str) -> Option<&ArrayInfo> {
        self.local_arrays
            .get(name)
            .or_else(|| self.global_arrays.get(name))
    }

    /// An `a()` declaration with no compile-time bounds is held as a
    /// zero-element static array until a REDIM is seen.  When such a variable
    /// is passed to a `BYREF a() AS T` parameter the callee may REDIM it, so
    /// the slot must be promoted to a runtime descriptor and every later
    /// access in this procedure must go through `pb_dynamic_array_data`.
    pub fn promote_array_to_dynamic(&mut self, name: &str) -> bool {
        let info = self
            .local_arrays
            .get_mut(name)
            .or_else(|| self.global_arrays.get_mut(name));
        if let Some(info) = info {
            info.dynamic = true;
            info.indirect_base = false;
            info.dims.clear();
            info.total_elements = 0;
            true
        } else {
            false
        }
    }

    pub fn clear_locals(&mut self) {
        self.locals.clear();
        self.local_arrays.clear();
    }
}
