---
name: cosmic-gui
description: Resource for building, auditing and fixing native COSMIC desktop apps and panel applets (libcosmic on iced, Rust). Design tokens (spacing, radii, color, type, icons), libcosmic component notes, task skills, real-app audits, lint scripts. Use when the user mentions COSMIC, libcosmic, cosmic-config, iced apps for COSMIC, a COSMIC applet, or wants an app to feel native on System76's COSMIC desktop.
---

# COSMIC GUI - Router

Read ONLY the one or two files your task needs. There is **no official COSMIC HIG**
(`reference/no-official-hig.md`); rules here are derived from libcosmic source and
official apps, pinned in `reference/provenance.md`. Your `Cargo.lock` is your libcosmic version.

## Route by task

| Task | Read |
|------|------|
| New app end to end | `QUICKSTART.md`, then `skills/scaffold-app/SKILL.md` |
| Understand Application/Message/Task/subscriptions | `skills/app-model/SKILL.md` |
| Preferences / settings UI | `skills/settings-page/SKILL.md` |
| Persist settings or window state | `skills/cosmic-config-state/SKILL.md` |
| Translate strings | `skills/i18n-fluent/SKILL.md` |
| Panel applet / popup | `skills/applets/SKILL.md` |
| Shortcuts, window size, tiling, multi-window | `skills/keyboard-and-windows/SKILL.md` |
| Accessibility claims or work | `skills/accessibility-status/SKILL.md` |
| .desktop, metainfo, app id, icon | `skills/desktop-entry-metainfo/SKILL.md` |
| Flatpak / just / distro packaging | `skills/flatpak-packaging/SKILL.md` |
| "Is this native?" / port vs rewrite | `skills/native-ness/SKILL.md` |
| Match the core apps' look and feel | `skills/cosmic-look-and-feel/SKILL.md`, `reference/core-app-conventions.md` |
| Audit or polish an app | `skills/cosmic-audit/SKILL.md` (first run `scripts/lint-app.sh <dir>`) |

## Route by lookup

| Need | Read |
|------|------|
| Spacing / radii / density | `tokens/spacing.md`, `tokens/radii.md` |
| Colors, accent, theme accessors | `tokens/color.md`; default hex values `tokens/palette-defaults.md` |
| Text presets | `tokens/typography.md` |
| Window, nav, drawer sizes, breakpoint | `tokens/sizing.md` |
| Icon names | `tokens/icons.md`; grep `reference/icons-cosmic.txt`; `scripts/check-icons.sh` |
| A widget's API | `components/<name>.md` (list in `INDEX.md`) |
| How an official app does X | `audits/<app>.md` (patterns), `reference/core-apps/<app>.md` (measured numbers) |
| Where a claim comes from / what was not verified | `reference/provenance.md`, `reference/open-questions.md` |

## Defaults to memorize

- Spacing from `cosmic::theme::spacing()` (`space_xxs`...); never literal px. Colors and radii from the active theme.
- Use `widget::text::{title3,heading,body,caption}`, not `.size(N)`.
- `Application::APP_ID` == desktop file stem == metainfo `<id>` == icon name; template ships a placeholder id: change it.
- Every user string through `fl!`; settings through `cosmic-config` (no GSettings).
- Header/nav/context drawer/dialog are Application hooks, not widgets you place.
- Min window width 360 px; condensed layout below 648 px. Esc/Ctrl+F/Tab are framework-level.
- Say "unverified" for anything you did not run; accessibility in particular is experimental.
