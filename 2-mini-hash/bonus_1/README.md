# Hash Cracker

Hash Cracker är ett Bash-script utvecklat inom kursen Applied Script CS26.
Scriptet använder Hashcat för att identifiera lösenord bakom hashvärden
genererade med algoritmen `SHA1(MD5_BIN(password))`.

## Hur fungerar scriptet?

1. Användaren anger ett hashvärde.
2. Hashvärdet valideras för att säkerställa att det består av 40 hexadecimala tecken.
3. Hashcat genomför en maskbaserad brute-force-attack mot alla möjliga sexsiffriga lösenord (000000–999999).
4. Resultatet hämtas från Hashcat och presenteras i terminalen.
5. Om en matchning hittas visas både hashvärdet och lösenordet.

## Krav

- Linux
- Bash
- Hashcat med stöd för hash-recept

## Användning

1. Öppna en terminal och navigera till katalogen där scriptet finns.
2. Gör scriptet körbart:

   ```bash
   chmod +x hash_cracker.sh
   ```

3. Starta scriptet:

   ```bash
   ./hash_cracker.sh
   ```

4. Ange ett hashvärde på 40 hexadecimala tecken från din egen testmiljö när
   scriptet frågar efter det och tryck på Enter.
5. Vänta tills Hashcat har slutfört sökningen. Resultatet visas automatiskt
   i terminalen. Om ingen matchning hittas visas ett felmeddelande.

> Exemplen utgår från att scriptet heter `hash_cracker.sh`. Anpassa filnamnet
> vid behov. Hashcat behöver vara installerat innan scriptet körs.

Scriptet är avsett för utbildningssyften och lösenordstestning i
auktoriserade miljöer.
