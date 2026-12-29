# Startet ein Testprogramm auf einem eigenen, unsichtbaren Windows-Desktop: Es kann dort weder Maus noch Fokus des Benutzers beruehren.
# pwsh -NoProfile -File tests/abseits.ps1 sekunden programm argumente...     Rueckgabe wie das Programm, 124 bei Zeitueberschreitung
Add-Type @'
using System; using System.Text; using System.Runtime.InteropServices;
public static class Abseits {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct SI { public int cb; public string r, desktop, titel; public int x, y, b, h, zb, zh, f, flags; public short show, r2; public IntPtr r3, ein, aus, fehler; }
  [StructLayout(LayoutKind.Sequential)] struct PI { public IntPtr p, t; public int pid, tid; }
  [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr CreateDesktopW(string n, IntPtr a, IntPtr b, int c, uint d, IntPtr e);
  [DllImport("user32.dll")] static extern bool CloseDesktop(IntPtr d);
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CreateProcessW(string a, StringBuilder c, IntPtr p, IntPtr t, bool erbe, uint f, IntPtr e, string ort, ref SI s, out PI i);
  [DllImport("kernel32.dll")] static extern IntPtr GetStdHandle(int n); [DllImport("kernel32.dll")] static extern bool SetHandleInformation(IntPtr h, uint m, uint f);
  [DllImport("kernel32.dll")] static extern uint WaitForSingleObject(IntPtr h, uint ms); [DllImport("kernel32.dll")] static extern bool GetExitCodeProcess(IntPtr h, out int c);
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern IntPtr CreateJobObjectW(IntPtr a, string n); [DllImport("kernel32.dll")] static extern bool AssignProcessToJobObject(IntPtr j, IntPtr p); [DllImport("kernel32.dll")] static extern bool TerminateJobObject(IntPtr j, uint c); [DllImport("kernel32.dll")] static extern uint ResumeThread(IntPtr t);
  public static int Lauf(string zeile, int sek) {
    IntPtr d = CreateDesktopW("sumi_test", IntPtr.Zero, IntPtr.Zero, 0, 0x10000000, IntPtr.Zero); if (d == IntPtr.Zero) { Console.Error.WriteLine("kein Desktop " + Marshal.GetLastWin32Error()); return 125; }
    var s = new SI(); s.cb = Marshal.SizeOf(s); s.desktop = "winsta0\\sumi_test"; s.flags = 0x100; s.ein = GetStdHandle(-10); s.aus = GetStdHandle(-11); s.fehler = GetStdHandle(-12); SetHandleInformation(s.aus, 1, 1); SetHandleInformation(s.fehler, 1, 1); PI i;
    if (!CreateProcessW(null, new StringBuilder(zeile), IntPtr.Zero, IntPtr.Zero, true, 0x4, IntPtr.Zero, null, ref s, out i)) { Console.Error.WriteLine("kein Start " + Marshal.GetLastWin32Error()); return 126; }
    IntPtr j = CreateJobObjectW(IntPtr.Zero, null); AssignProcessToJobObject(j, i.p); ResumeThread(i.t);      // Zeitgrenze trifft auch Kindprozesse
    int c = 124; if (WaitForSingleObject(i.p, (uint)sek * 1000) == 0) GetExitCodeProcess(i.p, out c); else TerminateJobObject(j, 124); CloseDesktop(d); return c; } }
'@
$teile = @($args[1..($args.Count - 1)]); if ("$($teile[0])" -match 'godot|sumi') { $teile = @($teile[0], '--audio-driver', 'Dummy') + @($teile | Select-Object -Skip 1) }      # Tests bleiben stumm
$z = ($teile | ForEach-Object { if ("$_" -match '[\s"&]') { '"' + ("$_" -replace '"', '\"') + '"' } else { "$_" } }) -join ' '
[Environment]::CurrentDirectory = (Get-Location).Path; exit [Abseits]::Lauf($z, [int]$args[0])
