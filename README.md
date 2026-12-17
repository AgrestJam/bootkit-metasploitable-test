# bootkit-metasploitable-test (Lab / VM Experiment)

A lab/testing repository for experimenting with a Windows VM (Metasploitable3 Win2k8) and bootkit/persistence/exfiltration scripts in an isolated environment.

**This repository is for educational/lab use only. Do not use on systems you do not own or have explicit permission to test.**

## What is in this repo
- `Vagrantfile` - Metasploitable3 Windows 2008 VM definition (VirtualBox)
- `bootkit_clean/` - "clean" variant scripts/binaries used in the experiment (MBR payload + helper scripts)
- `bootkit_diagnostic/` and `bootkit_backup/` - experiment variants/backups
- `server/` - simple PowerShell listeners/servers used to receive data in the lab
- `raport_dzialan_bootkit.txt`, `raport_rejestr.txt` - notes/reports from the experiment

## Repository structure
```text
.
├── Vagrantfile
├── server/                  # receiver/file server scripts (PowerShell)
├── bootkit_clean/           # scripts/binaries for the "clean" variant
├── bootkit_diagnostic/      # diagnostic variant
├── bootkit_backup/          # backup/original files
└── raport_*.txt             # experiment notes
```

## How to run (lab setup)
### 1) Bring up the VM (VirtualBox + Vagrant)
Prerequisites:
- VirtualBox
- Vagrant
- Vagrant box `rapid7/metasploitable3-win2k8`

Then:
```bash
vagrant up
```

The `Vagrantfile` configures forwarded ports and a private network (`192.168.56.10`).

### 2) Run the receiver/server scripts (on host)
Example (PowerShell):
```powershell
powershell -ExecutionPolicy Bypass -File .\server\recv_server.ps1 -BindIp 0.0.0.0 -Port 4444 -OutDir .\loot\exfil
```

See `server/` for additional scripts (file server / install log server).

### 3) Run experiment scripts inside the VM
Scripts in `bootkit_clean/` were used inside the Windows VM (PowerShell/batch). Read the scripts and `bootkit_clean/README.txt` before running anything.

## Safety / legal note
This project contains offensive-security/lab malware-simulation artifacts (bootkit/persistence/exfiltration). Use only in an isolated VM/lab network for learning and analysis.

## Status
Archived lab experiment kept as-is.
