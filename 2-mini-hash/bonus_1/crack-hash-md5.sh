#!/bin/bash

# Färger
RED='\033[1;31m'
GREEN='\033[1;32m'
CYAN='\033[1;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

clear

echo -e "${CYAN}========================================"
echo "           HASH CRACKER"
echo "         Applied Script CS26"
echo -e "========================================${NC}"

echo
read -rp "$(echo -e "${YELLOW}[?] Ange hash: ${NC}")" hash

# Validera hashen
if [[ ! "$hash" =~ ^[a-fA-F0-9]{40}$ ]]; then
    echo -e "${RED}[-] Ogiltigt hashformat!${NC}"
    exit 1
fi

echo -e "${CYAN}[*] Startar Hashcat...${NC}"
echo

# Kör Hashcat
hashcat -m 4000 --hash-recipe 'sha1(md5_bin(pass))' \
    -a 3 "$hash" '?d?d?d?d?d?d'

# Hämta resultat
result=$(hashcat -m 4000 \
    --hash-recipe 'sha1(md5_bin(pass))' \
    "$hash" --show --quiet)

echo
echo -e "${CYAN}============ RESULTAT ============${NC}"

if [[ -n "$result" ]]; then
    password="${result##*:}"

    echo -e "${GREEN}[+] Hash knäckt!${NC}"
    echo -e "${YELLOW}Hash:${NC}       $hash"
    echo -e "${YELLOW}Lösenord:${NC}   $password"
else
    echo -e "${RED}[-] Inget lösenord hittades.${NC}"
fi

echo -e "${CYAN}==================================${NC}"
