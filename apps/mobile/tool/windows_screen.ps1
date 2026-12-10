# The screens of this Windows machine for the desktop walkthrough
# (integration_test/desktop_walkthrough_test.dart, tool/ci_desktop_walkthrough.sh):
#
#   windows_screen.ps1 -Action info
#   windows_screen.ps1 -Action resolution -Width 1920 -Height 1080
#   windows_screen.ps1 -Action scale -Value 125       # every screen, in per cent
#   windows_screen.ps1 -Action scale -Value 125 -MainOnly
#   windows_screen.ps1 -Action shot -Path out.png     # all screens, in real pixels
#   windows_screen.ps1 -Action arrange                # the other screens left and right of the main one
#
# The scaling is the one Settings, Display, Scale sets: per screen, relative
# to the one Windows recommends (DisplayConfigSetDeviceInfo), and it applies
# at once. Meant for throwaway machines such as CI runners.
param(
  [Parameter(Mandatory)][ValidateSet('info', 'resolution', 'scale', 'shot', 'arrange')][string]$Action,
  [int]$Value = 100,
  [int]$Width = 1920,
  [int]$Height = 1080,
  [string]$Path = 'screen.png',
  [switch]$MainOnly
)
$ErrorActionPreference = 'Stop'

Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Runtime.InteropServices;

public static class NeoScreens {
  [StructLayout(LayoutKind.Sequential)] public struct LUID { public uint Low; public int High; }
  [StructLayout(LayoutKind.Sequential)] public struct SourceInfo { public LUID Adapter; public uint Id; public uint ModeIdx; public uint Flags; }
  [StructLayout(LayoutKind.Sequential)] public struct TargetInfo {
    public LUID Adapter; public uint Id; public uint ModeIdx; public int Tech; public int Rotation; public int Scaling;
    public uint RefreshNum; public uint RefreshDen; public int ScanLine; public int Available; public uint Flags;
  }
  [StructLayout(LayoutKind.Sequential)] public struct PathInfo { public SourceInfo Source; public TargetInfo Target; public uint Flags; }
  [StructLayout(LayoutKind.Sequential)] public struct Header { public int Type; public int Size; public LUID Adapter; public uint Id; }
  [StructLayout(LayoutKind.Sequential)] public struct DpiGet { public Header H; public int Min; public int Cur; public int Max; }
  [StructLayout(LayoutKind.Sequential)] public struct DpiSet { public Header H; public int Rel; }

  [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint flags, out uint paths, out uint modes);
  [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint flags, ref uint paths, [Out] PathInfo[] pathArray, ref uint modes, IntPtr modeArray, IntPtr topology);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(ref DpiGet info);
  [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(ref DpiSet info);
  [DllImport("user32.dll")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);

  static readonly int[] Steps = { 100, 125, 150, 175, 200, 225, 250, 300, 350, 400, 450, 500 };

  static PathInfo[] Paths() {
    uint n, m;
    if (GetDisplayConfigBufferSizes(2, out n, out m) != 0) throw new Exception("GetDisplayConfigBufferSizes");
    var paths = new PathInfo[n];
    IntPtr modes = Marshal.AllocHGlobal((int)(m * 64));
    try {
      if (QueryDisplayConfig(2, ref n, paths, ref m, modes, IntPtr.Zero) != 0) throw new Exception("QueryDisplayConfig");
    } finally { Marshal.FreeHGlobal(modes); }
    Array.Resize(ref paths, (int)n);
    return paths;
  }

  static DpiGet Get(PathInfo p) {
    var g = new DpiGet();
    g.H.Type = -3; g.H.Size = Marshal.SizeOf(typeof(DpiGet)); g.H.Adapter = p.Source.Adapter; g.H.Id = p.Source.Id;
    if (DisplayConfigGetDeviceInfo(ref g) != 0) throw new Exception("DisplayConfigGetDeviceInfo");
    return g;
  }

  // The scaling of every active screen, in per cent.
  public static List<int> Scales() {
    var list = new List<int>();
    foreach (var p in Paths()) {
      var g = Get(p);
      int recommended = Math.Abs(g.Min);
      int i = Math.Max(0, Math.Min(Steps.Length - 1, recommended + g.Cur));
      list.Add(Steps[i]);
    }
    return list;
  }

  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  public struct SourceName { public Header H; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Gdi; }
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(ref SourceName info);

  static string GdiName(PathInfo p) {
    var n = new SourceName();
    n.H.Type = 1; n.H.Size = Marshal.SizeOf(typeof(SourceName)); n.H.Adapter = p.Source.Adapter; n.H.Id = p.Source.Id;
    return DisplayConfigGetDeviceInfo(ref n) == 0 ? n.Gdi : "";
  }

  // [percent] on every screen, or on the main screen only.
  public static void SetScale(int percent, bool mainOnly) {
    int target = Array.IndexOf(Steps, percent);
    if (target < 0) throw new Exception("no such scaling: " + percent);
    string main = System.Windows.Forms.Screen.PrimaryScreen.DeviceName;
    foreach (var p in Paths()) {
      if (mainOnly && GdiName(p) != main) continue;
      var g = Get(p);
      int recommended = Math.Abs(g.Min);
      int rel = Math.Max(g.Min, Math.Min(g.Max, target - recommended));
      var s = new DpiSet();
      s.H.Type = -4; s.H.Size = Marshal.SizeOf(typeof(DpiSet)); s.H.Adapter = p.Source.Adapter; s.H.Id = p.Source.Id; s.Rel = rel;
      if (DisplayConfigSetDeviceInfo(ref s) != 0) throw new Exception("DisplayConfigSetDeviceInfo");
    }
  }

  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  public struct DevMode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string DeviceName;
    public short SpecVersion, DriverVersion, Size, DriverExtra; public int Fields;
    public int PositionX, PositionY, DisplayOrientation, DisplayFixedOutput;
    public short Color, Duplex, YResolution, TTOption, Collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string FormName;
    public short LogPixels; public int BitsPerPel, PelsWidth, PelsHeight, DisplayFlags, DisplayFrequency;
    public int ICMMethod, ICMIntent, MediaType, DitherType, Reserved1, Reserved2, PanningWidth, PanningHeight;
  }
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref DevMode mode, int flags);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int mode, ref DevMode dm);

  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  public struct DisplayDevice {
    public int Cb;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Name;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string String;
    public int Flags;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Id;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Key;
  }
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplayDevicesW(string device, int i, ref DisplayDevice dd, int flags);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsExW(string device, ref DevMode mode, IntPtr hwnd, int flags, IntPtr param);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsExW(string device, IntPtr mode, IntPtr hwnd, int flags, IntPtr param);

  // The main screen at 0,0; the first other screen left of it, the second
  // right of it, their tops level with its top.
  public static string Arrange() {
    string primary = null; var others = new List<string>();
    for (int i = 0; ; i++) {
      var dd = new DisplayDevice(); dd.Cb = Marshal.SizeOf(typeof(DisplayDevice));
      if (!EnumDisplayDevicesW(null, i, ref dd, 0)) break;
      if ((dd.Flags & 1) == 0) continue;  // not attached to the desktop
      if ((dd.Flags & 4) != 0) primary = dd.Name; else others.Add(dd.Name);
    }
    if (primary == null) return "no main screen";
    var pm = new DevMode(); pm.Size = (short)Marshal.SizeOf(typeof(DevMode));
    EnumDisplaySettingsW(primary, -1, ref pm);
    var log = new List<string>();
    for (int i = 0; i < others.Count && i < 2; i++) {
      var dm = new DevMode(); dm.Size = (short)Marshal.SizeOf(typeof(DevMode));
      EnumDisplaySettingsW(others[i], -1, ref dm);
      dm.PositionX = i == 0 ? -dm.PelsWidth : pm.PelsWidth; dm.PositionY = 0; dm.Fields = 0x20;
      // CDS_UPDATEREGISTRY | CDS_NORESET, then one reset for all
      log.Add(others[i] + " " + ChangeDisplaySettingsExW(others[i], ref dm, IntPtr.Zero, 0x1 | 0x10000000, IntPtr.Zero));
    }
    ChangeDisplaySettingsExW(null, IntPtr.Zero, IntPtr.Zero, 0, IntPtr.Zero);
    return string.Join(", ", log);
  }

  public static int SetResolution(int width, int height) {
    var dm = new DevMode(); dm.Size = (short)Marshal.SizeOf(typeof(DevMode));
    EnumDisplaySettingsW(null, -1, ref dm);
    dm.PelsWidth = width; dm.PelsHeight = height; dm.Fields = 0x80000 | 0x100000;
    return ChangeDisplaySettingsW(ref dm, 0);
  }

  // Every screen in real pixels, whatever this process's own scaling.
  public static void Shot(string path) {
    SetThreadDpiAwarenessContext(new IntPtr(-4));
    var all = System.Windows.Forms.SystemInformation.VirtualScreen;
    using (var bmp = new Bitmap(all.Width, all.Height))
    using (var g = Graphics.FromImage(bmp)) {
      g.CopyFromScreen(all.Location, Point.Empty, all.Size);
      bmp.Save(path, System.Drawing.Imaging.ImageFormat.Png);
    }
  }

  public static string Info() {
    SetThreadDpiAwarenessContext(new IntPtr(-4));
    var parts = new List<string>();
    foreach (var s in System.Windows.Forms.Screen.AllScreens) {
      parts.Add(s.DeviceName + " " + s.Bounds + (s.Primary ? " primary" : ""));
    }
    parts.Add("scales " + string.Join(",", Scales()));
    return string.Join("; ", parts);
  }
}
'@

switch ($Action) {
  'info' { [NeoScreens]::Info() }
  'resolution' {
    $r = [NeoScreens]::SetResolution($Width, $Height)
    if ($r -ne 0) { Write-Warning "resolution ${Width}x${Height} refused ($r)" }
    [NeoScreens]::Info()
  }
  'scale' { [NeoScreens]::SetScale($Value, [bool]$MainOnly); Start-Sleep 2; [NeoScreens]::Info() }
  'shot' { [NeoScreens]::Shot([System.IO.Path]::GetFullPath($Path)) }
  'arrange' { [NeoScreens]::Arrange(); Start-Sleep 2; [NeoScreens]::Info() }
}
