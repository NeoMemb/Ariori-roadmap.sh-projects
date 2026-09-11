#!/usr/bin/env bash
#
# disk.sh
#
# Reports total disk usage (free vs used, including percentage).

disk_usage() {
    print_header "Disk Usage (/)"

    if command -v df >/dev/null 2>&1; then
        df -h / | awk '
            NR == 2 {
                printf "Total: %s\n", $2
                printf "Used : %s (%s)\n", $3, $5
                printf "Free : %s\n", $4
            }
        '
    else
        echo "Unable to determine disk usage on this system."
    fi

    echo
    echo "${YELLOW}All mounted filesystems:${RESET}"
    df -h --total 2>/dev/null | grep -E '^(Filesystem|total|/dev)' || df -h
}
