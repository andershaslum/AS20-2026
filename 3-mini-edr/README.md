# Övning 3: AV/EDR Malware Test i Windows-miljö (`3-mini-edr`)

Ett projekt inom kursen *Applied Script* där antivirus- och EDR-funktioner i Windows testas med hjälp av den ofarliga **EICAR**-testsignaturen. Syftet är att kontrollera hur systemet reagerar på kända malware-signaturer, beräkna en kryptografisk SHA-256-hash (IOC) samt hämta och verifiera telemetri från Windows Defender-loggarna (Event ID 1116 & 1117).

> **Varning:** Kör inte detta skript i produktionsmiljöer med central loggning eller aktiv XDR, eftersom EICAR-filen kan trigga larm till en SOC/NOC.

## Filer i projektet

| Filnamn | Beskrivning |
| :--- | :--- |
| `av-test.py` | Python-skript som kontrollerar OS, beräknar SHA-256-hash för EICAR-signaturen, skapar testfilen `AV-TEST-NOT-DANGEROUS.txt` och kontrollerar om AV/EDR tar bort eller karantänsätter filen. |
| `get-telemetry.ps1` | PowerShell-skript som hämtar de senaste händelserna (Event ID `1116` och `1117`) från Windows Defenders loggkanal. |
| `dump-1` – `dump-6` (`.png`) | Skärmdumpar från körning, Windows Defender, Loggboken, VirusTotal och PowerShell-telemetri. |
| `README.md` | Dokumentation av övningen, hur skripten körs samt loggat resultat. |

## Förutsättningar

- Windows-miljö med **Python 3** installerat.
- Aktivt antivirus-/EDR-skydd (t.ex. **Windows Defender**).
- PowerShell för att hämta telemetriloggar.

## Hur skripten körs

1. **Kör antivirus-testet i Python:**
   ```powershell
   python av-test.py
   ```
2. Kör telemetri från Windows Defender i PowerSHell:
    ```powershell
    .\get-telemetry.ps1
    ```
    (Om skriptkörningen blockeras av Execution Policy, kör:)
    ```powershell
    powershell -ExecutionPolicy Bypass -File .\get-telemetry.ps1
    ```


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