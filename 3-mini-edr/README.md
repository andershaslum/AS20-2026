# Övning 3: AV/EDR Malware Test i Windows-miljö (`3-mini-edr`)

Ett projekt inom kursen *Applied Script* där antivirus- och EDR-funktioner i Windows testas med hjälp av den ofarliga **EICAR**-testsignaturen. Syftet är att kontrollera hur systemet reagerar på kända malware-signaturer, beräkna en kryptografisk SHA-256-hash (IOC) samt hämta och verifiera telemetri från Windows Defender-loggarna (Event ID 1116 & 1117).

> **Varning:** Kör inte detta skript i produktionsmiljöer med central loggning eller aktiv XDR, eftersom EICAR-filen kan trigga larm till en SOC/NOC.

## Filer i projektet

| Filnamn | Beskrivning |
| :--- | :--- |
| `av-test.py` | Python-skript som kontrollerar OS, beräknar SHA-256-hash för EICAR-signaturen, skapar testfilen `AV-TEST-NOT-DANGEROUS.txt` och kontrollerar om AV/EDR tar bort eller karantänsätter filen. |
| `get-telemetry.ps1` | PowerShell-skript som hämtar de senaste händelserna (Event ID `1116` och `1117`) från Windows Defenders loggkanal. |
| `dump.png` | Skärmdump som visar körningen av skripten, Windows Defender-detektionen och VirusTotal-uppslaget. |
| `README.md` | Dokumentation av övningen, hur skripten körs samt loggat resultat. |

## Förutsättningar

- Windows-miljö med **Python 3** installerat.
- Aktivt antivirus-/EDR-skydd (t.ex. **Windows Defender**).
- PowerShell för att hämta telemetriloggar.

## Hur skripten körs

1. **Kör antivirus-testet i Python:**
   ```powershell
   python av-test.py

### Observationer
När jag körde `av-test.py` upptäckte inte mitt AV/EDR-skydd testfilen automatiskt i realtid – filen låg kvar tills jag manuellt skannade mappen, varpå den hittades och hanterades. Som jämförelse testade en klasskompis samma skript, och hans antivirus upptäckte och tog bort filen direkt vid skapandet.

### Skärmdump
![Körning av båda skripten, detektion av AV/EDR och Virus Total](dump.png)