param(
    [string]$BindIp = '0.0.0.0',
    [int]$Port = 8082,
    [string]$OutDir = 'E:\METASPLOTIABLE\loot\exfil'
)
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$log = Join-Path $OutDir 'installations.log'
Add-Content -Path $log -Value "=== install-log server start $(Get-Date -Format s) bind ${BindIp}:$Port ==="
$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Parse($BindIp), $Port)
try { $listener.Start() } catch { Add-Content $log "$(Get-Date -Format s) LISTEN FAILED: $_"; exit 1 }
Add-Content -Path $log -Value "$(Get-Date -Format s) listening ${BindIp}:$Port"
while ($true) {
    try {
        $client = $listener.AcceptTcpClient()
        $remote = $client.Client.RemoteEndPoint.ToString()
        $stream = $client.GetStream()
        $reader = New-Object System.IO.StreamReader($stream)
        $line = $reader.ReadLine()
        Add-Content -Path $log -Value "$(Get-Date -Format s) FROM $remote :: $line"
        $client.Close()
    } catch {
        Add-Content -Path $log -Value "$(Get-Date -Format s) ERROR: $_"
        Start-Sleep -Seconds 1
    }
}
