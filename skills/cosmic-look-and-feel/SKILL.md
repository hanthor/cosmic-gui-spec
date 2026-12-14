---
name: cosmic-look-and-feel
description: Make a new COSMIC/libcosmic app indistinguishable in style from System76's core apps (Files, Edit, Terminal, Store, Settings, Player), with the measured numbers and a checklist. Use when asked to make an app look native, match the core apps, pick sizes/spacing/widgets for a window, header, tabs, menus, dialogs or settings, or to review an app's visual fidelity.
---

# Look and feel: match the core apps

No HIG exists (`reference/no-official-hig.md`); the reference is what the core apps do.
Numbers and the full table: `reference/core-app-conventions.md`; per-app detail: `reference/core-apps/<app>.md`.
Theme values to compare against: `tokens/palette-defaults.md`. Start from `skills/scaffold-app`.

## Procedure

1. Pick the closest core app by shape: file/list/tabs = files; document + tabs + find bar = edit; settings pages = settings;
   cards/grids = store; media = player; panel applet = applets; overlay = launcher.
   Read that app's file in `reference/core-apps/` sections 1-4 (window, header, nav, layout) before writing UI.
2. Window: do not set a default size (libcosmic gives 1024 x 768); set `size_limits` min width 360 (height 180 like the template).
3. Header (Application hooks, not widgets): menu bar in `header_start` for document/file apps; search icon button
   (`system-search-symbolic`, padding 8) that expands to `search_input` 240 wide for list apps. Menu bar: `item_width(Uniform(320))`.
4. Tabs: `tab_bar::horizontal(..).button_height(32).button_spacing(space_xxs)`, shown only with more than one tab.
5. Layout: tokens for every gap (`tokens/spacing.md`); page column `space_s`/`space_m`; settings via `settings::view_column`
   and `settings::section().title(..)`, controls = toggler / dropdown / radio / spin_button in `settings::item`.
6. Text: only `title2/3/4`, `heading`, `body`, `caption`, `monotext`. No `.size()`.
7. Dialogs: `widget::dialog().title().body().icon()`; primary `suggested` (destructive for delete/remove), secondary `standard` Cancel.
   Icon 64 for error/question dialogs (store).
8. Icons: 16 px symbolic in controls and nav; check names with `scripts/check-icons.sh`; bundle your own SVG when absent.
9. Colors and radii only from the theme; accept the tradeoffs the core apps make only where listed in the HIG-vs-practice table.
10. Run `scripts/lint-app.sh`; treat `tab-bar-height` and `menu-item-width` as house-style findings.

## Checklist (all must be yes)

- [ ] No default window size set; min width >= 360.
- [ ] Every spacing/padding is a `space_*` token, every radius a theme radius (core apps cheat; you should not need to).
- [ ] Header content in `header_start`/`header_end`; search = icon button then 240 px input.
- [ ] Menu bar items 320 wide; tab bar buttons 32 high.
- [ ] Section titles `heading`/`title4`, rows `body`, descriptions `caption`.
- [ ] Settings in a context drawer (`context-drawer`) or a page using `settings::view_column`; Esc closes the drawer.
- [ ] Dialog primary/secondary as above; Cancel always present.
- [ ] Empty state: centered column, icon 64 + `body` text + one `suggested` action (player) or a single `body` line (store).
- [ ] Condensed layout works at 360 px content width; nav bar toggles below 648 px (`tokens/sizing.md`).
- [ ] Verified against the nearest core app file, not memory; anything unverified said so.
