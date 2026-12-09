use std::env;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::{exit, Command};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum ConsoleNeed {
    On,
    Off,
    Heuristic,
    None,
    Conflict,
}

fn main() {
    let current = env::current_exe().unwrap_or_else(|_| PathBuf::from("CHK_CONSOLE.EXE"));
    let home = current
        .parent()
        .map(Path::to_path_buf)
        .unwrap_or_else(|| PathBuf::from("."));
    let mut real = env::var_os("PB64BASIC_REAL_EXE")
        .map(PathBuf::from)
        .unwrap_or_else(|| home.join("PB64Basic.exe"));
    if !real.is_file() {
        let release = home.join("target").join("release").join("PB64Basic.exe");
        if release.is_file() {
            real = release;
        }
    }

    if !real.is_file() {
        eprintln!(
            "[CHK_CONSOLE] ERROR: real compiler not found: {}",
            real.display()
        );
        exit(2);
    }
    if same_path(&current, &real) {
        eprintln!("[CHK_CONSOLE] ERROR: PB64BASIC_REAL_EXE points back to the wrapper");
        exit(2);
    }

    let raw: Vec<String> = env::args().skip(1).collect();
    if raw.is_empty() {
        eprintln!("CHK_CONSOLE.EXE: console-aware PB64Basic wrapper");
        eprintln!("Usage: CHK_CONSOLE.EXE build <file.bas> [PB64Basic build options]");
        exit(2);
    }

    let is_build = raw
        .get(0)
        .map(|s| s.eq_ignore_ascii_case("build"))
        .unwrap_or(false);
    let source_index = if is_build { find_source_index(&raw) } else { None };
    let Some(source_index) = source_index else {
        run(&real, &raw);
        return;
    };

    let source = PathBuf::from(&raw[source_index]);
    if !source.is_file() {
        eprintln!("[CHK_CONSOLE] ERROR: source not found: {}", source.display());
        exit(2);
    }

    let target = option_value(&raw, "--target").unwrap_or_default();
    let is_i686 = target.to_ascii_lowercase().contains("i686");
    let is_x64_windows = if target.is_empty() {
        true
    } else {
        let t = target.to_ascii_lowercase();
        t.contains("x86_64") && t.contains("windows")
    };
    let is_windows = if target.is_empty() {
        true
    } else {
        target.to_ascii_lowercase().contains("windows")
    };

    let wants_exe = compile_kind(&source) == "exe"
        && (raw.iter().any(|a| a == "--exe")
            || !raw.iter().any(|a| {
                a == "--dll"
                    || a == "--obj-only"
                    || a == "--parse-only"
                    || a == "--emit-llvm"
            }));

    let mut add_console = false;
    if is_build && wants_exe && is_windows {
        match scan_console(&source) {
            ConsoleNeed::On => {
                println!("[CHK_CONSOLE] explicit #CONSOLE ON: keep as-is");
            }
            ConsoleNeed::Off => {
                println!("[CHK_CONSOLE] explicit #CONSOLE OFF: no auto console");
            }
            ConsoleNeed::Heuristic => {
                if has_flag(&raw, "--console") {
                    println!("[CHK_CONSOLE] PRINT found; --console already present");
                } else {
                    add_console = true;
                    println!("[CHK_CONSOLE] PRINT found without #CONSOLE directive: add --console");
                }
            }
            ConsoleNeed::Conflict => {
                println!("[CHK_CONSOLE] WARNING: both #CONSOLE ON and #CONSOLE OFF present; explicit OFF wins, no auto --console");
            }
            ConsoleNeed::None => {}
        }
    }

    let mut args = raw.clone();
    if !has_flag(&raw, "--runtime-lib") && is_windows && (is_x64_windows || is_i686) {
        if let Some(rt) = runtime_lib_for(&home, &real, is_i686) {
            println!("[CHK_CONSOLE] runtime: {}", rt.display());
            args.push("--runtime-lib".to_string());
            args.push(rt.to_string_lossy().to_string());
        }
    }
    // `PB64Basic.exe` derives the default output path from the source path.
    // The wrapper ports x64 sources into %TEMP%, so without an explicit -o the
    // EXE would land in that temporary folder and callers that expect the
    // normal `<stem>_x64.exe` next to the source would see a false failure.
    // Preserve the compiler's own default name in the original directory.
    let needs_output = !has_output(&raw)
        && !has_flag(&raw, "--obj-only")
        && !has_flag(&raw, "--parse-only")
        && !has_flag(&raw, "--emit-llvm");
    if needs_output && is_windows && !is_ported_source(&source) {
        let kind = if has_flag(&raw, "--dll") {
            "dll"
        } else {
            compile_kind(&source)
        };
        if let Some(out) = default_output_path(&source, &target, kind) {
            args.push("-o".to_string());
            args.push(out.to_string_lossy().to_string());
        }
    }
    if add_console {
        args.push("--console".to_string());
    }

    let mut include_source_dir = true;
    if is_x64_windows && !is_ported_source(&source) {
        match port_source(&source, &home) {
            Ok((ported, temp_dir)) => {
                println!(
                    "[CHK_CONSOLE] port: {} -> {}",
                    source.display(),
                    ported.display()
                );
                args[source_index] = ported.to_string_lossy().to_string();
                add_include_dir(&mut args, &temp_dir);
            }
            Err(err) => {
                eprintln!("[CHK_CONSOLE] ERROR: pbabi64 port failed: {err}");
                exit(2);
            }
        }
    } else if is_x64_windows {
        println!("[CHK_CONSOLE] port skipped: source is already a .pb64.bas copy");
        include_source_dir = false;
    } else if is_i686 {
        println!("[CHK_CONSOLE] 32-bit target: skip pbabi64 port");
    } else {
        println!("[CHK_CONSOLE] non-x64 target: skip pbabi64 port");
    }

    if !has_flag(&raw, "--include-dir") {
        if let Some(inc) = pbwin_include_dir(&home, &real) {
            println!("[CHK_CONSOLE] PB/Win include: {}", inc.display());
            add_include_dir(&mut args, &inc);
        }
    }
    if include_source_dir {
        if let Some(parent) = source.parent() {
            add_include_dir(&mut args, parent);
        }
    }

    let code = run(&real, &args);
    exit(code);
}

fn same_path(a: &Path, b: &Path) -> bool {
    let ca = fs::canonicalize(a).unwrap_or_else(|_| a.to_path_buf());
    let cb = fs::canonicalize(b).unwrap_or_else(|_| b.to_path_buf());
    ca == cb
}

fn find_source_index(args: &[String]) -> Option<usize> {
    let mut i = 1;
    while i < args.len() {
        let a = &args[i];
        if a == "-o"
            || a == "--target"
            || a == "--runtime-lib"
            || a == "--include-dir"
            || a == "--lib-dir"
            || a == "--include"
            || a == "--session-struct"
        {
            i += 2;
            continue;
        }
        if a.starts_with('-') {
            i += 1;
            continue;
        }
        return Some(i);
    }
    None
}

fn option_value(args: &[String], name: &str) -> Option<String> {
    let mut i = 0;
    while i + 1 < args.len() {
        if args[i] == name {
            return Some(args[i + 1].clone());
        }
        i += 1;
    }
    None
}

fn has_flag(args: &[String], name: &str) -> bool {
    args.iter().any(|a| a == name)
}

fn has_output(args: &[String]) -> bool {
    args.iter().any(|a| a == "-o")
}

/// A compiler binary in `target\release` can auto-select a stale runtime object
/// next to itself.  Prefer the runtime next to the wrapper (the package root, or
/// the repository root in a source checkout), then the compiler's own folder.
/// The caller's explicit `--runtime-lib` always wins.
fn runtime_lib_for(home: &Path, real: &Path, is_i686: bool) -> Option<PathBuf> {
    let name = if is_i686 {
        "pb_runtime_x86.obj"
    } else {
        "pb_runtime_x64.obj"
    };
    let beside_wrapper = home.join(name);
    if beside_wrapper.is_file() {
        return Some(beside_wrapper);
    }
    let beside_compiler = real.parent().map(|p| p.join(name));
    beside_compiler.filter(|p| p.is_file())
}

/// A source tree may contain an intentionally empty `examples\win32api.inc`
/// stub.  If the wrapper puts the source directory first on the include path,
/// that stub shadows the real PB/Win `Win32API.inc` and API-heavy samples fail
/// with `unknown statement` or unresolved imports.  Prefer the installed
/// PB/Win include directory, then the source directory, when the caller did
/// not supply an explicit `--include-dir`.
fn pbwin_include_dir(home: &Path, real: &Path) -> Option<PathBuf> {
    if let Some(inc) = env::var_os("PBWIN_INC") {
        let p = PathBuf::from(inc);
        if p.is_dir() {
            return Some(p);
        }
    }
    let standard = PathBuf::from(r"C:\PBWin10\WINAPI");
    if standard.is_dir() {
        return Some(standard);
    }
    let beside_compiler = real.parent().map(|p| p.join("WINAPI"));
    if let Some(p) = beside_compiler {
        if p.is_dir() {
            return Some(p);
        }
    }
    let beside_wrapper = home.join("WINAPI");
    if beside_wrapper.is_dir() {
        return Some(beside_wrapper);
    }
    None
}

/// Return "dll", "sll" or "exe" from the source's #COMPILE directive.
/// Ignore comments and string literals, matching scan_console's rules.
fn compile_kind(path: &Path) -> &'static str {
    let text = read_source(path);
    for line in text.lines() {
        let cleaned = strip_strings_and_line_comment(line);
        let words = words(&cleaned);
        for i in 0..words.len() {
            if words[i].eq_ignore_ascii_case("#COMPILE") {
                if let Some(next) = words.get(i + 1) {
                    if next.eq_ignore_ascii_case("DLL") {
                        return "dll";
                    }
                    if next.eq_ignore_ascii_case("SLL") {
                        return "sll";
                    }
                }
            }
        }
    }
    "exe"
}

fn default_output_path(source: &Path, target: &str, kind: &str) -> Option<PathBuf> {
    let parent = source.parent()?;
    let stem = source.file_stem()?.to_string_lossy();
    let suffix = match kind {
        "dll" => ".dll".to_string(),
        "sll" => ".sll".to_string(),
        _ => {
            if target.to_ascii_lowercase().contains("i686") {
                "_x86.exe".to_string()
            } else {
                "_x64.exe".to_string()
            }
        }
    };
    Some(parent.join(format!("{stem}{suffix}")))
}

fn read_source(path: &Path) -> String {
    match fs::read_to_string(path) {
        Ok(s) => s,
        Err(_) => match fs::read(path) {
            Ok(bytes) => String::from_utf8_lossy(&bytes).into_owned(),
            Err(_) => String::new(),
        },
    }
}

fn add_include_dir(args: &mut Vec<String>, dir: &Path) {
    let value = dir.to_string_lossy().to_string();
    let mut exists = false;
    let mut i = 0;
    while i + 1 < args.len() {
        if args[i] == "--include-dir" && args[i + 1].eq_ignore_ascii_case(&value) {
            exists = true;
            break;
        }
        i += 1;
    }
    if !exists {
        args.push("--include-dir".to_string());
        args.push(value);
    }
}

fn is_ported_source(path: &Path) -> bool {
    let name = path
        .file_name()
        .map(|s| s.to_string_lossy().to_ascii_lowercase())
        .unwrap_or_default();
    let full = path.to_string_lossy().to_ascii_lowercase();
    name.ends_with(".pb64.bas") || full.contains("\\pb64_port\\") || full.contains("/pb64_port/")
}

fn find_pbabi64(home: &Path) -> Option<PathBuf> {
    if let Some(p) = env::var_os("PB64ABI64_EXE").map(PathBuf::from) {
        if p.is_file() {
            return Some(p);
        }
    }
    let a = home.join("tools").join("pbabi64.exe");
    if a.is_file() {
        return Some(a);
    }
    let b = home.join("pbabi64.exe");
    if b.is_file() {
        return Some(b);
    }
    None
}

fn port_source(source: &Path, home: &Path) -> Result<(PathBuf, PathBuf), String> {
    let tool = find_pbabi64(home).ok_or_else(|| {
        format!(
            "pbabi64.exe not found next to {} or in its tools folder",
            home.display()
        )
    })?;
    let stem = source
        .file_stem()
        .map(|s| s.to_string_lossy().to_string())
        .ok_or_else(|| "source has no file stem".to_string())?;
    let temp_dir = env::temp_dir()
        .join("chk_console")
        .join(format!("{}_{}", std::process::id(), stem));
    let _ = fs::remove_dir_all(&temp_dir);
    fs::create_dir_all(&temp_dir).map_err(|e| format!("create {}: {e}", temp_dir.display()))?;

    let status = Command::new(&tool)
        .arg("port")
        .arg(source)
        .arg("--out-dir")
        .arg(&temp_dir)
        .status()
        .map_err(|e| format!("run {}: {e}", tool.display()))?;
    if !status.success() {
        return Err(format!("pbabi64 exited with {}", status.code().unwrap_or(1)));
    }

    let ported = temp_dir.join(format!("{stem}.pb64.bas"));
    if !ported.is_file() {
        return Err(format!("expected ported source not found: {}", ported.display()));
    }
    undo_empty_win32api_include(&ported, &temp_dir)?;
    restore_type_callback_fields(source, &ported)?;
    // The wrapper may be invoked with a relative source path
    // (.\examples\foo.bas).  Resolving #RESOURCE paths against that relative
    // parent puts them under the temp port directory, so the compiler cannot
    // find the file.  Canonicalize the source directory first.
    let source_dir = source
        .parent()
        .map(|p| fs::canonicalize(p).unwrap_or_else(|_| p.to_path_buf()))
        .unwrap_or_else(|| home.to_path_buf());
    absolutize_link_paths(&ported, &source_dir)?;
    Ok((ported, temp_dir))
}

/// `pbabi64 port` rewrites callback/token fields inside a user TYPE from DWORD
/// to QUAD.  The compiler already promotes those fields to native width and
/// inserts the required padding in a packed TYPE; an explicit QUAD instead
/// makes the structure packed at offset 4 (size 20 instead of 24 for
/// GdiplusStartupInput).  Put those particular fields back to DWORD and let the
/// compiler apply its native-width rule.  Handle fields are left as ported.
fn restore_type_callback_fields(original: &Path, ported: &Path) -> Result<(), String> {
    let orig = fs::read(original).map_err(|e| format!("read {}: {e}", original.display()))?;
    let mut fields: Vec<String> = Vec::new();
    let mut in_type = false;
    for line in orig.split_inclusive(|b| *b == b'\n') {
        let text = String::from_utf8_lossy(line);
        let t = text.trim_start();
        if t.to_ascii_uppercase().starts_with("TYPE ") || t.to_ascii_uppercase().starts_with("TYPE\t") {
            in_type = true;
            continue;
        }
        if t.to_ascii_uppercase().starts_with("END TYPE") {
            in_type = false;
            continue;
        }
        if !in_type {
            continue;
        }
        let parts: Vec<&str> = t.split_whitespace().collect();
        if parts.len() < 3 || !parts[1].eq_ignore_ascii_case("AS") {
            continue;
        }
        let name = parts[0];
        let ty = parts[2].trim_end_matches(|c: char| c == ',' || c == '\r' || c == '\n');
        if ty.eq_ignore_ascii_case("DWORD")
            && (name.to_ascii_uppercase().ends_with("CALLBACK")
                || name.to_ascii_uppercase().ends_with("TOKEN"))
            && !name.to_ascii_uppercase().starts_with("DW")
        {
            fields.push(name.to_ascii_lowercase());
        }
    }
    if fields.is_empty() {
        return Ok(());
    }

    let data = fs::read(ported).map_err(|e| format!("read {}: {e}", ported.display()))?;
    let mut out: Vec<u8> = Vec::with_capacity(data.len());
    let mut in_type = false;
    let mut changed = 0usize;
    for line in data.split_inclusive(|b| *b == b'\n') {
        let text = String::from_utf8_lossy(line);
        let t = text.trim_start();
        if t.to_ascii_uppercase().starts_with("TYPE ") || t.to_ascii_uppercase().starts_with("TYPE\t") {
            in_type = true;
            out.extend_from_slice(line);
            continue;
        }
        if t.to_ascii_uppercase().starts_with("END TYPE") {
            in_type = false;
            out.extend_from_slice(line);
            continue;
        }
        if in_type {
            let parts: Vec<&str> = t.split_whitespace().collect();
            if parts.len() >= 3 && parts[1].eq_ignore_ascii_case("AS") {
                let name = parts[0].to_ascii_lowercase();
                let ty = parts[2].trim_end_matches(|c: char| c == ',' || c == '\r' || c == '\n');
                if ty.eq_ignore_ascii_case("QUAD")
                    && fields.iter().any(|n| *n == name)
                {
                    if let Some(q) = find_quad_after_as(line) {
                        out.extend_from_slice(&line[..q]);
                        out.extend_from_slice(b"DWORD");
                        out.extend_from_slice(&line[q + 4..]);
                        changed += 1;
                        continue;
                    }
                }
            }
        }
        out.extend_from_slice(line);
    }
    if changed > 0 {
        fs::write(ported, out).map_err(|e| format!("write {}: {e}", ported.display()))?;
        println!(
            "[CHK_CONSOLE] restored {changed} callback/token TYPE field(s) to DWORD (compiler adds native padding)"
        );
    }
    Ok(())
}

fn find_quad_after_as(line: &[u8]) -> Option<usize> {
    let upper = line.to_ascii_uppercase();
    let mut as_pos = None;
    let mut i = 0;
    while i + 1 < upper.len() {
        if upper[i] == b'A' && upper[i + 1] == b'S' {
            as_pos = Some(i + 2);
            break;
        }
        i += 1;
    }
    let start = as_pos?;
    let mut j = start;
    while j + 3 < upper.len() {
        if &upper[j..j + 4] == b"QUAD" {
            return Some(j);
        }
        j += 1;
    }
    None
}

/// `pbabi64 port` writes the copy into a temp directory.  Relative `#LINK`
/// and `OBJEXTERN` paths in the source then point at nothing.  Rewrite them to
/// absolute paths beside the original source before compiling the copy.
fn absolutize_link_paths(ported: &Path, source_dir: &Path) -> Result<(), String> {
    let data = fs::read(ported).map_err(|e| format!("read {}: {e}", ported.display()))?;
    let mut out: Vec<u8> = Vec::with_capacity(data.len());
    let mut changed = false;
    for line in data.split_inclusive(|b| *b == b'\n') {
        let start = line.iter().position(|b| !b.is_ascii_whitespace()).unwrap_or(0);
        let head = line[start..].to_ascii_lowercase();
        if head.starts_with(b"#resource") && resource_is_string(line) {
            // `#RESOURCE STRING, id, "text"` embeds literal text, not a file
            // path.  Prefixing the source directory here changed the resource
            // value and broke batch329_test's RESOURCE$(STRING, 1) assertion.
            out.extend_from_slice(line);
            continue;
        }
        if head.starts_with(b"#link")
            || head.starts_with(b"objextern")
            || head.starts_with(b"#resource")
        {
            if let Some(q1) = find_byte(line, b'"') {
                if let Some(rel) = find_byte(&line[q1 + 1..], b'"') {
                    let close = q1 + 1 + rel;
                    let raw = &line[q1 + 1..close];
                    let raw_str = String::from_utf8_lossy(raw);
                    if !raw.is_empty() && !Path::new(raw_str.as_ref()).is_absolute() {
                        let abs = source_dir.join(raw_str.as_ref());
                        out.extend_from_slice(&line[..q1 + 1]);
                        out.extend_from_slice(abs.to_string_lossy().as_bytes());
                        out.extend_from_slice(&line[close..]);
                        changed = true;
                        continue;
                    }
                }
            }
        }
        out.extend_from_slice(line);
    }
    if changed {
        fs::write(ported, out).map_err(|e| format!("write {}: {e}", ported.display()))?;
        println!("[CHK_CONSOLE] resolved relative #LINK/OBJEXTERN/#RESOURCE paths against the source directory");
    }
    Ok(())
}

fn resource_is_string(line: &[u8]) -> bool {
    let text = String::from_utf8_lossy(line);
    let trimmed = text.trim_start();
    let Some(rest) = trimmed.get("#resource".len()..) else {
        return false;
    };
    let first = rest
        .trim_start()
        .split(|c: char| c == ',' || c.is_ascii_whitespace())
        .next()
        .unwrap_or("");
    first.eq_ignore_ascii_case("STRING")
}

fn find_byte(data: &[u8], needle: u8) -> Option<usize> {
    data.iter().position(|b| *b == needle)
}

/// `examples\win32api.inc` is an intentionally empty stub so a machine without
/// PB/Win can still parse the other examples.  `pbabi64` copies that stub into
/// `Win32Api.pb64.inc`; the ported source then includes the empty copy and the
/// real PB/Win `Win32API.inc` is never seen.  When the copied include is tiny,
/// remove it and point the ported source back at `Win32Api.inc`, which the
/// compiler resolves from the PB/Win include directory.
fn undo_empty_win32api_include(ported: &Path, temp_dir: &Path) -> Result<(), String> {
    let inc = temp_dir.join("Win32Api.pb64.inc");
    let Ok(meta) = fs::metadata(&inc) else {
        return Ok(());
    };
    if meta.len() > 256 {
        return Ok(());
    }
    let data = fs::read(ported).map_err(|e| format!("read {}: {e}", ported.display()))?;
    let Some(replaced) = replace_ci(&data, b"win32api.pb64.inc", b"Win32Api.inc") else {
        return Ok(());
    };
    fs::write(ported, replaced).map_err(|e| format!("write {}: {e}", ported.display()))?;
    let _ = fs::remove_file(&inc);
    println!("[CHK_CONSOLE] empty Win32Api.pb64.inc removed; using the real PB/Win header");
    Ok(())
}

fn replace_ci(data: &[u8], needle: &[u8], replacement: &[u8]) -> Option<Vec<u8>> {
    let mut out: Vec<u8> = Vec::with_capacity(data.len());
    let mut rest = data;
    let mut changed = false;
    loop {
        let lower = rest.to_ascii_lowercase();
        let Some(pos) = lower
            .windows(needle.len())
            .position(|w| w == needle)
        else {
            out.extend_from_slice(rest);
            break;
        };
        out.extend_from_slice(&rest[..pos]);
        out.extend_from_slice(replacement);
        rest = &rest[pos + needle.len()..];
        changed = true;
    }
    changed.then_some(out)
}

fn run(exe: &Path, args: &[String]) -> i32 {
    match Command::new(exe).args(args).status() {
        Ok(status) => status.code().unwrap_or(1),
        Err(err) => {
            eprintln!("[CHK_CONSOLE] ERROR: cannot run {}: {err}", exe.display());
            2
        }
    }
}

fn scan_console(path: &Path) -> ConsoleNeed {
    scan_text(&read_source(path))
}

fn scan_text(text: &str) -> ConsoleNeed {
    let mut on = false;
    let mut off = false;
    let mut print = false;

    for line in text.lines() {
        let cleaned = strip_strings_and_line_comment(line);
        for statement in cleaned.split(':') {
            let trimmed = statement.trim_start();
            if is_rem(trimmed) {
                continue;
            }
            let words = words(statement);
            for i in 0..words.len() {
                if words[i].eq_ignore_ascii_case("#CONSOLE") {
                    if let Some(next) = words.get(i + 1) {
                        if next.eq_ignore_ascii_case("ON") {
                            on = true;
                        } else if next.eq_ignore_ascii_case("OFF") {
                            off = true;
                        }
                    }
                }
                if words[i].eq_ignore_ascii_case("PRINT") {
                    // Only a real console PRINT starts a statement: either the
                    // first word, or directly after THEN / ELSE.  This excludes
                    // DDT methods such as `GRAPHIC PRINT` and `TXT PRINT`,
                    // which are GUI drawing commands, not console output.
                    let statement_start = i == 0
                        || words.get(i - 1).is_some_and(|prev| {
                            prev.eq_ignore_ascii_case("THEN") || prev.eq_ignore_ascii_case("ELSE")
                        });
                    if !statement_start {
                        continue;
                    }
                    if let Some(next) = words.get(i + 1) {
                        if next.starts_with('#') {
                            continue;
                        }
                    }
                    print = true;
                }
            }
        }
    }

    match (on, off, print) {
        (true, true, _) => ConsoleNeed::Conflict,
        (false, true, _) => ConsoleNeed::Off,
        (true, false, _) => ConsoleNeed::On,
        (false, false, true) => ConsoleNeed::Heuristic,
        (false, false, false) => ConsoleNeed::None,
    }
}

fn is_rem(statement: &str) -> bool {
    let lower = statement.to_ascii_lowercase();
    if lower == "rem" {
        return true;
    }
    lower.starts_with("rem ")
        || lower.starts_with("rem\t")
        || lower.starts_with("rem'")
        || lower.starts_with("rem:")
}

fn strip_strings_and_line_comment(line: &str) -> String {
    let mut out = String::with_capacity(line.len());
    let mut in_string = false;
    let mut chars = line.chars().peekable();
    while let Some(c) = chars.next() {
        if in_string {
            if c == '"' {
                if chars.peek() == Some(&'"') {
                    chars.next();
                } else {
                    in_string = false;
                }
            }
            out.push(' ');
            continue;
        }
        if c == '\'' {
            break;
        }
        if c == '"' {
            in_string = true;
            out.push(' ');
            continue;
        }
        out.push(c);
    }
    out
}

fn words(s: &str) -> Vec<String> {
    let mut out = Vec::new();
    let mut cur = String::new();
    for c in s.chars() {
        if c.is_ascii_alphanumeric() || c == '_' || c == '$' || c == '#' || c == '.' {
            cur.push(c);
        } else if !cur.is_empty() {
            out.push(cur.clone());
            cur.clear();
        }
    }
    if !cur.is_empty() {
        out.push(cur);
    }
    out
}

#[cfg(test)]
mod tests {
    use super::{scan_text, ConsoleNeed};

    #[test]
    fn graphic_print_is_not_console() {
        assert_eq!(scan_text("GRAPHIC PRINT s;\n"), ConsoleNeed::None);
    }

    #[test]
    fn txt_print_is_not_console() {
        assert_eq!(scan_text("TXT PRINT s;\n"), ConsoleNeed::None);
    }

    #[test]
    fn plain_print_needs_console() {
        assert_eq!(scan_text("PRINT \"hello\"\n"), ConsoleNeed::Heuristic);
    }

    #[test]
    fn print_after_then_needs_console() {
        assert_eq!(
            scan_text("IF x THEN PRINT \"hello\"\n"),
            ConsoleNeed::Heuristic
        );
    }

    #[test]
    fn print_to_file_does_not_need_console() {
        assert_eq!(scan_text("PRINT #f, FORMAT$(gHiScore)\n"), ConsoleNeed::None);
    }

    #[test]
    fn explicit_off_wins_over_graphic_print() {
        assert_eq!(
            scan_text("#CONSOLE OFF\nGRAPHIC PRINT s;\n"),
            ConsoleNeed::Off
        );
    }

    #[test]
    fn explicit_on_wins() {
        assert_eq!(scan_text("#CONSOLE ON\nPRINT \"hello\"\n"), ConsoleNeed::On);
    }
}
