param(
    [string]$BindIp = '0.0.0.0',
    [int]$Port = 8083,
    [string]$OutDir = 'E:\METASPLOTIABLE\loot\exfil\images'
)
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$log = Join-Path $OutDir 'files.log'
Add-Content -Path $log -Value "=== file server start $(Get-Date -Format s) bind ${BindIp}:$Port ==="
$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Parse($BindIp), $Port)
try { $listener.Start() } catch { Add-Content $log "$(Get-Date -Format s) LISTEN FAILED: $_"; exit 1 }
Add-Content -Path $log -Value "$(Get-Date -Format s) listening ${BindIp}:$Port"
while ($true) {
    try {
        $client = $listener.AcceptTcpClient()
        $remote = $client.Client.RemoteEndPoint.ToString()
        $stream = $client.GetStream()
        $sb = New-Object System.Text.StringBuilder
        while ($true) {
            $b = $stream.ReadByte()
            if ($b -lt 0) { break }
            if ($b -eq 10) { break }
            if ($b -ne 13) { [void]$sb.Append([char]$b) }
        }
        $hdr = $sb.ToString()
        if ($hdr -like 'FILE|*') {
            $parts = $hdr.Split('|')
            $name = $parts[1]
            $size = [int]$parts[2]
            $buf = New-Object byte[] $size
            $read = 0
            while ($read -lt $size) {
                $n = $stream.Read($buf, $read, $size - $read)
                if ($n -le 0) { break }
                $read += $n
            }
            $safe = ($name -replace '[^\w\.\-]', '_')
            $fn = Join-Path $OutDir ((Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '_' + $safe)
            if ($read -gt 0) { [System.IO.File]::WriteAllBytes($fn, $buf[0..($read - 1)]) } else { [System.IO.File]::WriteAllBytes($fn, (New-Object byte[] 0)) }
            Add-Content -Path $log -Value "$(Get-Date -Format s) FROM $remote RECV $name ($read B) -> $fn"
        } else {
            Add-Content -Path $log -Value "$(Get-Date -Format s) FROM $remote UNKNOWN header: $hdr"
        }
        $client.Close()
    } catch {
        Add-Content -Path $log -Value "$(Get-Date -Format s) ERROR: $_"
        Start-Sleep -Seconds 1
    }
}
