#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGETS=(
  "$HOME/.config/opencode/skills"
  "$HOME/.gemini/antigravity/skills"
  "$HOME/.agents/skills"
)

for target in "${TARGETS[@]}"; do
  mkdir -p "$target"
done

# Global options (-mindepth, -maxdepth) must precede tests (-path, -name)
find "$REPO_DIR" -mindepth 2 -maxdepth 4 -path "$REPO_DIR/.git" -prune -o -name "SKILL.md" -print | sort | while read -r skill_file; do
  skill_dir="$(dirname "$skill_file")"
  skill_name="$(basename "$skill_dir")"

  for target in "${TARGETS[@]}"; do
    ln -sfn "$skill_dir" "$target/$skill_name"
    echo "Linked $skill_name -> $target/$skill_name"
  done
done
