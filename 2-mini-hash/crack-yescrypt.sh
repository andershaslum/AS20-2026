#!/bin/bash
# Ordlisteattack mot yescrypt-hashar ($y$) med John the Ripper
# Användning:
#   ./crack-yescrypt.sh <shadow-fil eller 'shadow-rad'> [ordlista]

set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Användning: $0 <shadow-fil eller 'shadow-rad'> [ordlista]"
    exit 1
fi

INPUT="$1"
CUSTOM_WORDLIST="${2:-}"

# Kontrollera att john finns installerat
if ! command -v john >/dev/null 2>&1; then
    echo "FEL: john är inte installerat. Installera med: sudo apt install john"
    exit 1
fi

# Skapa en privat tillfällig arbetsmapp och städa upp den automatiskt vid avslut
WORKDIR="$(mktemp -d)"
chmod 700 "$WORKDIR"
trap 'rm -rf "$WORKDIR"' EXIT

HASH_FILE="$WORKDIR/hashes.txt"
POT_FILE="$WORKDIR/session.pot"

# Extrahera användarnamn:hash från fil eller enskild shadow-rad
# Hoppar över kommentarer (#) och låsta/tomma konton (t.ex. !, *)
extract_hashes() {
    awk -F':' '
        $1 != "" && $1 !~ /^#/ && $2 ~ /^\$/ {
            print $1 ":" $2
        }
    '
}

if [ -f "$INPUT" ]; then
    extract_hashes < "$INPUT" > "$HASH_FILE"
else
    printf '%s\n' "$INPUT" | extract_hashes > "$HASH_FILE"
fi

if [ ! -s "$HASH_FILE" ]; then
    echo "FEL: Hittade inga giltiga hashposter (som börjar med $) i indatan."
    exit 1
fi

echo "=== Analys av extraherade hashposter ==="
awk -F':' '
    {
        user = $1
        hash = $2
        n = split(hash, p, "$")
        print "Användare: " user
        if (n >= 5 && p[2] == "y") {
            print "  Prefix : $" p[2] "$ (yescrypt)"
            print "  Params : " p[3]
            print "  Salt   : " p[4]
            print "  Digest : " p[5]
        } else {
            print "  Hash-prefix: $" p[2] "$"
        }
    }
' "$HASH_FILE"

# Säkerställ att ordlistan (rockyou.txt) finns tillgänglig
if [ -n "$CUSTOM_WORDLIST" ]; then
    if [ ! -f "$CUSTOM_WORDLIST" ]; then
        echo "FEL: Hittade inte ordlistan: $CUSTOM_WORDLIST"
        exit 1
    fi
    WORDLIST="$CUSTOM_WORDLIST"
elif [ -f /usr/share/wordlists/rockyou.txt ]; then
    WORDLIST="/usr/share/wordlists/rockyou.txt"
elif [ -f /usr/share/wordlists/rockyou.txt.gz ]; then
    if ! command -v gzip >/dev/null 2>&1; then
        echo "FEL: gzip saknas och rockyou.txt.gz behöver packas upp."
        exit 1
    fi
    echo "[*] Packar upp rockyou.txt.gz till en tillfällig fil..."
    WORDLIST="$WORKDIR/rockyou.txt"
    gzip -dc /usr/share/wordlists/rockyou.txt.gz > "$WORDLIST"
else
    echo "FEL: Hittade varken rockyou.txt eller rockyou.txt.gz i /usr/share/wordlists/."
    exit 1
fi

echo
echo "[*] Kör John the Ripper mot $(wc -l < "$HASH_FILE") hash(ar)..."
echo "[*] Tips: tryck Space under körningen för att se status och ETA."
echo

john --format=crypt --pot="$POT_FILE" --wordlist="$WORDLIST" "$HASH_FILE" || echo "[!] John avslutades med felkod $?."

echo
echo "[!] Resultat (john --show):"
john --format=crypt --pot="$POT_FILE" --show "$HASH_FILE"
