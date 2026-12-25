// Mở tiến trình trên 1 desktop Windows ẩn riêng (không phải desktop người dùng đang nhìn):
// cửa sổ của nó không bao giờ hiện lên, không giật focus khỏi game / ứng dụng người dùng đang dùng.
using System;
using System.Runtime.InteropServices;

namespace HbttDesk
{
    public static class Hidden
    {
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        struct STARTUPINFO
        {
            public int cb; public string lpReserved; public string lpDesktop; public string lpTitle;
            public int dwX, dwY, dwXSize, dwYSize, dwXCountChars, dwYCountChars, dwFillAttribute, dwFlags;
            public short wShowWindow, cbReserved2; public IntPtr lpReserved2, hStdInput, hStdOutput, hStdError;
        }

        [StructLayout(LayoutKind.Sequential)]
        struct PROCESS_INFORMATION { public IntPtr hProcess, hThread; public int dwProcessId, dwThreadId; }

        [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        static extern IntPtr CreateDesktop(string name, IntPtr device, IntPtr devmode, int flags, uint access, IntPtr sa);

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        static extern bool CreateProcess(string app, string cmd, IntPtr pa, IntPtr ta, bool inherit, uint flags,
            IntPtr env, string dir, ref STARTUPINFO si, out PROCESS_INFORMATION pi);

        [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
        [DllImport("kernel32.dll")] static extern bool SetProcessWorkingSetSize(IntPtr h, IntPtr min, IntPtr max);

        // bảo tiến trình đang ngồi không nhả RAM (Windows tự nạp lại khi cần)
        public static void Trim(int pid)
        {
            try { using (var p = System.Diagnostics.Process.GetProcessById(pid)) SetProcessWorkingSetSize(p.Handle, (IntPtr)(-1), (IntPtr)(-1)); } catch { }
        }

        static IntPtr desk = IntPtr.Zero; static string deskIs = null; // giữ handle suốt đời tiến trình PowerShell (đóng hết handle thì desktop bị huỷ)

        // trả PID; ném lỗi nếu không mở được
        public static int Start(string exe, string args, string deskName)
        {
            if (deskIs != deskName) // chay lai trong cung 1 cua so PowerShell voi ten khac thi phai tao desktop moi
            {
                deskIs = deskName;
                desk = CreateDesktop(deskName, IntPtr.Zero, IntPtr.Zero, 0, 0x10000000 /* GENERIC_ALL */, IntPtr.Zero);
                if (desk == IntPtr.Zero) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
            }
            var si = new STARTUPINFO();
            si.cb = Marshal.SizeOf(typeof(STARTUPINFO));
            si.lpDesktop = "WinSta0\\" + deskName;
            PROCESS_INFORMATION pi;
            string cmd = "\"" + exe + "\" " + args;
            if (!CreateProcess(null, cmd, IntPtr.Zero, IntPtr.Zero, false, 0, IntPtr.Zero, null, ref si, out pi))
                throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
            CloseHandle(pi.hThread);
            CloseHandle(pi.hProcess);
            return pi.dwProcessId;
        }
    }
}
