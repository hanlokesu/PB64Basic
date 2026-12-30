// =====================================================================
// Modified by the hanlokesu/PB64Basic fork (https://github.com/hanlokesu/PB64Basic).
// Derived from benstopics/powerbasilisk (https://github.com/benstopics/powerbasilisk), Apache-2.0.
// See LICENSE for the full license terms.
// =====================================================================
use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::process;

use pb::error::{PbError, PbResult};
use pb::lexer::Lexer;
use pb::parser::Parser;
use pb::preprocessor::Preprocessor;

mod codegen;
mod llvm_ir;
mod resfile;
mod symbols;

/// Resolve Windows PowerShell without depending on the caller's PATH.
/// Windows keeps powershell.exe under System32\WindowsPowerShell\v1.0,
/// which is not always present in a service/sandbox PATH; PB64Basic used
/// to emit "cannot run powershell for manifest embedding: program not
/// found" even though PowerShell was installed.  Fall back to the bare
/// name so a non-standard installation can still be found via PATH.
fn powershell_exe() -> PathBuf {
    let root = std::env::var_os("SystemRoot")
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from("C:\\Windows"));
    let candidate = root
        .join("System32")
        .join("WindowsPowerShell")
        .join("v1.0")
        .join("powershell.exe");
    if candidate.is_file() {
        candidate
    } else {
        PathBuf::from("powershell")
    }
}

/// Run a generated PowerShell embedding script from a temporary .ps1 file.
///
/// Passing the whole script through `-Command` breaks as soon as a sample
/// carries many resources: TOOLBAR.BAS embeds 23 icons and the resulting
/// command line exceeds the Windows 32 KB limit, so `Command::spawn` fails
/// with "The filename or extension is too long. (os error 206)" and all
/// icons are silently lost.  Writing the script to a UTF-8-with-BOM file
/// and using `-File` keeps the command line short regardless of resource
/// count, and the BOM makes Windows PowerShell 5.1 decode non-ASCII paths
/// correctly.
fn run_powershell_script(script: &str) -> std::io::Result<std::process::Output> {
    use std::io::Write;
    use std::os::windows::process::CommandExt;
    use std::sync::atomic::{AtomicU64, Ordering};
    static SEQ: AtomicU64 = AtomicU64::new(0);
    let seq = SEQ.fetch_add(1, Ordering::Relaxed);
    let path = std::env::temp_dir().join(format!("pb64_res_{}_{}.ps1", std::process::id(), seq));
    {
        let mut f = std::fs::File::create(&path)?;
        f.write_all(&[0xEF, 0xBB, 0xBF])?;
        f.write_all(script.as_bytes())?;
    }
    let out = std::process::Command::new(powershell_exe())
        .args([
            "-NoProfile",
            "-NonInteractive",
            "-ExecutionPolicy",
            "Bypass",
            "-File",
            &path.to_string_lossy(),
        ])
        .creation_flags(0x08000000)
        .output();
    let _ = std::fs::remove_file(&path);
    out
}

fn main() {
    // The front end (preprocessor -> lexer -> recursive-descent parser) and the code
    // generator recurse deeply enough that an *unoptimized* build's larger stack frames
    // overflow the platform default (0xC00000FD) on ordinary sources: the debug binary
    // died on `PRINT "x"` and on every example that carries a statement, and the release
    // binary overflowed once a source nested 200 parentheses (batch 349). A 32 MB-stack
    // build compiles all of those cleanly, so the fix is to stop relying on the
    // main-thread stack size rather than to guess at the recursion depth. The 32 MB is
    // reserved, not committed.
    const COMPILER_STACK: usize = 32 * 1024 * 1024;
    match std::thread::Builder::new()
        .name("pb64basic-compiler".to_string())
        .stack_size(COMPILER_STACK)
        .spawn(real_main)
    {
        Ok(worker) => {
            if worker.join().is_err() {
                // A panic inside the compiler thread keeps the historical main-thread
                // exit code so scripts and CI see the same signal as before.
                process::exit(101);
            }
        }
        Err(e) => {
            eprintln!("[PB64Basic] Error: cannot start compiler thread: {}", e);
            process::exit(2);
        }
    }
}

/// Rebuild the invocation as a copy-pasteable one-line command for the banner.
///
/// The EXE name is reduced to its file name so a build run from `target\release`
/// does not print an absolute path, and arguments containing whitespace are
/// quoted so a path with spaces survives both the log and a paste back into a
/// shell.  Only what the caller actually passed is echoed - defaults that codegen
/// resolves later (target, SDK lib dir) are reported by their own banner lines.
fn command_line_for_log(args: &[String]) -> String {
    let mut out = String::new();
    for (i, a) in args.iter().enumerate() {
        if i > 0 {
            out.push(' ');
        }
        if i == 0 {
            let exe = Path::new(a)
                .file_name()
                .and_then(|s| s.to_str())
                .unwrap_or(a.as_str());
            out.push_str(exe);
        } else if a.is_empty() || a.contains(' ') {
            out.push('"');
            out.push_str(a);
            out.push('"');
        } else {
            out.push_str(a);
        }
    }
    out
}

fn real_main() {
    let args: Vec<String> = std::env::args().collect();

    // Release version stamped at build time from the repository `VERSION` file
    // (see build.rs).  It is printed on every build so a compiler output can be
    // traced back to the release that produced it, and `--version` reports it
    // without doing any work.
    const VERSION: &str = env!("PB64BASIC_VERSION");

    if args.len() == 2 && (args[1] == "--version" || args[1] == "version") {
        println!("PB64Basic {}", VERSION);
        return;
    }

    if args.len() < 3 || args[1] != "build" {
        eprintln!("Usage: PB64Basic build <file.bas> [-o output] [--dll] [--exe] [--obj-only]");
        eprintln!("       [--session-struct]");
        eprintln!("       [--emit-llvm] [--parse-only] [--runtime-lib path] [--lib-dir path]");
        eprintln!("       [--include-dir path] [--debug] [--target triple] [--console]");
        eprintln!(
            "       [--no-debug-log]  disable pb_debug.log even on crash (default: lazy on crash)"
        );
        eprintln!("       [--no-callstk]    force skip CALLSTK instrumentation (default: auto when unused)");
        eprintln!(
            "       [--small]  link against the system VC++/UCRT DLLs instead of the static CRT"
        );
        eprintln!("       [--opt 0|1|2|3]  pin the clang optimization level (default: -O2 single unit, -O0 split main)");
        eprintln!("       PB64Basic --version");
        process::exit(2);
    }

    eprintln!("[PB64Basic] Version {}", VERSION);
    eprintln!("[PB64Basic] {}", command_line_for_log(&args));

    let file_path = &args[2];
    // Validate every token up front and collect any bare positional ".obj"
    // (runtime library). Fails loudly on unknown arguments instead of silently
    // ignoring them (msg1404).
    let positional_obj = match scan_positional_runtime(&args) {
        Ok(obj) => obj,
        Err(msg) => {
            eprintln!("[PB64Basic] Error: {}", msg);
            process::exit(2);
        }
    };
    let dll_mode = args.iter().any(|a| a == "--dll");
    // Source-level `#COMPILE DLL` (official PBWin form) implies DLL mode even
    // without --dll on the command line (batch 276: official DLL samples use
    // `#COMPILE DLL` only; run_examples/release flows pass no --dll).
    // `#COMPILE SLL` (batch 277) is a *Static Link Library*: it must NOT be
    // built as a DLL — the object is archived into <name>.SLL instead.
    let mut sll_mode = false;
    let mut sll_name: Option<String> = None;
    let mut exe_name: Option<(String, bool)> = None;
    let mut dll_name: Option<(String, bool)> = None;
    // Scan the first 64 lines for the single #COMPILE directive. The parser
    // returns the case-preserved name and whether the exact-name '=' is used.
    let src_text = std::fs::read_to_string(file_path).ok();
    let com_progid = src_text.as_deref().and_then(parse_com_name);
    let compile_dir = src_text
        .as_ref()
        .and_then(|s| s.lines().take(64).find_map(parse_compile_directive));
    let src_has_compile_dll = if let Some(cd) = &compile_dir {
        match cd.kind.as_str() {
            "SLL" => {
                sll_mode = true;
                if !cd.name.is_empty() {
                    sll_name = Some(cd.name.clone());
                }
                false
            }
            "DLL" => {
                if !cd.name.is_empty() {
                    dll_name = Some((cd.name.clone(), cd.has_eq));
                }
                true
            }
            _ => {
                if !cd.name.is_empty() {
                    exe_name = Some((cd.name.clone(), cd.has_eq));
                }
                false
            }
        }
    } else {
        false
    };
    let dll_mode = dll_mode || (src_has_compile_dll && !sll_mode);
    // A source-level `#COMPILE DLL` (or --dll) wins over the EXE link: a DLL
    // source must never also run the EXE link (undefined `main` from libcmt.exe,
    // batch 276b).
    // Building a .bas links a runnable EXE by default, matching PBWin's
    // "build produces a runnable program" behavior (an explicit --exe is
    // accepted and equivalent). The link is skipped for DLL/SLL targets and
    // for --obj-only / --parse-only / --emit-llvm, which intentionally stop at
    // an object/IR. Previously the EXE link required --exe and a bare runtime
    // .obj was silently ignored, so a build reported success with no EXE
    // (msg1404).
    let obj_only = args.iter().any(|a| a == "--obj-only");
    let exe_mode = !dll_mode
        && !sll_mode
        && !obj_only
        && !args
            .iter()
            .any(|a| a == "--parse-only" || a == "--emit-llvm");
    let session_mode = args.iter().any(|a| a == "--session-struct");
    let parse_only = args.iter().any(|a| a == "--parse-only");
    let emit_llvm = args.iter().any(|a| a == "--emit-llvm");
    let debug_mode = args.iter().any(|a| a == "--debug");
    // P0/P1 safe defaults: no debug log unless PB64_DEBUG=1 or a fatal
    // exception occurs; CALLSTK instrumentation is skipped only when the
    // program never references CALLSTK/CALLSTK$.
    let no_debug_log = args.iter().any(|a| a == "--no-debug-log");
    let no_callstk = args.iter().any(|a| a == "--no-callstk");
    // --console: force the console PE subsystem regardless of the source's
    // #CONSOLE directive (batch 310).
    let cli_console = args.iter().any(|a| a == "--console");
    // --small: use the system VC++/UCRT DLLs (dynamic CRT) instead of the
    // static CRT.  On an empty GUI program this cuts the EXE from ~180 KB to
    // ~31 KB.  Trade-off: the target machine needs the VC++ 2015-2022 runtime.
    let small_crt = args.iter().any(|a| a == "--small");

    let output_flag = get_flag_value(&args, "-o");
    let output = output_flag.clone().unwrap_or_else(|| {
        let p = Path::new(file_path);
        p.with_extension("obj").to_string_lossy().into_owned()
    });

    // Runtime library: an explicit --runtime-lib wins; otherwise a bare
    // positional ".obj" collected above is used. Two different runtime objects
    // is a hard error rather than a silent choice.
    let target =
        get_flag_value(&args, "--target").unwrap_or_else(|| codegen::DEFAULT_TARGET.to_string());
    // PB64Basic's default x86_64 EXE name carries an `_x64` suffix so it can
    // coexist with the reference compiler's `<source>.exe` during side-by-side
    // comparison.  `-o` and `#COMPILE EXE "name"` remain explicit overrides.
    let exe_default_base =
        if output_flag.is_none() && exe_name.is_none() && target.contains("x86_64") {
            let source = Path::new(file_path);
            let stem = source
                .file_stem()
                .and_then(|s| s.to_str())
                .unwrap_or("program");
            Some(source.with_file_name(format!("{}_x64", stem)))
        } else {
            None
        };
    let runtime_lib = match (get_flag_value(&args, "--runtime-lib"), positional_obj) {
        (Some(flag), Some(bare)) if flag != bare => {
            eprintln!(
                "[PB64Basic] Error: conflicting runtime libraries: --runtime-lib '{}' and bare '{}'.",
                flag, bare
            );
            process::exit(2);
        }
        (Some(flag), _) => Some(flag),
        (None, None) => {
            let auto = default_runtime_lib(&target);
            if let Some(path) = &auto {
                if exe_mode || dll_mode {
                    eprintln!("[PB64Basic] Auto runtime library: {}", path);
                }
            } else if exe_mode {
                eprintln!(
                    "[PB64Basic] Warning: --runtime-lib not given and no default runtime object was found next to the compiler; linking may fail."
                );
            }
            auto
        }
        (None, bare) => bare,
    };
    let lib_dir = get_flag_value(&args, "--lib-dir").or_else(|| {
        let d = detect_sdk_lib_dir(&target);
        match &d {
            Some(path) => {
                eprintln!(
                    "[PB64Basic] Auto-detected Windows SDK lib dir: {}",
                    path
                )
            }
            None => {
                if exe_mode {
                    eprintln!(
                        "[PB64Basic] Warning: --lib-dir not given and no Windows SDK found under C:\\Program Files (x86)\\Windows Kits\\10\\Lib; linking may fail."
                    );
                }
            }
        }
        d
    });
    let split_threshold = get_flag_value(&args, "--split-threshold")
        .and_then(|s| s.parse::<usize>().ok())
        .unwrap_or(0);
    // --opt N: pin the clang optimization level for every object.  Default is
    // unchanged (single module -O2, split main -O0); this exists so the same
    // IR can be built at 0/1/2/3 and compared without patching the compiler.
    let opt_flag_present = args.iter().any(|a| a == "--opt");
    let opt_level = match get_flag_value(&args, "--opt") {
        Some(s) => match s.parse::<u8>() {
            Ok(n) if n <= 3 => Some(n),
            _ => {
                eprintln!(
                    "[PB64Basic] Error: --opt expects 0, 1, 2 or 3 (got '{}').",
                    s
                );
                process::exit(2);
            }
        },
        None if opt_flag_present => {
            eprintln!("[PB64Basic] Error: --opt needs a value: 0, 1, 2 or 3.");
            process::exit(2);
        }
        None => None,
    };
    let mut include_dirs = collect_include_dirs(&args);
    // PB64Basic.ini (written by setup.ps1) supplies the default include root.
    // Command-line --include-dir / /I entries stay first so an explicit
    // command-line choice always wins over the configured default.
    for dir in config_include_dirs() {
        if !include_dirs.contains(&dir) {
            include_dirs.push(dir);
        }
    }

    let mut opts = codegen::CompileOptions {
        dll_mode,
        exe_mode,
        sll_mode,
        sll_name,
        exe_name,
        dll_name,
        exe_default_base,
        session_mode,
        emit_llvm,
        debug_mode,
        no_debug_log,
        no_callstk,
        runtime_lib,
        lib_dir,
        split_threshold,
        opt_level,
        target,
        option_explicit: false,
        stack_size: None,
        console_mode: None,
        small_crt,
        com_progid,
        export_names: Vec::new(),
        source_dir: Path::new(&file_path)
            .parent()
            .map(|p| p.to_path_buf())
            .filter(|p| !p.as_os_str().is_empty()),
    };

    match compile_file(
        file_path,
        &output,
        parse_only,
        cli_console,
        &mut opts,
        &include_dirs,
    ) {
        Ok(()) => {
            // --emit-llvm stops after writing <base>.ll; do not report the
            // requested .obj name that was never produced.  For a successful
            // EXE link, report the real final path (which may be the default
            // <source>_x64.exe) instead of the intermediate .obj, so the user
            // can find the binary without inferring the target suffix.
            let produced = if emit_llvm {
                Path::new(&output).with_extension("ll")
            } else if exe_mode {
                codegen::resolve_exe_path(Path::new(&output), &opts)
            } else {
                Path::new(&output).to_path_buf()
            };
            eprintln!("[PB64Basic] Success: {}", produced.display());
        }
        Err(e) => {
            eprintln!("Error: {}", e);
            // Exit with the PBWin10-compatible error code (PBWin.exe returns the
            // compile error number as its exit code, e.g. 477 = syntax error).
            process::exit(e.pbwin_code());
        }
    }
}

/// Get the value following a flag like "--runtime-lib /path/to/file"
fn get_flag_value(args: &[String], flag: &str) -> Option<String> {
    args.iter()
        .position(|a| a == flag)
        .and_then(|pos| args.get(pos + 1).cloned())
}

/// Locate the runtime object when `--runtime-lib` is omitted.  The packaged
/// layout keeps `pb_runtime_x64.obj` / `pb_runtime_x86.obj` beside the
/// compiler; a source checkout keeps them at the repository root (two levels
/// above `target/release`).  Selecting by target avoids linking the wrong
/// architecture, which produced a long list of unresolved `_pb_*` symbols.
fn default_runtime_lib(target: &str) -> Option<String> {
    let names: &[&str] = if target.contains("x86_64") {
        &["pb_runtime_x64.obj"]
    } else {
        &["pb_runtime_x86.obj", "pb_runtime.obj"]
    };
    let mut dirs: Vec<PathBuf> = Vec::new();
    if let Ok(exe) = std::env::current_exe() {
        if let Some(dir) = exe.parent() {
            dirs.push(dir.to_path_buf());
            dirs.push(dir.join("../.."));
            dirs.push(dir.join("../../pbcompiler/runtime"));
        }
    }
    if let Ok(cwd) = std::env::current_dir() {
        dirs.push(cwd);
    }
    for dir in dirs {
        for name in names {
            let candidate = dir.join(name);
            if candidate.is_file() {
                let resolved = std::fs::canonicalize(&candidate).unwrap_or(candidate);
                return Some(resolved.to_string_lossy().into_owned());
            }
        }
    }
    None
}

/// True for the PB-style include-directory switch `/I`, either attached
/// (`/IC:\WinAPI`) or separate (`/I C:\WinAPI`).
fn is_slash_i(tok: &str) -> bool {
    tok.len() >= 2 && tok[..2].eq_ignore_ascii_case("/I")
}

/// Collect every `--include-dir <path>` and `/I <path>` / `/I<path>` value,
/// in command-line order.  The switch is repeatable; duplicates are left to
/// the preprocessor to collapse.
fn collect_include_dirs(args: &[String]) -> Vec<String> {
    let mut dirs: Vec<String> = Vec::new();
    let mut i = 3; // args[0]=exe, args[1]=build, args[2]=source
    while i < args.len() {
        let tok = args[i].as_str();
        if tok == "--include-dir" {
            if let Some(v) = args.get(i + 1) {
                dirs.push(v.clone());
            }
            i += 2;
        } else if is_slash_i(tok) {
            if tok.len() == 2 {
                if let Some(v) = args.get(i + 1) {
                    dirs.push(v.clone());
                }
                i += 2;
            } else {
                dirs.push(tok[2..].to_string());
                i += 1;
            }
        } else {
            i += 1;
        }
    }
    dirs
}

/// Parse the `IncludeDir=<path>` entries of a `PB64Basic.ini` text.  Every
/// non-comment line `key = value` whose key is `IncludeDir` (case-insensitive)
/// contributes one directory; section headers are ignored, so a bare
/// `IncludeDir=...` and an `[Include]` section both work, and the key may
/// repeat.  A double-quoted value keeps its spaces and may contain `;`; an
/// unquoted value ends at the first `;` (comment).  Relative paths resolve
/// against `ini_dir`, so a portable package keeps working when moved.
fn parse_config_include_dirs(text: &str, ini_dir: &Path) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    let text = text.strip_prefix('\u{feff}').unwrap_or(text);
    for raw in text.lines() {
        let line = raw.trim();
        if line.is_empty()
            || line.starts_with(';')
            || line.starts_with('#')
            || line.starts_with('[')
        {
            continue;
        }
        let Some((key, value)) = line.split_once('=') else {
            continue;
        };
        if !key.trim().eq_ignore_ascii_case("IncludeDir") {
            continue;
        }
        let value = value.trim();
        let value = if let Some(rest) = value.strip_prefix('"') {
            match rest.find('"') {
                Some(end) => &rest[..end],
                None => rest,
            }
        } else {
            match value.find(';') {
                Some(pos) => value[..pos].trim(),
                None => value,
            }
        };
        let value = value.trim();
        if value.is_empty() {
            continue;
        }
        let p = Path::new(value);
        let full = if p.is_absolute() {
            p.to_path_buf()
        } else {
            ini_dir.join(p)
        };
        let s = full.to_string_lossy().into_owned();
        if !out.contains(&s) {
            out.push(s);
        }
    }
    out
}

/// Read the configured default include root(s) from `PB64Basic.ini`.
///
/// The compiler looks next to its own executable first (the packaged layout:
/// PB64Basic.exe and PB64Basic.ini share the package root), then in the
/// current working directory (source checkout, where the binary lives in
/// target\release and setup.ps1 writes the ini at the repository root).  The
/// first existing file wins; an existing file without an `IncludeDir=` value
/// means "no configured default" (the user chose to skip) and does not fall
/// through to the other location.
fn config_include_dirs() -> Vec<String> {
    let mut candidates: Vec<PathBuf> = Vec::new();
    if let Ok(exe) = std::env::current_exe() {
        if let Some(dir) = exe.parent() {
            candidates.push(dir.join("PB64Basic.ini"));
        }
    }
    if let Ok(cwd) = std::env::current_dir() {
        candidates.push(cwd.join("PB64Basic.ini"));
    }
    for ini in candidates {
        if let Ok(bytes) = std::fs::read(&ini) {
            let text = String::from_utf8_lossy(&bytes);
            let dir = ini
                .parent()
                .map(Path::to_path_buf)
                .unwrap_or_else(|| PathBuf::from("."));
            return parse_config_include_dirs(&text, &dir);
        }
    }
    Vec::new()
}

// Every CLI flag the parser understands. Value flags consume the token that
// follows them; boolean flags do not. Any positional token outside these sets
// is either a bare ".obj" runtime library or an error - it must never be
// silently swallowed (the bug in msg1404: a bare "pb_runtime_x86.obj" was
// ignored and the build reported success without producing an EXE).
const BOOL_FLAGS: &[&str] = &[
    "--dll",
    "--exe",
    "--session-struct",
    "--parse-only",
    "--emit-llvm",
    "--debug",
    "--no-debug-log",
    "--no-callstk",
    "--console",
    "--obj-only",
    "--small",
];
const VALUE_FLAGS: &[&str] = &[
    "-o",
    "--runtime-lib",
    "--lib-dir",
    "--target",
    "--split-threshold",
    "--opt",
    "--include-dir",
];

/// Scan the arguments after the source file. A bare token ending in ".obj" is
/// treated as the runtime library (the natural positional form users type);
/// any other unrecognized token is a hard error rather than a silent no-op.
fn scan_positional_runtime(args: &[String]) -> Result<Option<String>, String> {
    let mut bare_obj: Option<String> = None;
    let mut i = 3; // args[0]=exe, args[1]=build, args[2]=source
    while i < args.len() {
        let tok = &args[i];
        if BOOL_FLAGS.contains(&tok.as_str()) {
            i += 1;
        } else if VALUE_FLAGS.contains(&tok.as_str()) {
            // The next token is this flag's value, not a positional argument.
            i += 2;
        } else if is_slash_i(tok) {
            // PB-style include dir: `/I <dir>` (separate) or `/I<dir>`
            // (attached). The value is collected by collect_include_dirs();
            // here it is only recognised so it is not reported as unknown.
            i += if tok.len() == 2 { 2 } else { 1 };
        } else if tok.to_ascii_lowercase().ends_with(".obj") {
            if bare_obj.is_some() {
                return Err(format!(
                    "More than one positional runtime object given: '{}' and '{}'. Pass a single runtime .obj, or use --runtime-lib.",
                    bare_obj.as_deref().unwrap_or(""),
                    tok
                ));
            }
            bare_obj = Some(tok.clone());
            i += 1;
        } else {
            return Err(format!(
                "Unrecognized command-line argument: '{}'. Check the flag spelling (runtime objects use --runtime-lib, or a bare .obj).",
                tok
            ));
        }
    }
    Ok(bare_obj)
}

/// One parsed `#COMPILE {EXE|DLL|SLL} [=] ["name"]` directive.
struct CompileDirective {
    kind: String, // "EXE" | "DLL" | "SLL"
    has_eq: bool, // optional '=' present: name is exact, nothing appended
    name: String, // case-preserved target name (may be empty)
}

/// Extract the ProgID from `#COM NAME "Prime", 1.0` (or `#COM NAME = "Prime"`).
fn parse_com_name(text: &str) -> Option<String> {
    for line in text.lines().take(256) {
        let t = line.trim();
        let upper = t.to_uppercase();
        if !upper.starts_with("#COM") {
            continue;
        }
        let rest = t["#COM".len()..].trim_start();
        let rest_upper = rest.to_uppercase();
        if !rest_upper.starts_with("NAME") {
            continue;
        }
        let after = rest["NAME".len()..].trim_start();
        let after = after
            .strip_prefix('=')
            .map(str::trim_start)
            .unwrap_or(after);
        if let Some(q) = after.chars().next() {
            if q == '"' || q == '\'' {
                if let Some(end) = after[1..].find(q) {
                    return Some(after[1..1 + end].to_string());
                }
            }
        }
    }
    None
}

fn parse_compile_directive(line: &str) -> Option<CompileDirective> {
    let t = line.trim();
    let upper = t.to_uppercase();
    if !upper.starts_with("#COMPILE ") {
        return None;
    }
    let rest = t["#COMPILE ".len()..].trim();
    let kind_end = rest
        .find(|c: char| c.is_whitespace() || c == '=')
        .unwrap_or(rest.len());
    let kind = rest[..kind_end].to_uppercase();
    if kind != "EXE" && kind != "DLL" && kind != "SLL" {
        return None;
    }
    let mut tail = rest[kind_end..].trim();
    let has_eq = tail.starts_with('=');
    if has_eq {
        tail = tail[1..].trim();
    }
    let name = if tail.starts_with('"') || tail.starts_with('\'') {
        let q = tail.as_bytes()[0];
        match tail[1..].find(q as char) {
            Some(c) => tail[1..c + 1].to_string(),
            None => String::new(),
        }
    } else {
        let e = tail.find(char::is_whitespace).unwrap_or(tail.len());
        tail[..e].to_string()
    };
    Some(CompileDirective { kind, has_eq, name })
}
/// Roots to scan for the Windows SDK import libraries.
///
/// The registry value `KitsRoot10` is authoritative: once an SDK has been
/// installed, its location is "locked" and later installers keep using that
/// drive, so a machine can legitimately sit outside `C:\Program Files*`.
/// Hard-coding only the two Program Files roots therefore misses those
/// machines even though the SDK (and its registry entry) is perfectly valid.
fn sdk_install_roots() -> Vec<String> {
    let mut roots: Vec<String> = Vec::new();
    for key in [
        r"HKLM\SOFTWARE\Microsoft\Windows Kits\Installed Roots",
        r"HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows Kits\Installed Roots",
    ] {
        let out = std::process::Command::new("reg")
            .args(["query", key, "/v", "KitsRoot10"])
            .output();
        if let Ok(o) = out {
            if o.status.success() {
                let text = String::from_utf8_lossy(&o.stdout);
                for line in text.lines() {
                    // "    KitsRoot10    REG_SZ    D:\Windows Kits\10\"
                    if let Some(p) = line.find("REG_SZ") {
                        let value = line[p + "REG_SZ".len()..].trim();
                        if !value.is_empty() {
                            roots.push(Path::new(value).join("Lib").to_string_lossy().into_owned());
                        }
                    }
                }
            }
        }
    }
    for r in [
        r"C:\Program Files (x86)\Windows Kits\10\Lib",
        r"C:\Program Files\Windows Kits\10\Lib",
    ] {
        roots.push(r.to_string());
    }
    let mut seen = std::collections::HashSet::new();
    roots.retain(|r| seen.insert(r.to_lowercase()));
    roots
}

/// Newest version folder under one SDK root whose `um\<arch>` directory exists.
fn newest_um_lib(root: &Path, arch: &str) -> Option<(Vec<u64>, String)> {
    let entries = std::fs::read_dir(root).ok()?;
    let mut best: Option<(Vec<u64>, String)> = None;
    for entry in entries.flatten() {
        let name = entry.file_name().to_string_lossy().into_owned();
        // Version folders look like "10.0.26100.0"; skip non-version names.
        let ver: Vec<u64> = name
            .split('.')
            .filter_map(|s| s.parse::<u64>().ok())
            .collect();
        if ver.is_empty() {
            continue;
        }
        let um_dir = root.join(&name).join("um").join(arch);
        if !um_dir.is_dir() {
            continue;
        }
        if best.as_ref().is_none_or(|(bv, _)| ver > *bv) {
            best = Some((ver, um_dir.to_string_lossy().into_owned()));
        }
    }
    best
}

/// Auto-detect the Windows SDK import-library directory so users do not have
/// to pass --lib-dir by hand. Scans the registry-declared root plus the two
/// Program Files roots and picks the newest version whose `um\<arch>` exists.
fn detect_sdk_lib_dir(target: &str) -> Option<String> {
    let arch = if target.contains("i686") || target.contains("i386") {
        "x86"
    } else {
        "x64"
    };
    let mut best: Option<(Vec<u64>, String)> = None;
    for root in sdk_install_roots() {
        if let Some((ver, path)) = newest_um_lib(Path::new(&root), arch) {
            if best.as_ref().is_none_or(|(bv, _)| ver > *bv) {
                best = Some((ver, path));
            }
        }
    }
    best.map(|(_, path)| path)
}

fn compile_file(
    path: &str,
    output: &str,
    parse_only: bool,
    force_console: bool,
    opts: &mut codegen::CompileOptions,
    include_dirs: &[String],
) -> PbResult<()> {
    let path = Path::new(path);

    // Phase 1: Preprocess
    let t0 = std::time::Instant::now();
    let mut preprocessor = Preprocessor::new();
    preprocessor.set_target(&opts.target);
    preprocessor.set_build_mode(opts.exe_mode, opts.dll_mode, opts.sll_mode);
    // 64-bit bundle redirects for existing PowerBASIC sources that stay
    // unchanged (`#INCLUDE "rmchart.inc"`, `#LINK "MLG.SLL"`).  The 32-bit
    // target never registers these, so user-supplied original files win.
    let target_lower = opts.target.to_ascii_lowercase();
    if target_lower.contains("x86_64") || target_lower.contains("aarch64") {
        for (name, rel) in [
            ("rmchart.inc", "rmchart\\rmchart.inc"),
            ("MLG.SLL", "mlg\\MLG.SLL"),
            ("zSpinPB10.sll", "zspin\\zSpinPB10.sll"),
            ("PBUtils.sll", "pbutils\\PBUtils.SLL"),
        ] {
            if let Some(p) = codegen::find_bundled_asset(rel) {
                preprocessor.add_resolve_override(name, &p);
            }
        }
    }
    for dir in include_dirs {
        preprocessor.add_include_dir(dir);
    }
    let source_lines = preprocessor.preprocess(path)?;
    opts.export_names = preprocessor.export_names.clone();
    eprintln!(
        "[PB64Basic] Preprocessed {} lines ({:.1}s)",
        source_lines.len(),
        t0.elapsed().as_secs_f64()
    );
    // Batch306 debug: PB64DUMP_PP=<file> writes the preprocessed text (one
    // line per entry) so combined-stream line numbers can be mapped back.
    if let Ok(f) = std::env::var("PB64DUMP_PP") {
        let text = source_lines
            .iter()
            .map(|s| s.text.as_str())
            .collect::<Vec<_>>()
            .join("\n");
        std::fs::write(&f, text).ok();
    }
    // Diagnostic companion for the dump above: keep the originating file and
    // line number with each preprocessed entry.  The combined stream uses
    // one-based line numbers, so errors can be mapped back to the exact
    // include that produced the offending spelling.
    if let Ok(f) = std::env::var("PB64DUMP_PP_MAP") {
        let text = source_lines
            .iter()
            .map(|s| format!("{}\t{}\t{}", s.file.display(), s.line_num, s.text))
            .collect::<Vec<_>>()
            .join("\n");
        std::fs::write(&f, text).ok();
    }

    // Reassemble into single source string for lexing
    // Build line map: combined_line (1-based) -> original file line
    let mut combined = String::new();
    let mut line_map: Vec<usize> = Vec::new(); // index 0 = combined line 1
    let mut line_files: Vec<std::path::PathBuf> = Vec::new();
    for sl in &source_lines {
        combined.push_str(&sl.text);
        combined.push('\n');
        line_map.push(sl.line_num);
        line_files.push(sl.file.clone());
    }

    // Phase 2: Lex
    let t1 = std::time::Instant::now();
    let mut lexer = Lexer::new(&combined, path.to_str());
    let mut tokens = lexer.tokenize()?;
    // Remap token line numbers from preprocessed line to original file line
    for tok in &mut tokens {
        if tok.line > 0 && tok.line <= line_map.len() {
            tok.file = Some(line_files[tok.line - 1].display().to_string());
            tok.line = line_map[tok.line - 1];
        }
    }
    eprintln!(
        "[PB64Basic] Lexed {} tokens ({:.1}s)",
        tokens.len(),
        t1.elapsed().as_secs_f64()
    );

    // Phase 3: Parse
    let t2 = std::time::Instant::now();
    let mut parser = Parser::new(tokens);
    let program = parser.parse()?;
    eprintln!(
        "[PB64Basic] Parsed {} top-level items ({:.1}s)",
        program.items.len(),
        t2.elapsed().as_secs_f64()
    );

    if parser.error_count > 0 {
        // pbwin_code() only trusts a message that begins with "Error NNN".
        // Put the replicated PBWin error first, then the human summary.
        let msg = match parser.first_error_message {
            Some(m) if m.starts_with("Error ") => format!(
                "{} Build failed with {} parse error(s).",
                m, parser.error_count
            ),
            Some(m) => format!(
                "Build failed with {} parse error(s). Search for unexpected tokens in your .bas file. First error: {}",
                parser.error_count, m
            ),
            None => format!(
                "Build failed with {} parse error(s). Search for unexpected tokens in your .bas file.",
                parser.error_count
            ),
        };
        return Err(pb::error::PbError::parser(msg, None, 0));
    }

    // #DIM ALL (official meta-directive) == OPTION EXPLICIT. The parser only
    // sees the OPTION EXPLICIT statement form; the preprocessor records #DIM ALL.
    opts.option_explicit = parser.option_explicit || preprocessor.dim_all();
    // #STACK num_expr (batch 299): requested runtime stack size; the
    // preprocessor rounds it up (64 Kb boundary, min 128 Kb). Passed through
    // to the linker as /STACK:bytes in codegen::link_exe.
    opts.stack_size = preprocessor.stack_size();
    // #CONSOLE ON/OFF (batch 310): the source directive selects the PE
    // subsystem at link time; an explicit --console on the command line
    // overrides the source.
    opts.console_mode = preprocessor.console_mode();
    if force_console {
        opts.console_mode = Some(true);
    }

    if parse_only {
        eprintln!("[PB64Basic] Parse-only mode, skipping codegen");
        return Ok(());
    }

    // Phase 4: Codegen
    let t3 = std::time::Instant::now();
    let output_path = Path::new(output);
    let pp_constants: HashMap<String, i64> = preprocessor.constants().clone();
    // P1 safe default: skip CALLSTK instrumentation only when the
    // preprocessed program never mentions CALLSTK/CALLSTK$.  A false positive
    // (comment or string literal) merely keeps the old instrumentation; it
    // can never remove support from a program that actually uses it.
    if !opts.no_callstk {
        let upper = combined.to_ascii_uppercase();
        if !upper.contains("CALLSTK") {
            opts.no_callstk = true;
            if std::env::var("PB64_PERF_DIAG").is_ok() {
                eprintln!("[PB64Basic] CALLSTK not referenced; P1 skip enabled");
            }
        }
    }
    codegen::compile(&program, output_path, opts, &pp_constants)?;
    eprintln!(
        "[PB64Basic] Codegen complete ({:.1}s)",
        t3.elapsed().as_secs_f64()
    );

    // Phase 4b: #COMPILE SLL → archive the compiled object(s) into a static
    // link library named after the source (ABC.BAS → ABC.SLL), or the
    // explicit `#COMPILE SLL = "name.SLL"` name. The .SLL is a COFF archive
    // (llvm-ar), structurally identical to a .lib, so a host program can
    // `#LINK "ABC.SLL"` and lld pulls the members in (batch 277).
    if opts.sll_mode {
        let mut obj_inputs: Vec<std::path::PathBuf> = Vec::new();
        let base = output_path.with_extension("");
        for cand in ["main.obj", "split.obj", "obj"] {
            let p = output_path.with_extension(cand);
            if p.exists() {
                obj_inputs.push(p);
                break;
            }
        }
        if obj_inputs.is_empty() {
            return Err(PbError::generic(
                "SLL build: no object file produced (expected <name>.obj)",
            ));
        }
        let sll_path = match &opts.sll_name {
            Some(n) => {
                let mut p = PathBuf::from(n);
                if p.extension().is_none() {
                    p.set_extension("sll");
                }
                if p.is_absolute() {
                    p
                } else {
                    output_path.parent().unwrap_or(Path::new(".")).join(p)
                }
            }
            None => base.with_extension("sll"),
        };
        let ar = if std::process::Command::new("llvm-ar")
            .arg("--version")
            .output()
            .is_ok()
        {
            "llvm-ar".to_string()
        } else {
            r"C:\Program Files\LLVM\bin\llvm-ar.exe".to_string()
        };
        let mut cmd = std::process::Command::new(&ar);
        cmd.arg("cr").arg(&sll_path);
        for o in &obj_inputs {
            cmd.arg(o);
        }
        match cmd.output() {
            Ok(out) if out.status.success() => {
                // Embed the source's PB64_LINK_PROTO_BEGIN/END block as a
                // text archive member so `#LINK "x.SLL"` consumers can get
                // the export prototypes without hand-written DECLAREs.
                if let Some(proto) = std::fs::read_to_string(path)
                    .ok()
                    .as_deref()
                    .and_then(extract_pb64_link_proto)
                {
                    let proto_path = sll_path.with_extension("pb64proto.tmp");
                    if std::fs::write(&proto_path, proto.as_bytes()).is_ok() {
                        let mut add = std::process::Command::new(&ar);
                        add.arg("r").arg(&sll_path).arg(&proto_path);
                        let _ = add.output();
                        let _ = std::fs::remove_file(&proto_path);
                    }
                }
                eprintln!(
                    "[PB64Basic] Wrote SLL: {} ({} object(s))",
                    sll_path.display(),
                    obj_inputs.len()
                );
            }
            Ok(out) => {
                return Err(PbError::generic(format!(
                    "SLL archive failed: {}",
                    String::from_utf8_lossy(&out.stderr)
                )));
            }
            Err(e) => {
                return Err(PbError::generic(format!(
                    "SLL archive failed (cannot run {}): {}",
                    ar, e
                )));
            }
        }
    }

    // Phase 5: Embed resources (icons, manifests, version info) into EXE/DLL
    let target_exe = if opts.exe_mode {
        Some(codegen::resolve_exe_path(output_path, opts))
    } else if opts.dll_mode {
        Some(codegen::resolve_target_path(
            output_path,
            opts.dll_name.as_ref(),
            "dll",
        ))
    } else {
        None
    };
    if let Some(exe_path) = target_exe {
        if exe_path.exists() {
            let has_icons = !preprocessor.resources().is_empty();
            let has_raw = !preprocessor.raw_resources().is_empty();
            let has_strings = !preprocessor.string_resources().is_empty();
            let has_manifest = !preprocessor.manifests().is_empty();
            let has_version = !preprocessor.version_info().strings.is_empty();
            let mut res_files = preprocessor.res_files().to_vec();
            // PBWin automatically uses the snippet library that sits next to
            // the .bas (Gary Beene's samples ship gbsnippets.pbr and load
            // icons by name, e.g. ImageList Add Icon "mos001").  PB64 only
            // embedded explicitly listed #RESOURCE PBR files, so those icons
            // were missing and GRAPHIC IMAGELIST painted black squares (1110).
            if let Some(parent) = path.parent() {
                let snippet = parent.join("gbsnippets.pbr");
                if snippet.is_file() && !res_files.iter().any(|e| e.path == snippet) {
                    res_files.push(pb::preprocessor::ResFileEntry {
                        path: snippet,
                        is_pbr: true,
                    });
                }
            }
            let has_res_files = !res_files.is_empty();
            if has_icons {
                embed_resources(&exe_path, preprocessor.resources());
            }
            if has_res_files {
                embed_res_files(&exe_path, &res_files);
            }
            if has_raw {
                embed_raw_resources(&exe_path, preprocessor.raw_resources());
            }
            if has_strings {
                embed_string_resources(&exe_path, preprocessor.string_resources());
            }
            if has_manifest {
                embed_manifest(&exe_path, preprocessor.manifests());
            }
            if has_version {
                embed_version_info(&exe_path, preprocessor.version_info());
            }
        } else {
            eprintln!(
                "[PB64Basic] Warning: target binary not found for resource embedding: {}",
                exe_path.display()
            );
        }
    }

    Ok(())
}

/// Embed icon resources into the compiled EXE using Win32 UpdateResourceW.
/// Properly splits .ico into RT_ICON (type 3) + RT_GROUP_ICON (type 14).
fn embed_resources(exe_path: &Path, resources: &[(String, std::path::PathBuf)]) {
    let mut script = String::new();
    script.push_str("Add-Type -TypeDefinition @'\n");
    script.push_str("using System;\n");
    script.push_str("using System.Runtime.InteropServices;\n");
    script.push_str("public class ResEm {\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true, CharSet=CharSet.Unicode)] public static extern IntPtr BeginUpdateResource(string p, bool b);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", EntryPoint=\"UpdateResourceW\", SetLastError=true)] public static extern bool UpdateResource(IntPtr h, IntPtr t, IntPtr n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", EntryPoint=\"UpdateResourceW\", SetLastError=true)] public static extern bool UpdateResourceId(IntPtr h, IntPtr t, IntPtr n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", EntryPoint=\"UpdateResourceW\", CharSet=CharSet.Unicode, SetLastError=true)] public static extern bool UpdateResourceStr(IntPtr h, IntPtr t, string n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true)] public static extern bool EndUpdateResource(IntPtr h, bool d);\n");
    script.push_str("}\n'@\n");
    let exe_q = exe_path.to_string_lossy().replace('\'', "''");
    script.push_str(&format!("$exe = '{}'\n", exe_q));
    script.push_str("$h = [ResEm]::BeginUpdateResource($exe, $false)\n");
    script.push_str("$RT_ICON = [IntPtr]3\n");
    script.push_str("$RT_GROUP_ICON = [IntPtr]14\n");
    script.push_str("$nextIconId = 1000\n");
    for (rid, path) in resources {
        let path_q = path.to_string_lossy().replace('\'', "''");
        script.push_str(&format!("$ico = [IO.File]::ReadAllBytes('{}')\n", path_q));
        script.push_str("$count = [BitConverter]::ToUInt16($ico, 4)\n");
        /* A decimal #RESOURCE ICON id is an integer atom (MAKEINTRESOURCE); a
        symbolic id such as "zero" must be passed as a NUL-terminated wide
        string pointer, otherwise the group is filed under a different name
        and LoadImage("zero") cannot find it. */
        let named = !rid.chars().all(|c| c.is_ascii_digit());
        if !named {
            script.push_str(&format!("$grpId = [IntPtr]{}\n", rid));
        }
        script.push_str("$grp = New-Object byte[] (6 + 14*$count)\n");
        script.push_str("[Array]::Copy($ico, 0, $grp, 0, 6)\n");
        script.push_str("for ($i = 0; $i -lt $count; $i++) {\n");
        script.push_str("  $srcOff = 6 + $i * 16\n");
        script.push_str("  $dstOff = 6 + $i * 14\n");
        script.push_str("  [Array]::Copy($ico, $srcOff, $grp, $dstOff, 12)\n");
        script.push_str("  $imgOff = [BitConverter]::ToUInt32($ico, $srcOff + 12)\n");
        script.push_str("  $imgSize = [BitConverter]::ToUInt32($ico, $srcOff + 8)\n");
        script.push_str("  $imgData = New-Object byte[] $imgSize\n");
        script.push_str("  [Array]::Copy($ico, $imgOff, $imgData, 0, $imgSize)\n");
        script.push_str("  $iconId = [IntPtr]$nextIconId\n");
        script.push_str("  $nextIconId++\n");
        script.push_str("  [void][ResEm]::UpdateResource($h, $RT_ICON, $iconId, 0, $imgData, $imgData.Length)\n");
        script.push_str("  $grp[$dstOff + 12] = [byte]($iconId.ToInt64() -band 0xFF)\n");
        script.push_str("  $grp[$dstOff + 13] = [byte](($iconId.ToInt64() -shr 8) -band 0xFF)\n");
        script.push_str("}\n");
        if named {
            let name_q = rid.replace('\'', "''");
            script.push_str(&format!(
                "[void][ResEm]::UpdateResourceStr($h, $RT_GROUP_ICON, '{}', 0, $grp, $grp.Length)\n",
                name_q
            ));
        } else {
            script.push_str(
                "[void][ResEm]::UpdateResourceId($h, $RT_GROUP_ICON, $grpId, 0, $grp, $grp.Length)\n",
            );
        }
    }
    script.push_str("[void][ResEm]::EndUpdateResource($h, $false)\n");

    match run_powershell_script(&script) {
        Ok(out) => {
            if out.status.success() {
                eprintln!(
                    "[PB64Basic] Embedded {} icon resource(s) into {}",
                    resources.len(),
                    exe_path.display()
                );
            } else {
                eprintln!(
                    "[PB64Basic] Warning: icon embedding failed: {}",
                    String::from_utf8_lossy(&out.stderr)
                );
            }
        }
        Err(e) => eprintln!(
            "[PB64Basic] Warning: cannot run powershell for icon embedding: {}",
            e
        ),
    }
}

/// Embed #RESOURCE MANIFEST XML as RT_MANIFEST (type 24) with the given id.
/// This is what gives the EXE comctl32 v6 visual styles — flat, themed
/// buttons — exactly like a PBWin build that carries
/// `#RESOURCE MANIFEST, 1, "XPTheme.xml"`.
fn embed_manifest(exe_path: &Path, manifests: &[(u32, std::path::PathBuf)]) {
    let mut script = String::new();
    script.push_str("Add-Type -TypeDefinition @'\n");
    script.push_str("using System;\n");
    script.push_str("using System.Runtime.InteropServices;\n");
    script.push_str("public class ResMf {\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true, CharSet=CharSet.Unicode)] public static extern IntPtr BeginUpdateResource(string p, bool b);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true)] public static extern bool UpdateResource(IntPtr h, IntPtr t, IntPtr n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true)] public static extern bool EndUpdateResource(IntPtr h, bool d);\n");
    script.push_str("}\n'@\n");
    let exe_q = exe_path.to_string_lossy().replace('\'', "''");
    script.push_str(&format!("$exe = '{}'\n", exe_q));
    script.push_str("$h = [ResMf]::BeginUpdateResource($exe, $false)\n");
    script.push_str("$RT_MANIFEST = [IntPtr]24\n");
    for (id, path) in manifests {
        let path_q = path.to_string_lossy().replace('\'', "''");
        script.push_str(&format!("$xml = [IO.File]::ReadAllText('{}')\n", path_q));
        /* The PBWin sample manifests (XPTheme.xml) declare
        processorArchitecture="x86" because PBWin builds 32-bit EXEs.
        This fork builds x64, and an x64 EXE whose manifest pins the
        comctl32 dependency to x86 fails to start with 0xc000007b.
        Neutralise the architecture so the manifest applies on any
        build. */
        script.push_str(
            "$xml = $xml -replace 'processorArchitecture=\"x86\"', 'processorArchitecture=\"*\"'\n",
        );
        script.push_str("$bytes = [Text.Encoding]::UTF8.GetBytes($xml)\n");
        script.push_str(&format!("[void][ResMf]::UpdateResource($h, $RT_MANIFEST, [IntPtr]{}, 0, $bytes, $bytes.Length)\n", id));
    }
    script.push_str("[void][ResMf]::EndUpdateResource($h, $false)\n");

    match run_powershell_script(&script) {
        Ok(out) => {
            if out.status.success() {
                eprintln!(
                    "[PB64Basic] Embedded {} manifest resource(s) into {}",
                    manifests.len(),
                    exe_path.display()
                );
            } else {
                eprintln!(
                    "[PB64Basic] Warning: manifest embedding failed: {}",
                    String::from_utf8_lossy(&out.stderr)
                );
            }
        }
        Err(e) => eprintln!(
            "[PB64Basic] Warning: cannot run powershell for manifest embedding: {}",
            e
        ),
    }
}

/// Embed pre-compiled #RESOURCE RES/PBR files.  Each binary is parsed into
/// its resource entries and every entry is written through Win32
/// UpdateResource, preserving its type (integer or Unicode name), resource
/// id, language and byte-for-byte data.
fn embed_res_files(exe_path: &Path, files: &[pb::preprocessor::ResFileEntry]) {
    let mut script = String::new();
    script.push_str("Add-Type -TypeDefinition @'\n");
    script.push_str("using System;\n");
    script.push_str("using System.Runtime.InteropServices;\n");
    script.push_str("public class ResFile {\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true, CharSet=CharSet.Unicode)] public static extern IntPtr BeginUpdateResource(string p, bool b);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", EntryPoint=\"UpdateResourceW\", SetLastError=true)] public static extern bool UpdateResourceId(IntPtr h, IntPtr t, IntPtr n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", EntryPoint=\"UpdateResourceW\", CharSet=CharSet.Unicode, SetLastError=true)] public static extern bool UpdateResourceStr(IntPtr h, IntPtr t, string n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true)] public static extern bool EndUpdateResource(IntPtr h, bool d);\n");
    script.push_str("}\n'@\n");
    let exe_q = exe_path.to_string_lossy().replace('\'', "''");
    script.push_str(&format!("$exe = '{}'\n", exe_q));
    script.push_str("$ErrorActionPreference = 'Stop'\n");
    script.push_str("$h = [ResFile]::BeginUpdateResource($exe, $false)\n");
    script.push_str("if ($h -eq [IntPtr]::Zero) { throw 'BeginUpdateResource failed' }\n");

    let mut total_entries = 0usize;
    for entry in files {
        let bytes = match std::fs::read(&entry.path) {
            Ok(b) => b,
            Err(e) => {
                eprintln!(
                    "[PB64Basic] Warning: cannot read resource file {}: {}",
                    entry.path.display(),
                    e
                );
                continue;
            }
        };
        let parsed = if entry.is_pbr {
            resfile::parse_pbr(&bytes)
        } else {
            resfile::parse_res(&bytes)
        };
        let parsed = match parsed {
            Ok(p) => p,
            Err(e) => {
                eprintln!(
                    "[PB64Basic] Warning: cannot parse resource file {}: {}",
                    entry.path.display(),
                    e
                );
                continue;
            }
        };
        for item in &parsed {
            total_entries += 1;
            /* A PBR file can carry its own RT_MANIFEST (type 24).  PBWin's
            PBForms manifests pin processorArchitecture="x86"; embedding
            that verbatim into an x64 EXE makes Windows refuse to start
            it with 0xC000007B (batch31 046/048/049/050).  Neutralise the
            architecture the same way embed_manifest does. */
            let mut data = item.data.clone();
            if item.type_int == Some(24) {
                if let Ok(xml) = std::str::from_utf8(&data) {
                    let fixed = xml
                        .replace(
                            "processorArchitecture=\"x86\"",
                            "processorArchitecture=\"*\"",
                        )
                        .replace("processorArchitecture='x86'", "processorArchitecture='*'");
                    data = fixed.into_bytes();
                }
            }
            let b64 = base64_encode(&data);
            script.push_str(&format!(
                "$bytes = [Convert]::FromBase64String('{}')\n",
                b64
            ));
            // Type pointer: integer RT_* or Unicode string name.
            if let Some(t) = item.type_int {
                script.push_str(&format!("$tp = [IntPtr]{}\n", t));
            } else if let Some(s) = &item.type_str {
                let sq = s.replace('\'', "''");
                script.push_str(&format!(
                    "$tp = [Runtime.InteropServices.Marshal]::StringToHGlobalUni('{}')\n",
                    sq
                ));
            }
            // Name pointer: integer id or Unicode string name.
            if let Some(n) = item.name_int {
                script.push_str(&format!("$nm = [IntPtr]{}\n", n));
            } else if let Some(s) = &item.name_str {
                let sq = s.replace('\'', "''");
                script.push_str(&format!(
                    "$nm = [Runtime.InteropServices.Marshal]::StringToHGlobalUni('{}')\n",
                    sq
                ));
            }
            if item.name_int.is_some() {
                script.push_str(&format!(
                    "[void][ResFile]::UpdateResourceId($h, $tp, $nm, {}, $bytes, $bytes.Length)\n",
                    item.lang
                ));
            } else {
                let name_q = item.name_str.as_deref().unwrap_or("").replace('\'', "''");
                script.push_str(&format!(
                    "[void][ResFile]::UpdateResourceStr($h, $tp, '{}', {}, $bytes, $bytes.Length)\n",
                    name_q, item.lang
                ));
            }
        }
    }
    script.push_str("[void][ResFile]::EndUpdateResource($h, $false)\n");

    match run_powershell_script(&script) {
        Ok(out) => {
            if out.status.success() {
                eprintln!(
                    "[PB64Basic] Embedded {} resource entry/entries from {} file(s) into {}",
                    total_entries,
                    files.len(),
                    exe_path.display()
                );
            } else {
                eprintln!(
                    "[PB64Basic] Warning: RES/PBR embedding failed: {}",
                    String::from_utf8_lossy(&out.stderr)
                );
            }
        }
        Err(e) => eprintln!(
            "[PB64Basic] Warning: cannot run powershell for RES/PBR embedding: {}",
            e
        ),
    }
}

/// Embed file-based #RESOURCE items (BITMAP/RCDATA/WAVE/TYPELIB) via Win32
/// UpdateResource.  Numeric RT_* types are passed as integer pointers;
/// custom WAVE/TYPELIB types are passed as Unicode string-name pointers.
/// BITMAP data drops the 14-byte BITMAPFILEHEADER (RT_BITMAP stores only
/// the BITMAPINFO section).  All mappings match a PBWin10 build.
fn embed_raw_resources(exe_path: &Path, raw: &[pb::preprocessor::RawResource]) {
    let mut script = String::new();
    script.push_str("Add-Type -TypeDefinition @'\n");
    script.push_str("using System;\n");
    script.push_str("using System.Runtime.InteropServices;\n");
    script.push_str("public class ResRaw {\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true, CharSet=CharSet.Unicode)] public static extern IntPtr BeginUpdateResource(string p, bool b);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true)] public static extern bool UpdateResource(IntPtr h, IntPtr t, IntPtr n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", EntryPoint=\"UpdateResourceW\", CharSet=CharSet.Unicode, SetLastError=true)] public static extern bool UpdateResourceStr(IntPtr h, IntPtr t, string n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true)] public static extern bool EndUpdateResource(IntPtr h, bool d);\n");
    script.push_str("}\n'@\n");
    let exe_q = exe_path.to_string_lossy().replace('\'', "''");
    script.push_str(&format!("$exe = '{}'\n", exe_q));
    script.push_str("$h = [ResRaw]::BeginUpdateResource($exe, $false)\n");
    for item in raw {
        let path_q = item.path.to_string_lossy().replace('\'', "''");
        script.push_str(&format!("$bytes = [IO.File]::ReadAllBytes('{}')\n", path_q));
        if item.type_kind == pb::preprocessor::RawResType::Bitmap {
            // RT_BITMAP: drop the 14-byte BITMAPFILEHEADER.
            script.push_str("$bytes = $bytes[14..($bytes.Length-1)]\n");
        }
        // Build the type pointer (numeric RT_* or Unicode string name).
        if let Some(num) = item.type_kind.numeric_id() {
            script.push_str(&format!("$tp = [IntPtr]{}\n", num));
        } else if let Some(name) = item.type_kind.type_name() {
            script.push_str(&format!(
                "$tp = [Runtime.InteropServices.Marshal]::StringToHGlobalUni('{}')\n",
                name
            ));
        }
        let named = !item.id.chars().all(|c| c.is_ascii_digit());
        if named {
            let name_q = item.id.replace('\'', "''");
            script.push_str(&format!(
                "[void][ResRaw]::UpdateResourceStr($h, $tp, '{}', 0, $bytes, $bytes.Length)\n",
                name_q
            ));
        } else {
            script.push_str(&format!("$nm = [IntPtr]{}\n", item.id));
            script.push_str(
                "[void][ResRaw]::UpdateResource($h, $tp, $nm, 0, $bytes, $bytes.Length)\n",
            );
        }
    }
    script.push_str("[void][ResRaw]::EndUpdateResource($h, $false)\n");

    match run_powershell_script(&script) {
        Ok(out) => {
            if out.status.success() {
                eprintln!(
                    "[PB64Basic] Embedded {} raw resource(s) into {}",
                    raw.len(),
                    exe_path.display()
                );
            } else {
                eprintln!(
                    "[PB64Basic] Warning: raw resource embedding failed: {}",
                    String::from_utf8_lossy(&out.stderr)
                );
            }
        }
        Err(e) => eprintln!(
            "[PB64Basic] Warning: cannot run powershell for raw resource embedding: {}",
            e
        ),
    }
}

/// Group #RESOURCE STRING entries into Windows RT_STRING blocks and embed
/// them.  Each block holds 16 IDs: resource name = (id>>4)+1, slot inside
/// the block = id&15.  Block data is 16 consecutive (u16 length-in-WCHARs
/// followed by that many UTF-16 code units); empty slots have length 0.
/// Layout matches a PBWin10 build byte-for-byte.
fn embed_string_resources(exe_path: &Path, entries: &[pb::preprocessor::StringResource]) {
    // Determine the set of block indices present.
    let mut blocks: std::collections::BTreeSet<u32> = std::collections::BTreeSet::new();
    for e in entries {
        blocks.insert(e.id >> 4);
    }

    let mut script = String::new();
    script.push_str("Add-Type -TypeDefinition @'\n");
    script.push_str("using System;\n");
    script.push_str("using System.Runtime.InteropServices;\n");
    script.push_str("public class ResStr {\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true, CharSet=CharSet.Unicode)] public static extern IntPtr BeginUpdateResource(string p, bool b);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true)] public static extern bool UpdateResource(IntPtr h, IntPtr t, IntPtr n, ushort l, byte[] d, uint cb);\n");
    script.push_str("  [DllImport(\"kernel32.dll\", SetLastError=true)] public static extern bool EndUpdateResource(IntPtr h, bool d);\n");
    script.push_str("}\n'@\n");
    let exe_q = exe_path.to_string_lossy().replace('\'', "''");
    script.push_str(&format!("$exe = '{}'\n", exe_q));
    script.push_str("$h = [ResStr]::BeginUpdateResource($exe, $false)\n");
    script.push_str("$RT_STRING = [IntPtr]6\n");

    for block in &blocks {
        // Build the 16-slot block in Rust.
        let mut buf: Vec<u8> = Vec::new();
        let mut block_lang: u16 = 1033;
        for slot in 0u32..16 {
            let want_id = block * 16 + slot;
            // Find the entry for this exact id (first match wins).
            let entry = entries.iter().find(|e| e.id == want_id);
            if let Some(en) = entry {
                let wchars: Vec<u16> = en.text.encode_utf16().collect();
                buf.extend_from_slice(&(wchars.len() as u16).to_le_bytes());
                for w in &wchars {
                    buf.extend_from_slice(&w.to_le_bytes());
                }
                block_lang = en.lang_id;
            } else {
                buf.extend_from_slice(&0u16.to_le_bytes());
            }
        }
        let b64 = base64_encode(&buf);
        let block_name = block + 1; // resource name is 1-based block index
        script.push_str(&format!("$b = [Convert]::FromBase64String('{}')\n", b64));
        script.push_str(&format!(
            "[void][ResStr]::UpdateResource($h, $RT_STRING, [IntPtr]{}, {}, $b, $b.Length)\n",
            block_name, block_lang
        ));
    }
    script.push_str("[void][ResStr]::EndUpdateResource($h, $false)\n");

    match run_powershell_script(&script) {
        Ok(out) => {
            if out.status.success() {
                eprintln!(
                    "[PB64Basic] Embedded {} string resource(s) in {} block(s) into {}",
                    entries.len(),
                    blocks.len(),
                    exe_path.display()
                );
            } else {
                eprintln!(
                    "[PB64Basic] Warning: string resource embedding failed: {}",
                    String::from_utf8_lossy(&out.stderr)
                );
            }
        }
        Err(e) => eprintln!(
            "[PB64Basic] Warning: cannot run powershell for string resource embedding: {}",
            e
        ),
    }
}

/// Build and embed VS_VERSION_INFO resource into the EXE.
fn embed_version_info(exe_path: &Path, vi: &pb::preprocessor::VersionInfo) {
    // Build the VS_VERSIONINFO binary blob in little-endian UTF-16
    let _buf: Vec<u8> = Vec::new();
    let _pos: usize = 0;

    // We'll compute lengths after building. Use a helper to push aligned UTF-16 strings.
    fn align_to_4(buf: &mut Vec<u8>) {
        while !buf.len().is_multiple_of(4) {
            buf.push(0);
        }
    }
    fn push_u16(buf: &mut Vec<u8>, v: u16) {
        buf.extend_from_slice(&v.to_le_bytes());
    }
    fn push_u32(buf: &mut Vec<u8>, v: u32) {
        buf.extend_from_slice(&v.to_le_bytes());
    }
    fn push_utf16(buf: &mut Vec<u8>, s: &str) {
        for ch in s.encode_utf16() {
            buf.extend_from_slice(&ch.to_le_bytes());
        }
        buf.push(0);
        buf.push(0); // null terminator
    }

    // --- StringFileInfo block ---
    let mut sfi_buf: Vec<u8> = Vec::new();
    // String table header placeholder, fill later
    let _sfi_start = sfi_buf.len();
    push_u16(&mut sfi_buf, 0); // wLength placeholder
    push_u16(&mut sfi_buf, 0); // wValueLength
    push_u16(&mut sfi_buf, 1); // wType = text
    push_utf16(&mut sfi_buf, "StringFileInfo");
    align_to_4(&mut sfi_buf);

    // String table
    let mut st_buf: Vec<u8> = Vec::new();
    let _st_start = st_buf.len();
    push_u16(&mut st_buf, 0);
    push_u16(&mut st_buf, 0);
    push_u16(&mut st_buf, 1);
    let lang_hex = format!("{:04X}{:04X}", vi.lang_id, vi.codepage);
    push_utf16(&mut st_buf, &lang_hex);
    align_to_4(&mut st_buf);

    // String entries
    for (key, val) in &vi.strings {
        let mut se_buf: Vec<u8> = Vec::new();
        push_u16(&mut se_buf, 0); // length placeholder
        let val_w: Vec<u16> = val.encode_utf16().chain(std::iter::once(0)).collect();
        push_u16(&mut se_buf, (val_w.len() * 2) as u16); // wValueLength in bytes
        push_u16(&mut se_buf, 1); // wType = text
        push_utf16(&mut se_buf, key);
        align_to_4(&mut se_buf);
        for w in &val_w {
            se_buf.extend_from_slice(&w.to_le_bytes());
        }
        align_to_4(&mut se_buf);
        // Fix length
        let len = se_buf.len() as u16;
        se_buf[0..2].copy_from_slice(&len.to_le_bytes());
        st_buf.extend_from_slice(&se_buf);
    }

    // Fix string table length
    let st_len = st_buf.len() as u16;
    st_buf[0..2].copy_from_slice(&st_len.to_le_bytes());
    sfi_buf.extend_from_slice(&st_buf);

    // Fix SFI length
    let sfi_len = sfi_buf.len() as u16;
    sfi_buf[0..2].copy_from_slice(&sfi_len.to_le_bytes());

    // --- VarFileInfo block ---
    let mut vfi_buf: Vec<u8> = Vec::new();
    push_u16(&mut vfi_buf, 0);
    push_u16(&mut vfi_buf, 0);
    push_u16(&mut vfi_buf, 0); // wType = binary
    push_utf16(&mut vfi_buf, "VarFileInfo");
    align_to_4(&mut vfi_buf);
    // Var entry
    let mut var_buf: Vec<u8> = Vec::new();
    push_u16(&mut var_buf, 0);
    push_u16(&mut var_buf, 4); // value length = 4 bytes
    push_u16(&mut var_buf, 0); // binary
    push_utf16(&mut var_buf, "Translation");
    align_to_4(&mut var_buf);
    push_u16(&mut var_buf, vi.lang_id);
    push_u16(&mut var_buf, vi.codepage);
    align_to_4(&mut var_buf);
    let var_len = var_buf.len() as u16;
    var_buf[0..2].copy_from_slice(&var_len.to_le_bytes());
    vfi_buf.extend_from_slice(&var_buf);
    let vfi_len = vfi_buf.len() as u16;
    vfi_buf[0..2].copy_from_slice(&vfi_len.to_le_bytes());

    // --- VS_VERSIONINFO top-level ---
    let mut vi_buf: Vec<u8> = Vec::new();
    push_u16(&mut vi_buf, 0); // total length placeholder
    push_u16(&mut vi_buf, 52); // wValueLength = sizeof(VS_FIXEDFILEINFO)
    push_u16(&mut vi_buf, 0); // wType = binary
    push_utf16(&mut vi_buf, "VS_VERSION_INFO");
    align_to_4(&mut vi_buf);

    // VS_FIXEDFILEINFO (52 bytes)
    push_u32(&mut vi_buf, 0xFEEF04BD); // dwSignature
    push_u32(&mut vi_buf, 0x00010000); // dwStrucVersion
    let (a, b, c, d) = vi.file_version;
    push_u32(&mut vi_buf, (a << 16) | b); // dwFileVersionMS
    push_u32(&mut vi_buf, (c << 16) | d); // dwFileVersionLS
    let (pa, pb, pc, pd) = vi.product_version;
    push_u32(&mut vi_buf, (pa << 16) | pb); // dwProductVersionMS
    push_u32(&mut vi_buf, (pc << 16) | pd); // dwProductVersionLS
    push_u32(&mut vi_buf, 0x00000037); // dwFileFlagsMask
    push_u32(&mut vi_buf, 0x0); // dwFileFlags
    push_u32(&mut vi_buf, 0x40004); // dwFileOS = VOS_NT_WINDOWS32
    push_u32(&mut vi_buf, 0x1); // dwFileType = VFT_APP
    push_u32(&mut vi_buf, 0x0); // dwFileSubtype
    push_u32(&mut vi_buf, 0x0); // dwFileDateMS
    push_u32(&mut vi_buf, 0x0); // dwFileDateLS

    align_to_4(&mut vi_buf);
    vi_buf.extend_from_slice(&sfi_buf);
    vi_buf.extend_from_slice(&vfi_buf);

    // Fix total length
    let total_len = vi_buf.len() as u16;
    vi_buf[0..2].copy_from_slice(&total_len.to_le_bytes());

    // Embed via PowerShell UpdateResource
    let b64 = base64_encode(&vi_buf);
    let exe_q = exe_path.to_string_lossy().replace('\'', "''");
    let script = format!(
        r#"
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class VerRes {{
  [DllImport("kernel32.dll", SetLastError=true, CharSet=CharSet.Unicode)] public static extern IntPtr BeginUpdateResource(string p, bool b);
  [DllImport("kernel32.dll", SetLastError=true, CharSet=CharSet.Unicode)] public static extern bool UpdateResource(IntPtr h, IntPtr t, IntPtr n, ushort l, byte[] d, uint cb);
  [DllImport("kernel32.dll", SetLastError=true)] public static extern bool EndUpdateResource(IntPtr h, bool d);
}}
'@
$exe = '{exe}'
$b64 = '{data}'
$bytes = [Convert]::FromBase64String($b64)
$h = [VerRes]::BeginUpdateResource($exe, $false)
if ($h -eq [IntPtr]::Zero) {{ Write-Error "BeginUpdateResource failed"; exit 1 }}
$RT_VERSION = [IntPtr]16
$RT_VERSION_NAME = [IntPtr]1
[void][VerRes]::UpdateResource($h, $RT_VERSION, $RT_VERSION_NAME, 0, $bytes, $bytes.Length)
[void][VerRes]::EndUpdateResource($h, $false)
Write-Host "Version info embedded: $($bytes.Length) bytes"
"#,
        exe = exe_q,
        data = b64
    );

    match run_powershell_script(&script) {
        Ok(out) => {
            if out.status.success() {
                eprintln!(
                    "[PB64Basic] Embedded VERSIONINFO into {}",
                    exe_path.display()
                );
            } else {
                eprintln!(
                    "[PB64Basic] Warning: VERSIONINFO embed failed: {}",
                    String::from_utf8_lossy(&out.stderr)
                );
            }
        }
        Err(e) => eprintln!("[PB64Basic] Warning: VERSIONINFO embed error: {e}"),
    }
}

fn base64_encode(data: &[u8]) -> String {
    const CHARS: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = String::new();
    for chunk in data.chunks(3) {
        let b0 = chunk[0] as u32;
        let b1 = if chunk.len() > 1 { chunk[1] as u32 } else { 0 };
        let b2 = if chunk.len() > 2 { chunk[2] as u32 } else { 0 };
        let n = (b0 << 16) | (b1 << 8) | b2;
        out.push(CHARS[(n >> 18) as usize & 63] as char);
        out.push(CHARS[(n >> 12) as usize & 63] as char);
        if chunk.len() > 1 {
            out.push(CHARS[(n >> 6) as usize & 63] as char);
        } else {
            out.push('=');
        }
        if chunk.len() > 2 {
            out.push(CHARS[n as usize & 63] as char);
        } else {
            out.push('=');
        }
    }
    out
}

#[cfg(test)]
mod sdk_root_tests {
    use super::*;
    use std::fs;

    fn scratch(name: &str) -> std::path::PathBuf {
        let p = std::env::temp_dir().join(format!("pb64_sdk_scan_{}_{}", name, std::process::id()));
        let _ = fs::remove_dir_all(&p);
        fs::create_dir_all(&p).unwrap();
        p
    }

    #[test]
    fn newest_version_with_um_arch_wins() {
        let root = scratch("newest");
        for (v, arch) in [
            ("10.0.100.0", "x64"),
            ("10.0.22000.0", "x64"),
            ("10.0.30000.0", "arm64"),
        ] {
            fs::create_dir_all(root.join(v).join("um").join(arch)).unwrap();
        }
        let (ver, path) = newest_um_lib(&root, "x64").expect("x64 um dir");
        assert_eq!(ver, vec![10, 0, 22000, 0]);
        assert!(path.contains("10.0.22000.0"));
        let _ = fs::remove_dir_all(&root);
    }

    #[test]
    fn version_without_um_arch_is_skipped() {
        let root = scratch("skip");
        fs::create_dir_all(root.join("10.0.9.0").join("um").join("x64")).unwrap();
        fs::create_dir_all(root.join("10.0.10.0").join("Include")).unwrap();
        let (ver, _) = newest_um_lib(&root, "x64").expect("older version still usable");
        assert_eq!(ver, vec![10, 0, 9, 0]);
        let _ = fs::remove_dir_all(&root);
    }

    #[test]
    fn arch_selects_the_matching_um_dir() {
        let root = scratch("arch");
        fs::create_dir_all(root.join("10.0.1.0").join("um").join("x86")).unwrap();
        assert!(newest_um_lib(&root, "x86").is_some());
        assert!(newest_um_lib(&root, "x64").is_none());
        let _ = fs::remove_dir_all(&root);
    }
}

#[cfg(test)]
mod pb64basic_ini_tests {
    use super::*;

    #[test]
    fn parses_includedir_with_section_bom_and_comments() {
        let text = "\u{feff}; PB64Basic.ini - written by setup.ps1\r\n\
                    [Include]\r\n\
                    IncludeDir = vendor/WINAPI\r\n\
                    OtherKey = vendor/ignored\r\n\
                    ;; keep my headers/WINAPI\r\n\
                    includedir = \"my headers/WINAPI\" ; quoted wins ; trailing\r\n\
                    IncludeDir = C:/PBWin10/WINAPI ; licensed copy\r\n\
                    IncludeDir=\r\n\
                    [Paths]\r\n\
                    IncludeDir=vendor/WINAPI\r\n";
        let dirs = parse_config_include_dirs(text, Path::new("pkg"));
        let abs = Path::new("C:/PBWin10/WINAPI");
        let third = if abs.is_absolute() {
            "C:/PBWin10/WINAPI".to_string()
        } else {
            Path::new("pkg").join(abs).to_string_lossy().into_owned()
        };
        assert_eq!(
            dirs,
            vec![
                Path::new("pkg")
                    .join("vendor/WINAPI")
                    .to_string_lossy()
                    .into_owned(),
                Path::new("pkg")
                    .join("my headers/WINAPI")
                    .to_string_lossy()
                    .into_owned(),
                third,
            ]
        );
    }

    #[test]
    fn empty_or_missing_includedir_means_no_default() {
        let text = "[Include]\nIncludeDir=\n; IncludeDir=vendor/WINAPI\n";
        assert!(parse_config_include_dirs(text, Path::new("pkg")).is_empty());
    }

    #[test]
    fn relative_includedir_resolves_against_the_ini_folder() {
        let text = "IncludeDir=include/WINAPI-III-3.1.07\n";
        let dirs = parse_config_include_dirs(text, Path::new("D:/PB64Basic"));
        assert_eq!(dirs.len(), 1);
        assert_eq!(
            Path::new(&dirs[0]),
            Path::new("D:/PB64Basic").join("include/WINAPI-III-3.1.07")
        );
    }
}

/// Extract the lines between PB64_LINK_PROTO_BEGIN and PB64_LINK_PROTO_END
/// comment markers from the main source file.  Used when archiving a SLL so
/// consumers of `#LINK "name.SLL"` can receive the exported prototypes.
fn extract_pb64_link_proto(src: &str) -> Option<String> {
    let mut body = String::new();
    let mut in_block = false;
    let mut any = false;
    for line in src.lines() {
        let up = line.to_ascii_uppercase();
        if up.contains("PB64_LINK_PROTO_BEGIN") {
            in_block = true;
            continue;
        }
        if up.contains("PB64_LINK_PROTO_END") {
            break;
        }
        if in_block {
            let t = line.trim_start();
            let t = t.strip_prefix('\'').unwrap_or(t);
            let t = t.strip_prefix(' ').unwrap_or(t);
            body.push_str(t);
            body.push('\n');
            any = true;
        }
    }
    if any {
        let mut out = String::from("PB64_LINK_PROTO_BEGIN\n");
        out.push_str(&body);
        out.push_str("PB64_LINK_PROTO_END\n");
        Some(out)
    } else {
        None
    }
}
