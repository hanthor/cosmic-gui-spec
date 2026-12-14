# Core-app conventions (the "house style")

Synthesis of the ten measured files in `reference/core-apps/` (files, edit, term, store, settings, player,
launcher, applibrary, applets, panel; commits in each header). "N/M apps" counts only apps that have the feature.
Every number below is cited in the per-app file; none were rendered or run (all source reading).
Confidence: **high** = >=3 apps agree at source, **medium** = 2 apps or lib default plus 1, **low** = one app.

## Recurring numbers

| Convention | Value | Apps | Conf. |
|------------|-------|------|-------|
| Default window size | not set by app, so libcosmic 1024 x 768 (file-chooser dialog: 1024 x 640) | files, edit, term, store, player, settings | high |
| Minimum window | 360 x 180 (files, edit, term, player); 360 x 300 (settings); 420 x 300 (store) | 6 apps | high for width 360 |
| `exit_on_close(false)` | set (background-capable) | files, edit, store | high |
| Header start slot | menu bar (files, edit, term, player) or search button (store, settings) | 6 | high |
| Header search | `button::icon(system-search-symbolic).padding(8)`, expands to `search_input` `Fixed(240)` | files, store, settings | high |
| Menu bar | `ItemHeight::Dynamic(40)` (lib default); `ItemWidth::Uniform(320 or 360)` (lib default 150); spacing `space_xxxs` 4 (files, player) or literal 4 (edit, term) | files, edit, term, player | high |
| Tab bar | `.button_height(32)` (lib `tab_bar::horizontal` default is 44), spacing `space_xxs`, `tab_drag_threshold(25)`; shown only with >1 tab (edit: always) | files, edit, term | high |
| Context-menu / popup row padding | `[space_xxs, space_m]` = 8/24 (`menu_control_padding`) | launcher, applibrary, player dropdowns, applets | high |
| Page text classes | `title2` page titles (store), `title3` (settings, sub-page), `title4` section titles, `heading` labels, `body` rows, `caption` descriptions; no `.size()` overrides found | store, player, settings (launcher and applibrary do override) | high |
| Dialog shape | `widget::dialog().title().body().icon()`, primary `suggested` (or `destructive` for delete/remove/uninstall), secondary `standard` Cancel | files, edit, store, settings (applibrary hand-builds 142 px buttons instead) | high |
| Icon size in controls and nav | 16 px, set explicitly | files, store, player, settings (`go-next` 16-20) | high |
| Dialog icon size | 64 (store), 48 (applibrary) | 2 | low |
| Settings sections | `settings::view_column` (24 between sections), section inner gap 8, item row gap `space_xs` 12 (library values) | settings, store, files, edit, term (all use `settings::view_column`) | high |
| Applet popup | width fixed 360, height 1..1000 (container) / 1080 (positioner), 4 px from panel | all popup applets | high (lib) |
| Applet popup structure | `column.padding([8, 0])` of `menu_button` / `padded_control` rows; dividers `[space_xxs, space_s]` | 10 applets | high |
| Panel icon sizes (symbolic) | XS/S/M/L/XL = 16/20/28/32/48 with paddings 8/10/14/16/16 | cosmic-panel-config | high |
| Panel / dock defaults | Panel XS, Dock M (shipped schema) or L (in-code); two sources disagree | panel | low (which wins unverified) |
| Window radius at Round | `radius_s` 8 for content; overlays (launcher, applibrary) use `radius_s` +4 = 12 | launcher, applibrary | medium |
| Overlay text size | `default_text_size(16)`, `scale_factor(1.0)`, 600 wide | launcher, applibrary | medium |
| Settings page width | content `max_width(800)`, side padding `space_l` 32 (`space_s` 16 condensed) | settings only (template says 600; store 1600) | low |

## HIG vs practice

There is no HIG (`reference/no-official-hig.md`); "written" = libcosmic book, the app template, `tokens/*.md`, libcosmic defaults.

| Written | Practice | Where |
|---------|----------|-------|
| Use spacing tokens, never literals (`tokens/spacing.md`) | Literals are common: launcher and applibrary use only literals for padding/spacing (`[24,32]`, `[8,24]`, 16, 8); applets use `[8, 0]`, `padding(8)`, `spacing(12/24)`; store card rows 17/21/32; settings preview cards 191x100, 204x138, 240x160 | launcher, applibrary, applets, store, settings, player |
| Content width 600 (template `view()`) | settings 800, store 1600, player 320 audio column | settings, store, player |
| Min size 360 x 180 (template, metainfo) | store 420 x 300, settings 360 x 300 | store, settings |
| `tab_bar::horizontal` default button height 44 (libcosmic) | 32 in all three tabbed apps | files, edit, term |
| `menu::bar` default item width 150 (libcosmic); template sets none | 320 / 360 in all four menu apps | files, edit, term, player |
| Applet popup 100..500 x 100..400 (book), 300..372 x 200..1080 (template) | libcosmic `popup_container` fixed 360 wide; app-list overrides for window popups (up to 1408 wide) | applets |
| Book: apps "should strive to utilize" header/nav/drawer | launcher, applibrary and panel have none (layer-shell overlays, not libcosmic apps in the usual sense) | launcher, applibrary, panel |
| Colors from the theme (`tokens/color.md`) | `Color::WHITE/BLACK`, hex literals: settings display frame and frosted gradient, edit diff colors (`#004000`/`#400000`, TODO), term ANSI schemes, player video black, store gallery alpha 0.9 | settings, edit, term, player, store |
| Radius from theme (`tokens/radii.md`) | player popup literal 8, applibrary and launcher `radius_s`+4 | player, launcher, applibrary |
| `a11y` default-on in libcosmic | files, edit, term turn it off (crash TODO), store optional, settings on | see `skills/accessibility-status` |
| Icon names exist in the cosmic-icons set | files (`view-grid-symbolic`, `view-list-symbolic`), player (3 names), settings (`preferences-desktop-display-symbolic`) use names missing from `reference/icons-cosmic.txt`; edit, term, store, player bundle their own SVGs | per-app files |
| Dialog: title/body/primary/secondary | edit's save prompt has three actions: Save primary, Discard destructive secondary, Cancel tertiary text button | edit |

## Where to look for what

- Window, header, nav, drawer geometry: `tokens/sizing.md`; a real example per app in `reference/core-apps/<app>.md` sections 1-3.
- A page of settings: `reference/core-apps/settings.md` sections 4-5, then `components/settings-section.md`.
- A file/list/grid app: `files.md` (item 112 x 136 grid, 48 px rows), `store.md` (cards 288 x 102).
- A panel applet: `applets.md` and `panel.md` (button box = icon + paddings; popup structure).
- Theme numbers to compare against: `tokens/palette-defaults.md`.

## Not verified

Nothing rendered, so no pixel-level claim is checked against a screenshot. Apps not measured: cosmic-viewer, cosmic-reader,
cosmic-monitor, cosmic-osk, cosmic-greeter, cosmic-initial-setup, cosmic-notifications, cosmic-workspaces. The settings
pages not read (accessibility, input, sound, power, system) may disagree with the pages measured.
