Add-Type -Namespace W -Name U8 -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h,int c); [DllImport("user32.dll")] public static extern bool IsIconic(System.IntPtr h); [DllImport("user32.dll")] public static extern bool SetWindowPos(System.IntPtr h,System.IntPtr a,int x,int y,int w,int t,uint f);'
$h=(Get-Process RobloxStudioBeta | ? MainWindowTitle -like "*XemMau$($env:CUA).rbxlx*").MainWindowHandle
if([W.U8]::IsIconic($h)){[void][W.U8]::ShowWindow($h,4); [void][W.U8]::SetWindowPos($h,[IntPtr]1,0,0,0,0,0x13); Start-Sleep 1; 'da khoi phuc'}
