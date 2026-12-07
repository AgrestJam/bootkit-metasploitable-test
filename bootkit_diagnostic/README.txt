================================================================================
 WERSJA DIAGNOSTYCZNA (backup pełnej, instrumentowanej wersji)
================================================================================
To kopia roboczej wersji z pełną diagnostyką (do testów/dowodów). Zostawia
wiele śladów - celowo.

Zawartość tego folderu:
  polish_virus_do_not_install.ps1 / .bat   (instalator, pełny)
  bootkit_portable.bin                     (bootkit MBR: baner + licznik + magic)
  mbr_guardian.ps1                         (strażnik MBR z logiem)
  net_payload.ps1                          (payload z logiem, test 8.8.8.8)
  payload.ps1                              (plik-dowód na pulpicie)
  polish_virus_portable_template.ps1       (źródło instalatora)

Cechy diagnostyczne (widoczne/śladowe):
  - BOOTKIT: baner "BOOTKIT v5" przy starcie.
  - Licznik bootów + magic "BKT" w LBA2; magic "POLVF1" @0x1A0.
  - Rekordy instalacji: INSTALL/UNINSTALL|machineId|czas|status|host -> :8082.
  - Log sieciowy na pulpicie: bootkit_network_log.txt.
  - Logi: C:\ProgramData\polish_virus_install.log, C:\ProgramData\mbrguard.log.
  - Plik-dowód: C:\Users\vagrant\Desktop\pwned_by_bootkit.txt.
  - Test łączności 8.8.8.8:53.

Uruchomienie:
  polish_virus_do_not_install.bat              (tryb normalny: zadania SYSTEM)
  polish_virus_do_not_install.bat -Stealth     (Startup folder, rejestr czysty)
  polish_virus_do_not_install.bat -Uninstall   (usunięcie + przywrócenie MBR)
Parametry: -ServerIP (10.0.2.2) -ServerPort (4444) -LogPort (8082) -FilePort (8083)

Przeznaczenie: diagnostyka i dowody działania (widoczny baner, licznik, logi).
================================================================================
