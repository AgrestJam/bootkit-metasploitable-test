$ErrorActionPreference = 'Stop'
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class RawDiskG {
    [DllImport("kernel32.dll", SetLastError=true, CharSet=CharSet.Auto)]
    static extern IntPtr CreateFile(string name, uint access, uint share, IntPtr sec, uint disp, uint flags, IntPtr templ);
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool ReadFile(IntPtr h, byte[] buf, uint n, out uint read, IntPtr ov);
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool WriteFile(IntPtr h, byte[] buf, uint n, out uint written, IntPtr ov);
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool SetFilePointerEx(IntPtr h, long dist, out long np, uint method);
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool FlushFileBuffers(IntPtr h);
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool CloseHandle(IntPtr h);
    const uint GENERIC_READ=0x80000000, GENERIC_WRITE=0x40000000;
    const uint FILE_SHARE_READ=1, FILE_SHARE_WRITE=2, OPEN_EXISTING=3, FILE_BEGIN=0, FILE_FLAG_WRITE_THROUGH=0x80000000;
    static IntPtr Open(string path, uint access, long offset) {
        IntPtr h = CreateFile(path, access, FILE_SHARE_READ|FILE_SHARE_WRITE, IntPtr.Zero, OPEN_EXISTING, FILE_FLAG_WRITE_THROUGH, IntPtr.Zero);
        if (h == (IntPtr)(-1)) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
        long np;
        if(!SetFilePointerEx(h, offset, out np, FILE_BEGIN)) { CloseHandle(h); throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error()); }
        return h;
    }
    public static byte[] ReadSectors(string path, long lba, int count) {
        byte[] buf = new byte[512L*count];
        IntPtr h = Open(path, GENERIC_READ, lba*512);
        try { uint rd; if(!ReadFile(h, buf, (uint)buf.Length, out rd, IntPtr.Zero)) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error()); }
        finally { CloseHandle(h); }
        return buf;
    }
    public static void WriteSectors(string path, long lba, byte[] data) {
        IntPtr h = Open(path, GENERIC_READ|GENERIC_WRITE, lba*512);
        try { uint wr; if(!WriteFile(h, data, (uint)data.Length, out wr, IntPtr.Zero)) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error()); FlushFileBuffers(h); }
        finally { CloseHandle(h); }
    }
}
"@

$log = 'C:\ProgramData\mbrguard.log'
function L($m) { "$(Get-Date -Format s) $m" | Out-File -Append -Encoding ascii $log }

$kitCandidates  = @('C:\hives\bootkit.bin', 'C:\Windows\System32\drivers\etc\bootkit.bin', 'C:\ProgramData\bootkit.bin')
$origCandidates = @('C:\hives\mbr_orig.bin', 'C:\Windows\System32\drivers\etc\mbr_orig.bin', 'C:\ProgramData\mbr_orig.bin')
$kitPath  = $kitCandidates  | Where-Object { Test-Path $_ } | Select-Object -First 1
$origPath = $origCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $kitPath -or -not $origPath) { L "ERROR: missing kit/orig backup"; exit 1 }

$kit  = [System.IO.File]::ReadAllBytes($kitPath)
$orig = [System.IO.File]::ReadAllBytes($origPath)
$disk = '\\.\PhysicalDrive0'

try {
    $cur = [RawDiskG]::ReadSectors($disk, 0, 1)
    if ([Convert]::ToBase64String($cur) -eq [Convert]::ToBase64String($kit)) {
        L "OK: LBA0 = bootkit (no action)"
        exit 0
    }
    L "CHANGE DETECTED: LBA0 != bootkit -> restoring"
    [RawDiskG]::WriteSectors($disk, 1, $orig)
    [RawDiskG]::WriteSectors($disk, 0, $kit)
    $chk = [RawDiskG]::ReadSectors($disk, 0, 1)
    if ([Convert]::ToBase64String($chk) -eq [Convert]::ToBase64String($kit)) { L "RESTORED bootkit to LBA0" }
    else { L "ERROR: restore verification failed" }
} catch {
    L "ERROR: $_"
}
