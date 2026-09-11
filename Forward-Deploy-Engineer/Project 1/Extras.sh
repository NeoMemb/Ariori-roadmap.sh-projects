#!/usr/bin/env bash
#
# extras.sh
#
# Stretch-goal stats: OS version, uptime, load average, logged in users,
# failed login attempts.

os_version() {
    print_header "OS Version"
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        echo "${PRETTY_NAME:-Unknown}"
    elif command -v uname >/dev/null 2>&1; then
        uname -a
    else
        echo "Unable to determine OS version."
    fi
}

uptime_info() {
    print_header "Uptime"
    if command -v uptime >/dev/null 2>&1; then
        uptime -p 2>/dev/null || uptime
    else
        echo "Unable to determine uptime."
    fi
}

load_average() {
    print_header "Load Average"
    if [ -r /proc/loadavg ]; then
        awk '{ printf "1 min: %s | 5 min: %s | 15 min: %s\n", $1, $2, $3 }' /proc/loadavg
    elif command -v uptime >/dev/null 2>&1; then
        uptime | awk -F'load average:' '{ print $2 }'
    else
        echo "Unable to determine load average."
    fi
}

logged_in_users() {
    print_header "Logged In Users"
    if command -v who >/dev/null 2>&1; then
        who | awk '{ print $1 " on " $2 " since " $3, $4 }'
        local count
        count=$(who | wc -l)
        echo "Total sessions: $count"
    else
        echo "Unable to determine logged in users."
    fi
}

failed_login_attempts() {
    print_header "Failed Login Attempts"

    if command -v lastb >/dev/null 2>&1 && [ -r /var/log/btmp ] 2>/dev/null; then
        local count
        count=$( (lastb 2>/dev/null || sudo lastb 2>/dev/null) | grep -c '^' )
        echo "Failed attempts recorded: ${count:-0}"
    elif command -v journalctl >/dev/null 2>&1; then
        local count
        count=$(journalctl 2>/dev/null | grep -ci "failed password" )
        echo "Failed attempts (journalctl, best effort): ${count:-0}"
    else
        echo "No accessible record of failed login attempts (needs root or lastb/journalctl)."
    fi
}
