#!/usr/bin/env bash
# Verify Compose configuration. Run from the project root.
# Usage: bash "<base-directory-of-this-skill>/scripts/verify-compose.sh" [--help]
# <base-directory-of-this-skill> is this skill's directory (base directory), which contains this SKILL.md.
set -euo pipefail

usage() {
    echo "Usage: bash \"<base-directory-of-this-skill>/scripts/verify-compose.sh\" [--help]"
    echo "Run from the project root; <base-directory-of-this-skill> is this skill's directory (base directory), which contains this SKILL.md."
    echo "Validates compose.yaml with docker compose config --quiet (no rendered configuration)."
}

if [[ "${1:-}" == "--help" && $# == 1 ]]; then
    usage
    exit 0
fi

if (( $# != 0 )); then
    usage >&2
    exit 2
fi

docker compose config --quiet
