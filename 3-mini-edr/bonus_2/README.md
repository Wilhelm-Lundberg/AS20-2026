# Bonus 2 – Automatisk skanning med ClamAV i GitHub Actions

I [pull request #2](https://github.com/Wilhelm-Lundberg/AS20-2026/pull/2) testade jag om GitHub blockerar en merge till `main` när ClamAV upptäcker den ofarliga EICAR-testfilen. GitHub blockerade först ändringen och tillät sedan merge när jag hade tagit bort filen.

## Så fungerar kontrollen

Arbetsflödet [Malware Scan](../../.github/workflows/malware-scan.yml) körs vid push till `main` och vid pull requests mot `main`. Jobbet **ClamAV Scan** hämtar koden på en Ubuntu-maskin, installerar ClamAV och uppdaterar virussignaturerna med `freshclam`. Därefter skannar `clamscan` filerna i repot och dess undermappar, med undantag för `.git`.

Jag aktiverade regeluppsättningen **Protect main** och krävde både en pull request och en godkänd **ClamAV Scan**. Det är den regeln som gör att en misslyckad skanning spärrar merge-knappen.

## Test och resultat

Jag skapade branchen `test-eicar` från `main` och lade till `eicar.com.txt`. Eftersom repots `.gitignore` innehåller `*.txt` använde jag `git add -f eicar.com.txt` för just den filen. När jag öppnade min pull request hittade ClamAV signaturen `Eicar-Test-Signature`.

Jag tog sedan bort filen med `git rm eicar.com.txt`, gjorde en ny commit och pushade till samma branch. GitHub körde då kontrollen igen på samma pull request.

| Körning i GitHub Actions | Skannade filer | Träffar | Exitkod | Merge till `main` |
| --- | ---: | ---: | ---: | --- |
| [#2 – Med EICAR](https://github.com/Wilhelm-Lundberg/AS20-2026/actions/runs/50280279197/job/155084525823) | 28 | 1 | 1 | Blockerad |
| [#3 – Efter borttagning](https://github.com/Wilhelm-Lundberg/AS20-2026/actions/runs/50280785461/job/155086262000) | 27 | 0 | 0 | Tillåten |

## Skärmdumpar

### 1. GitHub blockerar merge

![Pull request #2 med underkänd ClamAV Scan och inaktiverad merge-knapp](dump1.webp)

### 2. ClamAV hittar EICAR-testfilen

![Loggen för körning 2 visar Eicar-Test-Signature FOUND, en träff och exitkod 1](dump2.webp)

### 3. GitHub tillåter merge efter att testfilen tagits bort

![Samma pull request efter den andra committen med godkänd kontroll och aktiv merge-knapp](dump3.webp)

### 4. ClamAV skannar 27 filer utan träff

![Loggen för körning 3 visar 27 skannade filer och noll infekterade filer](dump4.webp)
