#!/usr/bin/env bash
set -euo pipefail

AGENTS=("hermes-agent" "opencode" "antigravity")

SKILLS=(
  "tegirmon/kf-skills@verify-e2e"
  "GoogleChrome/modern-web-guidance@modern-web-guidance"
  "anthropics/skills@frontend-design"
  "mattpocock/skills@setup-matt-pocock-skills"
  "mattpocock/skills@handoff"
  "mattpocock/skills@retro"
  "mattpocock/skills@grill-with-docs"
  "mattpocock/skills@grill-me"
  "mattpocock/skills@to-spec"
  "mattpocock/skills@to-tickets"
  "mattpocock/skills@implement"
  "mattpocock/skills@tdd"
  "mattpocock/skills@diagnosing-bugs"
  "mattpocock/skills@code-review"
  "mattpocock/skills@improve-codebase-architecture"
  "mattpocock/skills@domain-modeling"
  "mattpocock/skills@codebase-design"
  "mattpocock/skills@pr"
)

AGENT_FLAGS=()
for agent in "${AGENTS[@]}"; do
  AGENT_FLAGS+=(-a "$agent")
done

export DISABLE_TELEMETRY=1

echo "==> Installing skills from GitHub manifest..."
for entry in "${SKILLS[@]}"; do
  if [[ "$entry" == *"@"* ]]; then
    repo="${entry%@*}"
    skill_name="${entry#*@}"
    echo "  + $repo ($skill_name)"
    npx -y skills add "$repo" -g -y "${AGENT_FLAGS[@]}" -s "$skill_name"
  else
    echo "  + $entry (all)"
    npx -y skills add "$entry" -g -y "${AGENT_FLAGS[@]}" -s '*'
  fi
done

echo "==> Updating all tracked skills..."
npx -y skills update -g

echo "==> Done. Active global skills:"
npx -y skills list -g
