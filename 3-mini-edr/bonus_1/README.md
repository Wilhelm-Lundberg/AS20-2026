# Bonus 1 – Slå upp en SHA-256-hash hos VirusTotal

`vt_lookup.py` tar emot en SHA-256-hash som argument och visar hur många analysmotorer som har flaggat filen som skadlig eller misstänkt. Skriptet hämtar den senaste [filrapporten från VirusTotal](https://docs.virustotal.com/reference/file-info). Filen laddas aldrig upp.

## Kör lokalt

Du behöver Python 3.8 eller senare och en API-nyckel från ett [VirusTotal-konto](https://www.virustotal.com/). Hämta nyckeln i profilmenyn. Skriptet använder bara Pythons standardbibliotek.

### 1. Gå till skriptets katalog

Kör från repots rot.

```sh
cd 3-mini-edr/bonus_1
```

### 2. Läs in API-nyckeln

Välj kommandona för ditt skal. Ange nyckeln när du får frågan. Inmatningen är dold eller maskerad. Lägg aldrig nyckeln i källkoden eller i Git.

#### Zsh

```zsh
read -rs "VT_API_KEY?VirusTotal API-nyckel: "
echo
export VT_API_KEY
```

#### Bash

```bash
read -rsp 'VirusTotal API-nyckel: ' VT_API_KEY
echo
export VT_API_KEY
```

#### PowerShell 7.1 eller senare

```powershell
$env:VT_API_KEY = Read-Host 'VirusTotal API-nyckel' -MaskInput
```

### 3. Slå upp en hash

Exemplet använder SHA-256 för en tom fil. Byt ut hashen för att göra ett annat uppslag. Om Python 3 startas med `python` på din dator, använd det i stället för `python3`.

```sh
python3 vt_lookup.py e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
```

Resultat från den lokala testkörningen

```text
HTTP 200 – Känd hash hos VirusTotal: e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
Skadlig: 0 | Misstänkt: 0 | Totalt antal svar: 73
Inga flaggningar i rapporten. Det garanterar inte att filen är säker.
```

För att testa en rapport med detektioner kan du slå upp hashen för EICAR-testfilen. Du behöver bara hashen.

```sh
python3 vt_lookup.py 275a021bbfb6489e54d471899f7db9d1663fc695ec2fe2a2c4538aabf651fd0f
```

### 4. Ta bort nyckeln från terminalsessionen

Kör `unset VT_API_KEY` i Zsh eller Bash. I PowerShell använder du `Remove-Item Env:VT_API_KEY`.

## Så fungerar uppslaget

Skriptet tar bort omgivande blanksteg och kontrollerar att argumentet består av exakt 64 hexadecimala tecken. Om formatet är fel eller API-nyckeln saknas avslutas skriptet före anropet.

Vid giltig indata skickar skriptet en HTTP GET-förfrågan till `https://www.virustotal.com/api/v3/files/{sha256}` med nyckeln från `VT_API_KEY` i HTTP-headern `x-apikey`. Vid träff läser det `data.attributes.last_analysis_stats` från JSON-svaret.

| HTTP-status | Betydelse |
| --- | --- |
| 200 | Rapporten hittades. Totalen omfattar alla svarskategorier, även tidsgränsfel. |
| 404 | VirusTotal saknar en rapport för hashen. Filens säkerhet är okänd. |
| 401 | Autentiseringen misslyckades. Kontrollera API-nyckeln. |
| 403 | Åtkomst nekad. Kontrollera behörigheten. |
| 429 | Anropsgränsen är nådd. Vänta tills kvoten förnyas. |

**Returkoder** – `0` betyder slutfört uppslag (200 eller 404), `1` betyder anrops- eller rapportfel och `2` betyder felaktig indata eller konfiguration. Returkoden anger om uppslaget lyckades. En rapport med detektioner ger också `0`.

Varje körning gör högst ett anrop utan automatiska omförsök. [Gratisnivån](https://docs.virustotal.com/reference/public-vs-premium-api) tillåter 4 anrop per minut och 500 per dygn. Vid automatisering behöver körningar som delar nyckel samordnas för att hålla båda gränserna.

## Testresultat

Alla åtta lokala tester gav förväntat resultat. Antalet svar och detektioner kan ändras över tid.

| Test | Observerat resultat |
| --- | --- |
| Inget argument | Skriptet meddelade att argumentet sha256 krävs. |
| För kort hash (`abc123`) | Valideringen avvisade hashen. |
| Giltig hash utan API-nyckel | Skriptet bad om miljövariabeln `VT_API_KEY`. |
| Inläsning av miljövariabel | Python kunde läsa en nyckel utan att skriva ut den. |
| Tom fil | HTTP 200. Av 73 svar var 0 skadliga och 0 misstänkta. |
| Slumpmässig hash från `openssl rand -hex 32` | HTTP 404. Hashen var okänd. |
| EICAR-testfil | Av 73 svar var 65 skadliga och 0 misstänkta. |
| Tillfälligt ogiltig API-nyckel | HTTP 401. Skriptet visade ett autentiseringsfel. |

HTTP 429 testades separat med ett simulerat API-svar för att undvika att förbruka kvoten.

## Valfritt – kör via GitHub Actions

Arbetsflödet i `.github/workflows/vt-lookup.yml` kör samma skript manuellt. GitHub Secrets blir inte automatiskt tillgängliga i den lokala terminalen.

1. Öppna **Settings → Secrets and variables → Actions → New repository secret** i repot.
2. Ange namnet `VT_API_KEY`, klistra in nyckeln som värde och spara.
3. När arbetsflödet finns på standardgrenen, välj **Actions → VirusTotal SHA-256 → Run workflow**.
4. Välj en betrodd gren, ange hashen och starta körningen.
5. Läs resultatet under **lookup → Hämta filrapport**. Hashen kan synas i loggen.

### Säkerhet i arbetsflödet

Semgrep flaggade den flyttbara taggen `actions/checkout@v4`. Därför låstes `actions/checkout` till en specifik commit med en fullständig 40 tecken lång SHA. Det förhindrar att en flyttad tagg ändrar vilken kod som körs.

- Bara steget som kör Python-skriptet får `VT_API_KEY` som miljövariabel.
- Arbetsflödets token har läsbehörighet till repots innehåll (`contents: read`).
- `persist-credentials: false` hindrar checkout från att spara Git-uppgifter för senare steg.
- Jobbets tidsgräns är två minuter.
