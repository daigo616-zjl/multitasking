#!/usr/bin/env bash
# Install the multitasking skills into ~/.claude/skills.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

mkdir -p "$DEST"

for src in "$ROOT"/skills/*/; do
  [ -f "$src/SKILL.md" ] || continue
  name="$(basename "$src")"
  rm -rf "$DEST/$name"
  cp -R "$src" "$DEST/$name"
  echo "installed: $name -> $DEST/$name"
done
