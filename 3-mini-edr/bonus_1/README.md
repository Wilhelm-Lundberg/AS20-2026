# Bonus 1 – Slå upp en SHA-256-hash hos VirusTotal

Skriptet hämtar den senaste [filrapporten](https://docs.virustotal.com/reference/file-info).
Det skickar bara hashen och API-nyckeln till VirusTotal. Filen stannar på din dator.
Skapa ett kostnadsfritt [VirusTotal-konto](https://www.virustotal.com/) och hämta din nyckel i profilmenyn.

## Kör i GitHub Actions

1. Öppna **Settings → Secrets and variables → Actions → New repository secret** i repot.
2. Ange namnet `VT_API_KEY` och klistra in nyckeln som värde. Spara.
3. När arbetsflödet ligger på standardgrenen, välj **Actions → VirusTotal SHA-256 → Run workflow**.
   Välj en betrodd gren, fyll i hashen och starta körningen.
4. Läs resultatet i **lookup → Hämta filrapport**. Hashen kan synas i loggen.

Bara steget som kör skriptet får nyckeln som miljövariabel. Inga uppslag görs automatiskt vid push.

## Kör lokalt

Du behöver Python 3.8 eller senare. Inga externa paket krävs.
GitHub Secrets sätts inte automatiskt i din terminal. Kör från repots rot.
Exemplet använder SHA-256 för en tom fil. Skriv nyckeln vid den dolda prompten.

### Bash

```bash
read -rsp 'VirusTotal API-nyckel: ' VT_API_KEY
echo
export VT_API_KEY
python3 3-mini-edr/vt_lookup.py e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
unset VT_API_KEY
```

### PowerShell 7.1 eller senare

```powershell
$env:VT_API_KEY = Read-Host 'VirusTotal API-nyckel' -MaskInput
python 3-mini-edr/vt_lookup.py e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
Remove-Item Env:VT_API_KEY
```

## Tolka resultatet

| HTTP | Betydelse |
| --- | --- |
| 200 | Känd hash. Se hur många motorer som bedömde filen som skadlig eller misstänkt. Totalen inkluderar även exempelvis tidsgränsfel. |
| 404 | Hashen saknas. Det innebär ingen säkerhetsbedömning. |
| 401 / 403 | Kontrollera nyckeln respektive behörigheten. |
| 429 | Vänta tills kvoten förnyas. |

Varken noll detektioner eller en okänd hash garanterar en säker fil.
Returkod 0 betyder slutfört uppslag (200 eller 404), 1 betyder anrops- eller rapportfel och 2 betyder felaktig indata eller konfiguration.

Varje körning gör högst ett anrop utan automatiska omförsök.
[Gratisnivån](https://docs.virustotal.com/reference/public-vs-premium-api) tillåter
4 anrop per minut och 500 per dygn. Vid automatisering behöver alla körningar som delar nyckeln
samordnas. Vänta exempelvis 16 sekunder mellan anrop och håll reda på dygnskvoten.

## Säkerhetsåtgärder

Vid statisk kodanalys med Semgrep identifierades en
säkerhetsrisk i GitHub Actions-konfigurationen.

Referensen actions/checkout@v4 använde en föränderlig
versionstagg, vilket potentiellt kan möjliggöra en
supply chain-attack.

För att minska risken implementerades SHA-pinning genom
att låsa GitHub Action till en specifik commit med en
fullständig 40 tecken lång commit-SHA.

Ytterligare säkerhetsåtgärder:

- API-nyckeln hanteras genom GitHub Secrets.
- Behörigheter begränsas enligt Principle of Least Privilege.
- Användarens indata valideras innan API-anrop genomförs.
- Git-autentiseringsuppgifter sparas inte efter checkout.
- Arbetsflödet har en begränsad körningstid.
