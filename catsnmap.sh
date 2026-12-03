#!/bin/sh
# Cat's Nmap 1.0 — © AC Kondo 1999–2026
command -v nc >/dev/null 2>&1 || { echo 'Netcat (nc) is required.'; exit 1; }
common='21 22 23 25 53 80 110 139 143 443 445 3306 3389 5432 8080 8443'
web='80 443 8000 8080 8443 8888'
get_target() {
    printf 'Authorized target hostname or IP: '
    IFS= read -r target || return 1
    case "$target" in ''|-*|*[!a-zA-Z0-9.:_-]*) echo 'Invalid target.'; return 1;; esac
}
scan() {
    printf '\nScanning %s (TCP)\n' "$target"
    for port in $1; do
        case "$port" in ''|*[!0-9]*) echo "Invalid port: $port"; continue;; esac
        if ! [ "$port" -ge 1 ] 2>/dev/null || ! [ "$port" -le 65535 ] 2>/dev/null; then
            echo "Invalid port: $port"; continue
        fi
        if nc -z -w 2 "$target" "$port" </dev/null >/dev/null 2>&1; then
            printf '%5s/tcp  OPEN\n' "$port"
        else
            printf '%5s/tcp  closed/unreachable\n' "$port"
        fi
    done
    echo '[DONE] Scan completed.'
}
while :; do
    printf '\n=== Cat\047s Nmap 1.0 ===\n'
    echo '1. Localhost common ports'
    echo '2. Target common ports'
    echo '3. Target web ports'
    echo '4. Custom TCP ports'
    echo '5. Resolve hostname / ping'
    echo '6. About'
    echo '0. Exit'
    printf 'Select: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) target=127.0.0.1; scan "$common";;
        2) get_target && scan "$common";;
        3) get_target && scan "$web";;
        4) if get_target; then printf 'Ports (space-separated): '; IFS= read -r ports || exit 0; scan "$ports"; fi;;
        5) get_target && ping -c 3 "$target";;
        6) echo "Cat's Nmap 1.0 | © AC Kondo 1999–2026"; echo 'Independent TCP connect scanner. Not official Nmap.';;
        0) echo 'Prr prr. Goodbye!'; exit 0;;
        *) echo 'Invalid selection.';;
    esac
done
