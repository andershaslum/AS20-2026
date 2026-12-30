#!/bin/bash
#
# Beskrivning: Samlar in grundläggande systeminformation för Linux
# Author: Anders
# Last Update: 2026-12-08

# Färgkoder för utdata i terminalen
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'  # Återställer färg

# Rensa skärmen och skriv ut en tydlig banner
clear

echo -e "${CYAN}==================================${NC}"
echo -e "${CYAN}       SYSTEMINFO LINUX${NC}"
echo -e "${CYAN}==================================${NC}"

echo
echo -e "${GREEN}[*] --- Aktiv user --- [*]${NC}"
echo -e "${YELLOW}$USER${NC}"

echo
echo -e "${GREEN}[*] --- ID och grupper --- [*]${NC}"
id

echo
echo -e "${GREEN}[*] --- Systemets uptime --- [*]${NC}"
uptime

echo
echo -e "${GREEN}[*] --- Konton med shell --- [*]${NC}"
cat /etc/passwd | grep "sh$"

echo
echo -e "${GREEN}[*] --- Visar inloggade användare --- [*]${NC}"
who

echo
echo -e "${GREEN}[*] --- Information om kernel, OS, arkitektur --- [*]${NC}"
uname -a

echo
echo -e "${GREEN}[*] --- Visar värdnamn, arkitektur, OS, VM(?) m.m. --- [*]${NC}"
hostnamectl

echo
echo -e "${GREEN}[*] --- Listar lagringsenheter --- [*]${NC}"
lsblk

echo
echo -e "${GREEN}[*] --- Visar IP, nätverkskort, Default Gateway --- [*]${NC}"
ip a

echo
echo -e "${GREEN}[*] --- Visar nätverksanslutningar & portar som lyssnar lokalt --- [*]${NC}"
ss -tulpn

# LinPEAS (PEASS-ng) linpeas.sh rad 23964:
#   suids_files=$(find $ROOT_FOLDER -perm -4000 -type f ! -path "/dev/*" 2>/dev/null)
echo
echo -e "${GREEN}[*] --- SUID-filer (LinPEAS rad 23964) --- [*]${NC}"
find / -perm -4000 -type f ! -path "/dev/*" 2>/dev/null | sort

# LinPEAS (PEASS-ng) linpeas.sh rad 24315:
#   getcap -r / 2>/dev/null | head -n 51 | while read cb; do
echo
echo -e "${GREEN}[*] --- Linux capabilities (LinPEAS rad 24315) --- [*]${NC}"
if command -v getcap >/dev/null 2>&1; then
    getcap -r / 2>/dev/null | head -n 50
elif [ -x /usr/sbin/getcap ]; then
    /usr/sbin/getcap -r / 2>/dev/null | head -n 50
else
    echo "getcap saknas på detta system."
fi

echo
echo -e "${CYAN}==================================${NC}"
echo -e "${CYAN}          KLART!${NC}"
echo -e "${CYAN}==================================${NC}"
