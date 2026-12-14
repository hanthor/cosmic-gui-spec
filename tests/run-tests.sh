#!/usr/bin/env bash
# Regression test for scripts/lint-app.sh against known-good and known-bad fixtures.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
fail=0
check() { if "$@"; then echo "ok   $*"; else echo "FAIL $*"; fail=1; fi; }

out=$(scripts/lint-app.sh tests/fixtures/good-app 2>&1); rc=$?
echo "$out" | tail -3
check test "$rc" -eq 0
check test -z "$(echo "$out" | grep -E '^(WARN|ERROR)')"

out=$(scripts/lint-app.sh tests/fixtures/bad-app 2>&1); rc=$?
check test "$rc" -eq 1
for rule in app-id-consistency hardcoded-spacing hardcoded-size hardcoded-color hardcoded-text-size \
            missing-i18n deprecated-api config-storage min-size metainfo template-leftover \
            tab-bar-height menu-item-width; do
  check grep -q "^\(WARN\|ERROR\) $rule:" <<< "$out"
done
# lint-ignore must suppress exactly one finding (the .spacing(8) line)
ign=$(grep -n 'lint-ignore: hardcoded-spacing' tests/fixtures/bad-app/src/main.rs | cut -d: -f1)
check test -n "$ign"
check test "$(grep -c "hardcoded-spacing: ./src/main.rs:$ign:" <<< "$out")" -eq 0
# split-line monotext size, literal radius and literal-alpha-only-from-theme distinctions
check grep -q 'hardcoded-text-size: ./src/main.rs:18' <<< "$out"
check test "$(grep -c '^WARN hardcoded-color' <<< "$out")" -eq 2
check test "$(grep -c '^WARN hardcoded-size' <<< "$out")" -eq 1
check grep -q 'config-storage: .: app writes its own files' <<< "$out"

# idioms: own tr() catalogue, test modules, spacers, circles, theme-derived colour: zero findings
out=$(scripts/lint-app.sh --strict tests/fixtures/idioms-app 2>&1); rc=$?
check test "$rc" -eq 0
check test -z "$(echo "$out" | grep -E '^(WARN|ERROR)')"

# metainfo fixtures validate (the <binary> form) when appstreamcli exists
if command -v appstreamcli >/dev/null 2>&1; then
  for m in tests/fixtures/good-app/resources/*.xml tests/fixtures/idioms-app/resources/*.xml; do
    check appstreamcli validate --no-net "$m" >/dev/null
  done
fi

check test "$(scripts/lint-app.sh --strict tests/fixtures/good-app >/dev/null 2>&1; echo $?)" -eq 0

# every skills/<name> named in the docs resolves to a directory
miss=0
while IFS= read -r ref; do
  [ -d "$ref" ] || { echo "unresolved skill reference: $ref"; miss=1; }
# `.claude/skills/` install paths and the prose "skills/tokens" are not references
done < <(grep -rhoE '(^|[^/a-z])skills/[a-z][a-z0-9-]*' --include='*.md' --include='*.sh' --include='*.json' . \
         --exclude-dir=.git --exclude-dir=fixtures | grep -oE 'skills/[a-z][a-z0-9-]*' | grep -vx -e skills/tokens | sort -u)
check test "$miss" -eq 0

# icon checker
out=$(scripts/check-icons.sh tests/fixtures 2>&1); rc=$?
check grep -q 'not-a-real-icon-symbolic' <<< "$out"
exit $fail
