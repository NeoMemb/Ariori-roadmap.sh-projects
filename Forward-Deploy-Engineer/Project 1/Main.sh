#!/usr/bin/env bash
#
# main.sh
#
# Entry point for the server-stats toolkit. Sources each module from ./lib
# and runs the full report.
#
#   * Total CPU usage
#   * Total memory usage (Free vs Used, including percentage)
#   * Total disk usage (Free vs Used, including percentage)
#   * Top 5 processes by CPU usage
#   * Top 5 processes by memory usage
#   * OS version, uptime, load average, logged in users, failed login attempts
#
# Usage: ./main.sh
#
# roadmap.sh project: https://roadmap.sh/projects/server-stats

set -uo pipefail

# Resolve the directory this script lives in, so it can be run from anywhere
# and still find its lib/ modules.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
LIB_DIR="${SCRIPT_DIR}/lib"

for module in formatting cpu memory disk processes extras; do
    module_path="${LIB_DIR}/${module}.sh"
    if [ ! -r "$module_path" ]; then
        echo "Error: missing module '${module}.sh' in ${LIB_DIR}" >&2
        exit 1
    fi
    # shellcheck source=/dev/null
    source "$module_path"
done

main() {
    echo "${BOLD}Server Stats Report${RESET}"
    echo "Generated: $(date)"
    echo "Host: $(hostname 2>/dev/null || echo unknown)"

    cpu_usage
    memory_usage
    disk_usage
    top_cpu_processes
    top_mem_processes

    # Stretch goals
    os_version
    uptime_info
    load_average
    logged_in_users
    failed_login_attempts

    echo
}

main "$@"