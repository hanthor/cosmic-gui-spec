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

# check-icons.sh: exit codes and edge cases (names present, RDNN skipped, nothing to check, bad target)
check test "$rc" -eq 1
out=$(scripts/check-icons.sh tests/fixtures/idioms-app 2>&1); rc=$?
check test "$rc" -eq 0
check grep -q 'checked 1 name(s), 0 not in catalog' <<< "$out"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir "$scratch/rdnn" "$scratch/none"
printf 'fn f() { icon::from_name("io.github.example.app"); }\n' > "$scratch/rdnn/a.rs"
out=$(scripts/check-icons.sh "$scratch/rdnn" 2>&1); rc=$?
check test "$rc" -eq 0
check grep -q 'checked 1 name(s), 0 not in catalog' <<< "$out"
printf 'fn f() {}\n' > "$scratch/none/a.rs"
out=$(scripts/check-icons.sh "$scratch/none" 2>&1); rc=$?
check test "$rc" -eq 0
check grep -q 'no icon names found' <<< "$out"
out=$(scripts/check-icons.sh "$scratch/missing" 2>&1); rc=$?
check test "$rc" -eq 2
check grep -q 'not a directory' <<< "$out"

# counts.sh: --json matches the plain line, and --check passes on the repo as it is
plain=$(scripts/counts.sh)
json=$(scripts/counts.sh --json)
check grep -qE '^\{"skills":[0-9]+,"components":[0-9]+,"audits":[0-9]+,"tokens":[0-9]+,"scripts":[0-9]+,"icons":[0-9]+\}$' <<< "$json"
check test "$(grep -oE '[0-9]+' <<< "$plain" | tr '\n' ' ')" = "$(grep -oE '[0-9]+' <<< "$json" | tr '\n' ' ')"
check scripts/counts.sh --check >/dev/null

# counts.sh --check must fail and name the file when a documented count drifts
mkdir "$scratch/spec"
cp -r scripts skills components audits tokens reference README.md SKILL.md INDEX.md package.json "$scratch/spec/"
sed -i 's|<!-- count:skills -->[0-9]*<!-- /count -->|<!-- count:skills -->999<!-- /count -->|' "$scratch/spec/README.md"
out=$("$scratch/spec/scripts/counts.sh" --check 2>&1); rc=$?
check test "$rc" -eq 1
check grep -q '^README.md: count:skills is 999, actual ' <<< "$out"
check test -z "$(grep 'counts ok' <<< "$out")"

# validate-spec.sh: a minimal valid tree passes, and each integrity rule fails with its own message
DESC='Use when building a COSMIC app and you need the documented conventions for it.'
mkspec() { # mkspec <dir>: minimal tree validate-spec.sh accepts
  local d=$1
  mkdir -p "$d/skills/one" "$d/audits" "$d/components" "$d/tokens" "$d/reference"
  cp -r scripts "$d/"
  printf -- '---\nname: root\ndescription: %s\n---\n# root\n' "$DESC" > "$d/SKILL.md"
  printf -- '---\nname: one\ndescription: %s\n---\n# one\n' "$DESC" > "$d/skills/one/SKILL.md"
  # shellcheck disable=SC2016 # backticks are literal markdown
  printf 'Source commit: %s\n`src/main.rs:10`\n## Not verified\nnothing\n' "$(printf 'a%.0s' $(seq 40))" > "$d/audits/app.md"
  printf 'icon-a\n' > "$d/reference/icons-cosmic.txt"
  printf '{"license":"Apache-2.0","pi":{"skills":["./skills"]}}\n' > "$d/package.json"
}
vs() { out=$("$1/scripts/validate-spec.sh" 2>&1); rc=$?; }

mkspec "$scratch/vs-ok"
vs "$scratch/vs-ok"
check test "$rc" -eq 0
check grep -q '^validate-spec: ok$' <<< "$out"

mkspec "$scratch/vs-nofm"; printf '# no frontmatter\n' > "$scratch/vs-nofm/skills/one/SKILL.md"
vs "$scratch/vs-nofm"
check test "$rc" -eq 1
check grep -q 'FAIL ./skills/one/SKILL.md: no frontmatter' <<< "$out"

mkspec "$scratch/vs-short"; printf -- '---\nname: one\ndescription: Use when short\n---\n' > "$scratch/vs-short/skills/one/SKILL.md"
vs "$scratch/vs-short"
check test "$rc" -eq 1
check grep -q 'description too short to carry trigger conditions' <<< "$out"

mkspec "$scratch/vs-notrig"
printf -- '---\nname: one\ndescription: Documents the conventions for a COSMIC application in great detail.\n---\n' > "$scratch/vs-notrig/skills/one/SKILL.md"
vs "$scratch/vs-notrig"
check test "$rc" -eq 1
check grep -q "description has no 'Use when' trigger" <<< "$out"

mkspec "$scratch/vs-noname"
printf -- '---\ndescription: %s\n---\n' "$DESC" > "$scratch/vs-noname/skills/one/SKILL.md"
vs "$scratch/vs-noname"
check test "$rc" -eq 1
check grep -q 'frontmatter lacks name' <<< "$out"

mkspec "$scratch/vs-dup"
mkdir "$scratch/vs-dup/skills/two"; cp "$scratch/vs-dup/skills/one/SKILL.md" "$scratch/vs-dup/skills/two/SKILL.md"
vs "$scratch/vs-dup"
check test "$rc" -eq 1
check grep -q "duplicate name 'one'" <<< "$out"

mkspec "$scratch/vs-link"; printf '[gone](missing.md)\n[web](https://example.com/x)\n' > "$scratch/vs-link/components/c.md"
vs "$scratch/vs-link"
check test "$rc" -eq 1
check grep -q "components/c.md: broken link 'missing.md'" <<< "$out"
check test "$(grep -c 'broken link' <<< "$out")" -eq 1

# The backticks below are a literal markdown fence in the fixture.
mkspec "$scratch/vs-fence"
# shellcheck disable=SC2016
printf '```\n[x](missing.md)\n```\n' > "$scratch/vs-fence/components/c.md"
vs "$scratch/vs-fence"
check test "$rc" -eq 0

mkspec "$scratch/vs-sha"; sed -i 's/^Source commit.*/Source commit: abc123/' "$scratch/vs-sha/audits/app.md"
vs "$scratch/vs-sha"
check test "$rc" -eq 1
check grep -q 'audits/app.md: no full 40-char source commit' <<< "$out"

mkspec "$scratch/vs-nv"; sed -i '/^## Not verified/d' "$scratch/vs-nv/audits/app.md"
vs "$scratch/vs-nv"
check test "$rc" -eq 1
check grep -q "missing '## Not verified' section" <<< "$out"

mkspec "$scratch/vs-cite"; sed -i '/src\/main.rs/d' "$scratch/vs-cite/audits/app.md"
vs "$scratch/vs-cite"
check test "$rc" -eq 1
check grep -q 'no path:line citations' <<< "$out"

mkspec "$scratch/vs-tpl"; printf 'no header\n' > "$scratch/vs-tpl/audits/TEMPLATE.md"
vs "$scratch/vs-tpl"
check test "$rc" -eq 0

mkspec "$scratch/vs-lic"; printf '{"license":"MIT","pi":{"skills":["./skills"]}}\n' > "$scratch/vs-lic/package.json"
vs "$scratch/vs-lic"
check test "$rc" -eq 1
check grep -q 'FAIL package.json invalid' <<< "$out"

mkspec "$scratch/vs-noskills"; rm -r "$scratch/vs-noskills/skills"
vs "$scratch/vs-noskills"
check test "$rc" -eq 1
check grep -q 'FAIL skills/ missing' <<< "$out"

mkspec "$scratch/vs-count"; printf '<!-- count:skills -->7<!-- /count -->\n' > "$scratch/vs-count/README.md"
vs "$scratch/vs-count"
check test "$rc" -eq 1
check grep -q '^README.md: count:skills is 7, actual 1$' <<< "$out"
# verify-pin.sh: runs against a copy in a scratch spec dir, with a stub `git` that answers ls-remote
# from a table (nothing touches the network). Reports current/drifted per pop-os pin and skips the rest.
mkpin() {
  mkdir -p "$1/scripts" "$1/reference" "$1/bin"; cp scripts/verify-pin.sh "$1/scripts/"
  cat > "$1/bin/git" <<'STUB'
#!/bin/sh
# usage: git ls-remote https://github.com/<repo> HEAD
case "$2" in
  */pop-os/same) printf '%s\tHEAD\n' aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa ;;
  */pop-os/moved) printf '%s\tHEAD\n' bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb ;;
  *) exit 128 ;;
esac
STUB
  chmod +x "$1/bin/git"
}
vp() { out=$(PATH="$1/bin:$PATH" "$1/scripts/verify-pin.sh" 2>&1); rc=$?; }

mkpin "$scratch/vp-ok"
# shellcheck disable=SC2016
printf '| repo | commit |\n| pop-os/same | `aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa` |\n| pop-os/moved | `cccccccccccccccccccccccccccccccccccccccc` |\n| pop-os/gone | `dddddddddddddddddddddddddddddddddddddddd` |\n| other/repo | `aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa` |\n| pop-os/short | `abc123` |\n' > "$scratch/vp-ok/reference/provenance.md"
vp "$scratch/vp-ok"
check test "$rc" -eq 0
check grep -qx 'current  pop-os/same' <<< "$out"
check grep -qx 'drifted  pop-os/moved pinned=ccccccc head=bbbbbbb' <<< "$out"
check grep -qx 'drifted  pop-os/gone pinned=ddddddd head=' <<< "$out"
check test "$(grep -c . <<< "$out")" -eq 3

mkpin "$scratch/vp-none"; printf 'no pins here\n' > "$scratch/vp-none/reference/provenance.md"
vp "$scratch/vp-none"
check test "$rc" -eq 2
check grep -qx 'no pins found' <<< "$out"
exit $fail
