#!/usr/bin/env bash
# check-icons.sh - compare icon names used in Rust sources with the COSMIC icon catalog.
# Catalog: reference/icons-cosmic.txt (cosmic-icons@f1a282a, see reference/provenance.md).
# A miss is a WARNING, not proof of breakage: the COSMIC theme inherits Pop and hicolor,
# and apps may ship their own icons. RDNN names (app icons) are skipped.
#
# Usage: scripts/check-icons.sh [path]    Exit 1 if any name is not in the catalog.
set -uo pipefail
spec=$(cd "$(dirname "$0")/.." && pwd)
catalog=$spec/reference/icons-cosmic.txt
target=${1:-.}
[ -f "$catalog" ] || { echo "missing $catalog" >&2; exit 2; }
[ -d "$target" ] || { echo "not a directory: $target" >&2; exit 2; }

# names from icon::from_name("x"), icon_cache_get("x", ..), and any "foo-bar-symbolic" literal
names=$(grep -rhoE --include='*.rs' \
  -e 'from_name\("[a-z0-9._-]+"' -e 'icon_cache_get\("[a-z0-9._-]+"' -e '"[a-z0-9-]+-symbolic"' "$target" 2>/dev/null \
  | grep -v -e '/target/' | grep -oE '"[^"]+"' | tr -d '"' | sort -u)
[ -n "$names" ] || { echo "no icon names found under $target"; exit 0; }

missing=0
while IFS= read -r n; do
  [[ $n =~ \..*\. ]] && continue                 # RDNN app icon
  if grep -qxF "$n" "$catalog"; then continue; fi
  base=${n%-symbolic}
  hint=$(grep -E "^${base%%-*}-" "$catalog" | head -3 | tr '\n' ' ')
  printf 'WARN not in catalog: %s%s\n' "$n" "${hint:+  (similar: $hint)}"
  missing=$((missing + 1))
done <<< "$names"
total=$(echo "$names" | wc -l)
printf 'checked %d name(s), %d not in catalog\n' "$total" "$missing"
[ "$missing" -eq 0 ]
