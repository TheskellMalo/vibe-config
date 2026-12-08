#!/usr/bin/env bash
# Verify Dockerfile build. Run from the project root.
# Usage: bash "<base-directory-of-this-skill>/scripts/verify-build.sh" [--help] [IMAGE_NAME]
# <base-directory-of-this-skill> is this skill's directory (base directory), which contains this SKILL.md.
set -euo pipefail

usage() {
    echo "Usage: bash \"<base-directory-of-this-skill>/scripts/verify-build.sh\" [--help] [IMAGE_NAME]"
    echo "Run from the project root; <base-directory-of-this-skill> is this skill's directory (base directory), which contains this SKILL.md."
    echo "Builds the Dockerfile, then reports image size and configured user."
}

if [[ "${1:-}" == "--help" && $# == 1 ]]; then
    usage
    exit 0
fi

if (( $# > 1 )); then
    usage >&2
    exit 2
fi

IMAGE="${1:-verify-build-test}"

echo "Building image..."
docker build -t "$IMAGE" .

echo ""
echo "Image size:"
docker images "$IMAGE" --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"

echo ""
echo "User:"
docker inspect "$IMAGE" --format '{{.Config.User}}'
