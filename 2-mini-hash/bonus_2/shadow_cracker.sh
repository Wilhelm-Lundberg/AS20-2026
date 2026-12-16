#!/bin/bash

set -euo pipefail
umask 077

# Sökvägar
WORDLIST="/usr/share/wordlists/rockyou.txt"
PASSWDFILE="${2:-/etc/passwd}"

# Kontrollera argument och visa användningsinstruktioner
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    echo "Användning:"
    echo ""
    echo "Alternativ 1 - Enskild shadow-post:"
    echo './shadow_cracker.sh "$(sudo grep "^<username>:" /etc/shadow)"'
    echo ""
    echo "Alternativ 2 - Shadow-fil:"
    echo "./shadow_cracker.sh shadow.txt"
    echo ""
    echo "Alternativ 3 - Shadow-fil och separat passwd-fil:"
    echo "./shadow_cracker.sh shadow.txt passwd.txt"
    echo ""
    echo "Ersätt <username> med önskat användarnamn."
    exit 1
fi

# Kontrollera nödvändiga verktyg
for TOOL in john unshadow awk gzip; do
    if ! command -v "$TOOL" > /dev/null 2>&1; then
        echo "[!] $TOOL är inte installerat."
        exit 1
    fi
done

# Kontrollera passwd-filen
if [ ! -r "$PASSWDFILE" ]; then
    echo "[!] Kan inte läsa passwd-filen."
    exit 1
fi

# Skapa tillfälliga arbetsfiler
WORKDIR=$(mktemp -d)
SHADOWFILE="$WORKDIR/shadow.txt"
HASHFILE="$WORKDIR/hashes.txt"
COMBINEDFILE="$WORKDIR/combined.txt"
JOHNFILE="$WORKDIR/john_input.txt"
POTFILE="$WORKDIR/john.pot"

# Ta bort arbetsfiler vid avslut
trap 'rm -rf -- "$WORKDIR"' EXIT

# Läs shadow-fil eller shadow-rad
if [ -f "$1" ]; then
    echo "[*] Läser shadow-fil..."
    cat -- "$1" > "$SHADOWFILE"
else
    echo "[*] Läser shadow-rad..."
    printf '%s\n' "$1" > "$SHADOWFILE"
fi

# Extrahera användarnamn och hash
awk -F: 'NF >= 2 && $1 != "" && $2 != "" && $2 !~ /^[!*]/ {
    print $1 ":" $2
}' "$SHADOWFILE" > "$HASHFILE"

# Kontrollera att hashposter finns
if [ ! -s "$HASHFILE" ]; then
    echo "[!] Inga giltiga hashposter hittades."
    exit 1
fi

# Analysera yescrypt-hashar
echo ""
echo "[*] Analyserar hashformat..."

awk -F: '{
    print "Användare: " $1

    if ($2 ~ /^\$y\$/) {
        split($2, hash, /\$/)

        print "Algoritm:   yescrypt"
        print "Prefix:     $" hash[2] "$"
        print "Parametrar: " hash[3]
        print "Salt:       " hash[4]
        print "Digest:     " hash[5]
    } else {
        print "Algoritm: Annat hashformat"
    }

    print ""
}' "$HASHFILE"

# Kombinera passwd- och shadow-filerna
echo "[*] Kör unshadow..."

unshadow "$PASSWDFILE" "$SHADOWFILE" > "$COMBINEDFILE"

# Behåll endast matchande användare och hashvärden
awk -F: 'NR == FNR {
    hashes[$1] = $2
    next
}
($1 in hashes) && $2 == hashes[$1] {
    print
}' "$HASHFILE" "$COMBINEDFILE" > "$JOHNFILE"

# Kontrollera resultatet från unshadow
if [ ! -s "$JOHNFILE" ]; then
    echo "[!] Inga matchande användare och hashvärden hittades."
    exit 1
fi

if [ "$(wc -l < "$HASHFILE")" -ne "$(wc -l < "$JOHNFILE")" ]; then
    echo "[!] Vissa shadow-poster saknar en matchande passwd-post."
fi

# Kontrollera ordlistan
if [ ! -r "$WORDLIST" ]; then
    if [ -r "${WORDLIST}.gz" ]; then
        echo "[*] Packar upp RockYou..."

        gzip -dc "${WORDLIST}.gz" > "$WORKDIR/rockyou.txt"
        WORDLIST="$WORKDIR/rockyou.txt"
    else
        echo "[!] Ordlistan hittades inte."
        exit 1
    fi
fi

# Kör John the Ripper
echo "[*] Startar John the Ripper..."

john --format=crypt \
     --wordlist="$WORDLIST" \
     --pot="$POTFILE" \
     "$JOHNFILE"

# Visa resultat
echo ""
echo "[*] Resultat:"

john --show \
     --format=crypt \
     --pot="$POTFILE" \
     "$JOHNFILE"

