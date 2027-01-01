#!/usr/bin/env bash
set -euo pipefail

# Resolve repo root (~/projects/kf-skills) relative to this script's location
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SKILL_REPO="$(cd -- "$SCRIPT_DIR/.." && pwd)"

# Target agents supported by `npx skills`
AGENTS=("hermes-agent" "opencode" "antigravity")

# Global skill directories for each harness
AGENT_DIRS=(
  "$HOME/.agents/skills"
  "$HOME/.hermes/skills"
  "$HOME/.config/opencode/skills"
  "$HOME/.gemini/antigravity/skills"
  "$HOME/.gemini/config/skills"
)

# Declarative list of external skills to install via `npx skills`
# Formats:
#   "owner/repo"                  -> installs all skills in the repo (-s '*')
#   "owner/repo@skill-name"       -> installs a specific skill by frontmatter name
#   "https://github.com/org/repo" -> full Git URL
SKILLS=(
  "GoogleChrome/modern-web-guidance/skills@modern-web-guidance"
  "mattpocock/skills@grill-me"
  "anthropics/skills@frontend-design"
  "mattpocock/skills@setup-matt-pocock-skills"
)

if [[ ! -d "$SKILL_REPO" ]]; then
  echo "Error: Skills repo not found at $SKILL_REPO" >&2
  exit 1
fi

# Build "-a hermes-agent -a opencode -a antigravity" flags
AGENT_FLAGS=()
for agent in "${AGENTS[@]}"; do
  AGENT_FLAGS+=(-a "$agent")
done

export DISABLE_TELEMETRY=1

echo "Repo root: $SKILL_REPO"
echo "Installing ${#SKILLS[@]} external skill entries for: ${AGENTS[*]}"

for entry in "${SKILLS[@]}"; do
  echo "----------------------------------------"
  echo "-> Processing: $entry"

  if [[ "$entry" == *"@"* ]]; then
    repo="${entry%@*}"
    skill_name="${entry#*@}"
    npx -y skills add "$repo" -g -y "${AGENT_FLAGS[@]}" -s "$skill_name"
  else
    npx -y skills add "$entry" -g -y "${AGENT_FLAGS[@]}" -s '*'
  fi
done

echo "----------------------------------------"
echo "Syncing installed skills into $SKILL_REPO..."

for dir in "${AGENT_DIRS[@]}"; do
  mkdir -p "$dir"
done

# 1. Move any newly installed real directories from ~/.agents/skills into ~/projects/kf-skills
for installed in "$HOME/.agents/skills"/*; do
  [[ -e "$installed" && ! -L "$installed" && -d "$installed" ]] || continue
  name="$(basename "$installed")"

  rm -rf "${SKILL_REPO:?}/$name"
  mv "$installed" "$SKILL_REPO/$name"
  echo "  Imported -> $SKILL_REPO/$name"
done

# 2. Symlink every skill folder in ~/projects/kf-skills (ignoring scripts/, .git/, etc.)
for skill_path in "$SKILL_REPO"/*; do
  [[ -d "$skill_path" && -f "$skill_path/SKILL.md" ]] || continue
  name="$(basename "$skill_path")"

  for target_dir in "${AGENT_DIRS[@]}"; do
    if [[ -e "$target_dir/$name" && ! -L "$target_dir/$name" ]]; then
      rm -rf "${target_dir:?}/$name"
    fi
    ln -sfn "$skill_path" "$target_dir/$name"
  done
  echo "  Linked   -> $name (Hermes, OpenCode, agy)"
done

echo "----------------------------------------"
echo "Done. Active global skills:"
npx -y skills list -g
