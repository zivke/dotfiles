#!/usr/bin/env bash
# Applies this repo to Claude Code, on the laptop and in every dev container:
#   CLAUDE.md                 imported into the user-level CLAUDE.md
#   claude/skills/            linked into the user-level skills
#   claude/10-rules.json      what Claude must never do, or must ask about
#   claude/20-container.json  no permission prompts; dev containers only
# Run it again after each `git pull`. Safe to run more than once.
# --instructions-only: just CLAUDE.md and the skills, for a cloud environment's setup script.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
policy=/etc/claude-code/managed-settings.d
as_root() { if [ "$(id -u)" -eq 0 ]; then "$@"; else sudo "$@"; fi; }

# --- instructions ------------------------------------------------------------
import="@$repo/CLAUDE.md"
mkdir -p "$config"
grep -qxF "$import" "$config/CLAUDE.md" 2>/dev/null || printf '\n%s\n' "$import" >> "$config/CLAUDE.md"
echo ">> CLAUDE.md: imported in $config/CLAUDE.md"

mkdir -p "$config/skills"
for skill in "$repo"/claude/skills/*/; do
  skill="${skill%/}"
  link="$config/skills/${skill##*/}"
  if [ -e "$link" ] && [ ! -L "$link" ]; then
    echo "!! $link is your own copy, not linked. Remove it to use the one in dotfiles." >&2
    continue
  fi
  ln -sfn "$skill" "$link"
  echo ">> Skill: /${skill##*/}"
done

[ "${1:-}" = --instructions-only ] && exit 0

# --- settings ----------------------------------------------------------------
# Claude Code refuses to start on a broken managed file, so check them first.
if command -v jq >/dev/null; then jq -e . "$repo"/claude/*.json >/dev/null; fi

as_root mkdir -p "$policy"
as_root install -m 644 "$repo/claude/10-rules.json" "$policy/"
if [ -f /.dockerenv ] || [ "${REMOTE_CONTAINERS:-}" = true ]; then
  as_root install -m 644 "$repo/claude/20-container.json" "$policy/"
  echo ">> Settings: rules + no prompts (dev container)"
else
  as_root rm -f "$policy/20-container.json"
  echo ">> Settings: rules only (not a container)"
fi
