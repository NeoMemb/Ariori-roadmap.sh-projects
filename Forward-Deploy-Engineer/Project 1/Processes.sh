#!/usr/bin/env bash
#
# processes.sh
#
# Reports the top 5 processes by CPU usage and by memory usage.

top_cpu_processes() {
    print_header "Top 5 Processes by CPU Usage"
    printf "%-8s %-20s %-8s %-8s\n" "PID" "COMMAND" "%CPU" "%MEM"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | awk 'NR>1' | head -n 5 | \
        awk '{ printf "%-8s %-20s %-8s %-8s\n", $1, $2, $3, $4 }'
}

top_mem_processes() {
    print_header "Top 5 Processes by Memory Usage"
    printf "%-8s %-20s %-8s %-8s\n" "PID" "COMMAND" "%MEM" "%CPU"
    ps -eo pid,comm,%mem,%cpu --sort=-%mem | awk 'NR>1' | head -n 5 | \
        awk '{ printf "%-8s %-20s %-8s %-8s\n", $1, $2, $3, $4 }'
}
