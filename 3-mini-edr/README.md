# Övning 3 – Test av Microsoft Defender med EICAR

Uppgiften är att undersöka hur Microsoft Defender reagerar på den ofarliga EICAR-testfilen och vilka händelser som registreras i Windows.

## Kör skripten

Öppna PowerShell i mappen `3-mini-edr` på en Windows-dator med Python 3 installerat. Kör kommandona i tur och ordning.

```powershell
python .\av-test.py
.\get-telemetry.ps1
```

Python-skriptet beräknar SHA-256, skapar testfilen i Hämtade filer och kontrollerar efter 10 sekunder om den går att läsa. PowerShell-skriptet visar de fyra senaste händelserna med ID 1116 eller 1117. Kontrollera tid och filsökväg för att skilja testet från tidigare körningar.

## Resultat

Filen låg kvar efter det automatiska testet. Vid en manuell genomsökning med `Start-MpScan` loggade Defender följande den 17 december 2026.

| Tid | Händelse-ID | Loggat resultat |
| --- | --- | --- |
| 15:25:08 | 1116 | Hotnamn: `Virus:DOS/EICAR_Test_File` |
| 15:25:21 | 1117 | Åtgärd: Karantän (slutförd) |

[Visa skärmbilden från testet (dump.png)](./dump.png)
