# The released desktop app updates itself on Windows: Kind (exe, msi), From, To.
# It finds and downloads the update by itself; Quit in the tray's own menu,
# opened with the message Windows sends for a right click, installs it.
param([string]$Kind, [string]$From, [string]$To)
$ErrorActionPreference = 'Stop'
$logs = "$env:LOCALAPPDATA\NeoPBX\logs"
$dir = if ($Kind -eq 'exe') { "$env:LOCALAPPDATA\Programs\NeoPBX" } else { "$env:ProgramFiles\NeoPBX" }
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Win {
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string title);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr w, System.Text.StringBuilder t, int n);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr w, out uint pid);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr w, uint m, IntPtr wp, IntPtr lp);
}
'@
function Lines { if (Test-Path $logs) { Get-ChildItem $logs -File | Sort-Object Name | ForEach-Object { $s = [IO.File]::Open($_.FullName, 'Open', 'Read', 'ReadWrite,Delete'); $r = New-Object IO.StreamReader $s; $r.ReadToEnd() -split "`n"; $r.Close() } } }
function Logged([string[]]$words) { @(Lines | Where-Object { $l = $_; -not ($words | Where-Object { -not $l.Contains($_) }) }) }
function Fail($t) {
  Write-Host "FAIL $t"; Write-Host '--- the log'; Lines | Select-Object -Last 40 | Write-Host
  if (Test-Path "$env:LOCALAPPDATA\NeoPBX\update-result") { Get-Content "$env:LOCALAPPDATA\NeoPBX\update-result" | Write-Host }
  exit 1
}
function Wait($what, $seconds, [scriptblock]$done, $every = 1) {
  $end = (Get-Date).AddSeconds($seconds)
  while ((Get-Date) -lt $end) { $r = & $done; if ($r) { return $r }; Start-Sleep $every }
  Fail "$what (waited $seconds s)"
}
function Package($v) {
  $base = "https://github.com/neo-stk/neopbx/releases/download/desktop-v$v"
  $f = (Invoke-RestMethod "$base/manifest.json").files | Where-Object { $_.name.EndsWith(".$Kind") }
  [pscustomobject]@{ url = "$base/$($f.name)"; name = $f.name; size = $f.size_bytes; sha = $f.sha256 }
}
function Sha($f) { (Get-FileHash $f -Algorithm SHA256).Hash.ToLower() }
function Installed { @(Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like 'NeoPBX*' } | ForEach-Object { $_.DisplayVersion }) -join ',' }
function App { @(Get-Process neopbx -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$dir\*" }) }
function QuitInTray {
  $ids = @(App | ForEach-Object { $_.Id }); $seen = @(); $found = [IntPtr]::Zero
  $end = (Get-Date).AddSeconds(30)
  while ($found -eq [IntPtr]::Zero -and (Get-Date) -lt $end) {
    $seen = @(); $w = [IntPtr]::Zero
    while (($w = [Win]::FindWindowEx([IntPtr]::Zero, $w, 'FLUTTER_RUNNER_WIN32_WINDOW', [NullString]::Value)) -ne [IntPtr]::Zero) {
      $o = [uint32]0; [void][Win]::GetWindowThreadProcessId($w, [ref]$o)
      $t = New-Object Text.StringBuilder 256; [void][Win]::GetWindowText($w, $t, 256)
      $seen += "$o '$t'"
      if ($ids -contains [int]$o -and "$t" -eq 'NeoPBX') { $found = $w }
    }
    if ($found -eq [IntPtr]::Zero) { Start-Sleep 1 }
  }
  Write-Host "     processes $($ids -join ', '); windows: $($seen -join ', ')"
  if ($found -eq [IntPtr]::Zero) { Fail 'the app has no main window' }
  $w = $found
  [void][Win]::PostMessage($w, 0x8000 + 0x4F, [IntPtr]0x00640064, [IntPtr]0x7B)  # the icon's WM_CONTEXTMENU
  Start-Sleep 2
  foreach ($k in 0x26, 0x0D) { [void][Win]::PostMessage($w, 0x100, [IntPtr]$k, [IntPtr]1); Start-Sleep -Milliseconds 500 }  # Up: the last row, Quit; Enter
}
$old = Package $From; $new = Package $To
$setup = "$env:RUNNER_TEMP\$($old.name)"
Invoke-WebRequest $old.url -OutFile $setup
if ((Sha $setup) -ne $old.sha) { Fail 'the package is not what the manifest says' }
$c = if ($Kind -eq 'exe') { (Start-Process $setup '/S' -Wait -PassThru).ExitCode } else { (Start-Process msiexec "/i `"$setup`" /qn" -Wait -PassThru).ExitCode }
if ($c -ne 0) { Fail "the install of $From ended with $c" }
if (-not (Installed).StartsWith($From)) { Fail "Apps lists $(Installed)" }
$began = Get-Date
Start-Process "$dir\neopbx.exe"
[void](Wait "the app does not start as $From" 90 { Logged '"event":"start"', "`"version`":`"$From`"" })
Write-Host "ok   $From from the $Kind runs"
$f = Wait 'the app downloaded no update' 2400 {
  $bad = Logged '"check_failed"'; if ($bad) { Fail "the app's look for updates failed: $($bad[-1])" }
  Get-ChildItem "$env:TEMP\neopbx-update-*\*.$Kind", "$([IO.Path]::GetTempPath())\neopbx-update-*\*.$Kind" -ErrorAction SilentlyContinue | Where-Object { $_.Length -eq $new.size } | Select-Object -First 1
} 5
Start-Sleep 10
if ((Sha $f.FullName) -ne $new.sha) { Fail "the download is not the release's package" }
Write-Host ("ok   the app found and downloaded $To by itself after {0:N0} min" -f ((Get-Date) - $began).TotalMinutes)
if (-not (Installed).StartsWith($From)) { Fail 'it was installed before Quit' }
QuitInTray
[void](Wait "$To did not start after Quit" 600 { Logged '"event":"start"', "`"version`":`"$To`"" })
if (-not (Logged '"installing"', $To)) { Fail 'the log names no install' }
if ((Installed) -ne $To) { Fail "Apps lists $(Installed), not $To alone" }
Write-Host "ok   Quit in the tray installed $To, Apps lists $(Installed), and the app came back as $To"
Start-Sleep 10
QuitInTray
[void](Wait 'the new app does not quit' 60 { (App).Count -eq 0 })
$n = (Logged '"event":"start"', "`"version`":`"$To`"").Count
Start-Process "$dir\neopbx.exe"
[void](Wait "the app does not start again as $To" 90 { (Logged '"event":"start"', "`"version`":`"$To`"").Count -gt $n })
Write-Host "ok   it quits and starts again as $To"
Write-Host '=== proven'
