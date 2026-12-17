# Övning 3 – Test av Microsoft Defender med EICAR

Syftet är att undersöka hur Microsoft Defender reagerar på den ofarliga EICAR-testfilen och vilka händelser som registreras i Windows.

## Kör skripten

Öppna PowerShell i mappen `3-mini-edr` på en Windows-dator med Python 3 installerat. Kör kommandona i tur och ordning.

```powershell
python .\av-test.py
.\get-telemetry.ps1
```

Python-skriptet beräknar teststrängens SHA-256, skriver ut en [länk till VirusTotal](https://www.virustotal.com/gui/file/275a021bbfb6489e54d471899f7db9d1663fc695ec2fe2a2c4538aabf651fd0f) och skapar testfilen i Hämtade filer. Efter 10 sekunder försöker skriptet läsa filen och jämföra innehållet med EICAR-strängen.

PowerShell-skriptet visar de fyra senaste händelserna med ID 1116 eller 1117 i Defender-loggen. Kontrollera tidpunkt och filsökväg för att hitta rätt körning.

## Resultat

Testet fungerade som avsett. Microsoft Defender upptäckte EICAR-testfilen automatiskt och satte den i karantän. Ingen manuell genomsökning behövdes.

Efter 10 sekunder kunde Python-skriptet inte längre läsa filen. Skriptet hanterade läsfelet och avslutades utan att krascha.

| Händelse-ID | Loggat resultat |
| --- | --- |
| 1116 | Hotnamn: `Virus:DOS/EICAR_Test_File` |
| 1117 | Åtgärd: Karantän |

![Skärmdump av testet](dump2.png)
![När det inte funkar](dump.png)