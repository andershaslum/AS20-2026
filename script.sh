#!/bin/bash

echo " = = = = = = = = = = "
echo " SYSTEMINFO LINUX    "
echo " = = = = = = = = = = "

echo "[*] - - - Aktiv user - - - [*]"
echo $USER


echo "[*] - - - Konton med shell - - - [*]"
cat /etc/passwd | grep "sh$"

echo "[*] - - - Visar inloggade  användare - - - [*]"
who

echo "[*] - - - Information om kernel, OS, arkitektur - - - [*]"
uname -a

echo "[*] - - - Visar värdnamn, arkitektur, OS, VM(?) m.m. - - - [*]"
hostnamectl

echo "[*] - - - Listar lagringsenheter - - - [*]"
lsblk 

echo "[*] - - - Visar IP, nätverkskort, Default Gataway - - - [*]"
ip a

echo "[*] - - - Visar nätverksanslutningar & portar som lyssnar lokalt - - - [*]"
ss -tulpn
