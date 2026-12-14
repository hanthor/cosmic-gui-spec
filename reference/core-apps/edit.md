# Measured facts: COSMIC Text Editor

> Repo `pop-os/cosmic-edit` at `6af05023c17178c96834ec05dd286329100a4f45`. Paths relative to that repo; `libcosmic:` = `82eabc844907f90b8bceee50c3fa5210773d1e19`.
> Spacing is Standard density (`tokens/spacing.md`). Pattern notes: [audits/cosmic-edit.md](../../audits/cosmic-edit.md); only measurements added here.

## 1. Window

| Property | Value | Cite |
|---|---|---|
| APP_ID | `com.system76.CosmicEdit` | src/main.rs:1395 |
| Default size | not set; libcosmic default 1024 x 768 | src/main.rs:182, libcosmic:src/app/settings.rs:109 |
| Min size | 360 x 180 | src/main.rs:184 |
| Close / decorations | `exit_on_close(false)`; libcosmic defaults (client decorations, resize border 8.0) | src/main.rs:185, libcosmic:src/app/settings.rs:98,104 |
| Multi-window | yes (feature `multi-window`; New window action; file chooser is its own window via `view_window`) | src/main.rs:3323, key_bind.rs:34 |
| Single-instance | none found; app daemonizes from a TTY (main.rs:94-96) | unverified |

## 2. Header bar

| Slot | Content | Cite |
|---|---|---|
| start | `responsive_menu_bar()`: File, Edit, View | src/main.rs:3026, src/menu.rs:212 |
| center / end | not overridden (search is in-view and in a drawer, not in the header) | src/main.rs:3026-3041 |

Menu bar: `ItemHeight::Dynamic(40)`, `ItemWidth::Uniform(320)`, spacing literal `4.0` (src/menu.rs:213-215); cosmic-files uses 360 and token `space_xxxs`.
No icons in the header. Header density: no override found.

## 3. Navigation

Nav bar = project tree, fully custom `segmented_button::vertical` + `SegmentedButton::FileNav` in a scrollable container with `nav_bar_style` (src/main.rs:1537-1565).

| Metric | Value | Cite |
|---|---|---|
| Button height | `space_xxxs` + 20 + `space_xxxs` = 28 (literal 20 = line height) | main.rs:1546 |
| Button padding | `[space_s, space_xxxs, space_s, space_xxxs]` = [16,4,16,4]; spacing `space_xxxs` = 4 | main.rs:1547-1548 |
| Inner spacing / container padding | `space_none` = 0 / `space_s` = 16 | main.rs:1550, 1553 |
| Max width | 280 unless `is_condensed()` | main.rs:1556-1558 |
| Empty-project item | text "Open project" + `folder-open-symbolic` (bundled) | main.rs:884-888 |
| Folder / file icons | `go-down-symbolic` (open) / `go-next-symbolic` (closed), both bundled, size 16; files use MIME icon via cosmic-files | src/project.rs:54-65 |

Document tabs: `tab_bar::horizontal`, `.button_height(32)`, `.button_spacing(space_xxs)` = 8, `.tab_drag_threshold(25.)`, `.width(Length::Shrink)`, close icon bundled `window-close-symbolic` 16; always shown (no ">1 tab" gate). A trailing `list-add-symbolic` (bundled, 16) `button::custom` `.padding(space_xxs)` = 8, `style::Button::Icon` (src/main.rs:3052-3074). Tab icon = MIME icon 16 (main.rs:637, tab.rs:283-286). Comment notes `minimum_button_width(240)` causes small-window issues (3063).

## 4. Layout metrics (view, src/main.rs:3043-3320)

| Region | Value | Kind | Cite |
|---|---|---|---|
| Tab column | `.padding([space_none, space_xxs])` = [0,8] | token | 3050 |
| Find bar rows | `.padding(space_xxs)` = 8, `.spacing(space_xxs)` = 8; wrapped in `layer_container` Primary | token | 3245-3313 |
| Find / replace inputs | `Length::Fixed(320.0)` | hardcoded | 3210, 3257 |
| Find-bar icon buttons | `.padding(space_xxs)`, bundled 16px icons | token | 3222-3278 |
| Drawer content columns | `.spacing(space_s)` = 16, `.padding([space_xxs, space_none])` = [8,0] (stats/git/search) | token | 1195-1203, 1289 |
| Row gaps in git/search lists | `space_xs` = 12 | token | 1147, 1257 |
| Scrollbar thickness in text box | `space_xxs` = 8 (read from system theme) | token | src/text_box.rs:414 |
| Editor font | default `Noto Sans Mono` 14, line height `ceil(size*1.4)`, zoom step 100% | config | src/config.rs:65-67, 98-101 |
| Quit-dialog list | column `.spacing(space_xxs)` | token | main.rs:1651, 1672 |
| Dialog icon | 64 | literal | main.rs:1664, 1707 |

Spacing is read via `self.core().system_theme().cosmic().spacing` (5 sites), never `theme::spacing()` (audit).

## 5. Typography

`text::body` only in find-bar tooltips (main.rs:3224-3280). Plain `widget::text(...)` for labels, tab titles and counts. Monospace: `widget::text(status).font(Font::MONOSPACE)` for the Vim status line (3134) and project-search lines (1253); `text::monotext` in the git diff (3147-3167). `text::heading(project_name)` in git drawer (1172). No `.size()` overrides in main.rs UI code.

## 6. Colors / containers

- Buttons: `suggested` (Save / Save all), `destructive` (Discard changes), `text` (Cancel), `standard` (per-tab Save/Save as, Stage/Unstage), `style::Button::Icon` for icon buttons, `theme::Button::AppletMenu` for git/search result rows (main.rs:1124, 1165, 1263).
- Containers: `layer_container(..).layer(Layer::Primary)` for find bar and diff (3313, 3187); nav uses `Container::custom(nav_bar::nav_bar_style)` (1563).
- Custom (non-token) colors: diff backgrounds `Color::from_rgb8(0x00,0x40,0x00)` added / `(0x40,0x00,0x00)` deleted, each with `//TODO: theme this color` (main.rs:3159, 3174). Git status markers use theme `success_color/destructive_color/warning_color` (1032-1042).
- Editor surface is drawn by `TextBox` using syntect theme colors; bundled "COSMIC Dark/Light" themes with background/gutter forced transparent so libcosmic paints them (main.rs:110-132). Scrollbar track/thumb colors come from theme in text_box.rs:789-870; corner radius = half of width (806).

## 7. Dialogs, menus, drawer

Dialogs (main.rs:1648-1717): single `Option<DialogPage>`. Both: title "Save changes before closing?", body "You have unsaved changes. If you continue without saving, these changes will be lost.", icon `dialog-warning-symbolic` 64, primary **suggested** "Save" (quit: "Save all", disabled unless every tab has a path), secondary **destructive** "Discard changes", tertiary `button::text` "Cancel". Quit variant adds `.control(column)` of rows: tab title, space, standard "Save" or "Save as...".

Menu bar (src/menu.rs:218-340; labels from i18n/en/cosmic_edit.ftl):
- File: New file, New window | Open file..., Open recent file >, Close file | Open project..., Open recent project >, Close project > | Save, Save as... | Revert all changes | Document statistics..., Git management... | Quit.
- Edit: Undo, Redo | Cut, Copy (disabled without selection), Paste, Select all | Find, Replace, Find in project...
- View: Indentation > (Automatic Indentation checkbox, Tab width: 1..8 checkboxes) | Zoom in, Default size, Zoom out | Word wrap, Show line numbers, Highlight current line (checkboxes) | Settings... | About COSMIC Text Editor...
Context menu on the text box (menu.rs:131-163): Undo, Redo | Cut, Copy (disabled w/o selection), Paste, Select all.

Drawer pages (main.rs:2997-3022): About (no title), "Document statistics", "Git management", "Project search", "Settings".
Find bar placeholders "Find..." / "Replace..."; tooltips "Find previous", "Find next", "Replace", "Replace all"; checkboxes "Case sensitive", "Use regex", "Wrap around".

## 8. Empty states

None: with no tab the editor area renders nothing (`None => {}`, main.rs:3190). Project nav shows "Open project" item when no projects (main.rs:884-888). Git drawer while loading: description + "Loading Git management..." plain `text` (1200).

## 9. Shortcuts (src/key_bind.rs:23-72; hard-coded, `//TODO: load from config`)

| Keys | Action |
|---|---|
| Ctrl+W / T / N / O / Q | close file / new file / new window / open file / quit |
| Ctrl+Shift+O | open project |
| Ctrl+S, Ctrl+Shift+S | save, save as |
| Ctrl+Z, Ctrl+Shift+Z | undo, redo |
| Ctrl+X/C/V/A; Shift+Delete, Ctrl+Insert, Shift+Insert | cut, copy, paste, select all; legacy cut/copy/paste |
| Ctrl+F, Ctrl+H | find, find and replace |
| Ctrl+Shift+F, Ctrl+Shift+G | project search, git management |
| Ctrl+0 / - / = / + | zoom reset / out / in / in |
| Ctrl+1..9, Ctrl+(Shift+)Tab | activate tab 1-9, next/prev tab |
| Ctrl+, , Alt+Z | settings drawer, toggle word wrap |

## 10. Settings drawer (main.rs:1293-1395)

`settings::view_column` with two sections: **Appearance**: Theme (Match desktop/Dark/Light), Syntax dark, Syntax light, Default font, Default font size, Zoom steps (all dropdowns). **Keyboard shortcuts**: toggler "Enable Vim bindings". Document statistics (main.rs:974-1024): one section of label/`widget::text` pairs: Word count, Characters, Characters (without spaces), Lines.

## 11. Disagreements with libcosmic/tokens

- Menu spacing literal `4.0`, width 320 (vs files 360); find inputs fixed 320; `+ 20` line-height literal in nav button height.
- Nav bar replaced wholesale (not `nav_bar()` widget) to get the tree look; `FileNav` style.
- Hardcoded diff colors with TODOs; tab bar always visible (files/term hide it for one tab).
- Bundled icons (`res/icons/*.svg`, 10 files incl. `replace-symbolic`, `replace-all-symbolic`) because those two names are absent from reference/icons-cosmic.txt; `go-up/down/next`, `edit-clear`, `folder-open`, `object-select`, `list-add`, `window-close` exist there too (src/icon_cache.rs:33-42).

## Not verified

Single-instance behavior and exact daemonize lines; rendered nav width; text_box draw-time colors beyond lines 789-870 (find-match highlight, current-line highlight); header density. Did not build or run.
