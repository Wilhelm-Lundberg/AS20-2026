# Övning 1 – Informationsinsamling i Linux

## Syfte

Syftet med övningen är att lära sig automatisera
systeminventering i Linux med Bash samt använda
Git och GitHub för versionshantering och dokumentation.

## Innehåll

| Fil | Beskrivning |
|---|---|
| `script.sh` | Mitt ursprungliga Bash-skript för systeminventering |
| `linux-audit.sh` | Ett alternativt skript framtaget med AI-assistans |
| `dump.png` | Skärmdump från terminalen |
| `README.md` | Dokumentation av övningen |

## Funktionalitet

Det ursprungliga skriptet samlar in information om:

- Användare och aktiva sessioner.
- Operativsystem och kärnversion.
- Värdnamn och systeminformation.
- Filsystem och lagringsenheter.
- Processor och arbetsminne.
- Nätverkskonfiguration.
- Aktuellt skal och systemtid.

Resultatet presenteras direkt i terminalen med
färgkodade rubriker för ökad läsbarhet.

## Systemkrav

- Linux
- Bash
- Tillgång till de systemverktyg som skriptet använder

Övningen har genomförts i Kali Linux.

## Användning

Navigera till övningskatalogen från repositoryts rot.

```bash
cd 1-mini-linux
```

Gör skriptet körbart och starta det.

```bash
chmod +x script.sh
./script.sh
```

## Bonus 1 – Utökad systeminventering

Det ursprungliga skriptet har kompletterats med
ytterligare information inspirerad av LinPEAS
och HackTricks.

Tilläggen är markerade med en separat kommentar
i källkoden och omfattar information om aktuellt
skal samt systemets datum och tid.

## Bonus 2 – Digital signering av commits

Jag har konfigurerat Git för att signera commits
med en SSH-nyckel av typen Ed25519.

Flaggan `-t ed25519` anger vilken typ av nyckel
som ska genereras.

Den privata nyckeln används för att signera commits
lokalt. Den publika nyckeln registreras hos GitHub
som en signing key och används för att verifiera
signaturen.

En giltig signatur visas med märkningen **Verified**
på GitHub.

### Verifiering

Kontrollera Git-konfigurationen med följande kommandon.

```bash
git config --get commit.gpgsign
git config --get gpg.format
```

Förväntad utdata:

```text
true
ssh
```

[Exempel på verifierad commit](https://github.com/Wilhelm-Lundberg/AS20-2026/commit/a5bc351953c9174caa9965edef9fd5d601cd9e90)

## AI-assistans och reflektion

Som en kompletterande övning skapades även
`linux-audit.sh` med hjälp av AI.

Syftet var att jämföra min egen implementation
med en AI-genererad lösning och undersöka skillnader
i struktur, omfattning och kodens läsbarhet.

AI-genererad kod behöver granskas och verifieras
innan den används.

## Säkerhetsaspekter

Systeminventering kan innehålla känslig information
om användare, nätverk och systemkonfiguration.

Granska därför alltid utdata och skärmdumpar innan
de delas eller publiceras.

## Skärmdump

![Systeminventering i Kali Linux](dump.png)
