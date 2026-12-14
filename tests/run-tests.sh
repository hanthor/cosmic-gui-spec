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
check test "$(grep -c 'hardcoded-spacing: ./src/main.rs:18' <<< "$out")" -eq 0
check test "$(scripts/lint-app.sh --strict tests/fixtures/good-app >/dev/null 2>&1; echo $?)" -eq 0

# icon checker
out=$(scripts/check-icons.sh tests/fixtures 2>&1); rc=$?
check grep -q 'not-a-real-icon-symbolic' <<< "$out"
exit $fail
