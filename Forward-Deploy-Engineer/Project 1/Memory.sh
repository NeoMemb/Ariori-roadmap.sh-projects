#!/usr/bin/env bash
#
# memory.sh
#
# Reports total memory usage (free vs used, including percentage).

memory_usage() {
    print_header "Memory Usage"

    if command -v free >/dev/null 2>&1; then
        free -m | awk '
            NR == 2 {
                total = $2; used = $3; free_mem = $4
                printf "Total: %d MB\n", total
                printf "Used : %d MB (%.2f%%)\n", used, used / total * 100
                printf "Free : %d MB (%.2f%%)\n", free_mem, free_mem / total * 100
            }
        '
    elif [ -r /proc/meminfo ]; then
        awk '
            /MemTotal/     { total = $2 }
            /MemAvailable/ { avail = $2 }
            END {
                used = total - avail
                printf "Total: %d MB\n", total / 1024
                printf "Used : %d MB (%.2f%%)\n", used / 1024, used / total * 100
                printf "Free : %d MB (%.2f%%)\n", avail / 1024, avail / total * 100
            }
        ' /proc/meminfo
    else
        echo "Unable to determine memory usage on this system."
    fi
}
