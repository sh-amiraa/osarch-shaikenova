#!/usr/bin/env bash
set -euo pipefail

# bandit.sh - connect to one level of the OverTheWire Bandit wargame over SSH.
# Usage: ./bandit.sh <level>
#   <level>  a whole number from 0 to 12, for example: ./bandit.sh 5
# It replaces the command typed at every level:
#   ssh banditN@bandit.labs.overthewire.org -p 2220
# No passwords are stored here: ssh asks for the password itself.

readonly HOST="bandit.labs.overthewire.org"
readonly PORT="2220"
readonly MIN_LEVEL=0
readonly MAX_LEVEL=12

usage() {
    echo "Usage: $0 <level>   (a number from ${MIN_LEVEL} to ${MAX_LEVEL})" >&2
}

# Check 1: exactly one argument.
if [[ $# -ne 1 ]]; then
    echo "Error: expected exactly one argument (the level number), got $#." >&2
    usage
    exit 1
fi

level="$1"

# Check 2: the argument is a number (only digits, at least one).
if [[ ! "$level" =~ ^[0-9]+$ ]]; then
    echo "Error: '${level}' is not a level number - use digits only." >&2
    usage
    exit 1
fi

# 10# forces base 10, so "05" means 5 and not an octal number.
level=$((10#$level))

# Check 3: the number is inside the range of levels played.
if (( level < MIN_LEVEL || level > MAX_LEVEL )); then
    echo "Error: level ${level} is outside the range ${MIN_LEVEL}-${MAX_LEVEL}." >&2
    usage
    exit 1
fi

# Connect: build the user name from the level number.
user="bandit${level}"
echo "Connecting as ${user} to ${HOST} on port ${PORT}..."
exec ssh "${user}@${HOST}" -p "${PORT}"
