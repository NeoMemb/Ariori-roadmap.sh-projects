#!/usr/bin/env bash
#
# formatting.sh
#
# Shared terminal formatting helpers used by all other modules.

BOLD="$(tput bold 2>/dev/null || true)"
RESET="$(tput sgr0 2>/dev/null || true)"
CYAN="$(tput setaf 6 2>/dev/null || true)"
YELLOW="$(tput setaf 3 2>/dev/null || true)"

print_header() {
    echo
    echo "${BOLD}${CYAN}== $1 ==${RESET}"
}
