# Index (catalog)

Agents: start at [SKILL.md](SKILL.md). This is the human-browsable list; counts are
generated (`scripts/counts.sh`): <!-- count:skills -->13<!-- /count --> skills,
<!-- count:components -->15<!-- /count --> components, <!-- count:audits -->11<!-- /count --> audits,
<!-- count:tokens -->7<!-- /count --> token files, <!-- count:scripts -->5<!-- /count --> scripts.

## Skills
| Skill | One line |
|-------|----------|
| [scaffold-app](skills/scaffold-app/SKILL.md) | cargo-generate template, what it gives, the APP_ID gap |
| [app-model](skills/app-model/SKILL.md) | Application trait, Message/Task, subscriptions |
| [settings-page](skills/settings-page/SKILL.md) | preferences UI; cosmic-settings page/binder |
| [cosmic-config-state](skills/cosmic-config-state/SKILL.md) | versioned settings and state, live watch |
| [i18n-fluent](skills/i18n-fluent/SKILL.md) | `fl!`, .ftl layout, i18n.toml |
| [applets](skills/applets/SKILL.md) | panel applets, popups, desktop keys, env |
| [keyboard-and-windows](skills/keyboard-and-windows/SKILL.md) | shortcuts, sizes, tiling, multi-window |
| [accessibility-status](skills/accessibility-status/SKILL.md) | honest a11y state and fallbacks |
| [desktop-entry-metainfo](skills/desktop-entry-metainfo/SKILL.md) | xdgen flow, desktop file, AppStream |
| [flatpak-packaging](skills/flatpak-packaging/SKILL.md) | BaseApp manifest, just, distro packages |
| [native-ness](skills/native-ness/SKILL.md) | native vs port: theme, portals, config, chrome |
| [cosmic-audit](skills/cosmic-audit/SKILL.md) | audit and fix loop |
| [cosmic-look-and-feel](skills/cosmic-look-and-feel/SKILL.md) | match the core apps: measured numbers and checklist |

## Tokens
[spacing](tokens/spacing.md) · [radii](tokens/radii.md) · [color](tokens/color.md) ·
[typography](tokens/typography.md) · [sizing](tokens/sizing.md) · [icons](tokens/icons.md) ·
[palette-defaults](tokens/palette-defaults.md)

## Components
[header-bar](components/header-bar.md) · [nav-bar](components/nav-bar.md) ·
[context-drawer](components/context-drawer.md) · [dialog](components/dialog.md) ·
[toaster](components/toaster.md) · [settings-section](components/settings-section.md) ·
[segmented-button](components/segmented-button.md) · [button](components/button.md) ·
[text-input](components/text-input.md) · [menu-bar](components/menu-bar.md) ·
[popover](components/popover.md) · [list-column](components/list-column.md) ·
[about](components/about.md) · [icon](components/icon.md) · [applet-widgets](components/applet-widgets.md)

## Audits (official unless noted)
[files](audits/cosmic-files.md) · [edit](audits/cosmic-edit.md) · [term](audits/cosmic-term.md) ·
[store](audits/cosmic-store.md) · [settings](audits/cosmic-settings.md) · [player](audits/cosmic-player.md) ·
[launcher](audits/cosmic-launcher.md) · [applibrary](audits/cosmic-applibrary.md) ·
[applets](audits/cosmic-applets.md) · [panel](audits/cosmic-panel.md) (not a libcosmic app) ·
[calculator](audits/cosmic-calculator.md) (community, cosmic-utils). Template: [audits/TEMPLATE.md](audits/TEMPLATE.md).

## Scripts and reference
[lint-app.sh](scripts/lint-app.sh) · [check-icons.sh](scripts/check-icons.sh) ·
[counts.sh](scripts/counts.sh) · [validate-spec.sh](scripts/validate-spec.sh) ·
[verify-pin.sh](scripts/verify-pin.sh) · [tests/run-tests.sh](tests/run-tests.sh) ·
[provenance](reference/provenance.md) · [no official HIG](reference/no-official-hig.md) ·
[icon catalog](reference/icons-cosmic.txt) · [open questions](reference/open-questions.md) ·
[core-app conventions](reference/core-app-conventions.md) · core apps: [files](reference/core-apps/files.md) ·
[edit](reference/core-apps/edit.md) · [term](reference/core-apps/term.md) · [store](reference/core-apps/store.md) ·
[settings](reference/core-apps/settings.md) · [player](reference/core-apps/player.md) ·
[launcher](reference/core-apps/launcher.md) · [applibrary](reference/core-apps/applibrary.md) ·
[applets](reference/core-apps/applets.md) · [panel](reference/core-apps/panel.md)
