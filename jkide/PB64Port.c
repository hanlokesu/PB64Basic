/*
 * PB64Port.exe - compiler wrapper for JK-IDE / PB64Basic
 *
 * Purpose: keep JK-IDE and its addon untouched.  Only Pb64Exe in JKIDE.ini
 * points to this exe instead of PB64Basic.exe.  On every "build" call it
 * ports the source with pbabi64 (the POST step), then calls the real
 * PB64Basic.exe with the ported file.  Inputs that are already ported
 * (*.pb64.bas) are passed straight through, so this is safe even when the
 * addon has already done the port step (Pb64PortEnabled=1).
 *
 * Build (clang, no runtime deps):
 *   clang -O2 -o PB64Port.exe PB64Port.c
 *
 * Optional PB64Port.ini next to the exe:
 *   [port]
 *   Compiler=PB64Basic.exe
 *   PortTool=tools\pbabi64.exe
 */

#define _CRT_SECURE_NO_WARNINGS
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define MAXBUF 32768

static void dir_of(const char *path, char *out, size_t n)
{
    const char *p = strrchr(path, '\\');
    const char *q = strrchr(path, '/');
    size_t len;
    if (q > p) p = q;
    if (!p) { strncpy(out, ".", n - 1); out[n - 1] = 0; return; }
    len = (size_t)(p - path) + 1;
    if (len >= n) len = n - 1;
    memcpy(out, path, len);
    out[len] = 0;
}

static int file_exists(const char *path)
{
    DWORD a = GetFileAttributesA(path);
    return a != INVALID_FILE_ATTRIBUTES && !(a & FILE_ATTRIBUTE_DIRECTORY);
}

static void ensure_dir(const char *path)
{
    char tmp[MAX_PATH];
    char *p;
    strncpy(tmp, path, MAX_PATH - 1);
    tmp[MAX_PATH - 1] = 0;
    for (p = tmp + 3; *p; p++) {
        if (*p == '\\') {
            *p = 0;
            CreateDirectoryA(tmp, NULL);
            *p = '\\';
        }
    }
    CreateDirectoryA(tmp, NULL);
}

static void append_quoted(char *buf, size_t cap, const char *s)
{
    size_t len = strlen(buf);
    if (len + 2 >= cap) return;
    buf[len++] = '"';
    buf[len] = 0;
    while (*s && len + 3 < cap) {
        if (*s == '"') buf[len++] = '\\';
        buf[len++] = *s++;
        buf[len] = 0;
    }
    if (len + 2 < cap) { buf[len++] = '"'; buf[len] = 0; }
}

static int run_child(const char *exe, const char *cmdline, const char *cwd)
{
    STARTUPINFOA si;
    PROCESS_INFORMATION pi;
    char *cmd;
    BOOL ok;
    DWORD ec = 1;

    ZeroMemory(&si, sizeof(si));
    si.cb = sizeof(si);
    ZeroMemory(&pi, sizeof(pi));

    cmd = (char *)malloc(strlen(cmdline) + 1);
    if (!cmd) return -1;
    strcpy(cmd, cmdline);

    ok = CreateProcessA(exe, cmd, NULL, NULL, TRUE, 0, NULL, cwd, &si, &pi);
    free(cmd);
    if (!ok) {
        fprintf(stderr, "[PORT] CreateProcess failed (%lu): %s\n",
                (unsigned long)GetLastError(), cmdline);
        return -1;
    }
    WaitForSingleObject(pi.hProcess, INFINITE);
    GetExitCodeProcess(pi.hProcess, &ec);
    CloseHandle(pi.hProcess);
    CloseHandle(pi.hThread);
    return (int)ec;
}

static int contains_pb64(const char *s)
{
    char low[MAX_PATH];
    size_t i, n;
    strncpy(low, s, MAX_PATH - 1);
    low[MAX_PATH - 1] = 0;
    n = strlen(low);
    for (i = 0; i < n; i++) low[i] = (char)tolower((unsigned char)low[i]);
    return strstr(low, ".pb64.") != NULL;
}

static void stem_and_ext(const char *src, char *stem, size_t sn, char *ext, size_t en)
{
    const char *base = strrchr(src, '\\');
    const char *dot;
    if (!base) base = src; else base++;
    dot = strrchr(base, '.');
    if (dot && dot != base) {
        size_t sl = (size_t)(dot - base);
        if (sl >= sn) sl = sn - 1;
        memcpy(stem, base, sl);
        stem[sl] = 0;
        strncpy(ext, dot, en - 1);
        ext[en - 1] = 0;
    } else {
        strncpy(stem, base, sn - 1);
        stem[sn - 1] = 0;
        strncpy(ext, ".bas", en - 1);
        ext[en - 1] = 0;
    }
}

int main(int argc, char **argv)
{
    char self[MAX_PATH], dir[MAX_PATH];
    char compiler[MAX_PATH], porttool[MAX_PATH], ini[MAX_PATH];
    char cfg[MAX_PATH];
    char cmd[MAXBUF];
    char stem[260], ext[32], outdir[MAX_PATH], ported[MAX_PATH], pcmd[MAXBUF];
    const char *src;
    int i, prc;

    GetModuleFileNameA(NULL, self, MAX_PATH);
    dir_of(self, dir, sizeof(dir));

    snprintf(ini, sizeof(ini), "%s\\PB64Port.ini", dir);

    snprintf(cfg, sizeof(cfg), "%s\\PB64Basic.exe", dir);
    GetPrivateProfileStringA("port", "Compiler", cfg, compiler, sizeof(compiler), ini);
    if (strchr(compiler, ':')) {
        /* absolute */
    } else {
        char tmp[MAX_PATH];
        snprintf(tmp, sizeof(tmp), "%s\\%s", dir, compiler);
        strncpy(compiler, tmp, sizeof(compiler) - 1);
        compiler[sizeof(compiler) - 1] = 0;
    }

    snprintf(cfg, sizeof(cfg), "%s\\tools\\pbabi64.exe", dir);
    GetPrivateProfileStringA("port", "PortTool", cfg, porttool, sizeof(porttool), ini);
    if (strchr(porttool, ':')) {
        /* absolute */
    } else {
        char tmp[MAX_PATH];
        snprintf(tmp, sizeof(tmp), "%s\\%s", dir, porttool);
        strncpy(porttool, tmp, sizeof(porttool) - 1);
        porttool[sizeof(porttool) - 1] = 0;
    }

    /* Not a build call: behave like the compiler itself. */
    if (argc < 3 || _stricmp(argv[1], "build") != 0) {
        cmd[0] = 0;
        append_quoted(cmd, sizeof(cmd), compiler);
        for (i = 1; i < argc; i++) {
            strncat(cmd, " ", sizeof(cmd) - strlen(cmd) - 1);
            append_quoted(cmd, sizeof(cmd), argv[i]);
        }
        return run_child(compiler, cmd, dir);
    }

    src = argv[2];

    /* Already ported by the addon: pass through unchanged. */
    if (contains_pb64(src)) {
        cmd[0] = 0;
        append_quoted(cmd, sizeof(cmd), compiler);
        for (i = 1; i < argc; i++) {
            strncat(cmd, " ", sizeof(cmd) - strlen(cmd) - 1);
            append_quoted(cmd, sizeof(cmd), argv[i]);
        }
        return run_child(compiler, cmd, dir);
    }

    stem_and_ext(src, stem, sizeof(stem), ext, sizeof(ext));
    {
        const char *tmp = getenv("TEMP");
        if (!tmp || !*tmp) tmp = ".";
        snprintf(outdir, sizeof(outdir), "%s\\pb64_port\\%s", tmp, stem);
    }
    ensure_dir(outdir);

    snprintf(pcmd, sizeof(pcmd), "\"%s\" port \"%s\" --out-dir \"%s\"",
             porttool, src, outdir);
    fprintf(stderr, "[PORT] %s\n", pcmd);
    prc = run_child(porttool, pcmd, dir);

    snprintf(ported, sizeof(ported), "%s\\%s.pb64%s", outdir, stem, ext);
    if (prc == 0 && file_exists(ported)) {
        fprintf(stderr, "[PORT] ported source: %s\n", ported);
        argv[2] = ported;
    } else {
        fprintf(stderr, "[PORT] port failed or output missing (exit=%d); compiling original source.\n", prc);
    }

    cmd[0] = 0;
    append_quoted(cmd, sizeof(cmd), compiler);
    for (i = 1; i < argc; i++) {
        strncat(cmd, " ", sizeof(cmd) - strlen(cmd) - 1);
        append_quoted(cmd, sizeof(cmd), argv[i]);
    }
    return run_child(compiler, cmd, dir);
}
