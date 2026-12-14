#!/usr/bin/env bash
# counts.sh - single source of truth for the numbers quoted in docs.
# Usage: scripts/counts.sh          human-readable
#        scripts/counts.sh --json   machine-readable
#        scripts/counts.sh --check  fail if README/SKILL/package.json quote a different count
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
skills=$(find skills -name SKILL.md | wc -l)
components=$(find components -name '*.md' | wc -l)
audits=$(find audits -name '*.md' ! -name TEMPLATE.md | wc -l)
tokens=$(find tokens -name '*.md' | wc -l)
scripts=$(find scripts -name '*.sh' | wc -l)
icons=$(wc -l < reference/icons-cosmic.txt)
case "${1:-}" in
  --json) printf '{"skills":%d,"components":%d,"audits":%d,"tokens":%d,"scripts":%d,"icons":%d}\n' \
            "$skills" "$components" "$audits" "$tokens" "$scripts" "$icons" ;;
  --check)
    rc=0
    # docs must mark counts as <!-- count:NAME -->N<!-- /count -->; verify each
    for k in skills components audits tokens scripts icons; do
      want=${!k}
      for f in README.md SKILL.md INDEX.md package.json; do
        [ -f "$f" ] || continue
        while IFS= read -r got; do
          [ "$got" = "$want" ] || { echo "$f: count:$k is $got, actual $want"; rc=1; }
        done < <(grep -oE "count:$k\>[^0-9]*[0-9]+" "$f" | grep -oE '[0-9]+$')
      done
    done
    [ $rc -eq 0 ] && echo "counts ok"
    exit $rc ;;
  *) printf 'skills=%d components=%d audits=%d tokens=%d scripts=%d icons=%d\n' \
       "$skills" "$components" "$audits" "$tokens" "$scripts" "$icons" ;;
esac
