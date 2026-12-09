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

echo
echo -e "${CYAN}==================================${NC}"
echo -e "${CYAN}          KLART!${NC}"
echo -e "${CYAN}==================================${NC}"
