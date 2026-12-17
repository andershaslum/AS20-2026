import platform
import hashlib
import time

# Hjälpfunktion för att snygga avskiljare i terminalen
def linje():
    print("=" * 60)

# Kontroll av operatiivsystem.
system = platform.system()

linje()
if system == "Windows":
# Forsätt med Windows-specifik kod
    print("Windows upptäckt. Scriptet fortsätter..")
    linje()

elif system == "Linux":
    print("Linux upptäckt. Detta script är avsett för Windows. Avbryter körning.")
    exit()

elif system == "Darwin":
    print("MacOS upptäckt. Detta script är avsett för Windows. Avbryter körning.")
    exit()

else:
    print(f"Okänt operativsystem: ({system}). Detta script är avsett för Windows. Avbryter körning.")
    exit()

# Skriv AV test signaturen baserad på EICAR-testfil, innehållet är helt ofarligt och kommer inte att skada systemet.
# Använd raw string (r"...") så att \P bevaras exakt byte för byte
eicar_str = r"X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*"

# Beräkna SHA-256 IOC och skriv ut en klickbar länk till VirusTotal
sha256_hash = hashlib.sha256(eicar_str.encode("utf-8")).hexdigest()

#Skapa EICAR-testfilen i nuvarande katalog
filnamn = "AV-TEST-NOT-DANGEROUS.txt"
try:
    with open(filnamn, "w", encoding="utf-8") as f:
        f.write(eicar_str)
    print(f"[*] Fil skapad: {filnamn}")
    print(f"[*] EICAR SHA-256 : {sha256_hash}")
    print(f"[*] VirusTotal    : https://www.virustotal.com/gui/file/{sha256_hash}")
    print("[*] Väntar på AV/EDR-respons...")
    linje()
except Exception as e:
    print(f"[!] Kunde inte skapa filen (kan ha blockerats direkt av AV/): {e}")   
    linje()

# Vänta 6 sekunder så att antivirus hinner analusera.
time.sleep(6)

# Kontrollera respons från AV/EDR genom att försöka läsa filen.

try:
    with open(filnamn, "r", encoding="utf-8") as f:
        fil_innehåll = f.read()

    if fil_innehåll == eicar_str:
        print(f"[!] Filen '{filnamn}' är fortfarande intakt. AV/EDR har inte blockerat filen.")
        print("[!]) Ditt AV/EDR-skydd verkar vara avstängt eller har inte reagerat ännu.")

except Exception as e:
    print("[!!!] Filen kunde inte läsas.")
    print("[!!!] Ditt AV/EDR-skydd verkar ha reagerat och tagit bort/karantänat filen.")
    print("[---] Din AV-EDR-lösning är helt fungerande och skyddar mot kända virus-signaturer.")


