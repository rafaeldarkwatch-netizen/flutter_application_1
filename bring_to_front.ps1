# Activate Flutter window
Add-Type @"
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;

public class WindowHelper {
    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    public const int SW_SHOW = 5;
}
"@

$proc = Get-Process -Name "flutter_application_1" -ErrorAction SilentlyContinue
if ($proc) {
    [WindowHelper]::ShowWindow($proc.MainWindowHandle, [WindowHelper]::SW_SHOW)
    [WindowHelper]::SetForegroundWindow($proc.MainWindowHandle)
    Write-Host "Window activated"
}
