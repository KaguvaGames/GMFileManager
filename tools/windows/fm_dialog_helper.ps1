# Presses the keys in the autotest's real file dialogs (GMFM_DIALOG_TEST=1), so they can be checked without a human.
# The game writes what to do in %TEMP%\gmfm_dialog_cmd.txt before it opens each dialog ("ENTER", "ESC" or
# "TYPE <text>"); every dialog the autotest opens has a title starting with "GMFM test".
# It must run in the logged-in desktop session (fm_run.ps1 -DialogTest starts it).
param([string]$Log = "$env:TEMP\gmfm_dialog_helper.log", [int]$Seconds = 240)
Add-Type -AssemblyName System.Windows.Forms
Add-Type @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class FmWin {
    public delegate bool EnumProc(IntPtr h, IntPtr p);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc f, IntPtr p);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
    public static List<KeyValuePair<IntPtr, string>> Find(string prefix) {
        var r = new List<KeyValuePair<IntPtr, string>>();
        EnumWindows((h, p) => {
            if (!IsWindowVisible(h)) return true;
            var sb = new StringBuilder(256);
            GetWindowText(h, sb, 256);
            var t = sb.ToString();
            if (t.StartsWith(prefix)) r.Add(new KeyValuePair<IntPtr, string>(h, t));
            return true;
        }, IntPtr.Zero);
        return r;
    }
}
"@
function Write-HelperLog([string]$line) { Add-Content -Path $Log -Value ("dialog helper: " + $line) }
Set-Content -Path $Log -Value "dialog helper: started"
$cmdFile = Join-Path ([IO.Path]::GetTempPath()) 'gmfm_dialog_cmd.txt'
$done = @{}
$t0 = Get-Date
while (((Get-Date) - $t0).TotalSeconds -lt $Seconds) {
    Start-Sleep -Milliseconds 400
    foreach ($w in [FmWin]::Find('GMFM test')) {
        $key = $w.Key.ToInt64()
        if ($done.ContainsKey($key)) { continue }
        $done[$key] = $true
        Start-Sleep -Milliseconds 1500   # let the dialog finish building its controls
        $cmd = if (Test-Path $cmdFile) { (Get-Content $cmdFile -Raw).Trim() } else { 'ESC' }
        [FmWin]::SetForegroundWindow($w.Key) | Out-Null
        Start-Sleep -Milliseconds 300
        if ($cmd -eq 'ESC') { [System.Windows.Forms.SendKeys]::SendWait('{ESC}') }
        elseif ($cmd.StartsWith('TYPE ')) {
            [System.Windows.Forms.SendKeys]::SendWait('%n')   # Alt+N: the file name box
            Start-Sleep -Milliseconds 200
            [System.Windows.Forms.SendKeys]::SendWait($cmd.Substring(5))
            Start-Sleep -Milliseconds 200
            [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
        }
        else { [System.Windows.Forms.SendKeys]::SendWait('{ENTER}') }
        Write-HelperLog "$($w.Value): $cmd"
        # a folder picker may need a second Enter (the first can open the folder in the list)
        Start-Sleep -Milliseconds 1200
        if ([FmWin]::IsWindow($w.Key) -and [FmWin]::IsWindowVisible($w.Key) -and $cmd -ne 'ESC') {
            [FmWin]::SetForegroundWindow($w.Key) | Out-Null
            [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
            Write-HelperLog "$($w.Value): second ENTER"
        }
    }
}
