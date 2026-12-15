#!/usr/bin/env bash
# Read-only inventory and security checks for the local Linux host.
set -u
export LC_ALL=C

usage() {
    printf 'Usage: %s [--help]\nPrint a local Linux inventory and security report to stdout.\n' "${0##*/}"
}

case "${1-}" in
    -h|--help) usage; exit 0 ;;
esac
if (( $# != 0 )); then
    usage >&2
    exit 2
fi
if [[ $(uname -s) != Linux ]]; then
    printf 'This script requires Linux.\n' >&2
    exit 1
fi

bold_cyan='' cyan='' green='' yellow='' magenta='' reset=''
if [[ -t 1 && ${TERM:-dumb} != dumb && -z ${NO_COLOR:-} ]]; then
    bold_cyan=$'\e[1;36m'
    cyan=$'\e[36m'
    green=$'\e[32m'
    yellow=$'\e[33m'
    magenta=$'\e[35m'
    reset=$'\e[0m'
fi

section() {
    printf '\n%s== %s ==%s\n' "$bold_cyan" "$1" "$reset"
}

finding() {
    local status=$1 format=$2 color
    shift 2
    case "$status" in
        OK) color=$green ;;
        REVIEW) color=$yellow ;;
        UNKNOWN) color=$magenta ;;
        INFO) color=$cyan ;;
    esac
    printf '%s[%s]%s ' "$color" "$status" "$reset"
    printf "$format\n" "$@"
}

show() {
    local label=$1
    shift
    printf '\n%s-- %s --%s\n' "$cyan" "$label" "$reset"
    if ! command -v "$1" >/dev/null 2>&1; then
        printf 'Unavailable (%s missing)\n' "$1"
    elif ! "$@" 2>&1; then
        printf 'Could not collect %s completely.\n' "$label"
    fi
}

check_sysctl() {
    local path=$1 expected=$2 label=$3 observed
    if ! { read -r observed < "$path"; } 2>/dev/null; then
        finding UNKNOWN '%s (unavailable)' "$label"
    elif [[ $observed == "$expected" ]]; then
        finding OK '%s (%s)' "$label" "$observed"
    else
        finding REVIEW '%s (found %s, expected %s)' "$label" "$observed" "$expected"
    fi
}

check_permissions() {
    local path=$1 forbidden=$2 details mode uid gid
    if ! details=$(stat -Lc '%a %u %g' -- "$path" 2>/dev/null); then
        finding UNKNOWN '%s (ownership and permissions unavailable)' "$path"
        return
    fi
    read -r mode uid gid <<< "$details"
    if [[ ! $mode =~ ^[0-7]{3,4}$ || ! $uid =~ ^[0-9]+$ || ! $gid =~ ^[0-9]+$ ]]; then
        finding UNKNOWN '%s (invalid ownership or permissions data)' "$path"
    elif [[ $uid != 0 ]] || (( (8#$mode & forbidden) != 0 )); then
        finding REVIEW '%s expected root ownership and restricted permissions (UID %s, GID %s, mode %s)' \
            "$path" "$uid" "$gid" "$mode"
    else
        finding OK '%s (UID %s, GID %s, mode %s)' "$path" "$uid" "$gid" "$mode"
    fi
}

section 'System'
show 'Host name and kernel' uname -snrm
if [[ -r /etc/os-release ]]; then
    show 'Distribution' awk '/^(PRETTY_NAME|VERSION_ID)=/' /etc/os-release
fi

section 'Hardware'
show 'CPU' lscpu | sed '/^[[:blank:]]*Flags:/d'
show 'Memory and swap' free -h
show 'Block devices' lsblk -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINT,MODEL
show 'Filesystem usage' df -h -x tmpfs -x devtmpfs

section 'Network'
if command -v ip >/dev/null 2>&1; then
    show 'Interfaces and addresses' ip -brief address
    show 'IPv4 routes' ip -4 route show
    show 'IPv6 routes' ip -6 route show
else
    show 'Interfaces and addresses' ifconfig -a
    show 'IPv4 routes' route -n
    show 'IPv6 routes' route -A inet6 -n
fi
if command -v ss >/dev/null 2>&1; then
    show 'Listening TCP sockets and bound UDP sockets' ss -lntu
else
    show 'Listening TCP sockets and bound UDP sockets' netstat -lntu
fi
show 'Resolver configuration' awk '/^(nameserver|search|domain)[[:space:]]/' /etc/resolv.conf

section 'Potential security issues'
printf 'REVIEW marks findings to investigate. UNKNOWN means the check could not run.\n'
check_sysctl /proc/sys/kernel/randomize_va_space 2 'Full address space layout randomization'
check_sysctl /proc/sys/fs/protected_hardlinks 1 'Hard link protection'
check_sysctl /proc/sys/fs/protected_symlinks 1 'Symlink protection'
check_permissions /etc/passwd 0022
check_permissions /etc/shadow 0037

shopt -s nullglob
cpu_status_files=(/sys/devices/system/cpu/vulnerabilities/*)
if (( ${#cpu_status_files[@]} == 0 )); then
    finding UNKNOWN 'No kernel CPU vulnerability entries available.'
fi
for path in "${cpu_status_files[@]}"; do
    if ! { read -r status < "$path"; } 2>/dev/null; then
        finding UNKNOWN 'CPU %s (status unavailable)' "${path##*/}"
        continue
    fi
    case "$status" in
        Vulnerable*) result=REVIEW ;;
        'Not affected'*) result=OK ;;
        *) result=INFO ;;
    esac
    finding "$result" 'CPU %s: %s' "${path##*/}" "$status"
done

printf '\nPackage advisories require distribution-specific security data.\n'
