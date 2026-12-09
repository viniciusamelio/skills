#!/usr/bin/env bash
set -euo pipefail

# Lists installed agent skills whose name or description mentions any of the
# given keywords, so a language- or framework-specific skill can be reused.
# Searches the project's and the user's skill directories for the common
# harnesses, plus Claude Code plugin caches. Read-only.
#
# Usage: find-skills.sh <keyword>...   e.g. find-skills.sh go golang gin

if [ "$#" -eq 0 ]; then
  echo "usage: $0 <keyword>..." >&2
  exit 2
fi

pattern="$(printf '%s|' "$@")"
pattern="${pattern%|}"

ROOTS=(
  ".agents/skills" ".claude/skills" ".cursor/skills" ".github/skills" ".codex/skills" ".gemini/skills" ".opencode/skills"
  "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.cursor/skills" "$HOME/.copilot/skills"
  "$HOME/.codex/skills" "$HOME/.gemini/skills" "$HOME/.config/opencode/skills"
  "$HOME/.claude/plugins/cache" "$HOME/.claude/plugins/marketplaces"
)

# Reads a top-level frontmatter field, including YAML block scalars
# (`description: >-` followed by indented lines), which many skills use.
frontmatter_field() {
  awk -v key="$2" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    collecting {
      if ($0 ~ /^[ \t]/) { line = $0; sub(/^[ \t]+/, "", line); value = value (value == "" ? "" : " ") line; next }
      exit
    }
    index($0, key ":") == 1 {
      value = $0; sub("^" key ":[ ]*", "", value)
      if (value ~ /^[>|][-+]?$/) { value = ""; collecting = 1; next }
      gsub(/^["\047]|["\047]$/, "", value)
      exit
    }
    END { print value }
  ' "$1"
}

seen=" "
found=0
for root in "${ROOTS[@]}"; do
  [ -d "$root" ] || continue
  while IFS= read -r skill_file; do
    name="$(frontmatter_field "$skill_file" name)"
    [ -n "$name" ] || name="$(basename "$(dirname "$skill_file")")"
    case "$seen" in *" $name "*) continue ;; esac
    description="$(frontmatter_field "$skill_file" description)"
    # Keywords are matched as whole words so that "go" does not match "google".
    if printf '%s %s\n' "$name" "$description" | grep -qiwE "$pattern"; then
      seen="$seen$name "
      found=1
      printf '%s\n  %s\n  %s\n' "$name" "${description:0:300}" "$skill_file"
    fi
  done < <(find -L "$root" -maxdepth 6 -name SKILL.md -type f 2>/dev/null | sort)
done

[ "$found" -eq 1 ] || echo "No installed skill matches: $*"
