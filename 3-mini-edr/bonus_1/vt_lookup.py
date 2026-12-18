"""Hämta den senaste filrapporten från VirusTotal via SHA-256."""

import argparse
import http.client
import json
import os
import re
import sys


def lookup(digest, api_key):
    connection = http.client.HTTPSConnection("www.virustotal.com", timeout=10)
    try:
        connection.request("GET", f"/api/v3/files/{digest}",
                           headers={"x-apikey": api_key})
        response = connection.getresponse()
        if response.status != 200:
            return response.status, None
        return 200, json.load(response)["data"]["attributes"]["last_analysis_stats"]
    finally:
        connection.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sha256", help="64 hexadecimala tecken")
    digest = parser.parse_args().sha256.strip().lower()
    if not re.fullmatch(r"[a-f0-9]{64}", digest):
        parser.error("SHA-256 måste bestå av exakt 64 hexadecimala tecken.")

    key = os.getenv("VT_API_KEY", "").strip()
    if not key:
        parser.error("Ange API-nyckeln i miljövariabeln VT_API_KEY.")
    if not key.isascii() or not key.isalnum():
        parser.error("Kontrollera formatet på VT_API_KEY.")

    try:
        status, stats = lookup(digest, key)
        if status == 404:
            print("HTTP 404 – Okänd hash hos VirusTotal. Filens säkerhet är okänd.")
            return 0
        if status != 200:
            errors = {
                401: "Autentiseringen misslyckades. Kontrollera VT_API_KEY.",
                403: "Åtkomst nekad. Kontrollera API-behörigheten.",
                429: "Anropsgränsen är nådd. Vänta tills kvoten förnyas.",
            }
            print(f"HTTP {status} – {errors.get(status, 'Uppslaget misslyckades.')}",
                  file=sys.stderr)
            return 1

        if not isinstance(stats, dict) or any(
            type(n) is not int or n < 0 for n in stats.values()
        ):
            raise ValueError
        malicious = stats["malicious"]
        suspicious = stats["suspicious"]
        total = sum(stats.values())
    except (OSError, http.client.HTTPException):
        print("Kunde inte nå VirusTotal eller läsa hela svaret.", file=sys.stderr)
        return 1
    except (KeyError, TypeError, ValueError):
        print("VirusTotal returnerade en ogiltig eller ofullständig rapport.",
              file=sys.stderr)
        return 1

    print(f"HTTP 200 – Känd hash hos VirusTotal: {digest}")
    print(f"Skadlig: {malicious} | Misstänkt: {suspicious} | Totalt antal svar: {total}")
    if not malicious and not suspicious:
        print("Inga flaggningar i rapporten. Det garanterar inte att filen är säker.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
