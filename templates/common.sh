#!/usr/bin/env bash
# -------------------------------------------------------------------
# common.sh - Common utilities for shell scripts
# -------------------------------------------------------------------

# Fail fast (let the main script decide if it wants these on/off)
#set -o errexit
#set -o nounset
#set -o pipefail

DEBUG=${DEBUG:-false}

# Debugging
if [[ "$DEBUG" == "true" ]]; then
    export PS4='+ [${BASH_SOURCE}:${LINENO}] '
    trap 'echo "💥 Error at ${BASH_SOURCE[0]} line ${LINENO}: $BASH_COMMAND" >&2' ERR
    set -o xtrace  # or: set -x. Debug: prints every command before execution
fi

# -------------------------------------------------------------------
# Colors & Text Attributes
# -------------------------------------------------------------------
#if command -v tput &>/dev/null; then
if command -v tput &>/dev/null && [[ -n "${TERM:-}" ]] && tput colors &>/dev/null; then
    RED=$(tput setaf 1)
    GREEN=$(tput setaf 2)
    YELLOW=$(tput setaf 3)
    BLUE=$(tput setaf 4)
    PURPLE=$(tput setaf 5)
    CYAN=$(tput setaf 6)
    WHITE=$(tput setaf 7)
    BOLD=$(tput bold)
    UNDERLINE=$(tput smul)
    RESET=$(tput sgr0)
else
    # Fallback (plain text if no tput)
    RED="" GREEN="" YELLOW="" BLUE="" PURPLE="" CYAN="" WHITE=""
    BOLD="" UNDERLINE="" RESET=""
fi

# -------------------------------------------------------------------
# Logging Helpers
# -------------------------------------------------------------------

info()    { printf "${BLUE}[>]${RESET} %s\n" "$*"; }
debug() {
    if [[ "${DEBUG:-false}" == "true" ]]; then
        printf "${PURPLE}[?]${RESET} %s\n" "$*" >&2
    fi
}
warn()    { printf "${YELLOW}[!]${RESET} %s\n" "$*" >&2; }
error()   { printf "${RED}[✗]${RESET} %s\n" "$*" >&2; }
success() { printf "${GREEN}[✔]${RESET} %s\n" "$*"; }
fatal()   { error "$*"; exit 1; }

bold()    { printf "${BOLD}[>]${RESET} %s\n" "$*"; }

# -------------------------------------------------------------------
# Utility Helpers
# -------------------------------------------------------------------

# Check if a command exists
has_cmd() {
    command -v "$1" &>/dev/null
}

# Join array by delimiter
join_by() {
    local IFS="$1"
    shift
    echo "$*"
}

# Ask user for confirmation
confirm() {
    local prompt="${1:-Are you sure?} [y/N] "
    read -r -p "$prompt" reply
    [[ "$reply" =~ ^[Yy]$ ]]
}

# Temp file creation
make_temp() {
    mktemp "/tmp/$(basename "$0").XXXXXX"
}

# -------------------------------------------------------------------
# Check if a value is in a list of valid options
# -------------------------------------------------------------------

is_included() {
    local value="$1"
    for v in "${VALID_OPTIONS[@]}"; do
        [[ "$v" == "$value" ]] && return 0
    done
    warn "$value not included."
    return 1
}