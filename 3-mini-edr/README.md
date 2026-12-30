# Övning 3: AV/EDR Malware Test i Windows-miljö (`3-mini-edr`)

Ett projekt inom kursen *Applied Script* där antivirus- och EDR-funktioner i Windows testas med hjälp av den ofarliga **EICAR**-testsignaturen. Syftet är att kontrollera hur systemet reagerar på kända malware-signaturer, beräkna en kryptografisk SHA-256-hash (IOC) samt hämta och verifiera telemetri från Windows Defender-loggarna (Event ID 1116 & 1117).

> **Varning:** Kör inte detta skript i produktionsmiljöer med central loggning eller aktiv XDR, eftersom EICAR-filen kan trigga larm till en SOC/NOC.

## Filer i projektet

| Filnamn | Beskrivning |
| :--- | :--- |
| `av-test.py` | Python-skript som kontrollerar OS, beräknar SHA-256-hash för EICAR-signaturen, skapar testfilen `AV-TEST-NOT-DANGEROUS.txt` och kontrollerar om AV/EDR tar bort eller karantänsätter filen. |
| `get-telemetry.ps1` | PowerShell-skript som hämtar de senaste händelserna (Event ID `1116` och `1117`) från Windows Defenders loggkanal. |
| `vt-lookup.py` | Bonus 1: Python-skript som slår upp en SHA-256-hash mot VirusTotals API v3 via miljövariabeln `VT_API_KEY`. |
| `dump-1` – `dump-7` (`.png`) | Skärmdumpar från körning, Windows Defender, Loggboken, VirusTotal, PowerShell-telemetri och API-uppslag. |
| `README.md` | Dokumentation av övningen, hur skripten körs samt loggat resultat. |
| [`.github/workflows/malware-scan.yml`](../.github/workflows/malware-scan.yml) | Bonus 2: Ligger i repots rot och skannar hela repot med ClamAV vid `push` och `pull_request` mot `main`. |

## Förutsättningar

- Windows-miljö med **Python 3** installerat.
- Aktivt antivirus-/EDR-skydd (t.ex. **Windows Defender**).
- PowerShell för att hämta telemetriloggar.
- Python-paketet `requests` samt en personlig VirusTotal API-nyckel (`VT_API_KEY`) för Bonus 1.

## Hur skripten körs

1. **Kör antivirus-testet i Python:**
   ```powershell
   python av-test.py
   ```
2. **Kör telemetri från Windows Defender i PowerShell:**
   ```powershell
   .\get-telemetry.ps1
   ```
   (Om skriptkörningen blockeras av Execution Policy, kör:)
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\get-telemetry.ps1
   ```
3. **Bonus 1 – VirusTotal Hash Lookup (`vt-lookup.py`):**
   Skriptet läser API-nyckeln från miljövariabeln `VT_API_KEY`, kontrollerar att inmatad sträng är en giltig 64-teckens SHA-256-hash och skickar ett GET-anrop till VirusTotals API.
   ```powershell
   $env:VT_API_KEY = "din-api-nyckel"
   python .\vt-lookup.py
   ```

## Bonus 2: Automatisk malware-skanning med ClamAV (GitHub Actions)

För att automatiskt upptäcka kända malware-signaturer innan kod når `main` lades workflow-filen [`.github/workflows/malware-scan.yml`](../.github/workflows/malware-scan.yml) till i repots rot (där GitHub Actions letar efter workflows).

- **Vad flödet gör:** Vid varje `push` och `pull_request` mot `main` installeras ClamAV, signaturerna uppdateras med `freshclam`, och hela repot skannas rekursivt med `clamscan -r -i . --exclude-dir='^\.git$'`.
- **Felkoder:** `exit 0` betyder att inga signaturer hittades (kontrollen passerar); `exit 1` betyder träff (jobbet misslyckas).
- **Branch-skydd (`protect-main`):** Ett ruleset kräver att kontrollen **`ClamAV Scan`** går igenom innan en Pull Request kan mergas till `main`.
- **Verifiering (PR #2):** Branchen `test/ci-clamav-block` gav först rött resultat i `Malware Scan #2` (kl. 12:21) när `test-eicar` fanns med, vilket blockerade merge. När testfilen togs bort slog `Malware Scan #3` (kl. 12:51) om till grönt, och PR #2 mergades till `main` (`Malware Scan #4`, commit `de9af6e`).
- **Varför `main` passerar trots `av-test.py`:** `3-mini-edr/av-test.py` innehåller EICAR-strängen på rad 32, men EICAR-signaturen är förmodligen utformad för att träffa fristående korta testfiler som inleds med strängen (upp till 128 byte), inte strängar inbäddade i ett Python-skript.
- **Extra app:** GitHub-appen `Semgrep Code - andershaslum` finns även installerad för statisk kodanalys på PR:er, men den är inte satt som obligatorisk kontroll — bara `ClamAV Scan` är ett krav i ruleset:et.

## Observationer
När jag körde `av-test.py` upptäckte inte mitt AV/EDR-skydd testfilen automatiskt i realtid – filen låg kvar tills jag manuellt skannade mappen, varpå den hittades och hanterades. Som jämförelse testade en klasskompis samma skript, och hans antivirus upptäckte och tog bort filen direkt vid skapandet.

## Skärmdumpar

1. **Körning av `av-test.py`:** Testfilen skapas och SHA-256/VirusTotal-länk skrivs ut, men filen ligger kvar efter 6 sekunder.
   ![Körning av av-test.py](dump-1-av-test.png)

2. **Detektion i Windows-säkerhet:** Manuell sökning hittar testfilen som `Virus:DOS/EICAR_Test_File`.
   ![Hot upptäckt i Windows-säkerhet](dump-2-defender.png)

3. **Karantän i Skyddshistorik:** Filen `AV-TEST-NOT-DANGEROUS.txt` har hanterats och flyttats till karantän.
   ![Hot i karantän i Skyddshistorik](dump-3-defender.png)

4. **Loggboken (Event ID 1116):** Windows Defender loggar varning om att EICAR-testfilen har upptäckts.
   ![Event ID 1116 i Loggboken](dump-4-loggboken.png)

5. **VirusTotal:** Uppslag av EICAR SHA-256 visar att 65 av 67 säkerhetsleverantörer flaggar filen.
   ![VirusTotal-resultat för EICAR](dump-5-virustotal.png)

6. **Telemetri (`get-telemetry.ps1`):** PowerShell-skriptet hämtar och visar både detektion (1116) och karantänåtgärd (1117).
   ![Telemetri från get-telemetry.ps1](dump-6-telemetri.png)

7. **VirusTotal API-uppslag (`vt-lookup.py`):** Skriptet slår upp EICAR-hashen via VirusTotals API.
   ![VirusTotal API-uppslag med vt-lookup.py](dump-7-vt-lookup.png)
