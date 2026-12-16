# Shadow Cracker

## Syfte

Shadow Cracker är ett Bash-skript utvecklat för kursen Applied Script. Syftet är att automatisera analys av Linux-lösenordshashar och testa deras styrka genom en ordlisteattack med John the Ripper. Skriptet tar emot en enskild shadow-post eller en fil med flera poster, utan hårdkodade lösenord eller facit.

## Så fungerar skriptet

1. Kontrollerar argument, nödvändiga verktyg och att passwd-filen är läsbar.
2. Skapar en tillfällig arbetskatalog och extraherar användarnamn och lösenordshashar med `awk`. Tomma och låsta lösenordsfält filtreras bort.
3. Identifierar yescrypt genom prefixet `$y$` och visar hashens parameterfält, salt och digest.
4. Använder `unshadow` för att kombinera passwd- och shadow-poster. Endast matchande användarnamn och hashvärden används vidare.
5. Kontrollerar att ordlistan RockYou finns. Om den endast finns i komprimerad form packas den upp till arbetskatalogen utan att originalfilen ändras.
6. Kör John the Ripper i ordlisteläge med hashformatet `crypt` och visar resultatet med `john --show`.
7. Raderar de tillfälliga filerna, inklusive den separata resultatfilen, när skriptet avslutas.

## Krav

- Bash och Kali Linux
- John the Ripper med `unshadow` och stöd för aktuellt hashformat
- `awk` och `gzip`
- RockYou: `/usr/share/wordlists/rockyou.txt` eller `/usr/share/wordlists/rockyou.txt.gz`

## Användning

Gör skriptet körbart:

```bash
chmod +x shadow_cracker.sh
```

Kör skriptet utan argument för att visa användningsinstruktionerna:

```bash
./shadow_cracker.sh
```

### Enskild shadow-post från labbmaskinen

```bash
./shadow_cracker.sh "$(sudo grep '^labtest:' /etc/shadow)"
```

Ersätt `labtest` med användarnamnet på det godkända testkontot.

### Shadow-fil

```bash
./shadow_cracker.sh shadow.txt
```

### Shadow-fil och separat passwd-fil

```bash
./shadow_cracker.sh shadow.txt passwd.txt
```

Om ingen passwd-fil anges används `/etc/passwd` som standard. Användarnamnen måste finnas i motsvarande passwd-fil.

## Resultat och begränsningar

John visar de lösenord som hittas i ordlistan. Ett uteblivet resultat betyder inte att lösenordet är omöjligt att knäcka, endast att den aktuella körningen inte hittade någon matchning. Yescrypt är avsiktligt resurskrävande, vilket kan göra testet långsamt. Stöd för olika hashalgoritmer beror på John-versionen och systemets bibliotek.

## Säkerhet och etik

Skriptet är avsett för utbildning och lösenordsgranskning på egna system eller i labbmiljöer där uttryckligt tillstånd finns. Lösenordshashar och återställda lösenord ska behandlas som känsliga uppgifter.
