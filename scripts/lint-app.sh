#!/usr/bin/env bash
# lint-app.sh - grep- and (optionally) cargo-based convention lint for libcosmic apps.
# Rules are derived (see reference/no-official-hig.md); treat output as a worklist.
#
# Usage: scripts/lint-app.sh [--strict] [--cargo] [path]      (default path: .)
#   --strict  warnings also fail the run
#   --cargo   additionally run `cargo clippy --all-features -- -W clippy::pedantic` (slow)
# Exit: 0 clean (or warnings only), 1 errors (or warnings with --strict), 2 usage.
# Suppress a finding: put `// lint-ignore: <rule>` on the same or the previous line.
set -uo pipefail

strict=0 cargo=0 target=.
for a in "$@"; do
  case "$a" in
    --strict) strict=1 ;;
    --cargo) cargo=1 ;;
    -h|--help) sed -n 2,9p "$0"; exit 0 ;;
    -*) echo "unknown option $a" >&2; exit 2 ;;
    *) target=$a ;;
  esac
done
[ -d "$target" ] || { echo "not a directory: $target" >&2; exit 2; }
cd "$target" || exit 2

errors=0 warns=0
emit() { # level rule location message
  printf '%s %s: %s: %s\n' "$1" "$2" "$3" "$4"
  if [ "$1" = ERROR ]; then errors=$((errors + 1)); else warns=$((warns + 1)); fi
}
section() { printf '\n== %s ==\n' "$1"; }

rs_files() { find . -name '*.rs' -not -path '*/target/*' -not -path '*/vendor/*' -not -path './.git/*' -print0; }

# scan LEVEL RULE ERE MESSAGE [EXCLUDE_ERE]
# Reports each matching line of .rs files unless it (or the previous line) has lint-ignore: RULE.
scan() {
  local level=$1 rule=$2 re=$3 msg=$4 excl=${5:-} f n line prev hits=0
  while IFS= read -r -d '' f; do
    prev=""
    n=0
    while IFS= read -r line || [ -n "$line" ]; do
      n=$((n + 1))
      if [[ $line =~ $re ]] && ! { [ -n "$excl" ] && [[ $line =~ $excl ]]; } \
         && [[ $line != *"lint-ignore: $rule"* ]] && [[ $prev != *"lint-ignore: $rule"* ]]; then
        emit "$level" "$rule" "$f:$n" "$msg"
        hits=$((hits + 1))
      fi
      prev=$line
    done < "$f"
  done < <(rs_files)
  [ "$hits" -eq 0 ] && echo "  ok ($rule)"
  return 0
}

if [ ! -f Cargo.toml ] && [ -z "$(find . -maxdepth 3 -name Cargo.toml -not -path '*/target/*' | head -1)" ]; then
  echo "no Cargo.toml found under $target: not a Rust project" >&2; exit 2
fi
uses_cosmic=0
grep -rqs 'libcosmic' --include=Cargo.toml . && uses_cosmic=1
[ "$uses_cosmic" = 1 ] || echo "note: no libcosmic dependency found; most rules are COSMIC-specific"

section "Identity (app-id-consistency)"
ids=$(grep -rhoE 'const APP_ID: *&(.static)? *str *= *"[^"]+"' --include='*.rs' . 2>/dev/null \
      | grep -v '/target/' | sed -E 's/.*"([^"]+)".*/\1/' | sort -u)
if [ -z "$ids" ]; then
  echo "  (no APP_ID constant: library or non-Application crate)"
else
  for id in $ids; do
    if ! [[ $id =~ ^[a-z][a-z0-9_]*(\.[A-Za-z_][A-Za-z0-9_-]*){2,}$ ]]; then
      emit ERROR app-id-consistency "APP_ID" "'$id' is not reverse-domain (need >= 3 dot-separated parts)"
    fi
    case "$id" in
      dev.mmurphy.Test) emit ERROR app-id-consistency "APP_ID" "'$id' is the cosmic-app-template placeholder; set your RDNN id" ;;
    esac
  done
  desktops=$(find . \( -name '*.desktop' -o -name '*.desktop.in' \) -not -path '*/target/*' -not -path '*/vendor/*')
  # only real desktop files named after an id (templates named app.desktop are placeholders)
  matched=0
  for id in $ids; do
    if echo "$desktops" | grep -q "/$id\.desktop"; then matched=1; fi
  done
  named=$(echo "$desktops" | grep -E '/[a-z][A-Za-z0-9_-]*(\.[A-Za-z0-9_-]+){2,}\.desktop' || true)
  if [ -n "$named" ] && [ "$matched" = 0 ]; then
    emit ERROR app-id-consistency "$(echo "$named" | head -1)" "no desktop file named <APP_ID>.desktop for APP_ID(s): $(echo "$ids" | tr '\n' ' ')"
  elif [ -z "$desktops" ]; then
    emit WARN app-id-consistency "." "no .desktop file found"
  else
    echo "  ok (APP_ID: $(echo "$ids" | tr '\n' ' '))"
  fi
  # metainfo <id> must equal APP_ID when it is not a template placeholder
  while IFS= read -r m; do
    [ -n "$m" ] || continue
    mid=$(grep -oE '<id>[^<]+</id>' "$m" | head -1 | sed -E 's/<\/?id>//g')
    [[ $mid == *"{{"* ]] && continue
    if [ -n "$mid" ] && ! echo "$ids" | grep -qxF "$mid" && [ "$mid" != "com.system76.CosmicApplication" ]; then
      emit ERROR app-id-consistency "$m" "metainfo <id> '$mid' differs from APP_ID"
    fi
  done < <(find . -name '*metainfo.xml*' -not -path '*/target/*' -not -path '*/vendor/*')
fi

section "Spacing (hardcoded-spacing)"
scan WARN hardcoded-spacing \
  '\.(spacing|padding)\(\s*(\[[^]]*[1-9][0-9.]*[^]]*\]|[1-9][0-9]*(\.[0-9]+)?(_?(f32|u16|u32))?)\s*\)' \
  "literal spacing/padding: use cosmic::theme::spacing() (space_xxs ... space_xxxl); tokens/spacing.md"
scan WARN hardcoded-size 'Length::Fixed\(\s*[0-9]' \
  "fixed pixel width/height: prefer Fill/Shrink or theme-derived sizes unless a canvas needs it"

section "Color and radius (hardcoded-color)"
scan WARN hardcoded-color 'Color::(from_rgba?8?|WHITE|BLACK|from_rgb8)|Color::from_rgb|"#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?"' \
  "literal color: read from cosmic::theme::active().cosmic() or use style classes; tokens/color.md" \
  '^\s*//'
scan WARN hardcoded-radius 'radius:\s*[0-9.]+\.into\(\)|Border::with_radius\(\s*[0-9]|border_radius\(\s*[0-9]' \
  "literal corner radius: use theme.cosmic().radius_s() etc.; tokens/radii.md"

section "Typography (hardcoded-text-size)"
scan WARN hardcoded-text-size '(text|title[1-4]|heading|body|caption)(::[a-z0-9_]+)?\(.*\)\.size\(\s*[0-9]' \
  "literal text size: use text::title3/heading/body/caption presets; tokens/typography.md"

section "Localization (missing-i18n)"
scan WARN missing-i18n \
  '(widget::|cosmic::widget::)?(text(::(title[1-4]|heading|body|caption|caption_heading))?|button::(standard|suggested|destructive|text|link)|\.title|\.body|\.description|\.tooltip|tooltip)\(\s*"[A-Za-z][^"]*[a-z][^"]*"' \
  "user-visible string literal: wrap in fl!(...) (skills/i18n-fluent)" \
  'fl!|tracing::|println!|eprintln!|format!\("\{'
if [ "$uses_cosmic" = 1 ] && [ ! -f i18n.toml ]; then
  emit WARN missing-i18n "." "no i18n.toml (template ships one); app strings cannot be localized"
fi

section "Core-app house style (tab-bar-height, menu-item-width)"
# file-level checks: a call chain spans lines, so test the whole file. Evidence: reference/core-app-conventions.md
filerule() { # rule call-regex needed-regex message
  local rule=$1 call=$2 need=$3 msg=$4 f hits=0
  while IFS= read -r -d '' f; do
    if grep -qE "$call" "$f" && ! grep -qE "$need" "$f" && ! grep -q "lint-ignore: $rule" "$f"; then
      emit WARN "$rule" "$f" "$msg"; hits=$((hits + 1))
    fi
  done < <(rs_files)
  [ "$hits" -eq 0 ] && echo "  ok ($rule)"
  return 0
}
filerule tab-bar-height 'tab_bar::horizontal\(' 'button_height\(' \
  "tab_bar::horizontal defaults to 44 px buttons; cosmic-files/edit/term all set .button_height(32)"
filerule menu-item-width 'menu::bar\(' 'item_width\(' \
  "menu bar items default to 150 px wide; cosmic-files/edit/term/player set Uniform(320..360)"

section "Deprecated / drift (deprecated-api)"
scan WARN deprecated-api 'cosmic::app::(context_drawer|ContextDrawer)|app::context_drawer::(context_drawer|about)\(' \
  "deprecated at libcosmic 82eabc8: use cosmic::widget::context_drawer / ContextDrawer / about"

section "Config (config-storage)"
gs=$(find . -name '*.gschema.xml' -not -path '*/target/*' | head -3)
if [ -n "$gs" ]; then
  while IFS= read -r g; do emit WARN config-storage "$g" "GSettings schema in a COSMIC app: use cosmic-config (skills/cosmic-config-state)"; done <<< "$gs"
else
  echo "  ok (no gschema)"
fi
if [ "$uses_cosmic" = 1 ] && ! grep -rqs 'CosmicConfigEntry\|cosmic_config\|cosmic-config' --include='*.rs' --include=Cargo.toml . 2>/dev/null; then
  emit WARN config-storage "." "no cosmic-config usage: if the app has settings/state, persist via cosmic-config"
fi

section "Window (min-size)"
if grep -rqs 'cosmic::app::run\|app::run_single_instance\|cosmic::applet::run' --include='*.rs' .; then
  if grep -rqs 'applet::run' --include='*.rs' .; then
    echo "  ok (applet: size managed by panel)"
  elif grep -rqs 'size_limits' --include='*.rs' .; then
    echo "  ok (size_limits set)"
  else
    emit WARN min-size "src/main.rs" "no Settings::size_limits: template sets min 360x180 (metainfo promises 360)"
  fi
else
  echo "  (no app entry point found)"
fi

section "Metadata (metainfo)"
mi=$(find . -name '*metainfo.xml*' -not -path '*/target/*' -not -path '*/vendor/*')
if [ -z "$mi" ]; then
  emit WARN metainfo "." "no metainfo file"
else
  while IFS= read -r m; do
    if ! grep -qE 'com\.system76\.Cosmic(Application|Applet)' "$m"; then
      emit WARN metainfo "$m" "missing <provides><id>com.system76.CosmicApplication</id> (or CosmicApplet)"
    fi
    if [[ $m == *.xml ]] && ! grep -q '{{' "$m" && command -v appstreamcli >/dev/null 2>&1; then
      appstreamcli validate --no-net "$m" >/dev/null 2>&1 || emit WARN metainfo "$m" "appstreamcli validate reports problems (run it for detail)"
    fi
  done <<< "$mi"
fi
if command -v desktop-file-validate >/dev/null 2>&1; then
  while IFS= read -r d; do
    [ -n "$d" ] || continue
    grep -q '{{' "$d" && continue
    # 'COSMIC' is the template's own non-registered category; official apps use it too
    out=$(desktop-file-validate "$d" 2>&1 | grep -v 'unregistered value "COSMIC"' || true)
    [ -z "$out" ] || emit WARN desktop-entry "$d" "$(echo "$out" | head -1)"
  done < <(find . -name '*.desktop' -not -path '*/target/*' -not -path '*/vendor/*')
fi

section "Template leftovers (template-leftover)"
hits=$(grep -rnE 'cosmic-app-template|cosmic_app_template|dev\.mmurphy' --include='*.rs' --include='*.toml' --include='*.desktop' --include='*.xml' --include='*.ftl' . 2>/dev/null | grep -v -e '/target/' -e '/vendor/' -e 'Cargo.lock' | head -5 || true)
if [ -n "$hits" ]; then
  while IFS= read -r h; do emit WARN template-leftover "${h%%:*}" "template placeholder text: ${h#*:}"; done <<< "$hits"
else
  echo "  ok"
fi

if [ "$cargo" = 1 ]; then
  section "cargo clippy (pedantic)"
  if command -v cargo >/dev/null 2>&1; then
    if ! cargo clippy --all-features -- -W clippy::pedantic 2>&1 | tail -30; then :; fi
    [ "${PIPESTATUS[0]}" -eq 0 ] || emit ERROR clippy "." "cargo clippy failed"
  else
    echo "  cargo not installed: skipped"
  fi
fi

printf '\nsummary: %d error(s), %d warning(s)\n' "$errors" "$warns"
[ "$errors" -gt 0 ] && exit 1
[ "$strict" = 1 ] && [ "$warns" -gt 0 ] && exit 1
exit 0
