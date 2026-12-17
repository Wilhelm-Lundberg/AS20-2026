#!/usr/bin/env python3

"""Testar AV/EDR-respons i Windows med EICAR-testfilen."""

import platform
import hashlib
import time
import sys
from pathlib import Path

# Färger för terminalen
GREEN = "\033[92m"
YELLOW = "\033[93m"
RED = "\033[91m"
RESET = "\033[0m"

# Avskiljande linje
line = "=" * 62

# Kontrollera operativsystem
system = platform.system()

if system == "Windows":
    print(GREEN + line)
    print(f"[---] OS är: {system} {platform.release()} version {platform.version()}")
    print(line)

elif system == "Linux":
    print("Linux upptäckt. Detta script är avsett för Windows.")
    sys.exit()

elif system == "Darwin":
    print("macOS upptäckt. Detta script är avsett för Windows.")
    sys.exit()

else:
    print(f"Okänt operativsystem ({system}). Avbryter körning.")
    sys.exit()

# EICAR-teststräng
eicar_str = r"X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*"

# Beräkna SHA-256
sha256_hash = hashlib.sha256(eicar_str.encode("ascii")).hexdigest()

# Skapa testfil
fil = Path.home() / "Downloads" / "AV-TEST-NOT-DANGEROUS.txt"

try:
    fil.write_bytes(eicar_str.encode("ascii"))

except OSError as e:
    print(YELLOW + "[!!!] Filen kunde inte skapas.")
    print(f"[!!!] Felmeddelande: {e}" + RESET)
    sys.exit(1)

# Skriv ut information
print(f"[+++] Fil skapad i Hämtade filer: {fil}")
print(f"[***] EICAR SHA-256: {sha256_hash}")
print(f"[***] VirusTotal: https://www.virustotal.com/gui/file/{sha256_hash}")
print(line + RESET)

# Vänta på AV/EDR-respons
print(YELLOW + "\n[...] Ger AV möjlighet att detektera och karantänisera testfilen ...")

# Animerad progressbar i 10 sekunder
for i in range(21):
    progress = "#" * i + " " * (20 - i)
    procent = i * 5

    print(f"\r[{progress}] {procent}%", end="", flush=True)

    if i < 20:
        time.sleep(0.5)

print()
print(line)

# Kontrollera om filen fortfarande finns kvar
try:
    with open(fil, "r", encoding="ascii") as f:
        fil_innehåll = f.read()

    if fil_innehåll == eicar_str:
        print(RED + "[!!!] EICAR-filen finns fortfarande kvar.")
        print("[!!!] Testfilen har inte tagits bort av antivirusprogrammet.")
        print("\n[---] Automatisk detektering kunde inte bekräftas.")

    else:
        print(YELLOW + "[!] Filens innehåll har förändrats.")

except OSError as e:
    print(YELLOW + "[!!!] Filen kunde inte läsas!")
    print("[!!!] Antivirus har möjligen tagit bort eller karantänat filen.")
    print(f"[!!!] Felmeddelande: {e}")

    print(GREEN + "\n[---] Möjlig AV/EDR-respons. Kontrollera skyddshistoriken.")

except Exception as e:
    print(RED + f"[!!!] Ett oväntat fel uppstod: {e}")

# Återställ terminalens färg
print(RESET, end="")

# Återställ terminalens färg
print(RESET, end="")