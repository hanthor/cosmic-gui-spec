# Measured facts: COSMIC Terminal

> Repo `pop-os/cosmic-term` at `8fa75e1969875ba3b62dec815771bb8a6f39ed4f`. Paths relative to that repo; `libcosmic:` = `82eabc844907f90b8bceee50c3fa5210773d1e19`.
> Spacing is Standard density (`tokens/spacing.md`). Pattern notes: [audits/cosmic-term.md](../../audits/cosmic-term.md); only measurements added here.

## 1. Window

| Property | Value | Cite |
|---|---|---|
| APP_ID | `com.system76.CosmicTerm` | src/main.rs:1713 |
| Default size | not set; libcosmic default 1024 x 768 | src/main.rs:202, libcosmic:src/app/settings.rs:109 |
| Min size | 360 x 180 | src/main.rs:204 |
| Close / decorations | `exit_on_close` NOT overridden (files/edit set false); libcosmic defaults otherwise | src/main.rs:202-204 |
| Content container | `content_container = false` so the terminal paints edge to edge; `show_headerbar` from config (default true) | src/main.rs:1725-1726, src/config.rs:263 |
| Multi-window | yes (New window action, file-chooser window via `view_window`) | src/main.rs:3339 |
| Single-instance | none found; daemonizes when stdin is a TTY (`fork::daemon`) | audit main.rs:151 |

## 2. Header bar

| Slot | Content | Cite |
|---|---|---|
| start | `responsive_menu_bar()`: File, Edit, View | src/main.rs:3325, src/menu.rs:152 |
| center | not overridden | audit |
| end | `button::custom(icon_cache_get("list-add-symbolic", 16))` + `.padding(8)` + `style::Button::Icon`, new tab | src/main.rs:3329-3336 |

Menu bar: `ItemHeight::Dynamic(40)`, `ItemWidth::Uniform(320)`, spacing literal `4.0` (src/menu.rs:153-155). Context menu items `ItemWidth::Uniform(360)` (main.rs:3445).
`list-add-symbolic` exists in reference/icons-cosmic.txt but the app bundles its own copy (src/icon_cache.rs:33-41: dialog-error, edit-clear, edit-delete, edit-undo, list-add, go-down, go-up, view-more, window-close, all `-symbolic`, 16px).
Header is user-hideable (Settings > Advanced "Show header"; context menu checkbox "Window header"). Header density: no override found.

## 3. Navigation

No nav bar. Tabs: `tab_bar::horizontal` per pane, only when that pane has >1 tab; `.button_height(32)`, `.button_spacing(space_xxs)` = 8, `.tab_drag_threshold(25.)`, drag id `x-cosmic-term/tab`; wrapper container `.width(Fill)` with custom style = `background(transparent).base` bg and `.on` text/icon (main.rs:3369-3394). Splits via `PaneGrid`: `.on_resize(space_xxs, ..)` = 8 resize leeway (3532); with borders on, `spacing(space_xxxs)` = 4 between panes (3540).

## 4. Layout metrics (src/main.rs)

| Region | Value | Kind | Cite |
|---|---|---|---|
| Terminal widget padding | `space_xxs` = 8 | token | 3418 |
| Terminal scrollbar | `space_xxs` = 8 (read from system theme) | token | src/terminal_box.rs:436 |
| Pane border | 1.0 stroke (only when enabled and >1 pane); radius = `radius_s` + `space_xxxs`/2 (+2) | token+literal | 3358-3362, 3630-3640 |
| Find bar | `layer_container` Primary; row `.padding(space_xxs)` = 8, `.spacing(space_xxs)` = 8; input `Length::Fixed(320.0)`; 16px bundled icons, buttons `.padding(space_xxs)` | token + literal | 3471-3506 |
| Header "+" button | `.padding(8)` | hardcoded | 3333 |
| Color-scheme popup menu | `.padding(1)`, `Length::Fixed(120.0)`, radius `radius_s + 1`, 1px divider border | hardcoded | src/menu.rs:117-134 |
| Shortcuts list | action rows `[space_xxs, space_m]` = [8,24], divider `space_s`; binding rows `[space_xxs, space_xl]` = [8,48], divider `space_l` | token | 1018-1023 |
| Profile details | `padding([0, space_s])` = [0,16], `spacing(space_xs)` = 12, inner `space_xxxs` = 4; container left/right `space_s` | token | 1231-1300 |
| Terminal font | default `Noto Sans Mono` 14, line height `ceil(size*1.4)`, zoom step 100%, opacity 100 | config | src/config.rs:256-261, 341-343 |

Spacing is read via `self.core().system_theme().cosmic().spacing` (and `cosmic.spacing` at 3354); `theme::spacing()` is never used (audit).

## 5. Typography

`text::body`: find tooltips (3485, 3494), shortcut hints/"No shortcuts" (1057-1106), color-scheme import errors (992). `text::heading`: shortcut action label with `.width(Fill)` (1072). `text::caption`: profile field descriptions "Override the default tab title" / "Remain open after child process exits." (1235, 1290). Terminal text is drawn by `TerminalBox` from config font, not a text class. No `.size()` overrides in UI code (unverified for terminal_box.rs).

## 6. Colors / containers

- Buttons: `suggested` (Replace), `standard` (Cancel, Import, Add profile), `text` (Cancel capture), `style::Button::Icon` for icon buttons.
- Containers: `layer_container(..).layer(Layer::Primary)` for find bar (3509); tab strip uses `style::Container::Custom` with `cosmic.background(theme.transparent)` tokens (3380-3390).
- Transparency aware: opacity = `alpha_map.blurred_alpha(frosted)` when the theme is transparent, else config ratio (3413-3417); opacity slider hidden when transparent (main.rs:1411). Divider/border alpha handled in `pane_divider_color`/`pane_border` with unit tests (3612-3690).
- Terminal ANSI colors come from its own color schemes (src/terminal_theme.rs), not the COSMIC palette: a necessary custom-color exception. Color-scheme popup is a hand-styled container (menu.rs:119-134) with a `//TODO: move style to libcosmic`.

## 7. Dialogs, menus, drawer

Dialog (main.rs:3297-3321): one `widget::dialog()`, title "Replace shortcut?", body "{binding} is already assigned to {existing}. Replace it with {new_action}?", primary **suggested** "Replace", secondary standard "Cancel". No icon.

Menu bar (src/menu.rs:158-235; strings i18n/en/cosmic_term.ftl):
- File: New tab, New window | Profile > (profile names), Profiles... | Close tab | Quit.
- Edit: Copy, Paste, Select all | Clear scrollback | Find.
- View: Larger text, Default text size, Smaller text | Next tab, Previous tab | Move tab left, Move tab right | Split horizontal, Split vertical, Maximize or restore pane | Color schemes..., Keyboard shortcuts..., Settings..., Passwords... (feature) | About COSMIC Terminal...
Context menu (menu.rs:42-95): [Open Link, Copy Link, divider if on link] New tab | Copy, Paste, Select all | Clear scrollback | Split horizontal, Split vertical, Maximize or restore pane | checkbox "Window header" | Passwords... (feature), Settings...
Drawer pages (main.rs:3257-3295; returns `None` when closed): About (no title), "Color schemes", "Keyboard shortcuts", "Profiles", "Settings", "Passwords" (feature). Color-scheme rows use `view-more-symbolic` popup (Rename/Export/Delete) plus standard "Import" button (898-1008).

## 8. Empty states

None found: a pane without a terminal renders an empty column; "No shortcuts" `text::body` row appears in the shortcuts list (main.rs:1080); profiles section shown only if profiles exist (src/menu.rs:148 `//TODO: what to do if there are no profiles?`).

## 9. Shortcuts (default map `fallback_shortcuts`, src/shortcuts.rs:439-513; user-remappable, config key `shortcuts_custom`)

| Keys | Action |
|---|---|
| Ctrl+Shift+C / V / A, Shift+Insert | copy, paste, select all, paste primary |
| Ctrl+C | Copy or SIGINT |
| Ctrl+Shift+F | find |
| Ctrl+Shift+N / T / W / Q | new window / new tab / close tab / close window |
| Ctrl+, , F11 | settings, fullscreen |
| Ctrl+Alt+D / R, Ctrl+Shift+X | split horizontal / split vertical, maximize pane |
| Ctrl+Alt+P | password manager (feature) |
| Ctrl+Tab, Ctrl+Shift+Tab | next / previous tab |
| Ctrl+Shift+PageUp / PageDown | move tab left / right |
| Ctrl+Shift+1..9 | activate tab 1-9 |
| Ctrl+0 / - / = / + | zoom reset / out / in / in |
| Ctrl+Shift+Arrows or H/J/K/L | focus pane left/down/up/right |
| Ctrl+Alt+L | clear scrollback |

Terminal convention: all app shortcuts use Ctrl+Shift so plain Ctrl+letter reaches the shell (contrast edit/files using plain Ctrl).

## 10. Settings drawer (main.rs:1327-1560)

`settings::view_column` of sections: **Appearance** (Theme, Color scheme dark, Color scheme light, Zoom steps dropdowns; "Background opacity" slider 0..=100 with `{n}%` description, hidden when transparent); **Font** (Font, Font size dropdowns; "Advanced font settings" toggle button using `go-up/down-symbolic`, revealing Font stretch, Normal/Dim/Bold font weight dropdowns and toggler "Make bold text brighter"); **Splits** (togglers "Typing focus follows mouse", "Show pane borders"); **Advanced** (togglers "Show header" with description "Reveal the header from the right-click menu", "New tabs and windows use current directory"). Profiles page: per-profile section with delete/up/down icon buttons, expandable fields (Name, Command line, Tab title, Working directory, Hold toggler), then standard "Add profile" right-aligned (main.rs:1131-1325).

## 11. Disagreements with libcosmic/tokens

- Literals: menu spacing `4.0`, item width 320, header `.padding(8)`, find input 320, popup menu `padding(1)`/120.
- Opacity can be forced down by compositor blur (theme.transparent) and the window header can be removed, which departs from default window chrome.
- `exit_on_close` left default (differs from files/edit); `context_drawer()` returns `Option` (audit note); shortcuts are remappable unlike files/edit.
- `button::custom` + `style::Button::Icon` + bundled SVGs where `button::icon(icon::from_name(..))` would do.

## Not verified

Single-instance behavior; header density; font/size overrides inside terminal_box.rs; rendered pane border colors. Did not build or run.
