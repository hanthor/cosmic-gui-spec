# Measured facts: COSMIC Files

> Repo `pop-os/cosmic-files` at `6f249f97ed7fb4931ab21d3da51dc61c1188e024`. Paths below are relative to that repo unless prefixed `libcosmic:`
> (`82eabc844907f90b8bceee50c3fa5210773d1e19`). Spacing resolved with Standard density (`tokens/spacing.md`). Pattern notes live in
> [audits/cosmic-files.md](../../audits/cosmic-files.md); this file only adds measurements.

## 1. Window
| Property | Value | Cite |
|---|---|---|
| APP_ID | `com.system76.CosmicFiles` (file chooser: `com.system76.CosmicFilesDialog`) | src/app.rs:2315, src/dialog.rs:998 |
| Default size | not set by app; inherits libcosmic `Size::new(1024.0, 768.0)` | src/lib.rs:231 (`Settings::default()`), libcosmic:src/app/settings.rs:109 |
| Min size | 360 x 180 | src/lib.rs:233 |
| Resizable / decorations | libcosmic defaults: resizable border 8.0, client decorations on | libcosmic:src/app/settings.rs:98,104 |
| Close | `exit_on_close(false)`, app handles close | src/lib.rs:234 |
| Multi-window | yes (feature `multi-window`; New window action, preview/dialog windows) | Cargo.toml:75-87, src/app.rs:6506 |
| Single-instance | none found (unverified) | grep |

## 2. Header bar
| Slot | Content | Cite |
|---|---|---|
| start | `responsive_menu_bar()`: File, Edit, View, Sort | src/app.rs:6389, src/menu.rs:599-607 |
| center | not overridden | audit |
| end | search: `button::icon("system-search-symbolic")` `.padding(8)`; when active `text_input::search_input` `Length::Fixed(240.0)`; condensed -> icon `.selected(true)` | src/app.rs:6400-6430 |

Menu bar metrics: `ItemHeight::Dynamic(40)`, `ItemWidth::Uniform(360)`, spacing `space_xxxs` = 4 (src/menu.rs:600-602).
Icons `system-search-symbolic` exists in reference/icons-cosmic.txt; the app bundles only its own app icon (res/icons/hicolor/*/apps/com.system76.CosmicFiles.svg).
Header density: no override found.

## 3. Navigation
Nav bar present in `Mode::App`, `None` in `Mode::Desktop` (src/app.rs:2614-2619). Built in `update_nav_model` (src/app.rs:1721-1822). Icon size 16 everywhere.

| Item | Label (en) | Icon | Cite |
|---|---|---|---|
| Recents (if `show_recents`) | Recents | `document-open-recent-symbolic` | app.rs:1725-1728 |
| Favorites (default: Home, Documents, Downloads, Music, Pictures, Videos) | Home... | `folder_icon_symbolic(path,16)` else `text-x-generic-symbolic` | config.rs:267-272, app.rs:1735-1745 |
| Trash (divider above) | Trash | `Trash::icon_symbolic(16)` | app.rs:1756-1761 |
| Networks (divider above, if MOUNTERS) | Networks | `network-workgroup-symbolic` | app.rs:1764-1776 |
| Mounted drives (divider above first; closable) | device name | mounter icon; close icon `media-eject-symbolic` size 16 | app.rs:1789-1810, 2501 |

Nav width: libcosmic default (not set in app; see `tokens/sizing.md`). Tabs: `tab_bar::horizontal`, only when >1 tab, `.button_height(32)`,
`.button_spacing(space_xxs)` = 8, `.tab_drag_threshold(25.)`, container `.padding([0, space_s])` = 16 (src/app.rs:6461-6477). No segmented controls.

## 4. Layout metrics (tab view; src/tab.rs)
| Region | Value | Source | Cite |
|---|---|---|---|
| Icon size list / list-condensed / grid | 32 / 48 / 64 (hardcoded consts; user % scale up to x5) | const | config.rs:23-27 |
| List row height | icon + 2*`space_xxs` = 48 (condensed 64) | token | tab.rs:3739 |
| List row spacing / padding | `space_xxs` = 8; column `.padding([0, space_s])` = 16 | token | tab.rs:3884, 4100 |
| List column widths | name 300, modified 200, size 100; condensed when width < 600 | hardcoded | tab.rs:3728-3732 |
| Heading row | height `space_m + 4` = 28; padding `[0, space_xxs]`; 1px rule | token+literal | tab.rs:3099-3100 |
| Grid item width | 3*`space_xxs` + icon + 3*`space_xxs` = 112 | token | tab.rs:3396 |
| Grid item height | `space_xxxs` + icon + `space_xxxs` + text_height 60 + `space_xxxs` = 136 | token + literal `3 * 20` | tab.rs:3395-3398 |
| Grid padding / gap | `space_xxs` = 8 | token | tab.rs:3447, 3389 |
| Grid icon button / label padding | `space_xxxs` = 4 / `[0, space_xxxs]` | token | tab.rs:3493, 3506 |
| Path bar row | `.padding([space_xxxs, 0])` = [4,0]; nav buttons `space_xxs` | token | tab.rs:3027-3032 |
| Footer progress bar | `Length::Fixed(4.0)` girth (comment `TODO: get height from theme?`) | hardcoded | app.rs:6327-6331 |
| Action-bar (Empty trash etc.) | `layer_container` Primary, `.padding([space_xxs, space_xs])` = [8,12] then outer `[0,0,7,0]` | token + literal 7 | tab.rs:4247-4250 |
| Icon buttons | `.padding(8)` | hardcoded | app.rs:6341, menu.rs:440 |
| Gallery status text | `.size(13)` / `.size(14)` | hardcoded | tab.rs:2879, 2886 |

## 5. Typography
`text::heading`: column headers (tab.rs:3065), breadcrumb current segment (3217), file-chooser combo label (dialog.rs:625), Trash/Recents crumbs (3296-3305).
`text::body`: breadcrumb segments (3233), list Modified/Size cells (3908-3911), empty state (3350), tooltips, preview details (4379).
`text::caption`: list subtitle "modified - size" (3877) and path line in search (3897). No `monotext`, no font overrides beyond the two `.size()` above.

## 6. Colors / containers
- Item buttons use a custom `theme::Button::Custom` (`button_appearance`, tab.rs:90-215): selected = `accent_color()` bg + `on_accent_color()` text (accent=true) else `bg_component_color()`; hover = `bg_component_color()`; cut items use `component.on_disabled` text; focus = outline 1 + border 2 transparent; radius `radius_xs` (condensed) or `radius_s`. This is non-library styling.
- Breadcrumb buttons: `Button::Standard` (selected) / `HeaderBar` (others) / `Link` / `LinkActive` / `Icon` / `Text` (tab.rs:3165-3261, 3299-3321). Completions dropdown: `Container::Dropdown` (3177).
- Accent heading rule: `theme::Rule::Custom` with `accent_color()` (tab.rs:3103-3109). Rule inset = `radius_xs[0]` (3744).
- Window-view wrapper: `Container::WindowBackground` (app.rs:6580). Text editor in preview uses `radius_m` (tab.rs:5165).
- Dialogs: `button::suggested` / `destructive` / `standard`; `link` for "Details" (app.rs:6370).

## 7. Dialogs, menus, drawer
All via `widget::dialog()` queue (`DialogPage`, app.rs:524+, built at 5446+). Order: primary action (right) then secondary (`Cancel`, standard); `tertiary_action` is used for inline validation text (`text::body`).

Dialog titles/primaries: EmptyTrash "Empty trash?" suggested "Empty trash" (app.rs:5573); PermanentlyDelete / DeleteTrash "Permanently delete?" **destructive** "Delete" (app.rs:6009, 6037); NewItem, ChangeSidebarLabel, RenameItem suggested "Save"/"Rename" (app.rs:5795, 6059, 6093); Replace `"{filename}" already exists in this location`, suggested "Replace", icon `dialog-question` 64 (app.rs:6169); Failed operation(s) standard "Cancel", icon `dialog-error` 64, untranslated title (app.rs:5590, 5611); MountError/NetworkError standard "Try again" (app.rs:5636); NetworkAuth suggested "Connect" (app.rs:5652-5766).

Menu bar (strings from i18n/en/cosmic_files.ftl; shortcuts from key_bind.rs, shown by menu from the same map; src/menu.rs:608-740):
- File: New tab, New window, New folder..., New file..., Open, Open with..., Rename..., Reload folder, Add to sidebar, Restore from trash, Move to trash / Delete permanently (Shift or in trash), Close tab, Quit.
- Edit: Cut, Copy, Move to..., Copy to..., Paste, Select all, History...
- View: Zoom in, Default size, Zoom out, Grid view, List view (checkboxes), Show hidden files, List directories first, Show details... (checkboxes), Gallery preview, Settings..., About COSMIC Files...
- Sort (checkboxes): A-Z, Z-A, Newest first, Oldest first, Smallest to largest, Largest to smallest.
Item context menus built in src/menu.rs:100-400 via `menu::Item`; sort entries there use `view-sort-ascending/descending-symbolic` at size 14 (menu.rs:68-74).

Drawer pages (src/app.rs:5378-5444): About (no title), Edit history ("Edit history"), Add network drive (header = text_input, footer = row), Preview (`.actions`, no title), Settings ("Settings").
Toasts: `widget::toaster` over `space::horizontal()`; delete toast has action "Undo" (app.rs:1331-1352, 6491).

## 8. Empty states
`empty_view` (tab.rs:3339-3366): column of `icon "folder-symbolic" size 64` + `text::body`, `spacing(space_xxs)` = 8, centered. Strings: "Empty folder", "Empty folder (has hidden items)", "No results found" (ftl:4-6). `Mode::Desktop` shows nothing.

## 9. Shortcuts (src/key_bind.rs:9-94)
| Keys | Action | Mode |
|---|---|---|
| Arrows (+Shift), Home/End, PgUp/PgDn; F5 | move/select; Reload | all |
| Ctrl+Shift+N; Enter; Ctrl+Space; Space | New folder; Open; Preview; Gallery | all |
| Ctrl+H, Ctrl+A, Ctrl+= / + / 0 / -, Ctrl+1 / 2 | hidden, select all, zoom in/default/out, list/grid | all |
| Ctrl+D, Ctrl+Enter, Ctrl+, , Ctrl+W/T/N/Q, Ctrl+(Shift+)Tab | sidebar, new tab, Settings, close tab, tab, window, quit, next/prev | App |
| Ctrl+C/X/V, Ctrl+Shift+C, Delete, Shift+Delete, Shift+Enter, F2 | copy, cut, paste, copy path, trash, permanent delete, new window, rename | App+Desktop |
| Ctrl+L, Ctrl+F, Alt+Left/Right/Up, Backspace | edit location, search, back/forward/up, back | App+Dialog |

## 10. Settings drawer (app.rs:2169-2216)
`settings::view_column` of 3 sections: **Appearance** (Theme dropdown: Match desktop/Dark/Light); **Type to search** (3 radios: "Searches the current folder and all subfolders", "Enters the path to the directory or file", "Selects the first matching file or folder"); **Other** (toggler "Single click to open", toggler "Recents folder in the sidebar").

## 11. File-chooser Dialog mode (src/dialog.rs)
- Separate `cosmic::Application` (`App`, impl at dialog.rs:987, APP_ID 998) embedded by other apps (cosmic-edit/term) via `Dialog::new`. `DialogKind`: OpenFile, OpenFolder, OpenMultipleFiles, OpenMultipleFolders, SaveFile{filename} (dialog.rs:58-64); titles "Open file", "Open folder", "Open multiple files", "Open multiple folders", "Save file".
- Window: `decorations: false`, resizable, transparent, size **1024 x 640**, min 360 x 180 (dialog.rs:262-267). Close/maximize/minimize hidden (dialog.rs:1011-1013).
- Header end: search icon (240 wide input), `folder-new-symbolic` (save/folder kinds only), then `dialog_menu`: three icon-only menu buttons `view-grid/list-symbolic`, `view-sort-ascending/descending-symbolic`, `view-more-symbolic`, all `.padding(8)` (dialog.rs:1205-1252, menu.rs:405-545). `view-grid-symbolic`/`view-list-symbolic` are absent from reference/icons-cosmic.txt (unverified source theme).
- Footer `button_view` (dialog.rs:572-690): `layer_container` Layer::Primary, `.padding([8, space_xs])` = [8,12]; column spacing `space_xxs` = 8; optional filename `text_input` (save), then row: filter dropdown, choices (checkbox / heading+dropdown), space, standard "Cancel", accept button `ButtonClass::Suggested` (dialog.rs:673) with custom row `.padding([0, space_s])` `.height(space_l)` = 32.
- Dialog pages: NewFolder ("Create new folder", suggested "Save") and Replace (icon `dialog-question` 64, suggested "Replace") (dialog.rs:1104-1199). Drawer only for Preview. Shortcut subset: `Mode::Dialog` gets common + App/Dialog keys only (key_bind.rs:78-87).

## 12. Mode::Desktop
Desktop-icons window: `content_container=false`, `show_headerbar=false`, `show_window_menu=false`, `sharp_corners=false`, no min/max buttons, `use_template=true` (app.rs:2332-2338); `settings.transparent(true)` (lib.rs:132). Grid items get `bg_color` buttons (`desktop` flag, tab.rs:116-123). No nav.

## 13. Disagreements with libcosmic/tokens
- Literal `.padding(8)` icon buttons (header, footer, dialog menu) instead of tokens; literal `7` bottom padding; literal list column widths 300/200/100 and `3 * 20`.
- `Length::Fixed(4.0)` progress girth with its own TODO; untranslated "Failed operation(s)".
- Custom item button style (tab.rs:90-215) bypasses standard button classes.

## Not verified
Single-instance behavior; nav bar width actually rendered; header density; whether `view-grid-symbolic`/`view-list-symbolic` resolve from the Cosmic icon theme. Did not build or run.
