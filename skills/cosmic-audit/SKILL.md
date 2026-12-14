---
name: cosmic-audit
description: Audit a libcosmic (COSMIC) Rust app for native-ness and convention compliance, then fix it. Runs scripts/lint-app.sh, then a manual 10-category pass. Use when asked to audit, review, polish or "make native" a COSMIC app, or before release.
---

# Audit and fix loop

There is no official COSMIC HIG (`reference/no-official-hig.md`): rules are derived.
Severity: **critical** broken/mismatched identity or crash risk, **major** violates
a library default or breaks user preferences, **minor** polish.

## Step 0 - automatic

```bash
scripts/lint-app.sh /path/to/app        # exit 1 on findings
scripts/check-icons.sh /path/to/app     # icon names vs reference/icons-cosmic.txt (warnings)
```

## Step 1 - categories (read only the named file)

| # | Category | Look for | Read |
|---|----------|----------|------|
| 1 | Identity | APP_ID == desktop stem == metainfo id == Icon == Flatpak id | `skills/desktop-entry-metainfo` |
| 2 | Spacing | literal `.spacing(8)` `.padding(12)` `Length::Fixed(..)` | `tokens/spacing.md` |
| 3 | Color/radius | `Color::from_rgb`, literal radii | `tokens/color.md`, `tokens/radii.md` |
| 4 | Typography | `.size(N)` on text | `tokens/typography.md` |
| 5 | i18n | string literals in widgets | `skills/i18n-fluent` |
| 6 | Structure | nav/header/context drawer usage matches model | `skills/app-model`, `components/` |
| 7 | Config | cosmic-config versioned, watched; no ad-hoc files | `skills/cosmic-config-state` |
| 8 | Keyboard | Esc/Ctrl+F handled, shortcut table, no Super | `skills/keyboard-and-windows` |
| 9 | A11y | feature state honest, tooltips, focus | `skills/accessibility-status` |
| 10 | Packaging | metainfo validates, provides id, min width 360 | `skills/flatpak-packaging` |

Report as `HIG-AUDIT.md` (in the app's `docs/` or root): per category a table `| Severity | file:line | Issue | Fix |`.
Do not report a category with no findings; do not pad. Note what you did not test (never claim a11y or tiling behavior without running).

## Step 2 - fix loop

Order: 1, 7, 5, 2, 3, 4, 6, 8, 10, 9. One commit per category. After each, re-run
`scripts/lint-app.sh` and `cargo clippy --all-features -- -W clippy::pedantic`
(`just check`). Do not "fix" a literal that a library widget requires (e.g. `Length::Fixed`
for a custom canvas); add `// lint-ignore: <rule> <reason>` and move on.

## Known false-positive classes

Official apps themselves contain literal paddings and widths (audits report counts).
Treat lint output as a worklist, not a verdict.
