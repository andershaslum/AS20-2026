# Övning 1: Grundläggande systeminformation i Linux (`1-mini-linux) 

Mitt första projekt i kursen *Applied Script* däre ett Bash-skript används för att samla in och presentera grundläggande systeminformation i en Linux-miljö.

## Filer i projektet

| Filnamn | Beskrivning |
| :--- | :--- |
| `script.sh` | Bash-skript som samlar in och visar grundläggande systeminformation i Linux (t.ex. aktiv användare). |
| `dump.png` | Skärmdump som visar när skriptet körs i terminalen. |

## Användning

Gör skriptet körbart och starta det i terminalen:

```bash
chmod +x script.sh
./script.sh
```

![Körning av script.sh i terminalen](dump.png)

## Bonus 1: LinPEAS-analys

`linpeas.sh` (PEASS-ng, 25 974 rader) laddades ner från [PEASS-ng Releases](https://github.com/peass-ng/PEASS-ng/releases/latest) till `/tmp/` (för att undvika att committa tredjepartsskript in i repot) och kördes som vanlig användare **utan `sudo`** med flaggan `-s` (7 385 rader utdata).

Två kontroller från LinPEAS återanvändes i `script.sh` med källkommentarer:

- **SUID-filer (`linpeas.sh` rad 23964):** `find / -perm -4000 -type f ! -path "/dev/*" 2>/dev/null | sort` — letar efter vanliga filer med SUID-biten satt (körs med filägarens rättigheter, ofta `root`). Körningen hittade 32 SUID-filer, bland annat vanliga systemverktyg (`passwd`, `sudo`, `su`, `pkexec`) och 11 `kismet_cap_*`-binärer.
- **Linux capabilities (`linpeas.sh` rad 24315):** `getcap -r / 2>/dev/null | head -n 50` (med en kontroll så att `/usr/sbin/getcap` också hittas) — listar filer med avgränsade kernel-rättigheter. Körningen hittade 4 filer: `fping`, `dumpcap`, `gst-ptp-helper` och `nmap`.

### Analys och falsklarm

- Flera rader i LinPEAS-utskriften (till exempel `umount -> BSD/Linux(08-1996)`) är namnmatchningar mot äldre historiska exploiter och sannolikt falsklarm på en modern Kali-maskin.
- `kismet_cap_hak5_wifi_coconut` flaggades som *Unknown SUID binary!* eftersom den inte fanns med i LinPEAS standardlista.
- `dumpcap` och `nmap` har `cap_net_admin,cap_net_raw=eip`, vilket är väntat i Kali (användaren är bland annat medlem i gruppen `wireshark`) men viktigt att granska manuellt i en produktionsmiljö.

## Bonus 2: Verifiering av commits med SSH-nyckel

Ett SSH-nyckelpar skapades med `ssh-keygen -t ed25519` (sparades som `~/.ssh/id_ed25519` och `~/.ssh/id_ed25519.pub`). Flaggan **`-t ed25519`** anger nyckeltyp/algoritm och väljer den moderna, kompakta elliptiska kurvalgoritmen EdDSA över Curve25519.

Den publika nyckeln lades till under **GitHub → Settings → SSH and GPG keys** med nyckeltypen **`Signing Key`**, och Git konfigurerades globalt:

```bash
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true
```

Efter detta signeras nya commits automatiskt och visas med **`Verified`**-badge på GitHub (först verifierat på commit `3ab2ee2`).
