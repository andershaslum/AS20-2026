import os
import requests

# 1. Hämta API-nyckeln från miljövariabeln
api_key = os.getenv("VT_API_KEY")

if not api_key:
    print("[!] Fel: Miljövariabeln VT_API_KEY saknas!")
    print('[!] Sätt den först i PowerShell med: $env:VT_API_KEY="DIN_NYCKEL"')
    exit()

# 2. Låt användaren skriva in en SHA-256-hash
file_hash = input("Ange SHA-256-hash att kontrollera: ").strip()

# En SHA-256-hash är alltid exakt 64 tecken lång (hex: 0-9 och a-f)
if len(file_hash) != 64 or not all(c in "0123456789abcdefABCDEF" for c in file_hash):
    print("[!] Ogiltig SHA-256-hash. En SHA-256 består av exakt 64 hexadecimalt tecken.")
    exit()

# 3. Skicka frågan (GET-request) till VirusTotals API
url = f"https://www.virustotal.com/api/v3/files/{file_hash}"
headers = {
    "x-apikey": api_key
}

print(f"\n[*] Frågar VirusTotal om hashen: {file_hash}...")
response = requests.get(url, headers=headers)

# 4. Hantera svaret (statuskoder) från VirusTotal
if response.status_code == 200:
    data = response.json()
    stats = data["data"]["attributes"]["last_analysis_stats"]

    print("\n=== Resultat från VirusTotal ===")
    print(f"Skadlig (malicious)     : {stats['malicious']}")
    print(f"Misstänkt (suspicious)  : {stats['suspicious']}")
    print(f"Harmlös (harmless)      : {stats['harmless']}")
    print(f"Oupptäckt (undetected)  : {stats['undetected']}")

elif response.status_code == 404:
    print("[*] Hashen hittades inte i VirusTotals databas (404).")
elif response.status_code == 401:
    print("[!] Ogiltig API-nyckel (401). Kontrollera din VT_API_KEY.")
elif response.status_code == 429:
    print("[!] För många anrop (429). Free tier tillåter max 4 anrop per minut.")
else:
    print(f"[!] Ett oväntat fel uppstod. HTTP-statuskod: {response.status_code}")