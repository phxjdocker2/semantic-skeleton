#!/usr/bin/env bash
set -euo pipefail

SKILL_DIR="${HOME}/.claude/skills/semantic-skeleton"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Semantic Skeleton — Installing skill..."

# Create skills directory if it doesn't exist
mkdir -p "${HOME}/.claude/skills"

# Remove existing symlink or directory if present
if [ -L "${SKILL_DIR}" ] || [ -d "${SKILL_DIR}" ]; then
    echo "    Removing existing installation at ${SKILL_DIR}"
    rm -rf "${SKILL_DIR}"
fi

# Create symlink
ln -s "${REPO_DIR}" "${SKILL_DIR}"

echo "    Symlinked: ${SKILL_DIR} → ${REPO_DIR}"
echo ""
echo "==> Done! Use /semantic-skeleton <directory> in Claude Code to start."
echo ""
echo "    Templates are at: ${REPO_DIR}/templates/"
echo "    Copy them into your project and fill in your domain content."
