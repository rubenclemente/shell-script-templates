#!/usr/bin/env bash
# -------------------------------------------------------------------
# Script Template with Subcommands
# -------------------------------------------------------------------
# Description: Template 2.
# Version    : 1.1.0
# Author     : Rubén Clemente
# -------------------------------------------------------------------

set -o errexit   # Exit on error
set -o nounset   # Error on unset variables
set -o pipefail  # Pipeline fails if any command fails

VERSION="1.1.0"

cd "$(dirname "$0")"
source ./common.sh

# -------------------------------------------------------------------
# Usage / Help
# GNU-style, common convention in CLI tools
# -------------------------------------------------------------------
usage() {
    cat <<EOF
Script description
   v$VERSION

Usage:
   $ ./$(basename "$0") [OPTIONS] <command> [ARGS...]

Options:
   -h, --help             Show this help and exit
   -o, --option <value>   Option (choices: opt1|opt2|opt3|opt4)

Commands:
   cmd1                   Do something with cmd1
   cmd2                   Do something with cmd2
   cmd3                   Do something with cmd3
EOF
    exit 1
}

# -------------------------------------------------------------------
# Constants
# -------------------------------------------------------------------

CMD_1="cmd1"
CMD_2="cmd2"
CMD_3="cmd3"
CMD_4="cmd4"

OPTION=""
COMMAND=""
ARGS=()
VALID_OPTIONS=("opt1" "opt2" "opt3" "opt4")

# -------------------------------------------------------------------
# Argument Parsing
# -------------------------------------------------------------------

parse_arguments() {
    debug "Parsing arguments: $*"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help)
                usage
                ;;
            -o|--option)
                if [[ -n "${2:-}" ]]; then
                    OPTION="$2"
                    shift
                else
                    fatal "'-o, --option' requires a non-empty argument."
                fi
                ;;
            --) # Explicit end of options
                shift
                break
                ;;
            -*) # Unknown flag
                warn "Unknown option ignored: $1"
                ;;
            *)  # First non-option = command
                COMMAND="$1"
                shift
                ARGS=("$@")
                break
                ;;
        esac
        shift
    done

    # Validate option if set
    if [[ -n "$OPTION" ]]; then
        if is_included "$OPTION"; then
            info "Using option: $OPTION"
        else
            fatal "Invalid option '$OPTION' (valid: ${VALID_OPTIONS[*]})"
        fi
    fi
}

# -------------------------------------------------------------------
# Subcommands
# -------------------------------------------------------------------

cmd_1() {
    if [[ -z "$OPTION" ]]; then
        warn "No option provided"
        exit 1
    fi

    info "Running $CMD_1 with $OPTION..."
    sleep 1
    success "$CMD_1 completed"
}

cmd_2() {
    info "Running $CMD_2..."
    sleep 3
    success "$CMD_2 completed"
}

cmd_3() {
    info "Running $CMD_3..."
    sleep 1
    success "$CMD_3 completed"
}

# -------------------------------------------------------------------
# Main
# -------------------------------------------------------------------

main() {
    parse_arguments "$@"
    case "$COMMAND" in
        $CMD_1)   cmd_1 "${ARGS[@]}" ;;
        $CMD_2)   cmd_2 "${ARGS[@]}" ;;
        $CMD_3)   cmd_3 "${ARGS[@]}" ;;
        ""|help|-h|--help) usage ;;
        *) fatal "Unknown command: $COMMAND" ;;
    esac
}

main "$@"
