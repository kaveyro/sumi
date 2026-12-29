# Fuehrt einen Test aus und bricht ihn sofort ab, wenn er die echte Maus einsperrt oder sich in den Vordergrund draengt. Liest nur, bewegt nichts.
# pwsh -File tests/mauswache.ps1 programm argumente...
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Wache { public struct R { public int l, t, r, b; } [DllImport("user32.dll")] public static extern bool GetClipCursor(out R r); [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint p); [DllImport("user32.dll")] public static extern int GetSystemMetrics(int i); }
'@
$p = Start-Process -FilePath $args[0] -ArgumentList $args[1..($args.Count - 1)] -NoNewWindow -PassThru; $null = $p.Handle
$r = New-Object Wache+R; $b = [Wache]::GetSystemMetrics(78); $h = [Wache]::GetSystemMetrics(79); $eng = 0; $vorn = 0; $n = 0; $kinder = @{}
while (-not $p.HasExited) {
  if ($n % 40 -eq 0) { $alle = Get-CimInstance Win32_Process -Property ProcessId, ParentProcessId; $kinder = @{ $p.Id = 1 }; do { $z = $kinder.Count; foreach ($x in $alle) { if ($kinder[[int]$x.ParentProcessId]) { $kinder[[int]$x.ProcessId] = 1 } } } while ($kinder.Count -gt $z) }
  $null = [Wache]::GetClipCursor([ref]$r); if ($r.r - $r.l -lt $b -or $r.b - $r.t -lt $h) { $eng++; "ENG $($r.l),$($r.t),$($r.r),$($r.b)" }
  $w = [uint32]0; $null = [Wache]::GetWindowThreadProcessId([Wache]::GetForegroundWindow(), [ref]$w); if ($kinder[[int]$w]) { $vorn++ }
  if ($eng -gt 3 -or $vorn -gt 3) { "ABBRUCH: Maus eingesperrt $eng, im Vordergrund $vorn"; foreach ($k in $kinder.Keys) { Stop-Process -Id $k -Force -ErrorAction SilentlyContinue }; exit 3 }
  $n++; Start-Sleep -Milliseconds 25 }
"Mauswache: $n Blicke, eingesperrt $eng, im Vordergrund $vorn"; exit $p.ExitCode
