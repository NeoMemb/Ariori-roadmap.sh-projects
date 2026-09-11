#!/usr/bin/env bash
#
# cpu.sh
#
# Reports total CPU usage.

cpu_usage() {
    print_header "Total CPU Usage"

    if command -v mpstat >/dev/null 2>&1; then
        # Average CPU idle over 1 second, then derive usage.
        local idle
        idle=$(mpstat 1 1 | awk '/Average/ {print $NF}')
        awk -v idle="$idle" 'BEGIN { printf "CPU Usage: %.2f%% (Idle: %.2f%%)\n", 100 - idle, idle }'
    elif [ -r /proc/stat ]; then
        # Sample /proc/stat twice, 1 second apart, and compute usage from the delta.
        read -r _ u1 n1 s1 i1 w1 irq1 sirq1 steal1 _ < <(grep '^cpu ' /proc/stat)
        sleep 1
        read -r _ u2 n2 s2 i2 w2 irq2 sirq2 steal2 _ < <(grep '^cpu ' /proc/stat)

        local prev_idle=$((i1 + w1))
        local idle=$((i2 + w2))
        local prev_total=$((u1 + n1 + s1 + i1 + w1 + irq1 + sirq1 + steal1))
        local total=$((u2 + n2 + s2 + i2 + w2 + irq2 + sirq2 + steal2))

        local total_diff=$((total - prev_total))
        local idle_diff=$((idle - prev_idle))

        awk -v td="$total_diff" -v id="$idle_diff" \
            'BEGIN { usage = (td - id) / td * 100; printf "CPU Usage: %.2f%% (Idle: %.2f%%)\n", usage, 100 - usage }'
    else
        echo "Unable to determine CPU usage on this system."
    fi

    if command -v nproc >/dev/null 2>&1; then
        echo "CPU Cores: $(nproc)"
    fi
}
