using System;
using System.Collections.Generic;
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

    private static bool BelongsToTarget(IntPtr h)
    {
        int pid;
        GetWindowThreadProcessId(h, out pid);
        return pid == s_pid;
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
                SendMessage(h, WM_COMMAND, new IntPtr(1), IntPtr.Zero);
                IntPtr ok = GetDlgItem(h, 1);
                if (ok != IntPtr.Zero)
                {
                    SetForegroundWindow(h);
                    SendMessage(ok, BM_CLICK, IntPtr.Zero, IntPtr.Zero);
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

        // Wait for the main window and clear the startup error dialogs.
        for (int i = 0; i < 100; i++)
        {
            CloseDialogs();
            if (s_main != IntPtr.Zero && IsWindowVisible(s_main))
                break;
            Thread.Sleep(100);
        }
        if (!File.Exists(session))
            return 0;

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
        return 0;
    }
}
