#!/usr/bin/env bash
# verify-pin.sh - show how far upstream has drifted from the commits in reference/provenance.md.
# Needs network + git. Read-only (ls-remote only).
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
grep -qE '[0-9a-f]{40}' reference/provenance.md || { echo "no pins found"; exit 2; }
while IFS='|' read -r _ repo sha _; do
  repo=$(echo "$repo" | tr -d ' ')
  sha=$(echo "$sha" | tr -d '` ')
  [[ $repo == pop-os/* && $sha =~ ^[0-9a-f]{40}$ ]] || continue
  head=$(git ls-remote "https://github.com/$repo" HEAD 2>/dev/null | cut -f1)
  if [ "$head" = "$sha" ]; then echo "current  $repo"; else echo "drifted  $repo pinned=${sha:0:7} head=${head:0:7}"; fi
done < reference/provenance.md
