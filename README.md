# Applied Script – AS20 2026

**Frans Schartaus Handelsinstitut**
IT- och cybersäkerhetsspecialist, CS26
Författare: Wilhelm Lundberg

## Om projektet

Detta repository innehåller mina övningar och bonusuppgifter
från kursen Applied Script (20 YH-poäng).

Övningarna behandlar automatisering, systemadministration,
IT-säkerhet, versionshantering och säker mjukvaruutveckling
med Bash, Python, PowerShell och GitHub Actions.

## Övningar

| Övning | Innehåll | Teknik |
|---|---|---|
| [Övning 1](1-mini-linux/README.md) | Systeminventering i Linux och versionshantering | Bash, Git |
| [Övning 2](2-mini-hash/README.md) | Lösenordssäkerhet och hashfunktioner | Bash, Python |
| [Övning 3](3-mini-edr/README.md) | Test och analys av Microsoft Defender | Python, PowerShell |

Varje övningskatalog innehåller separat dokumentation,
instruktioner och tillhörande filer.

## Bonusuppgifter

### Övning 1 – Linux och GitHub

- **Bonus 1 – Utökad systeminventering**
  Utökning av det ursprungliga Bash-skriptet med
  ytterligare systeminformation inspirerad av
  LinPEAS och HackTricks.

- **Bonus 2 – Digital signering av commits**
  Konfiguration av SSH-baserad signering med Ed25519
  för att verifiera commits på GitHub.

  [Exempel på verifierad commit](https://github.com/Wilhelm-Lundberg/AS20-2026/commit/a5bc351953c9174caa9965edef9fd5d601cd9e90)

### Övning 2 – Lösenordssäkerhet

- [Bonus 1 – SSM-PIN2](2-mini-hash/bonus_1/README.md)
- [Bonus 2 – Yescrypt](2-mini-hash/bonus_2/README.md)

### Övning 3 – Antivirus och automatiserade säkerhetskontroller

- **[Bonus 1 – VirusTotal API](3-mini-edr/bonus_1/README.md)**
  Ett Python-skript som hämtar information om en
  SHA-256-hash via VirusTotals API och presenterar
  en sammanfattning av analysresultatet.

  API-nyckeln hanteras genom miljövariabler eller
  GitHub Secrets.

- **[Bonus 2 – GitHub Actions och ClamAV](3-mini-edr/bonus_2/README.md)**
  En automatiserad CI-pipeline som genomsöker
  repositoryts filer med ClamAV.

  Branch protection och obligatoriska statuskontroller
  förhindrar att ändringar med underkända kontroller
  mergas till main.

## GitHub Actions

| Workflow | Funktion | Aktivering |
|---|---|---|
| [VirusTotal SHA-256](.github/workflows/vt-lookup.yml) | Hämtar filrapporter från VirusTotal | Manuell |
| [Malware Scan](.github/workflows/malware-scan.yml) | Genomsöker repositoryt med ClamAV | Push och Pull Request mot main |

### Verifierade testresultat

- [Godkänd VirusTotal-körning](https://github.com/Wilhelm-Lundberg/AS20-2026/actions/runs/50272753857)
- [Underkänd ClamAV-kontroll vid negativt test](https://github.com/Wilhelm-Lundberg/AS20-2026/actions/runs/50280279197)
- [Godkänd ClamAV-kontroll efter korrigering](https://github.com/Wilhelm-Lundberg/AS20-2026/actions/runs/50280785461)

## Säkerhet

Övningarna är genomförda i utbildningssyfte.

- Hantera API-nycklar och andra hemligheter utanför källkoden.
- Använd endast testdata och system som du har tillstånd att testa.
- Undvik att versionshantera känsliga uppgifter.
- Granska skript innan de körs.

## Exempel på körning

![Skärmdump](dump.png)

## Individuellt programmeringsprojekt

Mitt individuella examinationsprojekt finns i ett
separat repository.

[SSH Sentinel](https://github.com/Wilhelm-Lundberg/SSH_Sentinel)

Ett Bash-baserat verktyg som automatiserar analysen
av SSH-loggar och identifierar potentiella
brute-force-försök med konfigurerbara tröskelvärden.