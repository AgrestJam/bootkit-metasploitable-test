$ErrorActionPreference = 'SilentlyContinue'
$msg = "pwned by the BIOS bootkit"
$stamp = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
$body = "$msg`r`nTime : $stamp`r`nHost : $env:COMPUTERNAME`r`nUser : $env:USERNAME`r`n"
$targets = @('C:\Users\vagrant\Desktop') | Where-Object { Test-Path $_ }
if (-not $targets) { $targets = @("$env:PUBLIC\Desktop") }
foreach ($d in $targets) {
    $f = Join-Path $d 'pwned_by_bootkit.txt'
    try {
        [System.IO.File]::WriteAllText($f, $body)
        "WROTE $f" | Out-File -Append -Encoding ascii 'C:\hives\payload_log.txt'
    } catch {
        "FAIL $f : $_" | Out-File -Append -Encoding ascii 'C:\hives\payload_log.txt'
    }
}
