using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

internal static class JK_Restore
{
    private const uint WM_COMMAND = 0x0111;
    private const uint WM_CLOSE = 0x0010;
    private const uint WM_COPYDATA = 0x004A;
    private const uint BM_CLICK = 0x00F5;

    [StructLayout(LayoutKind.Sequential)]
    private struct COPYDATASTRUCT
    {
        public IntPtr dwData;
        public int cbData;
        public IntPtr lpData;
    }

    private delegate bool EnumProc(IntPtr hWnd, IntPtr lParam);

    [DllImport("user32.dll")]
    private static extern bool EnumWindows(EnumProc cb, IntPtr lParam);
    [DllImport("user32.dll")]
    private static extern bool EnumChildWindows(IntPtr parent, EnumProc cb, IntPtr lParam);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern int GetClassName(IntPtr hWnd, StringBuilder text, int count);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern int GetWindowText(IntPtr hWnd, StringBuilder text, int count);
    [DllImport("user32.dll")]
    private static extern int GetWindowThreadProcessId(IntPtr hWnd, out int pid);
    [DllImport("user32.dll")]
    private static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll")]
    private static extern IntPtr GetDlgItem(IntPtr hDlg, int id);
    [DllImport("user32.dll")]
    private static extern IntPtr SendMessage(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")]
    private static extern bool PostMessage(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")]
    private static extern bool SetForegroundWindow(IntPtr hWnd);

    private static int s_pid;
    private static IntPtr s_main;

    private static string ClassOf(IntPtr h)
    {
        var sb = new StringBuilder(128);
        GetClassName(h, sb, sb.Capacity);
        return sb.ToString();
    }

    private static string TextOf(IntPtr h)
    {
        var sb = new StringBuilder(512);
        GetWindowText(h, sb, sb.Capacity);
        return sb.ToString();
    }

    private static string DialogBody(IntPtr h)
    {
        var sb = new StringBuilder();
        EnumChildWindows(h, delegate(IntPtr c, IntPtr l)
        {
            if (ClassOf(c) == "Static")
            {
                string t = TextOf(c);
                if (t.Length > 0)
                    sb.AppendLine(t);
            }
            return true;
        }, IntPtr.Zero);
        return sb.ToString();
    }

    private static bool BelongsToTarget(IntPtr h)
    {
        int pid;
        GetWindowThreadProcessId(h, out pid);
        return pid == s_pid;
    }

    private static void ClickButton(IntPtr dialog, int id)
    {
        IntPtr button = GetDlgItem(dialog, id);
        if (button != IntPtr.Zero)
        {
            SetForegroundWindow(dialog);
            SendMessage(button, BM_CLICK, IntPtr.Zero, IntPtr.Zero);
        }
    }

    private static void CloseDialogs()
    {
        EnumWindows(delegate(IntPtr h, IntPtr l)
        {
            if (!BelongsToTarget(h) || ClassOf(h) != "#32770")
                return true;

            string title = TextOf(h);
            if (title == "Error")
            {
                // JK-IDE 2.5 raises Error #53 after SETFOLDE on exit.  OK
                // repeats the same dialog forever, so Cancel is the only way
                // to let the process close; the session was already saved.
                if (DialogBody(h).IndexOf("Error #53", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    ClickButton(h, 2); // IDCANCEL
                }
                else
                {
                    SendMessage(h, WM_COMMAND, new IntPtr(1), IntPtr.Zero);
                    ClickButton(h, 1); // IDOK
                }
            }
            else if (title == "About")
            {
                PostMessage(h, WM_CLOSE, IntPtr.Zero, IntPtr.Zero);
            }
            else if (title.IndexOf("File modified", StringComparison.OrdinalIgnoreCase) >= 0)
            {
                IntPtr no = GetDlgItem(h, 7);
                if (no == IntPtr.Zero)
                    no = GetDlgItem(h, 2);
                if (no != IntPtr.Zero)
                {
                    SetForegroundWindow(h);
                    SendMessage(no, BM_CLICK, IntPtr.Zero, IntPtr.Zero);
                }
            }
            return true;
        }, IntPtr.Zero);
    }

    private static bool AlreadyOpen(string path)
    {
        string name = Path.GetFileName(path);
        bool found = false;
        EnumChildWindows(s_main, delegate(IntPtr h, IntPtr l)
        {
            if (ClassOf(h).IndexOf("Scintilla", StringComparison.OrdinalIgnoreCase) < 0)
                return true;
            string t = TextOf(h);
            if (t.Length > 0 && t.IndexOf(name, StringComparison.OrdinalIgnoreCase) >= 0)
            {
                found = true;
                return false;
            }
            return true;
        }, IntPtr.Zero);
        return found;
    }

    private static void OpenOne(string path)
    {
        IntPtr text = Marshal.StringToHGlobalAnsi(path);
        var cds = new COPYDATASTRUCT();
        try
        {
            cds.dwData = new IntPtr(101);
            cds.cbData = Encoding.Default.GetByteCount(path) + 1;
            cds.lpData = text;
            IntPtr cdsPtr = Marshal.AllocHGlobal(Marshal.SizeOf(cds));
            try
            {
                Marshal.StructureToPtr(cds, cdsPtr, false);
                // SendMessage blocks while JK-IDE shows "File modified externally".
                // Put it on a worker thread so this thread can answer the dialog.
                Thread sender = new Thread(delegate()
                {
                    SendMessage(s_main, WM_COPYDATA, s_main, cdsPtr);
                });
                sender.IsBackground = true;
                sender.Start();
                for (int i = 0; i < 30 && sender.IsAlive; i++)
                {
                    Thread.Sleep(100);
                    CloseDialogs();
                }
                sender.Join(3000);
            }
            finally
            {
                Marshal.FreeHGlobal(cdsPtr);
            }
        }
        finally
        {
            Marshal.FreeHGlobal(text);
        }
    }

    private static void SanitizeIni()
    {
        string path = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "JK-IDE.ini");
        if (!File.Exists(path))
            return;

        string text = File.ReadAllText(path, Encoding.Default);
        string[] lines = text.Replace("\r\n", "\n").Replace('\r', '\n').Split('\n');
        string baseDir = AppDomain.CurrentDomain.BaseDirectory.TrimEnd('\\');
        var outLines = new List<string>(lines.Length);

        foreach (string raw in lines)
        {
            string line = raw;
            string trimmed = line.Trim();
            int eq = trimmed.IndexOf('=');
            if (eq > 0)
            {
                string key = trimmed.Substring(0, eq).Trim();
                string value = trimmed.Substring(eq + 1).Trim();
                switch (key)
                {
                    case "LastError":
                        line = "LastError=0";
                        break;
                    case "Recovery":
                        line = "Recovery=1";
                        break;
                    case "Sync":
                        line = "Sync=0";
                        break;
                    case "XOffset":
                    case "YOffset":
                        line = key + "=0";
                        break;
                    case "LastFolder":
                        if (!Directory.Exists(value))
                            line = "LastFolder=" + baseDir;
                        break;
                }
            }
            outLines.Add(line);
        }

        File.WriteAllText(path, string.Join("\r\n", outLines), Encoding.Default);
    }

    private static void WaitForExitAndSanitize()
    {
        try
        {
            Process process = Process.GetProcessById(s_pid);
            while (!process.HasExited)
            {
                // JK-IDE raises Error #53 after SETFOLDE on exit.  Keep
                // answering it while the main window is closing.
                CloseDialogs();
                Thread.Sleep(200);
            }
        }
        catch
        {
            // The IDE may have exited before the helper started.
        }
        SanitizeIni();
    }

    private static int Main(string[] args)
    {
        if (args.Length < 3)
            return 2;
        if (!int.TryParse(args[0], out s_pid))
            return 3;
        long handle;
        if (!long.TryParse(args[1], out handle))
            return 4;
        s_main = new IntPtr(handle);
        string session = args[2];

        // Fix values left by a previous JK-IDE exit before they can trigger
        // the startup Error #70 on the next launch.
        SanitizeIni();

        // Wait for the main window and clear the startup error dialogs.
        for (int i = 0; i < 100; i++)
        {
            CloseDialogs();
            if (s_main != IntPtr.Zero && IsWindowVisible(s_main))
                break;
            Thread.Sleep(100);
        }

        if (File.Exists(session))
        {
            foreach (string raw in File.ReadAllLines(session))
            {
                string path = raw.Trim();
                if (path.Length == 0 || !File.Exists(path))
                    continue;
                if (AlreadyOpen(path))
                    continue;
                OpenOne(path);
            }
            CloseDialogs();
        }

        // Stay alive while JK-IDE runs.  On exit JK-IDE writes garbage into
        // LastError / Recovery / Sync; rewrite them before the next start.
        WaitForExitAndSanitize();
        return 0;
    }
}
