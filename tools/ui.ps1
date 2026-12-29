# Desktop helpers for the Studio window. Kept in the workspace as reproducible tooling.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class SquishyWin32 {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int cmd);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
    [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
    [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags, int dx, int dy, uint data, UIntPtr extra);
    [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    [DllImport("user32.dll")] public static extern void SendMessage(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
}
'@

$script:StudioProcessName = 'RobloxStudioBeta'

function Get-StudioHandle {
    $p = Get-Process -Name $script:StudioProcessName -ErrorAction Stop | Sort-Object StartTime -Descending | Select-Object -First 1
    if ($p.MainWindowHandle -eq [IntPtr]::Zero) { throw 'Studio has no main window' }
    return $p.MainWindowHandle
}

function Set-StudioForeground {
    param([switch]$Maximize)
    $h = Get-StudioHandle
    if ($Maximize) { [SquishyWin32]::ShowWindow($h, 3) | Out-Null }
    elseif ([SquishyWin32]::IsIconic($h)) { [SquishyWin32]::ShowWindow($h, 9) | Out-Null }
    Start-Sleep -Milliseconds 350
    $targetPid = [uint32]0
    [SquishyWin32]::GetWindowThreadProcessId($h, [ref]$targetPid) | Out-Null
    $cur = [SquishyWin32]::GetCurrentThreadId()
    [SquishyWin32]::AttachThreadInput($cur, $targetPid, $true) | Out-Null
    [SquishyWin32]::BringWindowToTop($h) | Out-Null
    [SquishyWin32]::SetForegroundWindow($h) | Out-Null
    [SquishyWin32]::AttachThreadInput($cur, $targetPid, $false) | Out-Null
    Start-Sleep -Milliseconds 500
    return $h
}

function Get-StudioRect {
    $h = Get-StudioHandle
    $r = New-Object SquishyWin32+RECT
    if (-not [SquishyWin32]::GetWindowRect($h, [ref]$r)) { throw 'Could not read Studio window rect' }
    return [pscustomobject]@{ Left = $r.Left; Top = $r.Top; Right = $r.Right; Bottom = $r.Bottom; Width = $r.Right - $r.Left; Height = $r.Bottom - $r.Top }
}

function Save-StudioShot {
    param([Parameter(Mandatory)][string]$Path)
    $r = Get-StudioRect
    $bmp = New-Object Drawing.Bitmap $r.Width, $r.Height
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($r.Left, $r.Top, 0, 0, [Drawing.Size]::new($r.Width, $r.Height))
    New-Item -ItemType Directory -Force -Path (Split-Path $Path) | Out-Null
    $bmp.Save($Path, [Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
    return $Path
}

function Save-DesktopShot {
    param([Parameter(Mandatory)][string]$Path)
    $b = [Windows.Forms.Screen]::PrimaryScreen.Bounds
    $bmp = New-Object Drawing.Bitmap $b.Width, $b.Height
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
    New-Item -ItemType Directory -Force -Path (Split-Path $Path) | Out-Null
    $bmp.Save($Path, [Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
    return $Path
}

function Send-MouseClick {
    param([int]$X, [int]$Y, [ValidateSet('left', 'right', 'middle')][string]$Button = 'left', [int]$Count = 1, [int]$HoldMs = 45)
    [SquishyWin32]::SetCursorPos($X, $Y) | Out-Null
    Start-Sleep -Milliseconds 80
    $down = @{ left = 0x0002; right = 0x0008; middle = 0x0020 }[$Button]
    $up = @{ left = 0x0004; right = 0x0010; middle = 0x0040 }[$Button]
    for ($i = 0; $i -lt $Count; $i++) {
        [SquishyWin32]::mouse_event($down, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds $HoldMs
        [SquishyWin32]::mouse_event($up, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 90
    }
}

function Send-StudioClick {
    param([int]$X, [int]$Y, [ValidateSet('left', 'right', 'middle')][string]$Button = 'left', [int]$Count = 1, [int]$HoldMs = 45)
    $r = Get-StudioRect
    Send-MouseClick -X ($r.Left + $X) -Y ($r.Top + $Y) -Button $Button -Count $Count -HoldMs $HoldMs
}

function Send-KeyDown {
    param([Parameter(Mandatory)][byte]$Vk)
    [SquishyWin32]::keybd_event($Vk, 0, 0, [UIntPtr]::Zero)
}

function Send-KeyUp {
    param([Parameter(Mandatory)][byte]$Vk)
    [SquishyWin32]::keybd_event($Vk, 0, 2, [UIntPtr]::Zero)
}

function Send-Key {
    param([Parameter(Mandatory)][byte]$Vk, [byte[]]$Modifiers = @(), [int]$HoldMs = 60)
    foreach ($m in $Modifiers) { Send-KeyDown $m; Start-Sleep -Milliseconds 35 }
    Send-KeyDown $Vk
    Start-Sleep -Milliseconds $HoldMs
    Send-KeyUp $Vk
    foreach ($m in $Modifiers) { Send-KeyUp $m; Start-Sleep -Milliseconds 25 }
}

function Send-TextPaste {
    param([Parameter(Mandatory)][string]$Text)
    Set-Clipboard -Value $Text
    Start-Sleep -Milliseconds 150
    Send-Key -Vk 0x56 -Modifiers @(0x11) -HoldMs 90
    Start-Sleep -Milliseconds 180
}

function Send-MouseDrag {
    param([int]$FromX, [int]$FromY, [int]$ToX, [int]$ToY, [ValidateSet('left', 'right', 'middle')][string]$Button = 'left', [int]$Steps = 25, [int]$StepMs = 20)
    $down = @{ left = 0x0002; right = 0x0008; middle = 0x0020 }[$Button]
    $up = @{ left = 0x0004; right = 0x0010; middle = 0x0040 }[$Button]
    [SquishyWin32]::SetCursorPos($FromX, $FromY) | Out-Null
    Start-Sleep -Milliseconds 120
    [SquishyWin32]::mouse_event($down, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 100
    for ($i = 1; $i -le $Steps; $i++) {
        $x = [int]($FromX + ($ToX - $FromX) * $i / $Steps)
        $y = [int]($FromY + ($ToY - $FromY) * $i / $Steps)
        [SquishyWin32]::SetCursorPos($x, $y) | Out-Null
        Start-Sleep -Milliseconds $StepMs
    }
    [SquishyWin32]::mouse_event($up, 0, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 100
}

function Send-MouseWheel {
    param([int]$X, [int]$Y, [int]$Delta, [int]$Repeat = 1)
    [SquishyWin32]::SetCursorPos($X, $Y) | Out-Null
    Start-Sleep -Milliseconds 80
    $unsigned = [BitConverter]::ToUInt32([BitConverter]::GetBytes([int]$Delta), 0)
    for ($i = 0; $i -lt $Repeat; $i++) {
        [SquishyWin32]::mouse_event(0x0800, 0, 0, $unsigned, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 120
    }
}
