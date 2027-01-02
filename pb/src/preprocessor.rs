// =====================================================================
// Modified by the hanlokesu/PB64Basic fork (https://github.com/hanlokesu/PB64Basic).
// Derived from benstopics/powerbasilisk (https://github.com/benstopics/powerbasilisk), Apache-2.0.
// See LICENSE for the full license terms.
// =====================================================================
use std::collections::{HashMap, HashSet};
use std::path::{Path, PathBuf};

use crate::builtin_equates::PB_BUILTIN_EQUATES;
use crate::error::{PbError, PbResult};

/// A resolved source line with file origin tracking.
#[derive(Debug, Clone)]
pub struct SourceLine {
    pub text: String,
    pub file: PathBuf,
    pub line_num: usize,
}

/// Collected #RESOURCE VERSIONINFO data
#[derive(Debug, Clone, Default)]
pub struct VersionInfo {
    pub file_version: (u32, u32, u32, u32),
    pub product_version: (u32, u32, u32, u32),
    pub lang_id: u16,
    pub codepage: u16,
    pub strings: Vec<(String, String)>,
}

/// Win32 resource type for a file-based #RESOURCE item.
/// Numeric types are the standard RT_* integers; named types are custom
/// string type names (measured from PBWin10: WAVE and TYPELIB are stored
/// under their own string type names, not RT_RCDATA).
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RawResType {
    /// RT_BITMAP (2); the 14-byte BITMAPFILEHEADER is stripped at embed.
    Bitmap,
    /// RT_RCDATA (10); the whole file is stored byte-for-byte.
    RcData,
    /// Custom string type "WAVE"; whole file.
    Wave,
    /// Custom string type "TYPELIB"; whole file.
    TypeLib,
}

impl RawResType {
    /// Numeric RT_* id for integer types, or None for string-named types.
    pub fn numeric_id(&self) -> Option<u32> {
        match self {
            RawResType::Bitmap => Some(2),
            RawResType::RcData => Some(10),
            RawResType::Wave | RawResType::TypeLib => None,
        }
    }
    /// String type name for custom types, or None for integer types.
    pub fn type_name(&self) -> Option<&'static str> {
        match self {
            RawResType::Wave => Some("WAVE"),
            RawResType::TypeLib => Some("TYPELIB"),
            RawResType::Bitmap | RawResType::RcData => None,
        }
    }
}

/// A file-based #RESOURCE item (BITMAP/RCDATA/WAVE/TYPELIB) collected for
/// post-link embedding via UpdateResource.
#[derive(Debug, Clone)]
pub struct RawResource {
    /// Decimal atom or symbolic name, exactly as written in #RESOURCE.
    pub id: String,
    pub type_kind: RawResType,
    pub path: PathBuf,
}

/// A #RESOURCE STRING table entry.  Windows stores string resources in
/// blocks of 16 IDs (RT_STRING=6, resource name = block index = (id>>4)+1);
/// these individual entries are grouped into blocks at embed time.
#[derive(Debug, Clone)]
pub struct StringResource {
    pub id: u32,
    pub text: String,
    pub lang_id: u16,
}

/// A pre-compiled binary resource file referenced by
/// `#RESOURCE RES, "file.RES"` or `#RESOURCE PBR, "file.PBR"`.  The binary
/// is parsed into individual resource entries at embed time.  CHM hard rule:
/// RES/PBR cannot be mixed with any other #RESOURCE form.
#[derive(Debug, Clone)]
pub struct ResFileEntry {
    pub path: PathBuf,
    /// true = legacy PBRES .PBR format, false = standard .RES format.
    pub is_pbr: bool,
}

/// A MACRO definition (batch 27). Single-line macros have a 1-line body and
/// expand anywhere in a line; multi-line macros expand at statement position.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum MacroKind {
    Regular,
    Function,
}

#[derive(Debug, Clone)]
struct MacroDef {
    name: String,
    params: Vec<String>,
    body: Vec<String>,
    temps: Vec<String>,
    kind: MacroKind,
    /// `END MACRO = returnexpression` for a multi-line MACRO FUNCTION.  The
    /// statement body is hoisted in front of the call site and this expression
    /// replaces the call, which is exactly PBWin's compile-time text
    /// substitution semantics (the macro does not create a real function).
    return_expr: Option<String>,
}

/// Is `text` (already upper-cased) the keyword `kw` followed by a word
/// boundary?  `starts_with("MACRO")` used to treat `MacroInstructionCount`
/// as a macro definition header (batch 491).
fn starts_with_keyword(text: &str, kw: &str) -> bool {
    match text.strip_prefix(kw) {
        Some(rest) => match rest.chars().next() {
            None => true,
            Some(c) => c == ' ' || c == '\t',
        },
        None => false,
    }
}

/// Strip trailing comment from a line, respecting string literals.
/// Returns the code portion (everything before the comment marker).
/// e.g. `IF X=1 _ ' old code` → `IF X=1 _`
///      `A$ = "it's fine"` → `A$ = "it's fine"` (no strip)
fn strip_trailing_comment(line: &str) -> &str {
    let bytes = line.as_bytes();
    let mut in_string = false;
    for i in 0..bytes.len() {
        if bytes[i] == b'"' {
            in_string = !in_string;
        } else if bytes[i] == b'\'' && !in_string {
            return &line[..i];
        }
    }
    line
}

/// Find a standalone `_` (not part of an identifier) that is followed by
/// non-blank content on the same line.  PBWin's continuation rule ignores
/// that trailing text (official ObjBase.inc: `AS ANY, _ IStorage PTR` /
/// `AS ANY _ FAR * LPVOID`); the underscore itself still continues the line.
/// Returns the byte index of the underscore, or None.
fn standalone_underscore_with_tail(s: &str) -> Option<usize> {
    let bytes = s.as_bytes();
    let mut in_string = false;
    for i in 0..bytes.len() {
        let b = bytes[i];
        if b == b'"' {
            in_string = !in_string;
            continue;
        }
        if b != b'_' || in_string {
            continue;
        }
        let prev_ok = i == 0 || !(bytes[i - 1].is_ascii_alphanumeric() || bytes[i - 1] == b'_');
        if !prev_ok {
            continue;
        }
        // Skip blank after the underscore; a bare trailing `_` (line
        // continuation) has nothing after it and is not this case.
        let mut j = i + 1;
        while j < bytes.len() && (bytes[j] == b' ' || bytes[j] == b'\t') {
            j += 1;
        }
        if j < bytes.len() && bytes[j] != b'\r' && bytes[j] != b'\n' {
            return Some(i);
        }
    }
    None
}

/// Fast path for `$equate` substitution: instead of scanning the whole line
/// once per equate name (O(lines * equates * line_len)), scan the line once,
/// extract each `$IDENT` token and look it up in the map. Token-boundary rules
/// (prev char not alnum/_/`$`; the token run already ends at the next
/// non-identifier char, so the trailing boundary check is implied) match the
/// old per-name sweep. Single pass, no recursive expansion of substituted
/// values — same behavior as before.
fn substitute_equates_fast(text: &str, map: &HashMap<String, String>) -> String {
    let bytes = text.as_bytes();
    let mut out = String::with_capacity(text.len());
    let mut i = 0usize;
    // String equates are substituted in source text, never inside a quoted
    // string literal.  PBWin 10 leaves `"A$CRLF $FOO"` verbatim (measured with
    // a GUI probe); blindly expanding `$CRLF` turned 1421 WordWrap's
    // "(no $crlf characters)" into "(no CHR$(13,10) characters)" and shifted
    // the Edit control's horizontal scroll range.
    let mut in_string = false;
    while i < bytes.len() {
        if bytes[i] == b'"' {
            // A doubled quote is the PB escape for one literal quote.
            if in_string && i + 1 < bytes.len() && bytes[i + 1] == b'"' {
                out.push('"');
                out.push('"');
                i += 2;
                continue;
            }
            in_string = !in_string;
            out.push('"');
            i += 1;
            continue;
        }
        if bytes[i] == b'$' && !in_string {
            let start = i;
            let mut j = i + 1;
            while j < bytes.len()
                && (bytes[j].is_ascii_alphanumeric() || bytes[j] == b'_' || bytes[j] == b'$')
            {
                j += 1;
            }
            let before_ok = i == 0
                || !(bytes[i - 1].is_ascii_alphanumeric()
                    || bytes[i - 1] == b'_'
                    || bytes[i - 1] == b'$');
            if before_ok {
                let key = text[start..j].to_uppercase();
                if let Some(value) = map.get(&key) {
                    out.push_str(value);
                    i = j;
                    continue;
                }
            }
        }
        let ch_len = utf8_char_len(bytes[i]);
        out.push_str(&text[i..i + ch_len]);
        i += ch_len;
    }
    out
}

fn utf8_char_len(b: u8) -> usize {
    if b < 0x80 {
        1
    } else if b < 0xE0 {
        2
    } else if b < 0xF0 {
        3
    } else {
        4
    }
}

/// Resolve a string-equate right-hand side against the equates already
/// defined.  PBWin permits chains such as
/// `$TOOLTIPS_CLASS = $TOOLTIPS_CLASSA`, and the final source text must be
/// the literal value, not another `$name`.  Recursion is bounded by the map
/// size so a self-referential definition cannot loop forever.
fn resolve_equate_value(value: &str, map: &HashMap<String, String>) -> String {
    let mut resolved = value.to_string();
    for _ in 0..=map.len() {
        let next = substitute_equates_fast(&resolved, map);
        if next == resolved {
            break;
        }
        resolved = next;
    }
    resolved
}

/// CHW `Built-in_string_equates.htm`: the compiler-provided ANSI equates.
/// They are ordinary string equates, so seeding the table here makes them
/// expand exactly like user-defined ones.
fn builtin_string_equates() -> HashMap<String, String> {
    HashMap::from([
        ("$NUL".to_string(), "CHR$(0)".to_string()),
        ("$BEL".to_string(), "CHR$(7)".to_string()),
        ("$BS".to_string(), "CHR$(8)".to_string()),
        ("$TAB".to_string(), "CHR$(9)".to_string()),
        ("$LF".to_string(), "CHR$(10)".to_string()),
        ("$VT".to_string(), "CHR$(11)".to_string()),
        ("$FF".to_string(), "CHR$(12)".to_string()),
        ("$CR".to_string(), "CHR$(13)".to_string()),
        ("$CRLF".to_string(), "CHR$(13,10)".to_string()),
        ("$EOF".to_string(), "CHR$(26)".to_string()),
        ("$ESC".to_string(), "CHR$(27)".to_string()),
        ("$SPC".to_string(), "CHR$(32)".to_string()),
        ("$DQ".to_string(), "CHR$(34)".to_string()),
        ("$DQ2".to_string(), "CHR$(34,34)".to_string()),
        ("$SQ".to_string(), "CHR$(39)".to_string()),
        ("$SQ2".to_string(), "CHR$(39,39)".to_string()),
        ("$QCQ".to_string(), "CHR$(34, 44, 34)".to_string()),
        ("$WHITESPACE".to_string(), "CHR$(32, 9, 13, 10)".to_string()),
    ])
}

/// Preprocessor: resolves #INCLUDE, %CONSTANTS, MACRO blocks, and strips directives.
pub struct Preprocessor {
    constants: HashMap<String, i64>,
    /// String equates: `$CLSID_XXX = "..."` / `$$NAME` (batch 278).  The key
    /// is the full uppercase equate name (e.g. "$CLSID_FOO"); the value is the
    /// raw right-hand side of the definition line (quotes included), which is
    /// text-substituted where the equate name appears later in the source.
    string_constants: HashMap<String, String>,
    included: HashSet<PathBuf>,
    /// Second-pass include set: the macro-collection pass (batch 306) walks
    /// the include graph with its own cycle set so the emit pass can inline
    /// the same files again (with the now-complete macro table).
    collect_included: HashSet<PathBuf>,
    /// Canonicalised include paths, keyed by the path as written.  Official
    /// header sets pull hundreds of files through the same include guards in
    /// both passes; each canonicalize() is a filesystem open on Windows.
    canonical_paths: HashMap<PathBuf, PathBuf>,
    /// True while running the first (macro-collection) pass over the source.
    /// Regular lines are skipped; only MACRO definitions, %/$ constants,
    /// #IF stacks and #INCLUDE expansion run, so the macro table is complete
    /// before any line is expanded (PBWin semantics: WindowsX.inc defines
    /// ListBox_GetCurSel AFTER the function that calls it).
    collect_only: bool,
    /// Constants defined *during this pass* (plus the built-in SDK defaults),
    /// consulted by `%DEF(name)` in #IF guards.  The two-pass preprocess (batch
    /// 306) must NOT let the collection pass's definitions leak into the emit
    /// pass: official headers guard their defaults with
    /// `#IF NOT %DEF(%ANY_SIZE)` / `#IF NOT %DEF(%WIN32_WINNT)` — if the emit
    /// pass sees them as already defined, the `%ANY_SIZE = 1` line is skipped
    /// and the parser never registers it, so TYPE members like
    /// `table(%ANY_SIZE-1)` fail constant evaluation (38 parse errors, build44).
    defined_this_pass: HashSet<String>,
    macros: HashMap<String, MacroDef>,
    /// Per-macro expansion counter, used to give MACROTEMP identifiers and
    /// EXIT MACRO end labels a unique 4-digit suffix on each expansion.
    macro_expansions: HashMap<String, u32>,
    /// #RESOURCE ICON — the first field is the resource identifier exactly as
    /// written: a decimal id or a symbolic name ("zero").  PBWin's resource
    /// compiler keeps both forms, and samples load icons by name, so the
    /// identifier must survive to the post-link embedding step.
    pub resources: Vec<(String, PathBuf)>,
    /// #RESOURCE BITMAP/RCDATA/WAVE/TYPELIB — file-based raw resources.
    pub raw_resources: Vec<RawResource>,
    /// #RESOURCE STRING — individual string-table entries (grouped at embed).
    pub string_resources: Vec<StringResource>,
    /// #RESOURCE RES/PBR — pre-compiled binary resource files (parsed at
    /// embed; cannot be mixed with any other resource form).
    pub res_files: Vec<ResFileEntry>,
    /// #RESOURCE MANIFEST, id, "file.xml" — embedded as RT_MANIFEST so the
    /// EXE gets comctl32 v6 visual styles (flat buttons) like a PBWin build.
    pub manifests: Vec<(u32, PathBuf)>,
    /// `#EXPORT name [, name ...]` — names that must receive the DLL export
    /// attribute even though the procedure itself omits the EXPORT keyword.
    /// CHW #EXPORT adds the attribute to a Sub/Function declared elsewhere.
    pub export_names: Vec<String>,
    pub version_info: VersionInfo,
    /// Official PB: `#DIM ALL` == `OPTION EXPLICIT` (every variable must be
    /// declared). Recorded here so main.rs can enforce it at codegen time.
    dim_all: bool,
    /// `#STACK num_expr` — requested runtime stack size in bytes (CHW
    /// _STACK_metastatement.htm).  Recorded here (rounded up to the next
    /// 64 Kb boundary, minimum 128 Kb) so main.rs can pass it to the linker.
    stack_size: Option<u64>,
    /// `#CONSOLE ON` / `#CONSOLE OFF` (CHW meta directives).  Some(true)
    /// selects a console-subsystem EXE (PRINT/WRITE go to the owning console),
    /// Some(false) forces the GUI subsystem; None leaves the historical
    /// default (GUI, see codegen::link_exe).  Recorded here so main.rs can
    /// pass it to the linker as /SUBSYSTEM:CONSOLE.
    console_mode: Option<bool>,
    /// Extra user-supplied `#INCLUDE` search directories, in command-line
    /// order (`--include-dir <path>`, repeatable).  Consulted before the
    /// built-in PBWin install roots and the source directory for a bare
    /// include file name (msg1413: headers installed outside the hard-coded
    /// `C:\PBWin10\WINAPI` roots still resolve).
    include_dirs: Vec<PathBuf>,
    /// 64-bit bundle redirects: lowercase bare file name -> absolute path.
    /// Consulted before every normal #INCLUDE / #LINK search root so existing
    /// PowerBASIC sources that say `#INCLUDE "rmchart.inc"` or
    /// `#LINK "MLG.SLL"` pick up the 64-bit files shipped with PB64Basic
    /// without editing the source or clobbering the user's 32-bit copies.
    resolve_overrides: HashMap<String, PathBuf>,
    /// Directory of the top-level `.bas` file being compiled.  Resource
    /// directives (`#RESOURCE ICON`, `#RESOURCE file.ico`, manifests) are
    /// resolved against the project directory, like PBWin, even when the
    /// directive text lives in an `#INCLUDE`d library file in another folder.
    project_dir: Option<PathBuf>,
}

impl Default for Preprocessor {
    fn default() -> Self {
        Self::new()
    }
}

impl Preprocessor {
    pub fn new() -> Self {
        Preprocessor {
            constants: HashMap::from([
                // Batch 306: SDK version constants supplied before the official
                // headers run.  Note: the official includes DO define
                // %WIN32_WINNT themselves when unset — Win32Api.inc defaults
                // it to 0x0500, ObjBase.inc/ObjIdl.inc to 0x0600 via
                // `#IF (%NTDDI_VERSION >= ... AND NOT %DEF(%WIN32_WINNT))`.
                // Pre-defining 0x0600 keeps ws2def.inc's SOCKADDR_STORAGE on
                // the LongHorn alias path, which the recursive boolean
                // evaluator now reproduces faithfully.
                ("%WIN32_WINNT".to_string(), 0x0600),
                ("%WINVER".to_string(), 0x0600),
                ("%WIN32_IE".to_string(), 0x0700),
                // Hash family step 2 (revised in batch31): CHM built-in
                // compiler-identity equates.  Measured on PB/Win 10 with
                // #IF probes: %DEF(%PB_WIN32) TRUE and %PB_WIN32 = -1;
                // %DEF(%PB_DLL32) TRUE and %PB_DLL32 truthy even for EXE;
                // %PB_CC32 is NOT DEFINED at all (referencing it is Error
                // 460).  PB/CC-only guards like `#IF %DEF(%PB_CC32)` are the
                // standard way Windows sources pick the GUI branch (Gary
                // Beene's CommonDisplay.inc, WinAPI III AfxShowMsg, ...);
                // defining %PB_CC32 = 0 made %DEF see it as present and sent
                // every such file down the console branch.
                ("%PB_WIN32".to_string(), -1),
                ("%PB_DLL32".to_string(), -1),
                // %PB_CC32 intentionally absent: this compiler is a PB/Win
                // work-alike, not the Console Compiler.
                // PB_REVISION: high byte = 2 (0.2 line), low byte = 119 (patch).
                // 0x0277 = 631; its &H0FF00 part (0x0200) never matches the
                // PBWin10 &H1000 or PBWin9 &H0900 guards, so the existing
                // examples' fork branches are preserved.
                ("%PB_REVISION".to_string(), 0x0277),
                // PB_REVLETTER: no revision letter -> 0x20.
                ("%PB_REVLETTER".to_string(), 0x20),
                // PB_EXE: TRUE for an EXE target; set_build_mode flips it to
                // 0 for a DLL. Defaults to EXE (the documented default).
                ("%PB_EXE".to_string(), -1),
                // %PB64_TARGET_64: fork-only target marker (TRUE on x64),
                // defined through `%DEF` only on the 64-bit target.  Defaults
                // to 0 until set_target runs; this is not an official PBWin
                // constant, so headers must guard it with %DEF.
                ("%PB64_TARGET_64".to_string(), 0),
                // CHW Built-in_numeric_equates.htm / Built_In_RGB_Color_Equates.htm:
                // PBWin supplies these without any #INCLUDE.  CLONE_DRAW_017
                // (Walt Decker) uses them, so they must be present before the
                // source is parsed (batch 466).
                ("%MAX_PATH".to_string(), 260),
                ("%HALFTONE".to_string(), 4),
                ("%BS_AUTORADIOBUTTON".to_string(), 0x0000_0009),
                ("%BS_PUSHLIKE".to_string(), 0x0000_1000),
                ("%DS_SYSMODAL".to_string(), 0x0000_0002),
                ("%DS_CONTROL".to_string(), 0x0000_0400),
                ("%MF_ENABLED".to_string(), 0x0000_0000),
                ("%MF_GRAYED".to_string(), 0x0000_0001),
                ("%MF_CHECKED".to_string(), 0x0000_0008),
                ("%SB_HORZ".to_string(), 0),
                ("%SB_VERT".to_string(), 1),
                ("%SB_LINEUP".to_string(), 0),
                ("%SB_LINEDOWN".to_string(), 1),
                ("%SB_PAGEUP".to_string(), 2),
                ("%SB_PAGEDOWN".to_string(), 3),
                ("%SB_THUMBPOSITION".to_string(), 4),
                ("%SB_TOP".to_string(), 6),
                ("%SB_BOTTOM".to_string(), 7),
                ("%SC_CLOSE".to_string(), 0x0000_F060),
                ("%SC_RESTORE".to_string(), 0x0000_F120),
                ("%SW_MINIMIZE".to_string(), 6),
                ("%SW_NORMAL".to_string(), 1),
                ("%SW_RESTORE".to_string(), 9),
                ("%WM_DRAWITEM".to_string(), 0x002B),
                ("%WM_HSCROLL".to_string(), 0x0114),
                ("%WM_VSCROLL".to_string(), 0x0115),
                ("%WM_NCACTIVATE".to_string(), 0x0086),
                ("%WM_NCLBUTTONDOWN".to_string(), 0x00A1),
                ("%WM_RBUTTONDOWN".to_string(), 0x0204),
                ("%WM_RBUTTONUP".to_string(), 0x0205),
                ("%WS_EX_APPWINDOW".to_string(), 0x0004_0000),
                ("%WS_EX_NOPARENTNOTIFY".to_string(), 0x0000_0004),
                ("%RGB_AQUAMARINE".to_string(), 0x00D4_FF7F),
                ("%RGB_DIMGRAY".to_string(), 0x0069_6969),
                ("%RGB_IVORY".to_string(), 0x00F0_FFFF),
                ("%RGB_MOCCASIN".to_string(), 0x00B5_E4FF),
                ("%RGB_PALEGOLDENROD".to_string(), 0x00AA_E8EE),
                ("%RGB_PAPAYAWHIP".to_string(), 0x00D5_EFFF),
                ("%RGB_SKYBLUE".to_string(), 0x00EB_CE87),
                ("%RGB_STEELBLUE".to_string(), 0x00B4_8246),
            ]),
            string_constants: builtin_string_equates(),
            included: HashSet::new(),
            collect_included: HashSet::new(),
            canonical_paths: HashMap::new(),
            collect_only: false,
            export_names: Vec::new(),
            defined_this_pass: HashSet::from([
                "%WIN32_WINNT".to_string(),
                "%WINVER".to_string(),
                "%WIN32_IE".to_string(),
                "%PB_WIN32".to_string(),
                "%PB_DLL32".to_string(),
                "%PB_REVISION".to_string(),
                "%PB_REVLETTER".to_string(),
                "%PB_EXE".to_string(),
            ]),
            macros: HashMap::new(),
            macro_expansions: HashMap::new(),
            resources: Vec::new(),
            raw_resources: Vec::new(),
            string_resources: Vec::new(),
            res_files: Vec::new(),
            manifests: Vec::new(),
            version_info: VersionInfo::default(),
            dim_all: false,
            stack_size: None,
            console_mode: None,
            include_dirs: Vec::new(),
            resolve_overrides: HashMap::new(),
            project_dir: None,
        }
    }

    /// Configure the compilation target before preprocessing so #IF guards can
    /// select target-specific code (e.g. linking a 32-bit vs 64-bit COFF object
    /// produced by bin2coff).  Defines %TARGET_64 / %TARGET_32 as PB truth
    /// (-1) on the matching target and 0 on the other.  These live in the
    /// cross-pass `constants` table, so they are available in both
    /// preprocessing passes and are not cleared by reset_defined_this_pass.
    pub fn set_target(&mut self, target: &str) {
        let t = target.to_ascii_lowercase();
        let is_64 = t.contains("x86_64") || t.contains("aarch64");
        self.constants
            .insert("%TARGET_64".to_string(), if is_64 { -1 } else { 0 });
        self.constants
            .insert("%TARGET_32".to_string(), if is_64 { 0 } else { -1 });
        // Fork-only marker: `%DEF(%PB64_TARGET_64)` is true only for x64.
        // The official headers can therefore keep a NATIVE-aligned layout on
        // x64 while falling back to their PBWin-compatible packed layout on
        // i686, without exposing the keyword to PBWin.
        self.constants
            .insert("%PB64_TARGET_64".to_string(), if is_64 { -1 } else { 0 });
    }

    /// Configure the build output type before preprocessing so %PB_EXE carries
    /// the CHM value: TRUE (non-zero) for an EXE, FALSE (zero) for a DLL. SLL
    /// builds are not executables, so %PB_EXE is set to 0 there as well. The
    /// equate stays defined in every mode (CHM: %DEF(%PB_EXE) is always TRUE);
    /// only its assigned value changes.
    pub fn set_build_mode(&mut self, exe_mode: bool, dll_mode: bool, sll_mode: bool) {
        let val = if exe_mode { -1 } else { 0 };
        let _ = (dll_mode, sll_mode);
        self.constants.insert("%PB_EXE".to_string(), val);
    }

    /// Register one extra `#INCLUDE` search directory (repeatable from the
    /// command line).  Blank/whitespace entries are ignored; duplicates are
    /// collapsed so a directory passed twice does not lose search order or
    /// waste a probe.  User directories are consulted before the built-in
    /// PBWin install roots and the source directory.
    pub fn add_include_dir(&mut self, dir: &str) {
        let trimmed = dir.trim();
        if trimmed.is_empty() {
            return;
        }
        let path = PathBuf::from(trimmed);
        if !self.include_dirs.contains(&path) {
            self.include_dirs.push(path);
        }
    }

    /// Register a bare-filename redirect for the selected 64-bit target, e.g.
    /// `rmchart.inc` -> `<package>/rmchart/rmchart.inc`.  Only a spec with no
    /// directory component is redirected, so an explicit project path always
    /// wins.  Main registers these only for 64-bit builds (`--target x86_64...`)
    /// from files actually shipped with the package; 32-bit builds keep using
    /// the user's own files untouched.
    pub fn add_resolve_override(&mut self, name: &str, path: &Path) {
        let key = name.trim().to_ascii_lowercase();
        if key.is_empty() || !path.is_file() {
            return;
        }
        self.resolve_overrides.insert(key, path.to_path_buf());
    }

    /// Run the full two-pass preprocess (batch 306).  Pass 1 walks the source
    /// and include graph collecting every MACRO definition (with the correct
    /// #IF/constant state); pass 2 re-runs the same walk with the complete
    /// macro table so "use before macro definition" (WindowsX.inc:
    /// ListBox_GetCurSel) expands exactly like PBWin.
    pub fn preprocess(&mut self, path: &Path) -> PbResult<Vec<SourceLine>> {
        // Resource paths in include files are relative to the main project
        // file's directory (PBWin behaves this way; see #RESOURCE ICON in
        // PB_ToolbarLIB.inc using "..\..\Libraries\Graphics\add.ico").
        let main_canon = std::fs::canonicalize(path).unwrap_or_else(|_| path.to_path_buf());
        self.project_dir = main_canon.parent().map(|p| p.to_path_buf());
        // Each pass sees a fresh "defined this pass" set: the guarded
        // `#IF NOT %DEF(%ANY_SIZE)` definition lines must be emitted to the
        // parser in BOTH passes (collection pass builds the macro/constant
        // state; emit pass re-emits the same lines so the parser registers
        // them), exactly like a single PBWin pass.
        self.collect_only = true;
        self.collect_included.clear();
        self.macros.clear();
        self.macro_expansions.clear();
        self.reset_defined_this_pass();
        let _ = self.process_file(path)?;
        self.collect_only = false;
        self.reset_defined_this_pass();
        let lines = self.process_file(path)?;
        Ok(lines)
    }

    /// Restore `defined_this_pass` to just the built-in SDK defaults.
    fn reset_defined_this_pass(&mut self) {
        self.defined_this_pass.clear();
        for k in [
            "%WIN32_WINNT",
            "%WINVER",
            "%WIN32_IE",
            "%PB_WIN32",
            "%PB_DLL32",
            "%PB_REVISION",
            "%PB_REVLETTER",
            "%PB_EXE",
        ] {
            self.defined_this_pass.insert(k.to_string());
        }
        // %PB64_TARGET_64 is defined only on the 64-bit target.  The value
        // lives in the cross-pass constants table; the presence test (%DEF)
        // must follow the current target, not merely the fact that the key
        // exists.
        if self.constants.get("%PB64_TARGET_64").copied().unwrap_or(0) != 0 {
            self.defined_this_pass.insert("%PB64_TARGET_64".to_string());
        }
    }

    /// Process a source file, returning all resolved lines (with includes inlined).
    pub fn process_file(&mut self, path: &Path) -> PbResult<Vec<SourceLine>> {
        let canonical = match self.canonical_paths.get(path) {
            Some(c) => c.clone(),
            None => {
                let c = std::fs::canonicalize(path).map_err(|e| {
                    PbError::io(format!("Cannot resolve path {}: {}", path.display(), e))
                })?;
                self.canonical_paths.insert(path.to_path_buf(), c.clone());
                c
            }
        };

        let included_set = if self.collect_only {
            &mut self.collect_included
        } else {
            &mut self.included
        };
        if included_set.contains(&canonical) {
            return Ok(Vec::new()); // cycle detection
        }
        included_set.insert(canonical.clone());

        // PB sources are often ANSI/GBK (not UTF-8). Try UTF-8 first; on
        // failure fall back to lossy decode (comments/strings may show
        // replacement chars, but ASCII keywords & structure are unaffected).
        let bytes = std::fs::read(&canonical)
            .map_err(|e| PbError::io(format!("Cannot read {}: {}", canonical.display(), e)))?;
        let content = match String::from_utf8(bytes.clone()) {
            Ok(s) => s,
            // PBWin source files are ANSI/GBK.  Decode each byte to the
            // matching Latin-1 code point so the original bytes survive a
            // round-trip through the compiler; UTF-8 lossy decoding turned
            // every non-ASCII literal (for example the "º" in Address.bas)
            // into U+FFFD and printed mojibake at run time.
            Err(_) => bytes.iter().map(|&b| char::from(b)).collect(),
        };

        self.process_source(&content, &canonical)
    }

    fn process_source(&mut self, source: &str, file: &Path) -> PbResult<Vec<SourceLine>> {
        let asset_base = self
            .project_dir
            .clone()
            .unwrap_or_else(|| file.to_path_buf());
        let mut lines = Vec::new();
        let raw_lines: Vec<&str> = source.lines().collect();
        let mut i = 0;
        let mut if_stack: Vec<bool> = Vec::new(); // stack of "are we in an active block?"
        let mut prefix: Option<String> = None; // active PREFIX "source code" (batch 26)
        let mut struct_depth: usize = 0; // TYPE/UNION nesting (batch 306)

        while i < raw_lines.len() {
            let line_num = i + 1;
            let raw = raw_lines[i];
            let trimmed = raw.trim();

            // Collection pass only needs directives, %/$ equates and MACRO
            // definitions.  Official headers are ~67k lines of DECLAREs/TYPEs;
            // running trim + uppercase + every directive test on each of them
            // twice was the remaining preprocessing cost after the macro
            // lookup fix.  Skip ordinary code lines here without touching the
            // string.  #IF/#ELSE/#ENDIF still work because they start with '#'.
            if self.collect_only {
                let first = trimmed.as_bytes().first().copied();
                let is_macro =
                    trimmed.len() >= 5 && trimmed.as_bytes()[..5].eq_ignore_ascii_case(b"MACRO");
                if !matches!(first, Some(b'#' | b'%' | b'$')) && !is_macro {
                    i += 1;
                    continue;
                }
            }

            // Check if we're inside an inactive #IF block
            let active = if_stack.iter().all(|&b| b);

            // Handle #IF / #ELSEIF / #ELSE / #ENDIF
            let upper = trimmed.to_uppercase();
            if upper.starts_with("#IF ") || upper.starts_with("#IF\t") {
                let raw_cond = trimmed[3..].trim();
                if Self::contains_float_literal(&raw_cond.to_uppercase()) {
                    return Err(PbError::preprocessor(
                        "Error 427: Integer constant expected",
                        file.to_str(),
                        line_num,
                    ));
                }
                let condition = self.evaluate_if_condition(raw_cond);
                if active {
                    if_stack.push(condition);
                } else {
                    if_stack.push(false); // nested in inactive block
                }
                i += 1;
                continue;
            }
            if upper == "#ELSE"
                || upper.starts_with("#ELSE ")
                || upper.starts_with("#ELSE\t")
                || upper.starts_with("#ELSE'")
            {
                let len = if_stack.len();
                let parent_active = if len > 1 {
                    if_stack[..len - 1].iter().all(|&b| b)
                } else {
                    true
                };
                if let Some(last) = if_stack.last_mut() {
                    if parent_active {
                        *last = !*last;
                    }
                }
                i += 1;
                continue;
            }
            if upper.starts_with("#ELSEIF ") || upper.starts_with("#ELSEIF\t") {
                let len = if_stack.len();
                let parent_active = if len > 1 {
                    if_stack[..len - 1].iter().all(|&b| b)
                } else {
                    true
                };
                let raw_cond = trimmed[8..].trim();
                if Self::contains_float_literal(&raw_cond.to_uppercase()) {
                    return Err(PbError::preprocessor(
                        "Error 427: Integer constant expected",
                        file.to_str(),
                        line_num,
                    ));
                }
                let cond = self.evaluate_if_condition(raw_cond);
                if let Some(last) = if_stack.last_mut() {
                    if parent_active {
                        if *last {
                            *last = false;
                        } else {
                            *last = cond;
                        }
                    }
                }
                i += 1;
                continue;
            }
            if upper == "#ENDIF"
                || upper.starts_with("#ENDIF ")
                || upper.starts_with("#ENDIF\t")
                || upper.starts_with("#ENDIF'")
            {
                if_stack.pop();
                i += 1;
                continue;
            }

            if !active {
                i += 1;
                continue;
            }

            // Handle line continuations: join lines ending with _
            // Must strip comments BEFORE checking for _, because a comment may
            // contain a trailing _ that isn't a real continuation marker.
            // e.g.: IF X=1 _ ' old code was: IF X=1 AND Y=2 _
            //           OR Z=3 THEN
            let mut full_line = raw.to_string();
            loop {
                let mut code_owned = strip_trailing_comment(&full_line).to_string();
                // Batch 306: PBWin's continuation rule allows a standalone `_`
                // to be followed by text on the same line — the official
                // ObjBase.inc writes `AS ANY, _ IStorage PTR` (L1245) and
                // `AS ANY _ FAR * LPVOID` (BindMoniker, L1346) where the text
                // after the underscore is a documentation hint, not a real
                // continuation.  PBWin ignores everything after the underscore
                // (to end of line); the underscore itself still continues the
                // line into the next physical row.  Strip that trailing text so
                // the emitted line never carries a mid-line underscore.
                if let Some(pos) = standalone_underscore_with_tail(&code_owned) {
                    code_owned.truncate(pos + 1);
                }
                let trimmed_code = code_owned.trim_end();
                if !trimmed_code.ends_with('_') || trimmed_code.len() <= 1 {
                    break;
                }
                // PBWin only treats `_` as a continuation when it is preceded
                // by whitespace (`expr _`).  An identifier may legally end in
                // `_` (`FUNCTION = bearermode_` in Mcx.inc), and gluing the
                // next physical line onto it silently swallows `END FUNCTION`.
                let before_underscore = &trimmed_code[..trimmed_code.len() - 1];
                // PBWin accepts `_` after any token boundary, not only after
                // whitespace: official samples write `... ,_` / `)... _`.
                // Only refuse when the underscore is part of an identifier
                // (`bearermode_`), which would otherwise swallow the next line.
                let prev = before_underscore.chars().last();
                let ident_char = prev
                    .map(|c| c.is_ascii_alphanumeric() || c == '_' || c == '$')
                    .unwrap_or(false);
                if ident_char {
                    break;
                }
                full_line = before_underscore.to_string();
                i += 1;
                if i < raw_lines.len() {
                    let nxt = raw_lines[i].trim();
                    // Batch 306: an official include (WinDNS.inc) places a
                    // #IF / #ELSE / #ENDIF directive INSIDE a continued
                    // DECLARE parameter list (`... AS DNS_FREE_TYPE _` followed
                    // by a lone `_` then `#ENDIF ' ...`).  The directive line
                    // must NOT be glued onto the continued statement — it has
                    // to stay a standalone preprocessor line so the #IF stack
                    // stays balanced (PBWin treats directives the same way).
                    if nxt.starts_with('#') {
                        break;
                    }
                    full_line.push(' ');
                    full_line.push_str(nxt);
                }
            }

            let trimmed_full = full_line.trim();

            // Skip empty lines and comments
            if trimmed_full.is_empty() || trimmed_full.starts_with('\'') {
                i += 1;
                continue;
            }
            // REM comment
            if trimmed_full.len() >= 3
                && trimmed_full[..3].to_uppercase() == "REM"
                && (trimmed_full.len() == 3 || !trimmed_full.as_bytes()[3].is_ascii_alphanumeric())
            {
                i += 1;
                continue;
            }

            let upper_full = trimmed_full.to_uppercase();

            // #CONSOLE OFF / #CONSOLE ON are legal PB directives.  Batch 376
            // restores the target split documented by PB/CC: under #CONSOLE ON
            // `?` is the CON.PRINT shorthand; under the GUI subsystem it stays
            // the PB/Win MSGBOX abbreviation.
            if upper_full.starts_with("#CONSOLE OFF") {
                self.console_mode = Some(false);
                i += 1;
                continue;
            }
            if upper_full.starts_with("#CONSOLE ON") {
                self.console_mode = Some(true);
                i += 1;
                continue;
            }
            // (batch 129 note: #INCLUDE win32api.inc / windows.inc used to set
            //  console_off = true; that flag is gone, the directive itself is
            //  still handled normally below.)

            // Batch 376: `?` follows the target.  PB/CC documents it as
            // CON.PRINT (Screen_Text_Commands.htm); PB/Win documents it as
            // MSGBOX (msgbox_s.htm).  The lexer/parser Question token remains
            // the safety net for statement positions this pass does not see.
            let replaced: Option<String> = if trimmed_full.starts_with('?') {
                let rest = trimmed_full.strip_prefix('?').unwrap().trim_start();
                let stmt = if self.console_mode == Some(true) {
                    "CON.PRINT"
                } else {
                    "MSGBOX"
                };
                Some(format!("{} {}", stmt, rest))
            } else {
                None
            };
            let trimmed_full: &str = replaced.as_deref().unwrap_or(trimmed_full);

            // MACRO / END MACRO (batch 27): collect definitions, skip their lines.
            // Batch 491: the keyword needs a word boundary.  `starts_with("MACRO")`
            // also matched ordinary declarations such as
            //   MacroInstructionCount AS DWORD      (D3D10shader.inc:368)
            // which then swallowed the rest of the header as a macro body.
            if starts_with_keyword(&upper_full, "MACRO") {
                i = self.collect_macro(&raw_lines, i, trimmed_full);
                continue;
            }
            if upper_full.starts_with("END MACRO") {
                // stray END MACRO — skip
                i += 1;
                continue;
            }

            // PREFIX / END PREFIX (batch 26): prepend "source code" to every
            // following line until END PREFIX. Text-level transform only.
            if upper_full == "END PREFIX" {
                prefix = None;
                i += 1;
                continue;
            }
            if upper_full.starts_with("PREFIX") {
                let rest = trimmed_full[6..].trim();
                if let Some(code) = extract_string(rest) {
                    prefix = Some(code);
                }
                i += 1;
                continue;
            }

            // #COMPILE / #COMPILER — the compiler-family selector also fixes
            // the meaning of the `?` shorthand: PB/CC treats it as CON.PRINT,
            // PB/Win treats it as MSGBOX.  Respect the declared family before
            // skipping the directive itself.
            if upper_full.starts_with("#COMPILER") {
                if upper_full.contains("PBCC") {
                    self.console_mode = Some(true);
                } else if upper_full.contains("PBWIN") {
                    self.console_mode = Some(false);
                }
                i += 1;
                continue;
            }
            if upper_full.starts_with("#COMPILE") {
                i += 1;
                continue;
            }

            // #DIM ALL — official meta-directive == OPTION EXPLICIT.
            // Record it (main.rs enforces at codegen); other #DIM forms skip.
            if upper_full.starts_with("#DIM") {
                if upper_full.starts_with("#DIM ALL") {
                    self.dim_all = true;
                }
                i += 1;
                continue;
            }

            // #REGISTER — skip
            if upper_full.starts_with("#REGISTER") {
                i += 1;
                continue;
            }

            // #MESSAGES COMMAND / NOTIFY — CHW _MESSAGES_metastatement.htm:
            // selects whether %WM_NOTIFY is also dispatched to Control Callback
            // Functions.  The fork's callback dispatch already passes both
            // message classes through (PBWin's NOTIFY is the default), so the
            // directive is accepted and recorded as a no-op.
            if upper_full.starts_with("#MESSAGES") {
                i += 1;
                continue;
            }

            // #OPTIMIZE CODE [ON|OFF] / {SIZE|SPEED} — CHW
            // _OPTIMIZE_metastatement.htm: compiler optimization preference.
            // The fork's LLVM backend drives optimization via -O flags, so the
            // directive is accepted and ignored (SIZE/SPEED have no codegen
            // equivalent here).
            if upper_full.starts_with("#OPTIMIZE") {
                i += 1;
                continue;
            }

            // #STACK num_expr — CHW _STACK_metastatement.htm: requested runtime
            // stack size in bytes, rounded up to the next 64 Kb boundary, minimum
            // 128 Kb, default 1 Mb.  Recorded and passed to the linker as
            // /STACK:bytes by main.rs.
            if upper_full.starts_with("#STACK") {
                let rest = trimmed_full[6..].trim();
                if let Ok(n) = rest.parse::<u64>() {
                    let mut n = n.max(128 * 1024);
                    n = n.div_ceil(65536) * 65536;
                    self.stack_size = Some(n);
                }
                i += 1;
                continue;
            }

            // #TOOLS [ON|+|OFF|-] — CHW _TOOLS_metastatement.htm: disables the
            // TRACE / PROFILE / CALLSTK instrumentation.  The fork generates no
            // such instrumentation, so accept and ignore.
            if upper_full.starts_with("#TOOLS") {
                i += 1;
                continue;
            }

            // #UTILITY "text" — CHW _UTILITY_metastatement.htm: "The entire
            // line is ignored by the PowerBASIC compiler."  Swallow it.
            if upper_full.starts_with("#UTILITY") {
                i += 1;
                continue;
            }

            // #EXPORT name [, name ...] — CHW _EXPORT_metastatement.htm:
            // add the EXPORT attribute to a Sub/Function declared elsewhere.
            // Collect the names and let codegen mark their IR definitions
            // `dllexport`; unlike the ASM-only directives below this has a
            // real link-time effect for DLL output.
            if upper_full.starts_with("#EXPORT") {
                if !self.collect_only {
                    let rest = trimmed_full
                        .split_once(' ')
                        .map(|(_, r)| r)
                        .unwrap_or("")
                        .trim();
                    let rest = rest.split('\'').next().unwrap_or(rest);
                    for name in rest.split(',') {
                        let n = name.trim();
                        if !n.is_empty() {
                            self.export_names.push(n.to_uppercase());
                        }
                    }
                }
                i += 1;
                continue;
            }

            // #ALIGN / #BLOAT / #COM / #PAGE / #UNIQUE — CHW
            // metastatements with no 64-bit fork semantics:
            //   #ALIGN  NOP-pads instruction boundaries (assembler-level)
            //   #BLOAT  inflates the disk image (running size unaffected)
            //   #COM    COM type-library info (CLASS/DOC/HELP/NAME/GUID/TLIB)
            //   #PAGE   IDE print pagination — CHW: "no effect on your
            //           compiled code"
            //   #UNIQUE VAR [ON|OFF] — unique-name check (default OFF)
            // All are accepted and swallowed so official sources compile
            // (#PAGE is exactly equivalent to CHW; the rest are documented as
            // not implemented in the coverage CSV).  (A/B/C re-audit.)
            if upper_full.starts_with("#ALIGN")
                || upper_full.starts_with("#BLOAT")
                || upper_full.starts_with("#COM")
                || upper_full.starts_with("#PAGE")
                || upper_full.starts_with("#UNIQUE")
            {
                i += 1;
                continue;
            }

            // #DEBUG — skip (bounds/display/error/numeric all covered by this)
            if upper_full.starts_with("#DEBUG") {
                i += 1;
                continue;
            }

            // #OPTION — skip (explicit/ansi etc., we don't enforce)
            if upper_full.starts_with("#OPTION") {
                i += 1;
                continue;
            }

            // #PBFORMS ... — PBForms code-generator bookkeeping lines
            // (#PBForms BEGIN DIALOG ..., #PBForms END DIALOG, #PBForms BEGIN
            // CLEANUP ...).  PBWin10 recognises them and emits no code; the
            // PBForms add-in reads them back from the source.  Swallow the
            // whole line so generated forms code compiles unchanged.
            if upper_full.starts_with("#PBFORMS") {
                i += 1;
                continue;
            }

            // DEBUG
            // #RESOURCE STRING, ResID, "text" [, LangID] — string-table entry.
            // ResID must be numeric; text is 1..127 chars, no embedded nul.
            // Collected individually and grouped into 16-ID RT_STRING blocks
            // at embed time (block name = (id>>4)+1, slot = id&15).
            if upper_full.starts_with("#RESOURCE STRING") {
                let rest = trimmed_full
                    .strip_prefix("#RESOURCE STRING")
                    .or_else(|| trimmed_full.strip_prefix("#resource string"))
                    .unwrap_or("")
                    .trim()
                    .trim_start_matches(",")
                    .trim();
                let parts: Vec<&str> = rest.split(',').map(|s| s.trim()).collect();
                if parts.len() >= 2 {
                    if let Ok(sid) = parts[0].parse::<u32>() {
                        if let Some(text) = extract_string(parts[1]) {
                            // Optional LangID (4th comma field); default 1033.
                            let lang = parts
                                .get(2)
                                .and_then(|l| l.trim().parse::<u16>().ok())
                                .unwrap_or(1033);
                            if !self.collect_only {
                                self.string_resources.push(StringResource {
                                    id: sid,
                                    text,
                                    lang_id: lang,
                                });
                            }
                        }
                    }
                }
                i += 1;
                continue;
            }
            // #RESOURCE BITMAP/RCDATA/WAVE/TYPELIB, ResID, "file" — file-based
            // raw resources, collected for post-link UpdateResource embedding.
            // Type mapping measured from PBWin10 (llvm-readobj): BITMAP ->
            // RT_BITMAP(2, 14-byte header stripped), RCDATA -> RT_RCDATA(10),
            // WAVE -> custom "WAVE", TYPELIB -> custom "TYPELIB".
            let file_kind = ["BITMAP", "RCDATA", "WAVE", "TYPELIB"]
                .iter()
                .find(|k| upper_full.starts_with(&format!("#RESOURCE {}", k)));
            if let Some(kind_word) = file_kind {
                let prefix_len = "#RESOURCE ".len() + kind_word.len();
                let rest = trimmed_full[prefix_len..]
                    .trim()
                    .trim_start_matches(",")
                    .trim();
                // Both official spellings occur:
                //   #RESOURCE BITMAP, 100, "x.bmp"
                //   #Resource Bitmap cowgirl "cowgirl.bmp"
                // Named IDs must survive as strings so LoadImage("cowgirl")
                // finds the post-link RT_BITMAP entry.
                let (raw_id, raw_path) = if let Some((a, b)) = rest.split_once(',') {
                    (a.trim(), b.trim())
                } else {
                    match rest.find(char::is_whitespace) {
                        Some(pos) => (rest[..pos].trim(), rest[pos..].trim()),
                        None => ("", ""),
                    }
                };
                let res_id = if raw_id.parse::<u32>().is_ok() {
                    raw_id.to_string()
                } else {
                    extract_string(raw_id)
                        .or_else(|| {
                            let t = raw_id.trim();
                            (!t.is_empty()).then(|| t.to_string())
                        })
                        .unwrap_or_default()
                };
                if !res_id.is_empty() {
                    // batch 29: 1198 uses `$MyImage = "floor.png"` then
                    // `#Resource RcData, myimage, $MyImage`.  String equates
                    // are normally substituted after directive handling, so
                    // expand the path here before extracting the literal.
                    let raw_path_expanded =
                        substitute_equates_fast(raw_path, &self.string_constants);
                    if let Some(res_path) = extract_string(&raw_path_expanded) {
                        let resolved =
                            resolve_asset_path(&asset_base, &res_path, &self.include_dirs);
                        if resolved.exists() {
                            if !self.collect_only {
                                let type_kind = match *kind_word {
                                    "BITMAP" => RawResType::Bitmap,
                                    "RCDATA" => RawResType::RcData,
                                    "WAVE" => RawResType::Wave,
                                    _ => RawResType::TypeLib,
                                };
                                self.raw_resources.push(RawResource {
                                    id: res_id,
                                    type_kind,
                                    path: resolved,
                                });
                            }
                        } else if !self.collect_only {
                            eprintln!(
                                "[PB64Basic] warning: #RESOURCE {} file not found: {}",
                                kind_word,
                                resolved.display()
                            );
                        }
                    }
                }
                i += 1;
                continue;
            }
            // #RESOURCE RES, "file.RES" / #RESOURCE PBR, "file.PBR" — a
            // pre-compiled binary resource file.  Only the file path is
            // collected here; the binary is parsed into individual resource
            // entries at embed time.  CHM hard rule: RES/PBR cannot be mixed
            // with any other #RESOURCE form (enforced after preprocessing).
            let res_kind = if upper_full.starts_with("#RESOURCE RES") {
                Some(false)
            } else if upper_full.starts_with("#RESOURCE PBR") {
                Some(true)
            } else {
                None
            };
            if let Some(is_pbr) = res_kind {
                let marker = if is_pbr {
                    "#RESOURCE PBR"
                } else {
                    "#RESOURCE RES"
                };
                let rest = trimmed_full
                    .strip_prefix(marker)
                    .or_else(|| {
                        trimmed_full.strip_prefix(if is_pbr {
                            "#resource pbr"
                        } else {
                            "#resource res"
                        })
                    })
                    .unwrap_or("")
                    .trim()
                    .trim_start_matches(",")
                    .trim();
                if let Some(res_path) = extract_string(rest) {
                    let resolved = resolve_asset_path(&asset_base, &res_path, &self.include_dirs);
                    if resolved.exists() {
                        if !self.collect_only {
                            self.res_files.push(ResFileEntry {
                                path: resolved,
                                is_pbr,
                            });
                        }
                    } else if !self.collect_only {
                        eprintln!(
                            "[PB64Basic] warning: #RESOURCE {} file not found: {}",
                            if is_pbr { "PBR" } else { "RES" },
                            resolved.display()
                        );
                    }
                }
                i += 1;
                continue;
            }
            // #RESOURCE "file.PBR" / "file.RES" — PBWin's extension-inferred
            // shorthand.  It has no RES/PBR keyword, so the explicit branch
            // above never sees it; without this branch the resource is ignored
            // and IMAGE/IMGBUTTON names stay blank at runtime.
            if upper_full.starts_with("#RESOURCE") {
                // `#Resource` is the same nine ASCII characters; slicing the
                // original line keeps the case-insensitive match simple.
                let rest = if trimmed_full.len() >= 9 {
                    trimmed_full[9..].trim()
                } else {
                    ""
                }
                .trim_start_matches(",")
                .trim();
                if let Some(res_path) = extract_string(rest) {
                    let lower = res_path.to_ascii_lowercase();
                    if lower.ends_with(".pbr") || lower.ends_with(".res") {
                        let resolved =
                            resolve_asset_path(&asset_base, &res_path, &self.include_dirs);
                        if resolved.exists() {
                            if !self.collect_only {
                                self.res_files.push(ResFileEntry {
                                    path: resolved,
                                    is_pbr: lower.ends_with(".pbr"),
                                });
                            }
                        } else if !self.collect_only {
                            eprintln!(
                                "[PB64Basic] warning: #RESOURCE file not found: {}",
                                resolved.display()
                            );
                        }
                        i += 1;
                        continue;
                    }
                }
            }
            // #RESOURCE ICON, id, "file.ico" — collect for post-link embedding
            if upper_full.starts_with("#RESOURCE ICON") {
                let rest = trimmed_full[14..].trim().trim_start_matches(",").trim();
                // Both official spellings occur in the corpus:
                //   #RESOURCE ICON, 100, "Hello.ico"
                //   #Resource Icon zero "0.ico"
                // The second form is space separated, so splitting on commas
                // alone silently dropped every named icon.
                let (raw_id, raw_path) = if let Some((a, b)) = rest.split_once(',') {
                    (a.trim(), b.trim())
                } else if let Some(stripped) = rest.strip_prefix('"') {
                    match stripped.find('"') {
                        Some(end) => {
                            let q = &rest[..end + 2];
                            (q, stripped[end + 1..].trim())
                        }
                        None => ("", ""),
                    }
                } else {
                    match rest.find(char::is_whitespace) {
                        Some(pos) => (rest[..pos].trim(), rest[pos..].trim()),
                        None => ("", ""),
                    }
                };
                let res_id = if raw_id.parse::<u32>().is_ok() {
                    raw_id.to_string()
                } else {
                    extract_string(raw_id)
                        .or_else(|| {
                            let t = raw_id.trim();
                            (!t.is_empty()).then(|| t.to_string())
                        })
                        .unwrap_or_default()
                };
                if !res_id.is_empty() {
                    if let Some(icon_path) = extract_string(raw_path) {
                        let resolved =
                            resolve_asset_path(&asset_base, &icon_path, &self.include_dirs);
                        if resolved.exists() {
                            if !self.collect_only {
                                self.resources.push((res_id, resolved));
                            }
                        } else if !self.collect_only {
                            eprintln!(
                                "[PB64Basic] warning: #RESOURCE ICON file not found: {}",
                                resolved.display()
                            );
                        }
                    }
                }
                i += 1;
                continue;
            }
            // #RESOURCE MANIFEST, id, "file.xml" — visual-styles manifest,
            // embedded post-link as RT_MANIFEST (same layout as ICON).
            if upper_full.starts_with("#RESOURCE MANIFEST") {
                let rest = trimmed_full[18..].trim().trim_start_matches(",").trim();
                let parts: Vec<&str> = rest.split(',').map(|s| s.trim()).collect();
                if parts.len() >= 2 {
                    if let Ok(id) = parts[0].parse::<u32>() {
                        if let Some(mpath) = extract_string(parts[1]) {
                            let resolved =
                                resolve_asset_path(&asset_base, &mpath, &self.include_dirs);
                            if resolved.exists() {
                                self.manifests.push((id, resolved));
                            } else {
                                eprintln!(
                                    "[PB64Basic] warning: #RESOURCE MANIFEST file not found: {}",
                                    resolved.display()
                                );
                            }
                        }
                    }
                }
                i += 1;
                continue;
            }
            // #RESOURCE VERSIONINFO / FILEVERSION / PRODUCTVERSION / STRINGINFO / VERSION$
            if upper_full.starts_with("#RESOURCE FILEVERSION") {
                let nums: Vec<u32> = trimmed_full[21..]
                    .split(',')
                    .filter_map(|x| {
                        let t = x.trim();
                        if let Some(name) = t.strip_prefix('%') {
                            self.constants
                                .get(&format!("%{}", name.trim().to_uppercase()))
                                .copied()
                                .map(|v| v as u32)
                        } else {
                            t.parse().ok()
                        }
                    })
                    .collect();
                if nums.len() >= 4 {
                    self.version_info.file_version = (nums[0], nums[1], nums[2], nums[3]);
                }
                i += 1;
                continue;
            }
            if upper_full.starts_with("#RESOURCE PRODUCTVERSION") {
                let nums: Vec<u32> = trimmed_full[24..]
                    .split(',')
                    .filter_map(|x| {
                        let t = x.trim();
                        if let Some(name) = t.strip_prefix('%') {
                            self.constants
                                .get(&format!("%{}", name.trim().to_uppercase()))
                                .copied()
                                .map(|v| v as u32)
                        } else {
                            t.parse().ok()
                        }
                    })
                    .collect();
                if nums.len() >= 4 {
                    self.version_info.product_version = (nums[0], nums[1], nums[2], nums[3]);
                }
                i += 1;
                continue;
            }
            if upper_full.starts_with("#RESOURCE STRINGINFO") {
                let _q: Vec<Option<String>> = [trimmed_full[20..].trim()]
                    .iter()
                    .map(|s| extract_string(s))
                    .collect();
                // Parse two quoted strings: "0409", "04B0" = LANGID, CODEPAGE.
                let mut strs: Vec<String> = Vec::new();
                for part in trimmed_full[20..].split(',') {
                    if let Some(v) = extract_string(part.trim()) {
                        strs.push(v);
                    }
                }
                if strs.len() >= 2 {
                    self.version_info.lang_id = u16::from_str_radix(&strs[0], 16).unwrap_or(0x0409);
                    self.version_info.codepage =
                        u16::from_str_radix(&strs[1], 16).unwrap_or(0x04B0);
                }
                i += 1;
                continue;
            }
            if upper_full.starts_with("#RESOURCE VERSION") && trimmed_full.contains("$") {
                // #RESOURCE VERSION$ "Key", "Value"
                let rest = trimmed_full[18..].trim();
                let parts: Vec<&str> = rest.splitn(2, ',').map(|s| s.trim()).collect();
                if parts.len() == 2 {
                    if let (Some(k), Some(v)) = (extract_string(parts[0]), extract_string(parts[1]))
                    {
                        self.version_info.strings.push((k, v));
                    }
                }
                i += 1;
                continue;
            }
            // #RESOURCE VERSIONINFO (just a marker, skip)
            if upper_full.starts_with("#RESOURCE") {
                i += 1;
                continue;
            }

            // #INCLUDE "file"  (also `#INCLUDE ONCE "file"`, the PBWin-official
            // form; batch 276: official samples always use ONCE.  ONCE-once
            // semantics are the same here since included paths are tracked
            // per file, so just strip the keyword.)
            if upper_full.starts_with("#INCLUDE") {
                let mut rest = trimmed_full[8..].trim();
                if let Some(no_once) = rest
                    .strip_prefix("ONCE")
                    .or_else(|| rest.strip_prefix("once"))
                    .or_else(|| rest.strip_prefix("Once"))
                {
                    rest = no_once.trim();
                }
                if let Some(inc_path) = extract_include_string(rest) {
                    let resolved = resolve_override_path(&inc_path, &self.resolve_overrides)
                        .unwrap_or_else(|| {
                            resolve_include_path(file, &inc_path, &self.include_dirs)
                        });
                    match self.process_file(&resolved) {
                        Ok(inc_lines) => {
                            lines.extend(inc_lines);
                        }
                        Err(e) => {
                            return Err(PbError::preprocessor(
                                format!("#INCLUDE \"{}\" cannot be opened: {}", inc_path, e),
                                file.to_str(),
                                i + 1,
                            ));
                        }
                    }
                }
                i += 1;
                continue;
            }

            // #LINK "file.SLL" — a PB64Basic-built static library may carry
            // an embedded "PB64_LINK_PROTO_BEGIN ... PB64_LINK_PROTO_END"
            // text block with the DECLARE prototypes for its exports.  Emit
            // those declarations at the #LINK site (after the program's own
            // #INCLUDEs).  The original #LINK line is still emitted below so
            // the parser/linker keeps pulling in the archive members.
            let mut link_override_line: Option<String> = None;
            if upper_full.starts_with("#LINK") {
                if let Some(spec) = extract_include_string(trimmed_full[5..].trim()) {
                    if spec.to_ascii_lowercase().ends_with(".sll") {
                        let redirect = resolve_link_override_path(&spec, &self.resolve_overrides);
                        if let Some(ov) = &redirect {
                            // Rewrite the emitted #LINK spec to the bundled
                            // 64-bit archive; codegen/link_exe then links it
                            // directly without needing a local copy beside
                            // the source.
                            link_override_line = Some(format!("#LINK \"{}\"", ov.display()));
                        }
                        let resolved = redirect.unwrap_or_else(|| {
                            resolve_include_path(file, &spec, &self.include_dirs)
                        });
                        if let Ok(bytes) = std::fs::read(&resolved) {
                            let begin_marker = b"PB64_LINK_PROTO_BEGIN";
                            let end_marker = b"PB64_LINK_PROTO_END";
                            if let Some(bpos) = bytes
                                .windows(begin_marker.len())
                                .position(|w| w == begin_marker)
                            {
                                let s0 = bpos + begin_marker.len();
                                if let Some(epos) = bytes[s0..]
                                    .windows(end_marker.len())
                                    .position(|w| w == end_marker)
                                {
                                    if !self.collect_only {
                                        let raw = &bytes[s0..s0 + epos];
                                        let proto = String::from_utf8_lossy(raw);
                                        if let Ok(pl) = self.process_source(&proto, &resolved) {
                                            lines.extend(pl);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // $NAME = "..." — string equate (CHW equate directive; the
            // official MyDLL.bas uses $CLSID_xxx for its COM class IDs).
            // Definitions are recorded and later occurrences are text-
            // substituted with the raw definition text (quotes included).
            // The definition line itself is NOT emitted (pure preprocessor
            // directive — the parser has no $NAME statement).
            // batch31 025: only a real `$NAME = ...` line is a definition.
            // Inside a PREFIX block a bare `$DQ` line is the prefix
            // statement's argument (`sbOutput.add $DQ`), not a directive;
            // swallowing it made the prefix block append an empty string.
            if trimmed_full.starts_with('$') && trimmed_full.contains('=') {
                if let Some(eq_pos) = trimmed_full.find('=') {
                    let name = trimmed_full[..eq_pos].trim().to_uppercase();
                    if name.starts_with('$') && name.len() > 1 {
                        let raw_val = strip_comment(trimmed_full[eq_pos + 1..].trim());
                        let val_str = resolve_equate_value(&raw_val, &self.string_constants);
                        self.string_constants.insert(name.clone(), val_str);
                    }
                }
                i += 1;
                continue;
            }

            // %CONSTANT = value  (define a constant).  Official form is
            // `%CONSTANT %name = value` (CHW constant_directive.htm); the
            // leading `%CONSTANT` keyword must be stripped or the recorded
            // key becomes "%CONSTANT %NAME" and lookups of %NAME miss (they
            // fell back to 0 — batch 276 traced the LIBMAIN SELECT CASE
            // matching nothing through exactly this).
            // batch31 047: inside a PREFIX block a `%NAME, arg` line is the
            // prefix statement's argument list, NOT a %constant definition
            // (`PREFIX "CONTROL SET FONT hDlg, "` / `%IDC_CHECKBOX1, hFont1`).
            // Only keep the %-equate path when the line really defines a
            // constant; otherwise fall through so the prefix is prepended.
            let pct_is_equate = trimmed_full.starts_with('%') && {
                let mut found = false;
                for seg in split_colon_segments(trimmed_full) {
                    let seg = seg.trim();
                    if seg.starts_with('%') && seg.contains('=') {
                        found = true;
                        break;
                    }
                }
                found
            };
            if trimmed_full.starts_with('%') && (prefix.is_none() || pct_is_equate) {
                // PBWin permits several equate definitions on one physical
                // line, separated by colons:
                //   %IDC_Control = 500 : %IDC_Button = 501 : %IDC_Label = 502
                // The old code took only the first '=' and registered one
                // name, leaving %IDC_Button/%IDC_Label unknown (treated as
                // 0 by codegen).  Register every colon-separated segment
                // that is itself a % definition; quoted colons stay intact.
                for seg in split_colon_segments(trimmed_full) {
                    let seg = seg.trim();
                    if !seg.starts_with('%') {
                        continue;
                    }
                    let eq_pos = match seg.find('=') {
                        Some(p) => p,
                        None => continue,
                    };
                    let mut name = seg[..eq_pos].trim().to_uppercase();
                    if name.starts_with("%CONSTANT") {
                        name = name["%CONSTANT".len()..].trim().to_string();
                    }
                    if name.is_empty() || name == "%" {
                        continue;
                    }
                    let val_str = seg[eq_pos + 1..].trim();
                    // Strip trailing comments
                    let val_str = strip_comment(val_str);
                    let value = self.parse_constant_value(&val_str);
                    self.constants.insert(name.to_string(), value);
                    self.defined_this_pass.insert(name.to_string());
                }
                // Emit the line anyway so the parser can also see it
                lines.push(SourceLine {
                    text: full_line.clone(),
                    file: file.to_path_buf(),
                    line_num,
                });
                i += 1;
                continue;
            }

            // Macro-collection pass (batch 306): every directive handler above
            // (MACRO collect, #IF stack, %/$ constants, #INCLUDE expansion) has
            // run; ordinary lines are skipped entirely so the macro table is
            // complete before the emit pass expands any line.  PBWin semantics:
            // WindowsX.inc defines ListBox_GetCurSel AFTER the function that
            // calls it, and official headers do this 237 files wide.
            if self.collect_only {
                i += 1;
                continue;
            }

            // Regular line — emit it (prepend active PREFIX source code, batch 26)
            // DATA rewrite (batch 275): the lexer uppercases bare identifiers,
            // which corrupts unquoted DATA items (CHW: unquoted items are trimmed
            // of leading/trailing spaces but keep their text).  Rewrite unquoted
            // items as quoted string literals so the lexer keeps them verbatim.
            // TYPE/UNION block nesting (batch 306): inside a structure block
            // "DATA AS SomeType" is a MEMBER name (WinDNS.inc unions use DATA as
            // a field name), not the DATA statement — suppress the rewrite there
            // or the member line gets corrupted into quoted string literals.
            if struct_depth == 0 {
                if upper_full == "TYPE"
                    || upper_full.starts_with("TYPE ")
                    || upper_full == "UNION"
                    || upper_full.starts_with("UNION ")
                {
                    struct_depth += 1;
                }
            } else {
                if upper_full == "END TYPE"
                    || upper_full.starts_with("END TYPE ")
                    || upper_full.starts_with("END TYPE'")
                    || upper_full == "END UNION"
                    || upper_full.starts_with("END UNION ")
                    || upper_full.starts_with("END UNION'")
                {
                    struct_depth -= 1;
                }
            }
            let data_rewritten: Option<String> =
                if struct_depth == 0 && (upper_full.starts_with("DATA ") || upper_full == "DATA") {
                    Some(rewrite_data_line(trimmed_full))
                } else {
                    None
                };
            let expanded = self.expand_macros(
                data_rewritten.as_deref().unwrap_or(trimmed_full),
                data_rewritten.as_deref().unwrap_or(&full_line),
            );
            // batch31: PB/Win macro expansion is pure text substitution, so an
            // alias macro (`MACRO CONST = MACRO` ... `CONST x = 20&`) turns a
            // source line into a MACRO definition.  collect_macro() only saw
            // physical source lines, so the generated `MACRO x = 20&` was
            // emitted to the parser as text and derailed the whole file
            // ("No FUNCTION PBMAIN found", Both_Snippets_Constants/Macros).
            // Collect the expanded definition instead of emitting it.
            {
                let exp_trim = expanded.trim();
                if !exp_trim.is_empty() && starts_with_keyword(&exp_trim.to_uppercase(), "MACRO") {
                    i = self.collect_macro(&raw_lines, i, exp_trim);
                    continue;
                }
            }
            let mut emitted_text = expanded;
            // A 64-bit bundle #LINK redirect replaces the spec emitted to the
            // parser with the archive's absolute path (prototypes already
            // came from that same archive above).
            if let Some(link_line) = link_override_line {
                emitted_text = link_line;
            }
            // Second rewrite site (batch 129 legacy): `expand_macros` seeds
            // from the ORIGINAL line (`full`), so a `?`-leading line can come
            // back out of it as `? ...` again.  Batch 376 applies the same
            // target split as the first site.
            {
                let t = emitted_text.trim_start();
                if t.starts_with('?') {
                    let indent_len = emitted_text.len() - t.len();
                    let indent = &emitted_text[..indent_len];
                    let rest = t.strip_prefix('?').unwrap().trim_start();
                    let stmt = if self.console_mode == Some(true) {
                        "CON.PRINT "
                    } else {
                        "MSGBOX "
                    };
                    emitted_text = format!("{}{}{}", indent, stmt, rest);
                }
            }
            // `%DEF(name)` is not limited to `#IF` guards: ordinary source
            // statements such as `IF %DEF(%DEBUG) THEN` evaluate it to PB
            // truth (-1 defined, 0 not defined) before the parser sees them
            // (batch36 021).
            emitted_text = rewrite_def_calls(&emitted_text, &self.defined_this_pass);
            if let Some(p) = &prefix {
                // Keep the source line's leading indentation before the prefix
                // text.  `PREFIX "a_lngLocations"` followed by `    (1).X = ...`
                // must become `    a_lngLocations(1).X = ...`; prepending the
                // prefix ahead of the spaces produced `a_lngLocations    (1).X`
                // and the parser treated it as a function call followed by a
                // stray dot (batch36 024).
                let body = emitted_text.trim_start();
                let indent_len = emitted_text.len() - body.len();
                emitted_text = format!("{}{}{}", &emitted_text[..indent_len], p, body);
            }
            for piece in emitted_text.split('\n') {
                lines.push(SourceLine {
                    text: piece.to_string(),
                    file: file.to_path_buf(),
                    line_num,
                });
            }

            i += 1;
        }

        // String equate substitution (batch 278): every `$NAME` occurrence is
        // text-replaced with the definition's right-hand side, except on the
        // definition lines themselves (they were pushed raw above).
        if !self.string_constants.is_empty() {
            for sl in lines.iter_mut() {
                let t = sl.text.trim_start();
                if t.starts_with('$') && sl.text.contains('=') {
                    continue; // definition line
                }
                sl.text = substitute_equates_fast(&sl.text, &self.string_constants);
            }
        }

        Ok(lines)
    }

    /// Collect a MACRO definition starting at raw_lines[start_i] (whose trimmed
    /// text is `first_line`). Returns the index of the next unprocessed line.
    ///
    /// Supported forms:
    ///   * `MACRO name(params) = text`
    ///   * `MACRO FUNCTION name(params) = expr`
    ///   * multi-line `MACRO name(params)` with MACROTEMP and EXIT MACRO
    ///
    /// A multi-line `MACRO FUNCTION` is collected as a statement body plus its
    /// `END MACRO = returnexpression`, then lowered at the reference site by
    /// `expand_macro_function_calls`.
    fn collect_macro(&mut self, raw_lines: &[&str], start_i: usize, first_line: &str) -> usize {
        let rest = first_line[5..].trim();
        let upper_rest = rest.to_uppercase();
        if upper_rest.starts_with("FUNCTION") {
            let func_rest = rest[8..].trim();
            let (name, params) = parse_macro_proto(func_rest);
            if let Some(eqpos) = find_eq_outside_parens(func_rest) {
                // One-line macro function: the right-hand side is an expression,
                // expanded anywhere in a line like a single-line macro.
                let body_text = func_rest[eqpos + 1..].trim().to_string();
                if !name.is_empty() {
                    self.macros.insert(
                        name.clone(),
                        MacroDef {
                            name,
                            params,
                            body: vec![body_text],
                            temps: Vec::new(),
                            kind: MacroKind::Function,
                            return_expr: None,
                        },
                    );
                }
                return start_i + 1;
            }
            // Multi-line macro function: collect the statement body and the
            // `END MACRO = returnexpression` text.  PBWin performs a pure
            // compile-time text substitution: the statements are hoisted in
            // front of the reference and the return expression replaces the
            // call.  We keep the block here and perform that lowering in
            // `expand_macro_function_calls`.
            let mut body: Vec<String> = Vec::new();
            let mut temps: Vec<String> = Vec::new();
            let mut return_expr: Option<String> = None;
            let mut j = start_i + 1;
            while j < raw_lines.len() {
                let t = strip_trailing_comment(raw_lines[j].trim()).trim();
                let u = t.to_uppercase();
                if u.starts_with("END MACRO") {
                    if let Some(eqpos) = find_eq_outside_parens(t) {
                        let expr = t[eqpos + 1..].trim();
                        if !expr.is_empty() {
                            return_expr = Some(expr.to_string());
                        }
                    }
                    break;
                }
                if u.starts_with("MACROTEMP") {
                    let temp_list = t[9..].trim();
                    temps.extend(
                        split_args(temp_list)
                            .into_iter()
                            .map(|x| x.trim().to_string())
                            .filter(|x| !x.is_empty()),
                    );
                    j += 1;
                    continue;
                }
                body.push(t.to_string());
                j += 1;
            }
            if !name.is_empty() {
                if let Some(ret) = return_expr {
                    self.macros.insert(
                        name.clone(),
                        MacroDef {
                            name,
                            params,
                            body,
                            temps,
                            kind: MacroKind::Function,
                            return_expr: Some(ret),
                        },
                    );
                } else {
                    // A multi-line MACRO FUNCTION without the required
                    // `END MACRO = expression` is malformed.  Keep the
                    // diagnostic loud; the reference will then fail to parse
                    // instead of silently expanding to nothing.
                    eprintln!(
                        "[PB64Basic] warning: MACRO FUNCTION {} has no END MACRO = returnexpression",
                        name
                    );
                }
            }
            return j + 1;
        }

        let (name, params) = parse_macro_proto(rest);
        let eq_pos = find_eq_outside_parens(rest);
        if let Some(eqpos) = eq_pos {
            // Single-line macro: body is everything after '='.  A trailing
            // apostrophe comment is *not* part of the body — CComplex.inc
            // writes
            //   MACRO DBL_EPSILON = 2.2204460492503131e-016 ' /* ... */
            // and keeping the comment made the expansion end in a comment,
            // eating the `THEN` of the statement it was spliced into
            // (batch 491).
            let body_text = strip_trailing_comment(rest[eqpos + 1..].trim())
                .trim()
                .to_string();
            if !name.is_empty() {
                self.macros.insert(
                    name.clone(),
                    MacroDef {
                        name,
                        params,
                        body: vec![body_text],
                        temps: Vec::new(),
                        kind: MacroKind::Regular,
                        return_expr: None,
                    },
                );
            }
            return start_i + 1;
        }

        // Multi-line macro: collect until END MACRO. MACROTEMP identifiers are
        // recorded so each expansion can rename them to unique PB identifiers.
        let mut body: Vec<String> = Vec::new();
        let mut temps: Vec<String> = Vec::new();
        let mut j = start_i + 1;
        while j < raw_lines.len() {
            let t = raw_lines[j].trim();
            let u = t.to_uppercase();
            if u.starts_with("END MACRO") {
                break;
            }
            if u.starts_with("MACROTEMP") {
                let temp_list = t[9..].trim();
                temps.extend(
                    split_args(temp_list)
                        .into_iter()
                        .map(|x| x.trim().to_string())
                        .filter(|x| !x.is_empty()),
                );
                j += 1;
                continue;
            }
            body.push(t.to_string());
            j += 1;
        }
        if !name.is_empty() {
            self.macros.insert(
                name.clone(),
                MacroDef {
                    name,
                    params,
                    body,
                    temps,
                    kind: MacroKind::Regular,
                    return_expr: None,
                },
            );
        }
        j + 1
    }

    /// Expand macros in a line. Multi-line macros expand at statement position
    /// (line start); single-line macros expand anywhere in the line. Returns
    /// the expanded text, possibly containing embedded newlines.
    fn expand_macros(&mut self, trimmed: &str, full: &str) -> String {
        // Multi-line regular macros: statement position (line start).
        // Multi-line MACRO FUNCTION blocks are deliberately excluded here:
        // they are expression-position macros whose statements must be hoisted
        // before the reference (see expand_macro_function_calls below).
        let trimmed_upper = trimmed.to_uppercase();
        // O(1) first-identifier lookup instead of walking every collected
        // macro for every source line.  WINAPI_III_107 defines thousands of
        // macros; the old `for (name, def) in &self.macros.clone()` made
        // preprocessing O(lines * macros) and was the 92 s bottleneck on
        // 67k-line ConsTest.bas.
        let first_end = trimmed_upper
            .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_' || c == '$'))
            .unwrap_or(trimmed_upper.len());
        if first_end > 0 {
            let key = &trimmed_upper[..first_end];
            if let Some(def) = self.macros.get(key).cloned() {
                if def.body.len() > 1 && def.kind == MacroKind::Regular {
                    let rest = &trimmed_upper[first_end..];
                    let ok = rest.is_empty()
                        || rest.starts_with('(')
                        || rest
                            .chars()
                            .next()
                            .map(|c| c.is_whitespace())
                            .unwrap_or(false);
                    if ok {
                        let args = extract_paren_args(trimmed, first_end);
                        let expanded = self.expand_multiline_macro(&def, &args, true);
                        return self.expand_macro_function_calls(&expanded);
                    }
                }
            }
        }
        // Single-line macros: anywhere in the line.  Macro bodies may alias
        // other macros (NtDdndis.inc: NDIS_802_11_ENCRYPTION_STATUS_enum =
        // NDIS_802_11_WEP_STATUS_enum = LONG), so replacement is iterated to
        // a fixpoint (batch306 #5) — PBWin resolves the full alias chain.
        let mut result = full.to_string();
        for _ in 0..8 {
            let (next, changed) = Self::expand_single_macros_once(&result, &self.macros);
            result = next;
            if !changed {
                break;
            }
        }
        result = self.expand_inline_multiline_macros(&result);
        self.expand_macro_function_calls(&result)
    }

    /// Expand multi-line regular macros used INSIDE a statement line, e.g.
    /// `IF VARPTR(guidService) THEN OC_DP(...)` (WINAPI III OLECON.INC).
    /// The statement-position path above only sees line-leading calls.  Here
    /// the body is resolved (parameters + #IF) the same way, but without the
    /// trailing EXIT MACRO label; only single-line/empty expansions are
    /// spliced so the surrounding statement stays intact.
    fn expand_inline_multiline_macros(&mut self, text: &str) -> String {
        let mut current = text.to_string();
        for _ in 0..64 {
            let bytes = current.as_bytes();
            let mut in_string = false;
            let mut i = 0usize;
            let mut replaced = false;
            while i < bytes.len() {
                let b = bytes[i];
                if b == b'"' {
                    in_string = !in_string;
                    i += 1;
                    continue;
                }
                if in_string || !(b.is_ascii_alphanumeric() || b == b'_') {
                    i += 1;
                    continue;
                }
                let start = i;
                while i < bytes.len()
                    && (bytes[i].is_ascii_alphanumeric() || bytes[i] == b'_' || bytes[i] == b'$')
                {
                    i += 1;
                }
                let name = current[start..i].to_uppercase();
                let after_dot = current[..start]
                    .chars()
                    .rev()
                    .find(|ch| !ch.is_whitespace())
                    == Some('.');
                if after_dot {
                    continue;
                }
                let def = match self.macros.get(&name).cloned() {
                    Some(d) if d.body.len() > 1 && d.kind == MacroKind::Regular => d,
                    _ => continue,
                };
                let mut open = i;
                while open < bytes.len() && bytes[open].is_ascii_whitespace() {
                    open += 1;
                }
                if open >= bytes.len() || bytes[open] != b'(' {
                    continue;
                }
                let tail = &current[open..];
                let close = match find_matching_paren(tail) {
                    Some(c) => c,
                    None => continue,
                };
                let args = split_args(&tail[1..close]);
                let expanded = self.expand_multiline_macro(&def, &args, false);
                let trimmed = expanded.trim();
                if trimmed.contains('\n') {
                    continue;
                }
                let end = open + close + 1;
                current.replace_range(start..end, trimmed);
                replaced = true;
                break;
            }
            if !replaced {
                break;
            }
        }
        current
    }

    /// Lower every multi-line MACRO FUNCTION reference in `text`.
    ///
    /// PBWin defines the macro function as a text-substitution block, not a
    /// real procedure: the body statements are emitted in front of the
    /// statement containing the reference, and `END MACRO = returnexpression`
    /// replaces the reference itself.  Keeping that inline model avoids
    /// inventing a function signature (macro parameters are untyped), so
    /// string, numeric and UDT-returning macro functions all keep their
    /// original type at the call site.
    fn expand_macro_function_calls(&mut self, text: &str) -> String {
        let mut pending: Vec<String> = text.lines().map(|s| s.to_string()).collect();
        let mut out: Vec<String> = Vec::new();
        let mut guard = 0usize;
        while let Some(line) = pending.first().cloned() {
            pending.remove(0);
            if let Some((hoisted, replacement)) = self.expand_first_macro_function_call(&line) {
                // Process the hoisted statements first, then the rewritten
                // statement.  Inserting them back at the front preserves the
                // source order when several macro functions appear in one
                // expression.
                let mut items = hoisted;
                items.push(replacement);
                for item in items.into_iter().rev() {
                    pending.insert(0, item);
                }
                guard += 1;
                if guard > 8192 {
                    // Circular macro functions (CHW warns about them) must
                    // terminate compilation rather than hang the preprocessor.
                    out.push(line);
                    break;
                }
            } else {
                // A macro function body may itself reference a regular
                // multi-line macro (or a single-line macro).  Run the
                // non-function macro levels once more on this line so the
                // hoisted body becomes ordinary PB source before it reaches
                // the parser.
                match self.expand_regular_macros_in_line(&line) {
                    Some(expanded) if expanded != line => {
                        for item in expanded.lines().rev() {
                            pending.insert(0, item.to_string());
                        }
                        guard += 1;
                        if guard > 8192 {
                            out.push(line);
                            break;
                        }
                    }
                    _ => out.push(line),
                }
            }
        }
        out.join("\n")
    }

    /// Expand a multi-line regular macro or a single-line macro in one line.
    /// Returns None when nothing changed.  This is the fallback used for lines
    /// produced by MACRO FUNCTION lowering, so nested macro references in a
    /// function body do not reach the parser as unknown statements.
    fn expand_regular_macros_in_line(&mut self, line: &str) -> Option<String> {
        let trimmed = line.trim();
        let name_end = trimmed
            .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
            .unwrap_or(trimmed.len());
        if name_end > 0 {
            let key = trimmed[..name_end].to_uppercase();
            if let Some(def) = self.macros.get(&key).cloned() {
                if def.body.len() > 1 && def.kind == MacroKind::Regular {
                    let rest = &trimmed[name_end..];
                    let ok = rest.is_empty()
                        || rest.starts_with('(')
                        || rest
                            .chars()
                            .next()
                            .map(|c| c.is_whitespace())
                            .unwrap_or(false);
                    if ok {
                        let args = extract_paren_args(trimmed, name_end);
                        return Some(self.expand_multiline_macro(&def, &args, true));
                    }
                }
            }
        }

        let mut result = line.to_string();
        let mut changed = false;
        for _ in 0..8 {
            let (next, round_changed) = Self::expand_single_macros_once(&result, &self.macros);
            result = next;
            changed |= round_changed;
            if !round_changed {
                break;
            }
        }
        if changed {
            Some(result)
        } else {
            None
        }
    }

    /// Expand the first multi-line MACRO FUNCTION reference in one source
    /// line.  Returns `(hoisted_body_lines, rewritten_line)` or None.
    ///
    /// The scanner respects string literals and trailing comments, and accepts
    /// both `name(args)` and bare zero-parameter `name` references.  A name
    /// followed by `:` is a label, not a call.
    fn expand_first_macro_function_call(&mut self, line: &str) -> Option<(Vec<String>, String)> {
        let bytes = line.as_bytes();
        let mut i = 0usize;
        let mut in_string = false;
        while i < bytes.len() {
            let c = bytes[i] as char;
            if c == '"' {
                in_string = !in_string;
                i += 1;
                continue;
            }
            if c == '\'' && !in_string {
                break;
            }
            if in_string || !(c.is_ascii_alphabetic() || c == '_') {
                i += 1;
                continue;
            }
            let start = i;
            while i < bytes.len()
                && ((bytes[i] as char).is_ascii_alphanumeric()
                    || bytes[i] == b'_'
                    || bytes[i] == b'$')
            {
                i += 1;
            }
            let word = &line[start..i];
            let after_dot = line[..start].chars().rev().find(|ch| !ch.is_whitespace()) == Some('.');
            if after_dot {
                continue;
            }
            let key = word.to_uppercase();
            let def = match self.macros.get(&key) {
                Some(d) if d.kind == MacroKind::Function && d.return_expr.is_some() => d.clone(),
                _ => continue,
            };
            let mut j = i;
            while j < bytes.len() && (bytes[j] as char).is_ascii_whitespace() {
                j += 1;
            }
            if j < bytes.len() && bytes[j] == b':' {
                continue; // label, not a macro reference
            }
            let (args, call_end) = if j < bytes.len() && bytes[j] == b'(' {
                let tail = &line[j..];
                let close = match find_matching_paren(tail) {
                    Some(rel) => j + rel,
                    None => continue,
                };
                (split_args(&line[j + 1..close]), close + 1)
            } else {
                if !def.params.is_empty() {
                    continue;
                }
                (Vec::new(), i)
            };

            let expansion = self
                .macro_expansions
                .entry(def.name.clone())
                .and_modify(|v| *v += 1)
                .or_insert(1);
            let suffix = format!("{:04}", *expansion);

            let mut body: Vec<String> = def
                .body
                .iter()
                .map(|body| substitute_params(body, &def.params, &args))
                .collect();
            for temp in &def.temps {
                let renamed = format!("{}{}", temp, suffix);
                for body_line in body.iter_mut() {
                    *body_line = replace_word(body_line, temp, &renamed);
                }
            }
            let ret = substitute_params(
                def.return_expr.as_deref().unwrap_or("0"),
                &def.params,
                &args,
            );
            let mut ret = ret;
            for temp in &def.temps {
                let renamed = format!("{}{}", temp, suffix);
                ret = replace_word(&ret, temp, &renamed);
            }

            let end_label = format!("PB_MFEND_{}_{}", def.name, suffix);
            let mut hoisted: Vec<String> = body
                .into_iter()
                .map(|body_line| replace_exit_macro(&body_line, &end_label))
                .collect();
            // EXIT MACRO is GOTO END-MACRO; the label must sit after all
            // replacement text and before the statement that uses the return
            // expression.
            hoisted.push(format!("{}:", end_label));

            let mut rewritten = String::with_capacity(line.len());
            rewritten.push_str(&line[..start]);
            rewritten.push('(');
            rewritten.push_str(&ret);
            rewritten.push(')');
            rewritten.push_str(&line[call_end..]);
            return Some((hoisted, rewritten));
        }
        None
    }

    /// Expand a multi-line macro for one call site. MACROTEMP identifiers are
    /// suffixed with the current expansion number; EXIT MACRO becomes a GOTO a
    /// generated end label, matching CHW's "GOTO END-MACRO" semantics.
    fn expand_multiline_macro(
        &mut self,
        def: &MacroDef,
        args: &[String],
        with_label: bool,
    ) -> String {
        let suffix = {
            let expansion = self
                .macro_expansions
                .entry(def.name.clone())
                .and_modify(|v| *v += 1)
                .or_insert(1);
            format!("{:04}", *expansion)
        };
        let mut lines: Vec<String> = def
            .body
            .iter()
            .map(|body| substitute_params(body, &def.params, args))
            .collect();

        // Batch 491: a macro body may itself contain #IF/#ELSE/#ENDIF — the
        // WINAPI headers use that for debug tracing:
        //   MACRO OC_DP(st)
        //   #IF %OC_DEBUG
        //      OutputDebugString BYCOPY st
        //   #ENDIF
        // Expansion happens after the conditional pass has already run, so an
        // un-evaluated block left `#IF %OC_DEBUG` in the token stream and the
        // parser reported "unrecognised statement" (OLECON.INC:613).  Resolve
        // the conditionals here, with the macro arguments substituted.
        lines = self.eval_macro_conditionals(lines);

        for temp in &def.temps {
            let renamed = format!("{}{}", temp, suffix);
            for line in lines.iter_mut() {
                *line = replace_word(line, temp, &renamed);
            }
        }

        if def.kind == MacroKind::Regular && with_label {
            let end_label = format!("PB_MEND_{}_{}", def.name, suffix);
            for line in lines.iter_mut() {
                *line = replace_exit_macro(line, &end_label);
            }
            lines.push(format!("{}:", end_label));
        }

        lines.join("\n")
    }

    /// Resolve `#IF` / `#ELSEIF` / `#ELSE` / `#ENDIF` lines that live inside a
    /// macro body.  The condition is evaluated with the current equate table,
    /// exactly like the top-level pass; inactive lines are dropped instead of
    /// being emitted into the token stream (batch 491).
    fn eval_macro_conditionals(&self, lines: Vec<String>) -> Vec<String> {
        if !lines.iter().any(|l| {
            let t = strip_trailing_comment(l.trim()).trim().to_uppercase();
            t.starts_with("#IF ")
                || t.starts_with("#IF\t")
                || t.starts_with("#ENDIF")
                || t == "#ELSE"
                || t.starts_with("#ELSEIF")
        }) {
            return lines;
        }
        let mut out: Vec<String> = Vec::with_capacity(lines.len());
        // (active_now, a_branch_already_taken)
        let mut stack: Vec<(bool, bool)> = Vec::new();
        for line in lines {
            let t = strip_trailing_comment(line.trim()).trim().to_string();
            let u = t.to_uppercase();
            if u.starts_with("#IF ") || u.starts_with("#IF\t") {
                let parent = stack.iter().all(|&(a, _)| a);
                let cond = parent && self.evaluate_if_condition(t[3..].trim());
                stack.push((cond, cond));
                continue;
            }
            if u.starts_with("#ELSEIF ") || u.starts_with("#ELSEIF\t") {
                let parent = stack[..stack.len().saturating_sub(1)]
                    .iter()
                    .all(|&(a, _)| a);
                if let Some((active, taken)) = stack.last_mut() {
                    if parent && !*taken {
                        let cond = self.evaluate_if_condition(t[8..].trim());
                        *active = cond;
                        *taken = cond;
                    } else {
                        *active = false;
                    }
                }
                continue;
            }
            if u == "#ELSE" || u.starts_with("#ELSE ") || u.starts_with("#ELSE\t") {
                let parent = stack[..stack.len().saturating_sub(1)]
                    .iter()
                    .all(|&(a, _)| a);
                if let Some((active, taken)) = stack.last_mut() {
                    *active = parent && !*taken;
                    *taken = true;
                }
                continue;
            }
            if u == "#ENDIF"
                || u.starts_with("#ENDIF ")
                || u.starts_with("#ENDIF\t")
                || u.starts_with("#ENDIF'")
            {
                stack.pop();
                continue;
            }
            if stack.iter().all(|&(a, _)| a) {
                out.push(line);
            }
        }
        out
    }

    /// One fixpoint round of single-line macro expansion: scan the line once,
    /// extract each identifier token and look it up in the macro map, instead
    /// of walking every macro over the whole line (O(lines * macros * line_len)).
    /// Only body.len()==1 macros are matched here; multi-line macros are handled
    /// by the statement-position pass above. Returns (new text, changed).
    fn expand_single_macros_once(
        result: &str,
        macros: &HashMap<String, MacroDef>,
    ) -> (String, bool) {
        let bytes = result.as_bytes();
        let mut out = String::new();
        let mut changed = false;
        let mut i = 0usize;
        let mut in_string = false;
        while i < bytes.len() {
            let c = bytes[i] as char;
            // Macro names occurring inside string literals are data, not
            // references.  Official headers define e.g.
            //   MACRO Document () = ENVIRON$("DOCUMENT")
            // and expanding that self-reference turned the body into an
            // exponentially growing string until the preprocessor appeared to
            // hang.  Comments are likewise opaque.
            if c == '"' {
                out.push(c);
                i += 1;
                if in_string && i < bytes.len() && bytes[i] == b'"' {
                    out.push('"');
                    i += 1;
                } else {
                    in_string = !in_string;
                }
                continue;
            }
            if c == '\'' && !in_string {
                out.push_str(&result[i..]);
                break;
            }
            if !in_string && (c.is_ascii_alphabetic() || c == b'_' as char) {
                let start = i;
                while i < bytes.len()
                    && ((bytes[i] as char).is_ascii_alphanumeric()
                        || bytes[i] == b'_'
                        || bytes[i] == b'$')
                {
                    i += 1;
                }
                let word = &result[start..i];
                let key = word.to_uppercase();
                // `%LOCALE_USER_DEFAULT` is a named constant, not the macro
                // LOCALE_USER_DEFAULT.  WinNT.inc defines both; expanding the
                // macro here left a bare `%` in front of `(` and the lexer
                // rejected it.  Never expand an identifier immediately
                // preceded by the PB constant prefix.
                let prefixed_by_percent = start > 0 && bytes[start - 1] == b'%';
                // `$SERVICE_DESCRIPTION` is a named string equate, not the macro
                // SERVICE_DESCRIPTION from WinSvc.inc (which aliases to
                // SERVICE_DESCRIPTIONA).  Expanding the macro here turned the
                // equate reference into `$SERVICE_DESCRIPTIONA` and broke
                // samples 014/018.  Never expand an identifier preceded by `$`.
                let prefixed_by_dollar = start > 0 && bytes[start - 1] == b'$';
                // A declared name followed by AS (TYPE field, LOCAL/DIM/GLOBAL
                // variable, parameter) is not a macro reference: `NMHeader AS
                // NMHDR` in MLG.INC was renamed to NMHEADERW by CommCtrl.inc's
                // `MACRO NMHEADER = NMHEADERW`, while `@g.NMHeader` after a dot
                // stayed NMHeader, so codegen reported Unknown field (sample 028).
                let followed_by_as = {
                    let mut j = i;
                    while j < bytes.len() && (bytes[j] as char).is_ascii_whitespace() {
                        j += 1;
                    }
                    let mut k = j;
                    while k < bytes.len()
                        && ((bytes[k] as char).is_ascii_alphanumeric() || bytes[k] == b'_')
                    {
                        k += 1;
                    }
                    k > j && result[j..k].eq_ignore_ascii_case("AS")
                };
                // `pWindow.CreateWindow(...)` is a member call, not the
                // WinAPI function: WinUser.inc defines
                // `MACRO CreateWindow = CreateWindowW` and expanding it across
                // the dot turned the CWindow method call into CreateWindowW,
                // which no class implements (1295 then fell through to
                // late-bound IDispatch on a PB object and crashed).  PBWin
                // leaves identifiers after a dot untouched.
                let preceded_by_dot =
                    result[..start].chars().rev().find(|ch| !ch.is_whitespace()) == Some('.');
                // A procedure declaration may reuse a macro name.  MMSystem.inc
                // defines `MACRO MAKEFOURCC(...)=...`, and ddraw.inc later
                // declares `FUNCTION MAKEFOURCC (...)`.  Expanding the
                // declaration name turned the signature into MAK(WORD,...)
                // and produced a bogus `")" expected, got Identifier("WORD")`.
                let declaration_name = {
                    let mut k = start;
                    while k > 0 && (bytes[k - 1] as char).is_ascii_whitespace() {
                        k -= 1;
                    }
                    if k == start {
                        false
                    } else {
                        let mut w = k;
                        while w > 0
                            && ((bytes[w - 1] as char).is_ascii_alphanumeric()
                                || bytes[w - 1] == b'_')
                        {
                            w -= 1;
                        }
                        matches!(
                            result[w..k].to_uppercase().as_str(),
                            "FUNCTION" | "SUB" | "METHOD" | "PROPERTY" | "DECLARE" | "MACRO"
                        )
                    }
                };
                let hit = if prefixed_by_percent
                    || prefixed_by_dollar
                    || declaration_name
                    || followed_by_as
                    || preceded_by_dot
                {
                    None
                } else {
                    macros.get(&key).filter(|d| {
                        d.body.len() == 1
                            && !(d.kind == MacroKind::Function && d.return_expr.is_some())
                    })
                };
                if let Some(def) = hit {
                    let body = def.body.first().cloned().unwrap_or_default();
                    let mut j = i;
                    while j < bytes.len() && (bytes[j] as char).is_ascii_whitespace() {
                        j += 1;
                    }
                    if j < bytes.len() && bytes[j] == b'(' {
                        if let Some(close_rel) = find_matching_paren(&result[j..]) {
                            let close = j + close_rel;
                            let args = split_args(&result[j + 1..close]);
                            // A parameterless alias macro used as a function
                            // (`MACRO SendMessage = SendMessageA`) must keep the
                            // call arguments: PBWin forwards them to the target
                            // name.  Dropping them here turned every wrapper
                            // body into `FUNCTION = SendMessageA`, which codegen
                            // then reported as an undeclared variable.
                            let substituted = substitute_params(&body, &def.params, &args);
                            if def.params.is_empty()
                                && body
                                    .trim()
                                    .chars()
                                    .all(|ch| ch.is_ascii_alphanumeric() || ch == '_' || ch == '$')
                            {
                                out.push_str(&substituted);
                                out.push('(');
                                out.push_str(&result[j + 1..close]);
                                out.push(')');
                            } else {
                                out.push_str(&substituted);
                            }
                            i = close + 1;
                            changed = true;
                            continue;
                        }
                    }
                    out.push_str(&substitute_params(&body, &def.params, &[]));
                    changed = true;
                    continue;
                }
                out.push_str(word);
            } else {
                out.push(c);
                i += 1;
            }
        }
        (out, changed)
    }

    /// Evaluate a #IF / #ELSEIF condition.
    ///
    /// Batch 306 rewrite: full recursive boolean evaluation.  The old
    /// implementation handled only `NOT expr`, one bare comparison operator
    /// and `%DEF(x)` as an entire line, so official guards such as
    ///
    ///   #IF (%NTDDI_VERSION >= %NTDDI_VISTA AND NOT %DEF(%WIN32_WINNT))
    ///   #IF %DEF(%STATUS_SUCCESS) OR (%WIN32_WINNT > &H0500)
    ///
    /// were mis-evaluated: ObjBase.inc's four conditional `%WIN32_WINNT =`
    /// defaults all fired (the right operand `... AND NOT %DEF(...)` parsed as
    /// 0, so `0 >= 0` was true), the last one overwrote the constant with
    /// &H0500, and ws2def.inc's `MACRO SOCKADDR_STORAGE=` alias was never
    /// defined -> clang "use of undefined type named 'SOCKADDR_STORAGE'".
    fn evaluate_if_condition(&self, condition: &str) -> bool {
        let cond = strip_comment(condition.trim()).to_uppercase();
        self.eval_bool_expr(&cond)
    }

    /// Detect a floating-point literal (e.g. `3.5`) in a #IF condition.
    /// PBWin rejects these with Error 427 "Integer constant expected".
    /// String contents are masked so a '.' inside CVQ("..") is not flagged.
    fn contains_float_literal(condition: &str) -> bool {
        let bytes = condition.as_bytes();
        let mut masked = Vec::with_capacity(bytes.len());
        let mut quote: Option<u8> = None;
        for &b in bytes {
            match quote {
                Some(q) => {
                    masked.push(b' ');
                    if b == q {
                        quote = None;
                    }
                }
                None => {
                    if b == b'"' || b == b'\'' {
                        quote = Some(b);
                        masked.push(b' ');
                    } else {
                        masked.push(b);
                    }
                }
            }
        }
        let s = masked;
        for w in s.windows(3) {
            if w[0].is_ascii_digit() && w[1] == b'.' && w[2].is_ascii_digit() {
                return true;
            }
        }
        false
    }

    /// Recursive boolean expression evaluator over an upper-cased condition.
    /// Grammar: expr ::= expr OR expr | expr AND expr | NOT expr
    ///                | '(' expr ')' | %DEF(name) | cmp | atom
    /// where cmp ::= operand (' = ' | ' <> ' | ' >= ' | ' <= ' | ' > ' | ' < ') operand.
    /// AND/OR are only split at paren depth 0, so `(A AND B) = C` keeps its
    /// inner AND inside the operand (handled by eval_operand).
    fn eval_bool_expr(&self, s: &str) -> bool {
        let s = s.trim();
        if s.is_empty() {
            return false;
        }
        // Strip fully balanced outer parentheses (repeat).
        let mut stripped = s.to_string();
        loop {
            if stripped.starts_with('(') && stripped.ends_with(')') {
                let inner = &stripped[1..stripped.len() - 1];
                let mut depth = 0i32;
                let mut ok = true;
                for b in inner.bytes() {
                    match b {
                        b'(' => depth += 1,
                        b')' => {
                            depth -= 1;
                            if depth < 0 {
                                ok = false;
                                break;
                            }
                        }
                        _ => {}
                    }
                }
                if ok && depth == 0 {
                    stripped = inner.to_string();
                    continue;
                }
            }
            break;
        }
        let s = stripped.as_str();

        // Exact integer fast path.  `AND` / `OR` in a PB constant expression
        // are bitwise, not logical: `&H1000 AND &H0FFF` is zero even though
        // both operands are non-zero.  The boolean splitter below treats them
        // as logical connectives (needed for `%DEF` and comparison guards),
        // so evaluate a plain integer expression as a whole first.  Division
        // and CVQ keep the PBWin float path.
        let needs_float_semantics = s.contains('/') || s.contains('\\') || s.contains("CVQ");
        if !needs_float_semantics {
            if let Some(v) = eval_integer_expression(s, &self.constants) {
                return v != 0;
            }
        }

        // OR binds loosest.
        if let Some(parts) = split_top_level(s, " OR ") {
            if parts.len() > 1 {
                return parts.iter().any(|p| self.eval_bool_expr(p));
            }
        }
        // AND binds tighter than OR.
        if let Some(parts) = split_top_level(s, " AND ") {
            if parts.len() > 1 {
                return parts.iter().all(|p| self.eval_bool_expr(p));
            }
        }
        // NOT prefix.
        if let Some(stripped) = s.strip_prefix("NOT ") {
            return !self.eval_bool_expr(stripped);
        }
        // %DEF(%CONSTANT) — defined *in this pass* (plus the built-in SDK
        // defaults).  Matching normalises the leading '%' so keys stored as
        // "%ANY_SIZE" and lookups written "%ANY_SIZE" / "ANY_SIZE" agree.
        // Batch 306: must NOT consult the cross-pass `constants` table, or the
        // collection pass's definitions would suppress the emit pass's
        // guarded `%ANY_SIZE = 1` / `%WIN32_WINNT = ...` definition lines and
        // the parser would never register them (38 parse errors, build44).
        if s.starts_with("%DEF(") {
            if let Some(end) = s.find(')') {
                let const_name = s[5..end].trim().to_string();
                let bare = const_name.trim_start_matches('%');
                return self
                    .defined_this_pass
                    .iter()
                    .any(|k| k.trim_start_matches('%').eq_ignore_ascii_case(bare));
            }
            return false;
        }
        // Comparison forms: "%CONST = 0", "%CONST <> 5", "(X AND Y) = &H1000",
        // ">= " / "<= " / "> " / "< " relational guards.
        // (batch 229: without "= " the %MY_PBVER discriminator blocks evaluate
        // "0 = 0" as the bare-constant truth test "is the %CONST non-zero?" ->
        // false, silently dropping every fork-only statement inside the block,
        // e.g. WINDOW SET/GET TEXT, ARRAY ASSIGN, TYPE SET.)
        for (op, cmpf, cmpi) in [
            (
                " <> ",
                (|a: f64, b: f64| a != b) as fn(f64, f64) -> bool,
                (|a: i64, b: i64| a != b) as fn(i64, i64) -> bool,
            ),
            (
                " = ",
                (|a: f64, b: f64| a == b) as fn(f64, f64) -> bool,
                (|a: i64, b: i64| a == b) as fn(i64, i64) -> bool,
            ),
            (
                " >= ",
                (|a: f64, b: f64| a >= b) as fn(f64, f64) -> bool,
                (|a: i64, b: i64| a >= b) as fn(i64, i64) -> bool,
            ),
            (
                " <= ",
                (|a: f64, b: f64| a <= b) as fn(f64, f64) -> bool,
                (|a: i64, b: i64| a <= b) as fn(i64, i64) -> bool,
            ),
            (
                " > ",
                (|a: f64, b: f64| a > b) as fn(f64, f64) -> bool,
                (|a: i64, b: i64| a > b) as fn(i64, i64) -> bool,
            ),
            (
                " < ",
                (|a: f64, b: f64| a < b) as fn(f64, f64) -> bool,
                (|a: i64, b: i64| a < b) as fn(i64, i64) -> bool,
            ),
        ] {
            if let Some(pos) = find_top_level(s, op) {
                let lhs = &s[..pos];
                let rhs = &s[pos + op.len()..];
                // Arithmetic may produce fractional values (floating-point
                // divide), so compare in f64 when both sides are expressions.
                if let (Some(a), Some(b)) = (self.eval_arith_expr(lhs), self.eval_arith_expr(rhs)) {
                    return cmpf(a, b);
                }
                return cmpi(self.eval_operand(lhs), self.eval_operand(rhs));
            }
        }

        // Bare integer/arithmetic expression: PB/Win treats a non-zero
        // constant expression as true.  `#IF 1` / `#IF 0` are common legacy
        // enable/disable guards; before this fallback every bare number (and
        // any expression that was not a comparison or %CONSTANT) evaluated to
        // false, silently dropping the whole guarded block.  The exact integer
        // fast path above handles the common forms; float division and CVQ
        // still need eval_arith_expr.
        if let Some(v) = self.eval_arith_expr(s) {
            return v != 0.0;
        }
        false
    }

    /// Evaluate one #IF operand: a plain number, an &H hex literal, a
    /// %CONSTANT reference, or a parenthesized bitwise-AND expression such as
    /// `(%PB_REVISION AND &H0FF00)`. Unknown %CONSTANTs evaluate to 0 (same
    /// rule parse_constant_value uses). A top-level split may leave a single
    /// trailing ')' on the right operand, which is stripped here.
    fn eval_operand(&self, s: &str) -> i64 {
        let mut s = s.trim();
        let opens = s.matches('(').count();
        let mut closes = s.matches(')').count();
        while closes > opens && s.ends_with(')') {
            s = &s[..s.len() - 1];
            closes -= 1;
        }
        if s.starts_with('(') && s.ends_with(')') {
            let inner = &s[1..s.len() - 1];
            // Find the top-level "AND" (depth 0) and split on it.
            let mut depth = 0i32;
            let bytes = inner.as_bytes();
            let mut i = 0usize;
            while i < bytes.len() {
                match bytes[i] {
                    b'(' => depth += 1,
                    b')' => depth -= 1,
                    b'A' if depth == 0
                        && inner[i..].starts_with("AND ")
                        && (i == 0 || bytes[i - 1] == b' ' || bytes[i - 1] == b'\t') =>
                    {
                        return self.eval_operand(&inner[..i]) & self.eval_operand(&inner[i + 4..]);
                    }
                    _ => {}
                }
                i += 1;
            }
            return self.eval_operand(inner);
        }
        // Strip unmatched leading '(' / trailing ')' — a comparison split like
        // `(%WIN32_IE >= &H0300)` yields operands "(%WIN32_IE" and "&H0300)"
        // (batch306).  Also normalises `(X) = Y` style operands.
        let bytes = s.as_bytes();
        let mut start = 0usize;
        let mut end = s.len();
        while start < end && bytes[start] == b'(' {
            start += 1;
        }
        while end > start && bytes[end - 1] == b')' {
            end -= 1;
        }
        s = &s[start..end];
        // Arithmetic expression (2 + 3, 17 \ 3, CVQ(".."), ...); a plain
        // constant or number also parses to its own value.
        if let Some(v) = self.eval_arith_expr(s) {
            return v as i64;
        }
        self.parse_constant_value(s)
    }

    fn parse_constant_value(&self, s: &str) -> i64 {
        let s = s.trim();

        // Full integer constant expression: parentheses, unary NOT/-,
        // + - * / \, AND/OR/XOR, SHL/SHR, hex literals and earlier
        // %CONSTANTs.  Official WinAPI headers define masks such as
        // `%TH32CS_SNAPALL = (%TH32CS_SNAPHEAPLIST OR ...)`; the legacy
        // single-literal path below returned 0 for those and the parser's
        // fixed-string length then fell back to a pointer.
        if let Some(v) = eval_integer_expression(s, &self.constants) {
            return v;
        }

        // Hex literal
        if s.starts_with("&H") || s.starts_with("&h") {
            let hex = s[2..].trim_end_matches(['&', '%', '?']);
            return i64::from_str_radix(hex, 16).unwrap_or(0);
        }

        // Reference to another constant
        if s.starts_with('%') {
            if let Some(&val) = self.constants.get(&s.to_uppercase()) {
                return val;
            }
            // PBWin pre-defines its compiler built-ins (compiler-built-in.inc:
            // %BLACK/%BLUE/%RED/... colour equates and the Windows equates).
            // Those never enter self.constants, so `%Blocked = %Blue` used to
            // fold to 0 while a direct `%Blue` in code resolved correctly.
            // batch18 1014 drew every particle black through exactly this.
            if let Some(v) = builtin_equate_value(&s.to_uppercase()) {
                return v;
            }
            return 0;
        }
        // Bare name on the right of an equate (`%X = TRUE`).
        if let Some(v) = builtin_equate_value(&format!("%{}", s.to_uppercase())) {
            return v;
        }

        // Simple integer
        s.parse::<i64>().unwrap_or(0)
    }

    /// Evaluate a compile-time arithmetic expression (hash family step 2).
    /// Returns `None` when the text is not an arithmetic expression, so the
    /// caller can fall back to the legacy integer/constant path.
    ///
    /// PBWin #IF semantics reproduced here:
    ///
    /// - `+ - * /` ordinary floating-point arithmetic
    /// - `\` floating-point divide followed by banker's rounding
    ///   (round half to even), NOT run-time integer truncation
    /// - `CVQ("..")` bytes packed little-endian into a 64-bit integer
    ///
    /// Operator precedence: `+,-` < `*,/,\`; parentheses override.
    fn eval_arith_expr(&self, raw: &str) -> Option<f64> {
        let mut p = ArithParser {
            s: raw,
            pos: 0,
            pre: self,
        };
        p.skip_ws();
        let v = p.parse_expr().ok()?;
        p.skip_ws();
        if p.pos != p.s.len() {
            return None;
        }
        Some(v)
    }

    pub fn get_constant(&self, name: &str) -> Option<i64> {
        self.constants.get(&name.to_uppercase()).copied()
    }

    pub fn constants(&self) -> &HashMap<String, i64> {
        &self.constants
    }

    pub fn resources(&self) -> &[(String, PathBuf)] {
        &self.resources
    }

    pub fn raw_resources(&self) -> &[RawResource] {
        &self.raw_resources
    }

    pub fn string_resources(&self) -> &[StringResource] {
        &self.string_resources
    }

    pub fn res_files(&self) -> &[ResFileEntry] {
        &self.res_files
    }

    pub fn manifests(&self) -> &[(u32, PathBuf)] {
        &self.manifests
    }

    pub fn dim_all(&self) -> bool {
        self.dim_all
    }

    pub fn stack_size(&self) -> Option<u64> {
        self.stack_size
    }

    pub fn console_mode(&self) -> Option<bool> {
        self.console_mode
    }

    pub fn version_info(&self) -> &VersionInfo {
        &self.version_info
    }
}

fn extract_string(s: &str) -> Option<String> {
    let s = s.trim();
    if let Some(stripped) = s.strip_prefix('"') {
        if let Some(end) = stripped.find('"') {
            return Some(stripped[..end].to_string());
        }
    }
    None
}

/// `#INCLUDE` is more forgiving than the general string extractor: PBWin
/// accepts a quoted path whose closing quote is missing at end-of-line (several
/// official José Roca headers rely on this, e.g. `ws2def.inc` writes
/// `#INCLUDE ONCE "inaddr.inc`).  Keep the rest of the line up to an unquoted
/// comment marker so the include is still processed.
fn extract_include_string(s: &str) -> Option<String> {
    if let Some(path) = extract_string(s) {
        return Some(path);
    }
    let s = s.trim().strip_prefix('"')?;
    let path = s.split('\'').next().unwrap_or(s).trim();
    if path.is_empty() {
        None
    } else {
        Some(path.to_string())
    }
}

/// Parse `name(params)` or `name` from the text after the MACRO keyword.
fn parse_macro_proto(rest: &str) -> (String, Vec<String>) {
    let rest = rest.trim();
    if rest.is_empty() {
        return (String::new(), Vec::new());
    }
    let name_end = rest
        .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
        .unwrap_or(rest.len());
    let name = rest[..name_end].to_uppercase();
    let tail = rest[name_end..].trim();
    if tail.starts_with('(') {
        if let Some(close) = find_matching_paren(tail) {
            let inner = &tail[1..close];
            let params: Vec<String> = split_args(inner)
                .into_iter()
                .map(|p| p.trim().to_uppercase())
                .filter(|p| !p.is_empty())
                .collect();
            return (name, params);
        }
    }
    (name, Vec::new())
}

/// Find the position of '=' outside any parentheses in `s`.
fn find_eq_outside_parens(s: &str) -> Option<usize> {
    let mut depth = 0i32;
    let mut in_string = false;
    for (i, ch) in s.char_indices() {
        match ch {
            '"' => in_string = !in_string,
            '(' if !in_string => depth += 1,
            ')' if !in_string => depth -= 1,
            '=' if !in_string && depth == 0 => return Some(i),
            _ => {}
        }
    }
    None
}

/// Given `s` starting with '(', return the index of the matching ')'.
fn find_matching_paren(s: &str) -> Option<usize> {
    let mut depth = 0i32;
    let mut in_string = false;
    for (i, ch) in s.char_indices() {
        match ch {
            '"' => in_string = !in_string,
            '(' if !in_string => depth += 1,
            ')' if !in_string => {
                depth -= 1;
                if depth == 0 {
                    return Some(i);
                }
            }
            _ => {}
        }
    }
    None
}

/// Split a comma-separated argument list (depth 0 commas only).
fn split_args(inner: &str) -> Vec<String> {
    let mut out = Vec::new();
    let mut depth = 0i32;
    let mut in_string = false;
    let mut cur = String::new();
    for ch in inner.chars() {
        match ch {
            '"' => {
                in_string = !in_string;
                cur.push(ch);
            }
            '(' if !in_string => {
                depth += 1;
                cur.push(ch);
            }
            ')' if !in_string => {
                depth -= 1;
                cur.push(ch);
            }
            ',' if !in_string && depth == 0 => {
                out.push(cur.trim().to_string());
                cur = String::new();
            }
            _ => cur.push(ch),
        }
    }
    if !cur.trim().is_empty() {
        out.push(cur.trim().to_string());
    }
    out
}

/// Extract the parenthesised argument list text after `name` in `s`.
/// Returns the args split at depth-0 commas.
fn extract_paren_args(s: &str, name_len: usize) -> Vec<String> {
    let tail = &s[name_len..];
    let tail = tail.trim_start();
    if tail.starts_with('(') {
        if let Some(close) = find_matching_paren(tail) {
            return split_args(&tail[1..close]);
        }
    }
    Vec::new()
}

/// Replace occurrences of parameter `param` (word-boundary) with `arg`.
fn replace_word(body: &str, param: &str, arg: &str) -> String {
    let mut out = String::new();
    let bytes = body.as_bytes();
    let mut i = 0;
    while i < bytes.len() {
        let c = bytes[i] as char;
        if c.is_ascii_alphanumeric() || c == '_' {
            let start = i;
            while i < bytes.len()
                && ((bytes[i] as char).is_ascii_alphanumeric()
                    || bytes[i] == b'_'
                    || bytes[i] == b'$')
            {
                i += 1;
            }
            let word = &body[start..i];
            if word.to_uppercase() == param.to_uppercase() {
                out.push_str(arg);
            } else {
                out.push_str(word);
            }
        } else {
            out.push(c);
            i += 1;
        }
    }
    out
}

/// Replace `EXIT MACRO` (whole two-keyword form, possibly after `THEN` on the
/// same line) with `GOTO <label>`.  CHW defines EXIT MACRO as functionally
/// identical to GOTO the imaginary END-MACRO label.
fn replace_exit_macro(line: &str, label: &str) -> String {
    let bytes = line.as_bytes();
    let mut out = String::new();
    let mut i = 0;
    while i < bytes.len() {
        let c = bytes[i] as char;
        if c.is_ascii_alphanumeric() || c == '_' {
            let start = i;
            while i < bytes.len()
                && ((bytes[i] as char).is_ascii_alphanumeric()
                    || bytes[i] == b'_'
                    || bytes[i] == b'$')
            {
                i += 1;
            }
            let word = &line[start..i];
            if word.eq_ignore_ascii_case("EXIT") {
                let mut j = i;
                while j < bytes.len() && (bytes[j] as char).is_whitespace() {
                    j += 1;
                }
                let m_start = j;
                while j < bytes.len()
                    && ((bytes[j] as char).is_ascii_alphanumeric()
                        || bytes[j] == b'_'
                        || bytes[j] == b'$')
                {
                    j += 1;
                }
                let next_word = &line[m_start..j];
                if next_word.eq_ignore_ascii_case("MACRO") {
                    out.push_str("GOTO ");
                    out.push_str(label);
                    i = j;
                    continue;
                }
            }
            out.push_str(word);
        } else {
            out.push(c);
            i += 1;
        }
    }
    out
}

/// Split `s` at top-level (paren depth 0) occurrences of `sep`, returning the
/// pieces when at least one split happened.  Parentheses (including %DEF(...))
/// keep their interiors from being split.
/// Round half to even (banker's rounding), the PBWin #IF `\` semantics.
/// PBWin performs a floating-point divide then rounds .5 to the nearest even
/// integer rather than always away from zero.
fn banker_round(x: f64) -> f64 {
    if !x.is_finite() {
        return x;
    }
    let floor = x.floor();
    let diff = x - floor;
    if diff < 0.5 {
        floor
    } else if diff > 0.5 {
        floor + 1.0
    } else {
        // exactly halfway: pick the even neighbour
        let fl = floor as i64;
        if fl % 2 == 0 {
            floor
        } else {
            floor + 1.0
        }
    }
}

/// Recursive-descent parser for #IF compile-time arithmetic. The input is
/// already upper-cased. Whitespace is allowed around tokens.
struct ArithParser<'a> {
    s: &'a str,
    pos: usize,
    pre: &'a Preprocessor,
}

impl<'a> ArithParser<'a> {
    fn skip_ws(&mut self) {
        while self.pos < self.s.len() {
            let b = self.s.as_bytes()[self.pos];
            if b == b' ' || b == b'\t' {
                self.pos += 1;
            } else {
                break;
            }
        }
    }

    fn peek(&self) -> Option<u8> {
        self.s.as_bytes().get(self.pos).copied()
    }

    // expr := term (('+' | '-') term)*
    fn parse_expr(&mut self) -> Result<f64, ()> {
        let mut v = self.parse_term()?;
        loop {
            self.skip_ws();
            match self.peek() {
                Some(b'+') => {
                    self.pos += 1;
                    v += self.parse_term()?;
                }
                Some(b'-') => {
                    self.pos += 1;
                    v -= self.parse_term()?;
                }
                _ => break,
            }
        }
        Ok(v)
    }

    // term := factor (('*' | '/' | '\') factor)*
    fn parse_term(&mut self) -> Result<f64, ()> {
        let mut v = self.parse_factor()?;
        loop {
            self.skip_ws();
            match self.peek() {
                Some(b'*') => {
                    self.pos += 1;
                    v *= self.parse_factor()?;
                }
                Some(b'/') => {
                    // PBWin #IF: both / and \ are a floating-point divide
                    // followed immediately by banker's rounding; they are
                    // equivalent at compile time (verified against PBWin 10).
                    self.pos += 1;
                    let r = self.parse_factor()?;
                    v = banker_round(v / r);
                }
                Some(b'\\') => {
                    self.pos += 1;
                    let r = self.parse_factor()?;
                    v = banker_round(v / r);
                }
                _ => break,
            }
        }
        Ok(v)
    }

    // factor := unary '-' factor | atom
    fn parse_factor(&mut self) -> Result<f64, ()> {
        self.skip_ws();
        if self.peek() == Some(b'-') {
            self.pos += 1;
            return Ok(-self.parse_factor()?);
        }
        if self.peek() == Some(b'+') {
            self.pos += 1;
            return self.parse_factor();
        }
        self.parse_atom()
    }

    // atom := CVQ('(' string ')') | '(' expr ')' | hex | integer | %constant
    fn parse_atom(&mut self) -> Result<f64, ()> {
        self.skip_ws();
        let bytes = self.s.as_bytes();
        // CVQ("...")
        if self.s[self.pos..].starts_with("CVQ(") {
            self.pos += 4;
            self.skip_ws();
            // read a quoted string literal
            let q = self.peek().ok_or(())?;
            if q != b'"' && q != b'\'' {
                return Err(());
            }
            self.pos += 1;
            let start = self.pos;
            while self.pos < self.s.len() && bytes[self.pos] != q {
                self.pos += 1;
            }
            let lit = &self.s[start..self.pos];
            if self.pos >= self.s.len() {
                return Err(());
            }
            self.pos += 1; // closing quote
            self.skip_ws();
            if self.peek() != Some(b')') {
                return Err(());
            }
            self.pos += 1;
            // little-endian byte packing (up to 8 bytes, high bytes zero)
            let mut val: i64 = 0;
            for (i, c) in lit.bytes().take(8).enumerate() {
                val |= (c as i64) << (8 * i);
            }
            return Ok(val as f64);
        }
        // parenthesised sub-expression
        if self.peek() == Some(b'(') {
            self.pos += 1;
            let v = self.parse_expr()?;
            self.skip_ws();
            if self.peek() != Some(b')') {
                return Err(());
            }
            self.pos += 1;
            return Ok(v);
        }
        // hex literal &H....
        if self.s[self.pos..].starts_with("&H") {
            let start = self.pos + 2;
            let mut e = start;
            while e < self.s.len() {
                let b = bytes[e];
                if b.is_ascii_hexdigit() {
                    e += 1;
                } else {
                    break;
                }
            }
            let hex = &self.s[start..e];
            let val = i64::from_str_radix(hex, 16).map_err(|_| ())?;
            self.pos = e;
            // skip an optional trailing type suffix
            if matches!(self.peek(), Some(b'&') | Some(b'%') | Some(b'?')) {
                self.pos += 1;
            }
            return Ok(val as f64);
        }
        // %constant reference
        if self.peek() == Some(b'%') {
            let start = self.pos;
            self.pos += 1;
            while self.pos < self.s.len() {
                let b = bytes[self.pos];
                if b.is_ascii_alphanumeric() || b == b'_' {
                    self.pos += 1;
                } else {
                    break;
                }
            }
            let name = &self.s[start..self.pos];
            return Ok(self.pre.parse_constant_value(name) as f64);
        }
        // plain integer
        let start = self.pos;
        while self.pos < self.s.len() && bytes[self.pos].is_ascii_digit() {
            self.pos += 1;
        }
        if self.pos == start {
            return Err(());
        }
        let txt = &self.s[start..self.pos];
        txt.parse::<i64>().map_err(|_| ()).map(|v| v as f64)
    }
}

fn split_top_level<'a>(s: &'a str, sep: &str) -> Option<Vec<&'a str>> {
    let bytes = s.as_bytes();
    let mut depth = 0i32;
    let mut parts: Vec<&'a str> = Vec::new();
    let mut start = 0usize;
    let mut i = 0;
    while i < bytes.len() {
        match bytes[i] {
            b'(' => depth += 1,
            b')' => depth -= 1,
            _ => {
                if depth == 0 && s[i..].starts_with(sep) {
                    // The segment ends *before* the separator.  The old
                    // implementation advanced the next start past the
                    // separator but pushed only starts, so the previous
                    // segment kept a trailing " AND " / " OR ": `#IF 1 AND 1`
                    // became ["1 AND ", "1"] and the first operand never
                    // evaluated, making every bare AND/OR expression false.
                    parts.push(&s[start..i]);
                    i += sep.len();
                    start = i;
                    continue;
                }
            }
        }
        i += 1;
    }
    if parts.is_empty() {
        None
    } else {
        parts.push(&s[start..]);
        Some(parts)
    }
}

/// Find `needle` at top-level (paren depth 0).  Used to locate comparison
/// operators without splitting inside nested parentheses.
fn find_top_level(s: &str, needle: &str) -> Option<usize> {
    let bytes = s.as_bytes();
    let mut depth = 0i32;
    let mut i = 0;
    while i < bytes.len() {
        match bytes[i] {
            b'(' => depth += 1,
            b')' => depth -= 1,
            _ => {
                if depth == 0 && s[i..].starts_with(needle) {
                    return Some(i);
                }
            }
        }
        i += 1;
    }
    None
}

/// Substitute macro parameters into a body line.
///
/// batch31 015: PBWin10 substitutes all parameters simultaneously (textual
/// macro expansion).  The old loop called replace_word once per parameter, so
/// swapping identifiers at the call site collapsed both arguments:
/// `mFoldString(strData2, strData1)` first turned every `strData1` into
/// `strData2`, then the second pass turned all of them (including the freshly
/// substituted ones) into `strData1`, producing "AABBCCDD" instead of
/// "1A2B3C4D".  Scan the body once and look up each word in the parameter
/// table instead.
fn substitute_params(body: &str, params: &[String], args: &[String]) -> String {
    if params.is_empty() {
        return body.to_string();
    }
    let mut out = String::new();
    let bytes = body.as_bytes();
    let mut i = 0usize;
    while i < bytes.len() {
        let c = bytes[i] as char;
        if c.is_ascii_alphanumeric() || c == '_' {
            let start = i;
            while i < bytes.len()
                && ((bytes[i] as char).is_ascii_alphanumeric()
                    || bytes[i] == b'_'
                    || bytes[i] == b'$')
            {
                i += 1;
            }
            let word = &body[start..i];
            let mut replaced = false;
            for (idx, p) in params.iter().enumerate() {
                if word.eq_ignore_ascii_case(p) {
                    out.push_str(args.get(idx).map(|s| s.as_str()).unwrap_or(""));
                    replaced = true;
                    break;
                }
            }
            if !replaced {
                out.push_str(word);
            }
        } else {
            out.push(c);
            i += 1;
        }
    }
    out
}

fn resolve_asset_path(base_dir: &Path, asset_path: &str, include_dirs: &[PathBuf]) -> PathBuf {
    let normalized = asset_path.replace('\\', "/");
    if asset_path.contains(':') || Path::new(&normalized).is_absolute() {
        return PathBuf::from(&normalized);
    }
    // Resource files follow the same search roots as includes.  This matters
    // after the port step moves the .bas to %TEMP%\pb64_port\<stem>: the
    // original source directory is passed as --include-dir, so "ARROW.bmp"
    // still resolves even though the temp folder only contains the .bas.
    for dir in include_dirs {
        let p = dir.join(&normalized);
        if p.exists() {
            return p;
        }
    }
    // `base_dir` is already the project directory passed by process_source.
    base_dir.join(&normalized)
}

/// Bare-filename redirect registered for a 64-bit bundle (e.g. `rmchart.inc`).
/// Explicit paths (drive, slash or backslash) are never redirected.
fn resolve_override_path(spec: &str, overrides: &HashMap<String, PathBuf>) -> Option<PathBuf> {
    let trimmed = spec.trim();
    if trimmed.is_empty()
        || trimmed.contains(':')
        || trimmed.contains('/')
        || trimmed.contains('\\')
    {
        return None;
    }
    overrides
        .get(&trimmed.to_ascii_lowercase())
        .filter(|p| p.is_file())
        .cloned()
}

/// `#LINK` variant: a source tree may spell the 64-bit static library with an
/// explicit relative path (`#LINK "..\MLG\MLG.SLL"`).  On a 64-bit target
/// the named bundled `.SLL` is the real PB64 archive (the path-local copy is
/// the 32-bit vendor file), so match by basename for `.SLL` specs only.
/// Plain `#INCLUDE` keeps `resolve_override_path`'s bare-name-only rule.
fn resolve_link_override_path(spec: &str, overrides: &HashMap<String, PathBuf>) -> Option<PathBuf> {
    let trimmed = spec.trim();
    if trimmed.is_empty() || !trimmed.to_ascii_lowercase().ends_with(".sll") {
        return None;
    }
    let base = trimmed.rsplit(['/', '\\']).next().unwrap_or(trimmed).trim();
    resolve_override_path(base, overrides)
}

fn resolve_include_path(
    current_file: &Path,
    include_path: &str,
    include_dirs: &[PathBuf],
) -> PathBuf {
    // Convert backslashes to forward slashes for cross-platform
    let normalized = include_path.replace('\\', "/");
    // Absolute path or drive-qualified path: use it directly.
    if include_path.contains(':') || Path::new(&normalized).is_absolute() {
        return PathBuf::from(&normalized);
    }
    let parent = current_file.parent().unwrap_or_else(|| Path::new("."));
    // A name containing a directory separator is a project-relative path.
    // Search the explicit include roots first, then the including file's
    // directory.  The compiler/JK-IDE port step rewrites the .bas into
    // %TEMP%\pb64_port\<stem>, so a source-relative "sub\file.inc" would
    // otherwise be looked up under the temp folder and fail; passing the
    // original source directory as --include-dir keeps it resolvable.
    if normalized.contains('/') {
        for dir in include_dirs {
            let p = dir.join(&normalized);
            if p.exists() {
                return p;
            }
        }
        return parent.join(&normalized);
    }
    // CHW #INCLUDE: "The compiler scans the search path for each #INCLUDE
    // file before checking the current (default) directory."  Batch 276:
    // official samples do `#INCLUDE ONCE "Win32api.inc"`; the file lives in
    // the PBWin10 WINAPI folder, not next to the source.  Auto-detect the
    // installed PBWin include directory (same spirit as the Windows SDK lib
    // auto-detection) and search it BEFORE the local directory, so a
    // same-named local file (e.g. the repo's 70-byte win32api.inc stub)
    // cannot hijack the official SDK header (batch 306).
    // User-supplied `--include-dir` roots are consulted first, in the order
    // given on the command line (msg1413: headers installed outside the
    // hard-coded PBWin roots still resolve).
    for dir in include_dirs {
        let p = dir.join(&normalized);
        if p.exists() {
            return p;
        }
    }
    for cand in [
        "C:\\PBWin10\\WINAPI",
        "C:\\PBWin10\\WINAPI\\INC",
        "C:\\PBWin9\\WINAPI",
    ] {
        let p = std::path::Path::new(cand).join(&normalized);
        if p.exists() {
            return p;
        }
    }
    parent.join(&normalized)
}

fn split_colon_segments(s: &str) -> Vec<&str> {
    let mut out = Vec::new();
    let mut start = 0;
    let mut in_string = false;
    for (i, ch) in s.char_indices() {
        if ch == '"' {
            in_string = !in_string;
        } else if ch == ':' && !in_string {
            out.push(&s[start..i]);
            start = i + 1;
        }
    }
    out.push(&s[start..]);
    out
}

fn strip_comment(s: &str) -> String {
    // Find a comment marker that's not inside a string
    let mut in_string = false;
    for (i, ch) in s.char_indices() {
        if ch == '"' {
            in_string = !in_string;
        } else if ch == '\'' && !in_string {
            return s[..i].trim().to_string();
        }
    }
    s.trim().to_string()
}

/// Replace ordinary-source `%DEF(%NAME)` / `%DEF(NAME)` calls with `-1` when
/// the equate was defined so far in this pass (including SDK built-ins) and
/// `0` otherwise.  Strings and trailing `'` comments are copied untouched.
fn rewrite_def_calls(text: &str, defined: &HashSet<String>) -> String {
    let bytes = text.as_bytes();
    let len = bytes.len();
    let mut out = String::with_capacity(len);
    let mut i = 0;
    let mut in_string = false;
    while i < len {
        let b = bytes[i];
        if in_string {
            let ch = text[i..].chars().next().unwrap();
            out.push(ch);
            i += ch.len_utf8();
            if b == b'"' {
                in_string = false;
            }
            continue;
        }
        if b == b'"' {
            in_string = true;
            out.push('"');
            i += 1;
            continue;
        }
        if b == b'\'' {
            // Comment to end of line: leave the rest verbatim.
            out.push_str(&text[i..]);
            break;
        }
        if b == b'%' && i + 4 <= len && text[i..i + 4].eq_ignore_ascii_case("%DEF") {
            let mut j = i + 4;
            while j < len && bytes[j].is_ascii_whitespace() && bytes[j] != b'\n' {
                j += 1;
            }
            if j < len && bytes[j] == b'(' {
                if let Some(rel) = text[j + 1..].find(')') {
                    let close = j + 1 + rel;
                    let name = text[j + 1..close].trim();
                    if !name.is_empty() {
                        let bare = name.trim_start_matches('%');
                        let is_defined = defined
                            .iter()
                            .any(|k| k.trim_start_matches('%').eq_ignore_ascii_case(bare));
                        out.push_str(if is_defined { "-1" } else { "0" });
                        i = close + 1;
                        continue;
                    }
                }
            }
        }
        let ch = text[i..].chars().next().unwrap();
        out.push(ch);
        i += ch.len_utf8();
    }
    out
}

/// Rewrite a `DATA ...` line so every *unquoted* item becomes a quoted string
/// literal, keeping its text verbatim (CHW DATA_statement.htm: unquoted items
/// are trimmed of leading/trailing spaces but otherwise preserved).  The
/// lexer uppercases bare identifiers, which would corrupt items like `plain`;
/// quoting them sidesteps that.  Quoted items are left untouched (they keep
/// their spaces).  An unquoted `:` ends the data list (statement separator,
/// CHW); anything after it is left as-is.
fn rewrite_data_line(line: &str) -> String {
    let head = "DATA";
    let rest = line[head.len()..].trim_start();
    let mut out = String::new();
    out.push_str(head);
    let mut data_part_end = rest.len();
    let mut in_string = false;
    for (i, ch) in rest.char_indices() {
        if ch == '"' {
            in_string = !in_string;
        } else if ch == ':' && !in_string {
            data_part_end = i;
            break;
        }
    }
    let data = &rest[..data_part_end];
    let tail = &rest[data_part_end..];
    let mut items: Vec<String> = Vec::new();
    let mut cur = String::new();
    let mut in_q = false;
    for ch in data.chars() {
        if ch == '"' {
            in_q = !in_q;
            cur.push(ch);
        } else if ch == ',' && !in_q {
            items.push(cur.clone());
            cur.clear();
        } else {
            cur.push(ch);
        }
    }
    if !cur.is_empty() || !items.is_empty() {
        items.push(cur);
    }
    let mut first = true;
    for item in &items {
        let it = item.trim();
        if it.is_empty() {
            continue;
        }
        if !first {
            out.push_str(", ");
        }
        first = false;
        if it.starts_with('"') && it.ends_with('"') && it.len() >= 2 {
            out.push_str(it);
        } else {
            // batch31 017: DATA More Test "data" — PBWin keeps embedded
            // quote characters inside an unquoted item as literal text.
            // Wrapping it in quotes without doubling them made the lexer
            // see `"More Test "` + `data` + `""`, dropping ` "data"`.
            out.push('"');
            for ch in it.chars() {
                if ch == '"' {
                    out.push_str("\"\"");
                } else {
                    out.push(ch);
                }
            }
            out.push('"');
        }
    }
    if first {
        out.push(' ');
    }
    if !tail.is_empty() {
        out.push_str(tail);
    }
    out
}

/// One token in a compile-time integer expression.
#[derive(Debug, Clone, PartialEq)]
enum ConstExprToken {
    Number(i64),
    /// A `%CONSTANT` or a bare identifier, stored without the leading `%`.
    Name(String),
    Plus,
    Minus,
    Star,
    Slash,
    Backslash,
    LParen,
    RParen,
    Shl,
    Shr,
}

/// Evaluate a PB integer constant expression.  Returns `None` when the text is
/// not a complete expression (a string literal, an unknown function, an
/// unbalanced parenthesis, ...), so callers can fall back to their legacy
/// single-value parser.
fn eval_integer_expression(
    text: &str,
    constants: &std::collections::HashMap<String, i64>,
) -> Option<i64> {
    let tokens = tokenize_const_expr(text)?;
    let mut p = ConstExprParser {
        tokens,
        pos: 0,
        constants,
    };
    let value = p.parse_or()?;
    if p.pos == p.tokens.len() {
        Some(value)
    } else {
        None
    }
}

fn tokenize_const_expr(text: &str) -> Option<Vec<ConstExprToken>> {
    let bytes = text.as_bytes();
    let mut out = Vec::new();
    let mut i = 0usize;
    while i < bytes.len() {
        let c = bytes[i];
        if c.is_ascii_whitespace() {
            i += 1;
            continue;
        }
        match c {
            b'(' => {
                out.push(ConstExprToken::LParen);
                i += 1;
            }
            b')' => {
                out.push(ConstExprToken::RParen);
                i += 1;
            }
            b'+' => {
                out.push(ConstExprToken::Plus);
                i += 1;
            }
            b'-' => {
                out.push(ConstExprToken::Minus);
                i += 1;
            }
            b'*' => {
                out.push(ConstExprToken::Star);
                i += 1;
            }
            b'/' => {
                out.push(ConstExprToken::Slash);
                i += 1;
            }
            b'\\' => {
                out.push(ConstExprToken::Backslash);
                i += 1;
            }
            b'<' if i + 1 < bytes.len() && bytes[i + 1] == b'<' => {
                out.push(ConstExprToken::Shl);
                i += 2;
            }
            b'>' if i + 1 < bytes.len() && bytes[i + 1] == b'>' => {
                out.push(ConstExprToken::Shr);
                i += 2;
            }
            b'&' => {
                // &H / &h / &O / &o integer literals.  A bare '&' is the PB
                // string-concatenation operator and is not valid in an integer
                // constant expression.
                if i + 1 >= bytes.len() {
                    return None;
                }
                let base_ch = bytes[i + 1].to_ascii_uppercase();
                if base_ch != b'H' && base_ch != b'O' {
                    return None;
                }
                let radix = if base_ch == b'H' { 16 } else { 8 };
                let start = i + 2;
                let mut end = start;
                while end < bytes.len() && bytes[end].is_ascii_alphanumeric() {
                    end += 1;
                }
                if end == start {
                    return None;
                }
                let digits = &text[start..end];
                let value = i64::from_str_radix(digits, radix).ok()?;
                // Optional PB literal suffix chain (&, %, ?); WinAPI uses `???`
                // (e.g. `&HFFFFFFFF???` in `%HWND_TOPMOST`).  Consume the whole
                // run, otherwise the remaining `??` makes the tokenizer fail
                // and the equate silently falls back to 0.
                while end < bytes.len() && matches!(bytes[end], b'&' | b'%' | b'?') {
                    end += 1;
                }
                out.push(ConstExprToken::Number(value));
                i = end;
            }
            b'%' => {
                let start = i + 1;
                let mut end = start;
                while end < bytes.len()
                    && (bytes[end].is_ascii_alphanumeric() || bytes[end] == b'_')
                {
                    end += 1;
                }
                if end == start {
                    return None;
                }
                out.push(ConstExprToken::Name(text[start..end].to_ascii_uppercase()));
                i = end;
            }
            c if c.is_ascii_digit() => {
                let start = i;
                let mut end = i;
                while end < bytes.len() && bytes[end].is_ascii_digit() {
                    end += 1;
                }
                let value = text[start..end].parse::<i64>().ok()?;
                // Optional PB literal suffix chain (&, %, ?); WinAPI uses `???`
                // (e.g. `&HFFFFFFFF???` in `%HWND_TOPMOST`).  Consume the whole
                // run, otherwise the remaining `??` makes the tokenizer fail
                // and the equate silently falls back to 0.
                while end < bytes.len() && matches!(bytes[end], b'&' | b'%' | b'?') {
                    end += 1;
                }
                out.push(ConstExprToken::Number(value));
                i = end;
            }
            c if c.is_ascii_alphabetic() || c == b'_' => {
                let start = i;
                let mut end = i;
                while end < bytes.len()
                    && (bytes[end].is_ascii_alphanumeric() || bytes[end] == b'_')
                {
                    end += 1;
                }
                out.push(ConstExprToken::Name(text[start..end].to_ascii_uppercase()));
                i = end;
            }
            _ => return None,
        }
    }
    if out.is_empty() {
        None
    } else {
        Some(out)
    }
}

struct ConstExprParser<'a> {
    tokens: Vec<ConstExprToken>,
    pos: usize,
    constants: &'a std::collections::HashMap<String, i64>,
}

impl<'a> ConstExprParser<'a> {
    fn peek(&self) -> Option<&ConstExprToken> {
        self.tokens.get(self.pos)
    }

    /// A bare identifier is either a keyword or a constant name.  Constants
    /// are stored with a leading `%`; the lookup accepts both spellings and is
    /// case-insensitive, matching PBWin's equates.
    fn lookup_name(&self, name: &str) -> Option<i64> {
        let upper = name.to_ascii_uppercase();
        if upper == "TRUE" {
            return Some(-1);
        }
        if upper == "FALSE" {
            return Some(0);
        }
        let key = format!("%{}", upper);
        if let Some(v) = self.constants.get(&key) {
            return Some(*v);
        }
        if let Some(v) = builtin_equate_value(&key) {
            return Some(v);
        }
        self.constants
            .iter()
            .find(|(k, _)| k.trim_start_matches('%').eq_ignore_ascii_case(&upper))
            .map(|(_, v)| *v)
    }

    fn parse_or(&mut self) -> Option<i64> {
        let mut v = self.parse_xor()?;
        loop {
            match self.peek() {
                Some(ConstExprToken::Name(n)) if n.eq_ignore_ascii_case("OR") => {
                    self.pos += 1;
                    v |= self.parse_xor()?;
                }
                _ => break,
            }
        }
        Some(v)
    }

    fn parse_xor(&mut self) -> Option<i64> {
        let mut v = self.parse_and()?;
        loop {
            match self.peek() {
                Some(ConstExprToken::Name(n)) if n.eq_ignore_ascii_case("XOR") => {
                    self.pos += 1;
                    v ^= self.parse_and()?;
                }
                _ => break,
            }
        }
        Some(v)
    }

    fn parse_and(&mut self) -> Option<i64> {
        let mut v = self.parse_shift()?;
        loop {
            match self.peek() {
                Some(ConstExprToken::Name(n)) if n.eq_ignore_ascii_case("AND") => {
                    self.pos += 1;
                    v &= self.parse_shift()?;
                }
                _ => break,
            }
        }
        Some(v)
    }

    fn parse_shift(&mut self) -> Option<i64> {
        let mut v = self.parse_add()?;
        loop {
            match self.peek() {
                Some(ConstExprToken::Shl) => {
                    self.pos += 1;
                    let n = self.parse_add()?;
                    if !(0..64).contains(&n) {
                        return None;
                    }
                    v = v.checked_shl(n as u32)?;
                }
                Some(ConstExprToken::Shr) => {
                    self.pos += 1;
                    let n = self.parse_add()?;
                    if !(0..64).contains(&n) {
                        return None;
                    }
                    v = v.checked_shr(n as u32)?;
                }
                _ => break,
            }
        }
        Some(v)
    }

    fn parse_add(&mut self) -> Option<i64> {
        let mut v = self.parse_mul()?;
        loop {
            match self.peek() {
                Some(ConstExprToken::Plus) => {
                    self.pos += 1;
                    v = v.checked_add(self.parse_mul()?)?;
                }
                Some(ConstExprToken::Minus) => {
                    self.pos += 1;
                    v = v.checked_sub(self.parse_mul()?)?;
                }
                _ => break,
            }
        }
        Some(v)
    }

    fn parse_mul(&mut self) -> Option<i64> {
        let mut v = self.parse_unary()?;
        loop {
            match self.peek() {
                Some(ConstExprToken::Star) => {
                    self.pos += 1;
                    v = v.checked_mul(self.parse_unary()?)?;
                }
                Some(ConstExprToken::Slash) => {
                    self.pos += 1;
                    let d = self.parse_unary()?;
                    if d == 0 {
                        return None;
                    }
                    v = v.checked_div(d)?;
                }
                Some(ConstExprToken::Backslash) => {
                    // PBWin's compile-time `\` is a floating-point divide
                    // followed by banker's rounding, not a truncating integer
                    // divide.  The runtime arith parser already uses
                    // banker_round for #IF expressions; keep the same rule here.
                    self.pos += 1;
                    let d = self.parse_unary()?;
                    if d == 0 {
                        return None;
                    }
                    v = banker_round(v as f64 / d as f64) as i64;
                }
                _ => break,
            }
        }
        Some(v)
    }

    fn parse_unary(&mut self) -> Option<i64> {
        match self.peek().cloned() {
            Some(ConstExprToken::Minus) => {
                self.pos += 1;
                self.parse_unary()?.checked_neg()
            }
            Some(ConstExprToken::Plus) => {
                self.pos += 1;
                self.parse_unary()
            }
            Some(ConstExprToken::Name(n)) if n.eq_ignore_ascii_case("NOT") => {
                self.pos += 1;
                Some(!self.parse_unary()?)
            }
            Some(ConstExprToken::LParen) => {
                self.pos += 1;
                let v = self.parse_or()?;
                match self.peek() {
                    Some(ConstExprToken::RParen) => {
                        self.pos += 1;
                        Some(v)
                    }
                    _ => None,
                }
            }
            Some(ConstExprToken::Number(v)) => {
                self.pos += 1;
                Some(v)
            }
            Some(ConstExprToken::Name(n)) => {
                self.pos += 1;
                self.lookup_name(&n)
            }
            _ => None,
        }
    }
}

/// Case-insensitive lookup in the shared PB/Win built-in equate table.
fn builtin_equate_value(name_upper: &str) -> Option<i64> {
    PB_BUILTIN_EQUATES
        .iter()
        .find(|(k, _)| *k == name_upper)
        .map(|(_, v)| *v)
}

#[cfg(test)]
mod if_condition_tests {
    use super::*;

    #[test]
    fn bare_integer_literals_are_truthy() {
        let p = Preprocessor::new();
        assert!(p.evaluate_if_condition("1"));
        assert!(p.evaluate_if_condition("2"));
        assert!(p.evaluate_if_condition("&H1"));
        assert!(!p.evaluate_if_condition("0"));
    }

    #[test]
    fn arithmetic_literal_is_truthy() {
        let p = Preprocessor::new();
        assert!(p.evaluate_if_condition("2 + 3"));
        assert!(!p.evaluate_if_condition("2 - 2"));
    }

    #[test]
    fn builtin_equates_and_booleans_are_truthy() {
        let p = Preprocessor::new();
        assert!(p.evaluate_if_condition("%TRUE"));
        assert!(!p.evaluate_if_condition("%FALSE"));
        assert!(p.evaluate_if_condition("TRUE"));
        assert!(!p.evaluate_if_condition("FALSE"));
        assert!(p.evaluate_if_condition("%BLUE"));
    }

    #[test]
    fn parentheses_and_not_are_evaluated() {
        let p = Preprocessor::new();
        assert!(p.evaluate_if_condition("(1)"));
        assert!(!p.evaluate_if_condition("((0))"));
        assert!(p.evaluate_if_condition("NOT 0"));
        // PB `NOT` is bitwise at compile time: NOT 1 is -2 (non-zero), and
        // NOT -1 is 0.  Only the truth value matters here.
        assert!(p.evaluate_if_condition("NOT 1"));
        assert!(!p.evaluate_if_condition("NOT -1"));
    }

    #[test]
    fn and_or_bare_operands_are_split_correctly() {
        let p = Preprocessor::new();
        assert!(p.evaluate_if_condition("1 AND 1"));
        assert!(!p.evaluate_if_condition("1 AND 0"));
        assert!(p.evaluate_if_condition("0 OR 1"));
        assert!(!p.evaluate_if_condition("0 OR 0"));
        assert!(p.evaluate_if_condition("(1 = 1) AND (2 > 1)"));
        assert!(p.evaluate_if_condition("(1 = 0) OR (2 > 1)"));
        assert!(!p.evaluate_if_condition("(1 = 0) OR (2 = 0)"));
    }

    #[test]
    fn integer_masks_keep_64_bit_precision() {
        let p = Preprocessor::new();
        // 64-bit masks must stay integers: the exact evaluator resolves AND
        // bitwise, while a float round-trip can lose the low bits.
        assert!(p.evaluate_if_condition("&H1000000000000000"));
        assert!(!p.evaluate_if_condition("&H1000000000000000 AND &H0FFFFFFFFFFFFFFF"));
    }
}

#[cfg(test)]
mod batch35_macro_tests {
    use super::*;

    fn alias_macro(name: &str, target: &str) -> MacroDef {
        MacroDef {
            name: name.to_string(),
            params: Vec::new(),
            body: vec![target.to_string()],
            temps: Vec::new(),
            kind: MacroKind::Regular,
            return_expr: None,
        }
    }

    /// Batch 35 (samples 014/018): `$SERVICE_DESCRIPTION` is a string equate,
    /// not the WinSvc.inc `SERVICE_DESCRIPTION -> SERVICE_DESCRIPTIONA` macro.
    #[test]
    fn dollar_prefixed_name_is_not_macro_expanded() {
        let mut macros = HashMap::new();
        macros.insert(
            "SERVICE_DESCRIPTION".to_string(),
            alias_macro("SERVICE_DESCRIPTION", "SERVICE_DESCRIPTIONA"),
        );
        let src = "pbsInit 0, $SERVICE_NAME, $SERVICE_DESCRIPTION";
        let (out, _) = Preprocessor::expand_single_macros_once(src, &macros);
        assert_eq!(out, src);
        // A bare macro reference still expands.
        let (out2, changed) =
            Preprocessor::expand_single_macros_once("x = SERVICE_DESCRIPTION", &macros);
        assert!(changed);
        assert_eq!(out2, "x = SERVICE_DESCRIPTIONA");
    }

    /// Batch 35 (sample 028): a field/variable name followed by AS is a
    /// declaration name, so CommCtrl's `NMHEADER -> NMHEADERW` alias must not
    /// rename `NMHeader AS NMHDR` while `@p.NMHeader` stays untouched.
    #[test]
    fn declared_name_before_as_is_not_macro_expanded() {
        let mut macros = HashMap::new();
        macros.insert("NMHEADER".to_string(), alias_macro("NMHEADER", "NMHEADERW"));
        let src = "NMHeader AS NMHDR\n@p.NMHeader.idFrom";
        let (out, _) = Preprocessor::expand_single_macros_once(src, &macros);
        assert_eq!(out, src);
        let (bare, changed) = Preprocessor::expand_single_macros_once("x = NMHeader", &macros);
        assert!(changed);
        assert_eq!(bare, "x = NMHEADERW");
    }
}

#[cfg(test)]
mod batch36_def_tests {
    use super::*;

    /// Batch 36 (021): `%DEF(%DEBUG)` also appears in ordinary statements,
    /// not just `#IF` guards.  Defined equates become PB truth -1, missing
    /// ones 0; strings and trailing comments stay verbatim.
    #[test]
    fn rewrite_def_calls_in_ordinary_statements() {
        let defined: HashSet<String> = ["%DEBUG".to_string()].into_iter().collect();
        assert_eq!(
            rewrite_def_calls("  IF %DEF(%DEBUG) THEN", &defined),
            "  IF -1 THEN"
        );
        assert_eq!(
            rewrite_def_calls("  IF NOT %DEF(%DEBUG) THEN", &defined),
            "  IF NOT -1 THEN"
        );
        assert_eq!(
            rewrite_def_calls("  IF %DEF(MISSING) THEN", &defined),
            "  IF 0 THEN"
        );
        let untouched = "  s = \"%DEF(%DEBUG)\" ' %DEF(%DEBUG)";
        assert_eq!(rewrite_def_calls(untouched, &defined), untouched);
    }
}
