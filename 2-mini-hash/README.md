# Lösenordspolicy 

- **Längd:** 11 tecken
- **Uppsättning:** Siffror
- **Generator:** Slumpat Via modulen 'secrets' i python
- **Hash-algoritm:** MD5 (används i utb. syfte för b-force-test med Hashcat)

![Pwned](pwned.png)
Cracked all passwords!

## Bonus 2: Ordlisteattack mot Kali Linux (`yescrypt`) med John the Ripper

I denna bonusuppgift analyserades Linux `yescrypt`-formatet (`$y$`), kontofiler kombinerades med `unshadow` och en ordlisteattack kördes mot `rockyou.txt.gz` med John the Ripper. *Testet utfördes enbart mot ett tillfälligt testkonto (`kali:kali`) i `/tmp/yescrypt-lab/` som raderades efteråt — inga riktiga `/etc/shadow`-hashar har laddats upp.*

### 1. Analys av `yescrypt`-hashen

En rad i `/etc/shadow` separeras med kolon (`:`), och själva hashsträngen delas i sin tur upp av dollartecken (`$`):

`kali:$y$j9T$gRiM2gFnl65I66vTwZh8l.$EYYKE9Xy7VeYDyzz1TYKVZ7XuJbJvrd.9mvJlAX8Zz/:20817:0:99999:7:::`

- **Användare:** `kali`
- **Prefix (`$y$`):** Anger algoritmen `yescrypt`, en minnes- och tidskrävande KDF som är standard i nyare versioner av Debian och Kali.
- **Parameterfält (`j9T`):** Styr arbetskostnaden (tid och minne per beräkning).
- **Salt (`gRiM2gFnl65I66vTwZh8l.`):** Unikt slumpvärde per användare så att identiska lösenord ger olika hashar och rainbow tables stoppas.
- **Digest (`EYYKE9Xy7VeYDyzz1TYKVZ7XuJbJvrd.9mvJlAX8Zz/`):** Själva det beräknade hashvärdet.
- **Kontopolicy (`20817:0:99999:7:::`):** Lösenordsmetadata (dagar sedan 1970-01-01 vid senaste ändring, min/max ålder och varningsdagar; `20817` motsvarar `2026-12-30`).

### 2. Förberedelse med `unshadow`

Linux lagrar kontoinformation i `/etc/passwd` (med platshållaren `x` i lösenordsfältet) och hasharna i `/etc/shadow`. Verktyget `unshadow` slog samman filerna och ersatte `x`:et med `$y$`-hashen så att John the Ripper kan läsa användarnamn, hash och kontodata i en samlad rad:

```bash
unshadow /tmp/yescrypt-lab/passwd.kali /tmp/yescrypt-lab/shadow.kali
```

### 3. Hur `crack-yescrypt.sh` fungerar

Skriptet `crack-yescrypt.sh` (utan hårdkodat lösenord eller facit) tar emot antingen en shadow-fil eller en enskild shadow-rad (inom enkla citattecken) och kan även ta en valfri ordlista som andra argument:

```bash
./crack-yescrypt.sh <shadow-fil eller 'shadow-rad'> [ordlista]
```

- **Extrahering & städning:** Skapar en privat arbetsmapp med `mktemp -d` (`chmod 700`) som tas bort automatiskt via `trap` vid avslut. `awk` plockar ut `användarnamn:hash` för rader vars hashfält börjar med `$` (hoppar över kommentarer och låsta konton som `!`/`*`) och visar uppdelningen av `$y$`-fälten.
- **Ordlista:** Använder `/usr/share/wordlists/rockyou.txt` om den finns uppackad, eller packar annars upp `/usr/share/wordlists/rockyou.txt.gz` med `gzip -dc` till den tillfälliga mappen (ingen `sudo` behövs).
- **Explicit formatflagga (`--format=crypt`):** Denna version av John the Ripper saknar ett separat inbyggt `yescrypt`-format och gav `No password hashes loaded` utan flagga. Med `--format=crypt` anropar John systemets `libcrypt` (`crypt(3)`), vilket fungerade för både `shadow`-filen och `unshadow`-utdatan.
- **Potfil & visning:** En tillfällig `--pot`-fil används så att varje körning testar ordlistan från början utan att lämna sparade lösenord i `~/.john/john.pot`, och resultatet skrivs ut med `john --format=crypt --show`.

### 4. Resultat

Ordet `kali` fanns på rad `117146` i `rockyou.txt.gz` (~14,3 miljoner lösenord). Under körningen kontrollerades statusen med `pkill -USR1 john` (`SIGUSR1`):

- **Körtid:** `0:00:07:58` (klart `2026-12-30 14:49`)
- **Hastighet:** ~245–253 kandidater per sekund (`245.1c/s` vid avslut, 4 OpenMP-trådar)
- **Resultat (`john --show`):** `kali:kali` — `1 password hash cracked, 0 left`

Trots att `yescrypt` bromsar gissningstakten kraftigt jämfört med rå MD5 knäcks ett vanligt lösenord ur `rockyou.txt` ändå relativt snabbt vid en offline-attack mot `/etc/shadow`.

![Körning av crack-yescrypt.sh mot temporärt kali-konto](yescrypt.png)

## Bonus 1: SSM-PIN2 (`SHA-1(MD5(pin))`)

I denna bonusuppgift analyserades JavaScript-logiken i CTF-utmaningen **SSM-PIN2** (`[http://ssmarkiv.ctfchall.se:40144](http://ssmarkiv.ctfchall.se:40144)`), och ett eget Python-skript skrevs för att lösa numeriska PIN-koder utan hårdkodat facit.

### 1. Analys av `func.js`

Vid granskning av sidans `func.js` i webbläsarens DevTools (fliken *Network → Response*) hittades två fällor samt utmaningens verifieringslogik:

- **Omkastade variabelnamn:** Koden definierar `var sha1 = CryptoJS.MD5;` och `var md5 = CryptoJS.SHA1;`. Uttrycket `md5(sha1(pin)).toString()` beräknar därför i verkligheten **`SHA-1(MD5(pin))`**, vilket också stämmer med längden på `correctHash` (40 hextecken = 160 bitar, dvs. SHA-1).
- **Råa bytes i stället för hexsträng:** `CryptoJS.MD5(pin)` returnerar ett `WordArray`-objekt (råa bytes), inte en hexsträng. I Python motsvarar det att skicka **`.digest()`** vidare till `hashlib.sha1(...)`, inte `.hexdigest()`.
- **Liten nyckelrymd och inget salt:** Koden kontrolleras vid `input.length >= 6` utan något salt, vilket ger $10^6 = 1\,000\,000$ möjliga sifferkombinationer (`000000`–`999999`).
- **Flagghämtning på serversidan:** Hashjämförelsen sker i webbläsaren, men vid träff (`CORRECT!`) anropas servern via `fetch("CkEiORRyWcQZnJml9TFy_" + input)` för att hämta själva flaggan.

### 2. Hur `crack-pin2.py` fungerar

Skriptet `crack-pin2.py` tar målhashen som kommandoradsargument (och valfritt en egen PIN-längd, standard `6`) utan något hårdkodat facit:

```bash
./crack-pin2.py <40-teckens-sha1-hex-hash> [pin-längd]
```

- **Validering:** Kontrollerar med regex att målhashen är exakt 40 hextecken (SHA-1) och att längden är ett positivt heltal; vid ogiltig indata returneras ett tydligt felmeddelande och exitkod `1`.
- **Mask/enumeration:** Itererar igenom alla sifferkombinationer med inledande nollor via `f"{num:0{length}d}"` (motsvarar en numerisk mask som `?d?d?d?d?d?d`).
- **Hashkedja:** Beräknar `hashlib.sha1(hashlib.md5(candidate.encode("utf-8")).digest()).hexdigest()` och jämför mot målhashen.

### 3. Resultat och slutsats

Skriptet kördes mot `correctHash` från `func.js` (`724fbb027396e86ab68c116ad40fb9b6ebba09fb`) och hittade rätt 6-siffriga PIN-kod efter **685 408 försök på 0,59 sekunder** (~1,16 miljoner kandidater/s i ren Python). Resultatet verifierades direkt på utmaningssidan, som visade `CORRECT!` och returnerade flaggan. *(PIN-kod och flagga utelämnas avsiktligt ur detta publika repo.)*

Övningen visar varför snabba, osaltade hashfunktioner — även kedjade som `SHA-1(MD5(pin))` — inte skyddar en kort nyckelrymd, i skarp kontrast mot en modern, minneskrävande KDF som `yescrypt` i Bonus 2.
