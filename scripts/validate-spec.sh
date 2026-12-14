#!/usr/bin/env bash
# validate-spec.sh - checks this repo's own integrity (used by CI):
#   1. every skills/*/SKILL.md and root SKILL.md has YAML frontmatter with name + description
#   2. frontmatter `name` is unique
#   3. every relative markdown link resolves to a file
#   4. every audit has the required header fields and a commit sha
#   5. package.json parses and its skills path exists
#   6. documented counts match scripts/counts.sh
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
rc=0
bad() { echo "FAIL $*"; rc=1; }

# 1-2 frontmatter
declare -A seen
while IFS= read -r f; do
  first=$(sed -n 1p "$f")
  [ "$first" = "---" ] || { bad "$f: no frontmatter"; continue; }
  fm=$(awk 'NR>1 && /^---$/ {exit} NR>1 {print}' "$f")
  name=$(grep -E '^name:' <<< "$fm" | head -1 | sed -E 's/^name:\s*//')
  desc=$(grep -E '^description:' <<< "$fm" | head -1 | sed -E 's/^description:\s*//')
  [ -n "$name" ] || bad "$f: frontmatter lacks name"
  [ -n "$desc" ] || bad "$f: frontmatter lacks description"
  [ "${#desc}" -ge 60 ] || bad "$f: description too short to carry trigger conditions"
  grep -qiE 'use when|when ' <<< "$desc" || bad "$f: description has no 'Use when' trigger"
  if [ -n "$name" ]; then
    [ -z "${seen[$name]:-}" ] || bad "$f: duplicate name '$name' (also ${seen[$name]})"
    seen[$name]=$f
  fi
done < <(find . -name SKILL.md -not -path './.git/*' -not -path './tests/*')

# 3 links
while IFS= read -r f; do
  dir=$(dirname "$f")
  # strip fenced code blocks, then extract ](target)
  while IFS= read -r link; do
    t=${link%%#*}
    [ -z "$t" ] && continue
    case "$t" in http*|mailto:*) continue ;; esac
    [ -e "$dir/$t" ] || bad "$f: broken link '$link'"
  done < <(awk '/^```/ {c=!c; next} !c' "$f" | grep -oE '\]\([^)]+\)' | sed -E 's/^\]\(//; s/\)$//')
done < <(find . -name '*.md' -not -path './.git/*' -not -path './tests/*')

# 4 audits
for f in audits/*.md; do
  [ "$(basename "$f")" = TEMPLATE.md ] && continue
  grep -qE 'Source commit.*[0-9a-f]{40}' "$f" || bad "$f: no full 40-char source commit"
  grep -q '^## Not verified' "$f" || bad "$f: missing '## Not verified' section"
  grep -qE '`[A-Za-z0-9_./-]+:[0-9]+' "$f" || bad "$f: no path:line citations"
done

# 5 package.json
python3 -c 'import json,sys; d=json.load(open("package.json")); sys.exit(0 if d["pi"]["skills"] and d["license"]=="Apache-2.0" else 1)' \
  || bad "package.json invalid"
[ -d skills ] || bad "skills/ missing"

# 6 counts
scripts/counts.sh --check || rc=1

[ $rc -eq 0 ] && echo "validate-spec: ok"
exit $rc
