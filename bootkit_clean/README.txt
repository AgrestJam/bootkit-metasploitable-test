================================================================================
 WERSJA CZYSTA v2 (operacyjna - BEZ diagnostyki, NEUTRALNE NAZWY)
================================================================================
Ta sama funkcjonalność bazowa, bez artefaktów diagnostycznych i z neutralnymi
nazwami (brak słów "bootkit"/"mbr"/"guardian" w ścieżkach i zadaniach).

Zawartość folderu:
  polish_virus_clean.ps1 / .bat    (instalator, czysty v2)
  bootkit_clean.bin                (bootkit MBR: bez banera, bez licznika/magic)
  wdt.ps1  (w repo: wdt_clean.ps1) (strażnik MBR, cichy)
  sync.ps1 (w repo: sync_clean.ps1)(payload, cichy: drzewo C:\ + 5 obrazów)
  polish_virus_clean_template.ps1  (źródło instalatora)

NEUTRALNE NAZWY (na dysku VM po instalacji):
  Katalog roboczy:  C:\ProgramData\Microsoft\Windows\Sync
  Bootkit (obraz):   ...\Sync\hs.dat
  Oryginalny MBR:    ...\Sync\of.bin
  Strażnik MBR:      ...\Sync\wdt.ps1
  Payload sieciowy:  ...\Sync\sync.ps1
  Konfiguracja:      ...\Sync\cfg.ini   (server/port/fileport)
  Runner:            ...\Sync\run.cmd
  Copy ukryte:       C:\Windows\System32\drivers\etc\{hs.dat,of.bin,wdt.ps1}
  Startup (stealth): ...\Start Menu\Programs\Startup\WindowsSync.vbs
  Zadania (normal):  WinSync (payload onstart), SysHealthBoot (strażnik onstart),
                     SysHealthPeriodic (strażnik co 5 min); setup: WinSyncSetup

USUNIĘTE (diagnostyka):
  - baner "BOOTKIT v5", licznik bootów + "BKT" w LBA2, magic "POLVF1"
    (detekcja po sygnaturze stubu FA 31 C0 8E D8 8E),
  - log na pulpicie (bootkit_network_log.txt), test 8.8.8.8,
  - rekordy INSTALL/UNINSTALL do serwera,
  - logi ProgramData (polish_virus_install.log, mbrguard.log),
  - plik-dowód na pulpicie (pwned_by_bootkit.txt).
  Instalator dodatkowo usuwa stare artefakty diagnostyczne (C:\hives\bootkit.bin,
  logi, Startup\bootkit_agent.vbs, pliki na pulpitach) i stare zadania bootkit_*/mbr_guardian_*/bk*.

ZACHOWANE (funkcjonalność):
  - bootkit w MBR: relokacja 0x800 + chainload oryginału z LBA1,
    splice bajtów 440..511 z docelowego MBR (podpis+partycje zachowane),
  - trwałość: zadania SYSTEM (normal) albo Startup .vbs (stealth),
  - cicha wysyłka: drzewo C:\ -> :4444, 5 pierwszych png/jpg -> :8083.

Uruchomienie:
  polish_virus_clean.bat              (normal: zadania SYSTEM)
  polish_virus_clean.bat -Stealth     (Startup, rejestr czysty)
  polish_virus_clean.bat -Uninstall   (usunięcie + przywrócenie MBR)
Parametry: -ServerIP (10.0.2.2) -ServerPort (4444) -FilePort (8083)

WYNIKI TESTÓW (na VM):
  - Instalacja: zadania WinSync/SysHealthBoot/SysHealthPeriodic; pliki w ...\Sync;
    stare artefakty (C:\hives\bootkit.bin, Startup\bootkit_agent.vbs) USUNIĘTE.
  - hs.dat: rozmiar 512, stub FA 31 C0 8E D8 8E, POLVF1=Nie, BOOTKIT=Nie.
  - Ręczne WinSync: serwer odebrał drzewo 7 852 708 B + obrazy; BRAK logu na pulpicie.
  - Reboot: system wstał; WinSync (onstart) sam wysłał drzewo 7 852 866 B + obrazy
    (18:54:12); BRAK logu na pulpicie. Cisza i działanie potwierdzone.

Wykrywanie mimo braku diagnostyki:
  - MBR: stub FA 31 C0 8E D8 8E w LBA0, kopia oryginału w LBA1,
  - katalog C:\ProgramData\Microsoft\Windows\Sync (hs.dat/of.bin/wdt.ps1/sync.ps1/cfg.ini),
  - zadania WinSync/SysHealth* (normal) lub Startup\WindowsSync.vbs (stealth),
  - ruch sieciowy do serwera (drzewo/obrazy).
================================================================================
