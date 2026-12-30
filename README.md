# AS20 - Applied Script (2026)

Detta repo innehåller labbar, skript och dokumentation från kursen Applied Script.

## Innehåll
- **`1-mini-linux/`** - Grundläggande Bash-skript (`script.sh`) för Linux-hantering, kompletterat med LinPEAS-kontroller och SSH-signerade commits ([README](1-mini-linux/README.md)).
- **`2-mini-hash/`** - Kryptografiskt säker lösenords- och MD5-generator (`safe-hash.py`), brute-force-skript med Hashcat (`crack-hash.sh`), SSM-PIN2-lösare (`crack-pin2.py`) samt `yescrypt`-skript med John the Ripper (`crack-yescrypt.sh`) ([README](2-mini-hash/README.md)).
- **`3-mini-edr/`** - AV/EDR malware-test i Windows-miljö (EICAR & PowerShell-telemetri), VirusTotal API-lookup (`vt-lookup.py`) och automatisk ClamAV-skanning via GitHub Actions ([README](3-mini-edr/README.md)).

## Bonusövningar

| Övning | Bonus 1 | Bonus 2 |
| --- | --- | --- |
| **1-mini-linux** | Två kontroller hämtade från LinPEAS inlagda i `1-mini-linux/script.sh` med källkommentarer | SSH-signering av Git-commits med `ed25519` (`Verified` på GitHub) |
| **2-mini-hash** | SSM-PIN2: `2-mini-hash/crack-pin2.py` löser 6-siffriga PIN-koder hashade med `SHA-1(MD5(pin))` (råa bytes) utan hårdkodat facit | `yescrypt` (`$y$`): analys, `unshadow` och `2-mini-hash/crack-yescrypt.sh` med John the Ripper (`--format=crypt`) mot `rockyou.txt.gz` |
| **3-mini-edr** | VirusTotal API-lookup (`3-mini-edr/vt-lookup.py`) | ClamAV CI-workflow (`.github/workflows/malware-scan.yml`) kombinerat med ruleset `protect-main` |

Se respektive underkatalogs `README.md` för körinstruktioner, metodbeskrivning och verifiering.
