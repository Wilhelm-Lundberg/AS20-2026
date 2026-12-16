#!/bin/bash
# set -e
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
XX=$'\033[0m'
echo ""
echo "${YELLOW}=========================================="
echo "            SYSTEMINFO - LINUX"
echo "==========================================${XX}"
echo ""
echo "${GREEN}[*] --- Användare ---${XX}"
echo "$USER"
echo ""
echo "${GREEN}[*] --- Användare med aktivt shell ---${XX}"
cat /etc/passwd | grep "sh$"
echo ""
echo "${GREEN}[*] --- Inloggade användare ---${XX}"
w
echo ""
echo "${GREEN}[*] --- Systeminfo ---${XX}"
uname -a
echo ""
hostnamectl
echo ""
echo "${GREEN}[*] --- Filsystem ---${XX}"
df -h
echo ""
lsblk -o NAME,SIZE,MODE,SERIAL,TYPE,MOUNTPOINTS
echo ""
echo "${GREEN}[*] --- CPU & RAM Info ---${XX}"
lscpu | grep "Model name"
echo ""
free -h
echo ""
echo "${GREEN}[*] --- Nätverksinfo ---${XX}"
ip a
echo ""
echo "${GREEN}[*] --- Publik IP-adress ---${XX}"
curl ifconfig.me
echo ""
echo ""
echo "${GREEN}[*] --- Öppna sockets ---${XX}"
ss -tulnap
echo ""
echo "${YELLOW}=========================================="
echo ""
# Extra kommandon från Linpeas/Hacktricks:
echo "${GREEN}[*] --- Shell ---${XX}"
(env || set) 2>/dev/null | grep '^SHELL='
echo ""
echo "${GREEN}[*] --- Datum ---${XX}"
date 2>/dev/null
echo ""
echo "${YELLOW}=========================================="