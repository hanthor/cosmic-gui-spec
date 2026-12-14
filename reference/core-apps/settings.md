# cosmic-settings: measured style facts

Repo `cosmic-settings`, commit `8ae4259182df322271f9f04f4ea5723ec084c0b7`. Pattern notes (Page/Binder/Section, search,
drawer, countdown dialog): [audits/cosmic-settings.md](../../audits/cosmic-settings.md); not repeated here.
Paths are relative to the repo; `app.rs` = `cosmic-settings/src/app.rs`, `pages/` = `cosmic-settings/src/pages/`.
`libcosmic:` = libcosmic clone at `82eabc844907f90b8bceee50c3fa5210773d1e19`. Standard density tokens (tokens/spacing.md):
`space_xxs` 8, `space_xs` 12, `space_s` 16, `space_m` 24, `space_l` 32.

## 1. Window
| Item | Value | Source |
|------|-------|--------|
| APP_ID | `com.system76.CosmicSettings` | `app.rs:201` |
| Default size | not set by the app; libcosmic default 1024 x 768 | `cosmic-settings/src/main.rs:241`, `libcosmic:src/app/settings.rs:109` |
| Min size | 360 x 300 | `main.rs:242-243` |
| Single instance | yes (`run_single_instance`) | `main.rs:245-248` |
| Condensed / nav width | condensed below `280+8+360` = 648 (+352 with drawer); nav max 280 | `libcosmic:src/core.rs:261-268,311` |

## 2. Header bar

Only `header_start` is overridden: a single widget (`app.rs:270-290`).

| State | Widget | Metrics |
|-------|--------|---------|
| idle | `button::icon(system-search-symbolic).padding(8)` | padding 8 hardcoded (`app.rs:282-285`) |
| searching | `text_input::search_input("")` width **240** fixed, with clear, input, submit | `app.rs:274-280` |

Escape clears search (`app.rs:297-301`). Center/end not overridden. `system-search-symbolic` is in icons-cosmic.txt; app bundles `illustration-appearance-*` in `resources/icons/`.

## 3. Navigation

Nav bar of 11 top-level pages, inserted in this order (`app.rs:232-248`); each is `.text(title).icon(from_name(icon))` (`app.rs:1089-1097`).

| # | Page (English) | Icon | Source |
|---|----------------|------|--------|
| 1 | Network & wireless | `preferences-network-and-wireless-symbolic` | `pages/networking/mod.rs:75-79` |
| 2 | Bluetooth | `bluetooth-symbolic` | `pages/bluetooth/mod.rs:182` |
| 3 | Accessibility | `preferences-desktop-accessibility-symbolic` | `pages/accessibility/mod.rs:127-131` |
| 4 | Desktop | `video-display-symbolic` | `pages/desktop/mod.rs:30` |
| 5 | Displays (key `display`) | `preferences-desktop-display-symbolic` (not in icons-cosmic.txt; unverified fallback) | `pages/display/mod.rs:231` |
| 6 | Sound | `preferences-sound-symbolic` | `pages/sound/mod.rs:134` |
| 7 | Power & battery | `preferences-power-and-battery-symbolic` | `pages/power/mod.rs:131` |
| 8 | Input devices | `preferences-input-devices-symbolic` | `pages/input/mod.rs:216` |
| 9 | Applications | `preferences-applications-symbolic` | `pages/applications/mod.rs:25` |
| 10 | Time & language | `preferences-time-and-language-symbolic` | `pages/time/mod.rs:22` |
| 11 | System & accounts | `system-users-symbolic` | `pages/system/mod.rs:26` |

Strings: `i18n/en/cosmic_settings.ftl:152,243,277,331,601,653,689,743,1047,1003,1099`. Desktop is a sub-page list (wallpaper, appearance, panel, dock, window management, workspaces; `pages/desktop/mod.rs:35-60`) rendered as `page_list_item` rows (`app.rs:1270-1297`).

## 4. Shared page layout helpers (measured)
| Helper | Metrics | Source |
|--------|---------|--------|
| `page_container` | content `max_width(800)`, centered; padding `[0, P, space_m, P]` with `P = space_s` (16) when condensed else `space_l` (32); bottom spacer `space_m` (24) | `app.rs:1300-1321` |
| Page header (sub-page) | `sub_page_header`: back button (`go-previous-symbolic`, `.extra_small()`, `.padding(0)`, label = parent title, `.spacing(4)`, `ButtonClass::Link`) over `text::title3`, column `.spacing(6)` | `widget/mod.rs:149-171` |
| Sections stack | `settings::view_column` = column `.spacing(space_m)` = 24 | `libcosmic:src/widget/settings/mod.rs:14-17`; used `app.rs:1147` |
| One section | column `.spacing(8)` (hardcoded in libcosmic): optional title header, then list column | `libcosmic:src/widget/settings/section.rs:73-78` |
| Settings item | title `text::body`, description `text::caption`, inner gap 2; row gap `space_xs` (12) | `libcosmic:src/widget/settings/item.rs:41,119-121` |
| `page_list_item` (sub-page rows) | row: icon 20 in `container.padding(8)`; control: info `text::body` + `go-next-symbolic` 20 in `padding(8)`; item spacing `space_xxs`; outer `container.padding([space_s, space_m])` = `[16, 24]`, `Container::List`; wrapped in `button::custom.padding(0)` `Button::Transparent`; rows separated `space_s` (16) | `widget/mod.rs:106-146`, `app.rs:1288` |

## 5. Appearance page (`pages/desktop/appearance/`)

Icon `preferences-appearance-symbolic`, desc "Accent colors and theming" (`mod.rs:851-855`). Sections (`mod.rs:836-848`): Mode, Dark theme, Light theme, Interface density, Frosted glass, Window management, Toolkit theming (toggler "Apply current theme to GNOME apps", `mod.rs:992-1005`). Frosted: same 191 x 100 cards, sliders `.max_width(250)` (`frosted.rs:77-185`). Icon thumbs 32 (`icon_themes.rs:17`). Bundle dialogs: `suggested` Rename/Save/Import + `standard` Cancel (`theme_bundles.rs:366-461`).

| Section | Widgets (English) | Source |
|---------|-------------------|--------|
| Mode (no title) | toggler "Automatically switch between light and dark modes" with dynamic description; `segmented_button::horizontal` with `SegmentedButton::Control` style for dark/light | `mode_and_auto.rs:36-91`; ftl:403 |
| Theme bundles ("Dark theme"/"Light theme") | `text::title4` title row; `flex_row` of cards `.spacing(space_s)`; empty state `text::body` "No saved themes yet"; button `button::standard` "Import theme"; cards **204 x 138** fixed; edit link `[0, space_s]` with `go-next-symbolic` 16 | `theme_bundles.rs:35-36,548-605,611-613,640-650,688-723`; ftl:390-396 |
| Interface density | three radios: Compact / Comfortable / Spacious (`Density::Compact/Standard/Spacious`) | `mod.rs:904-937`; ftl:456-459 |
| Style (round/slightly/square) | three image buttons: preview `height(100)`, `ButtonClass::Image`, `padding(0)`, fixed width **191**, column `.spacing(8)`, labels `text::body`, `Wrapping::None`; container bg `neutral_9` alpha **0.1**, radius `radius_s` | `style.rs:30-136` |
| Window management | two `spin_button` rows: "Active window hint size" 0..64 step 1; "Gaps around tiled windows" up to 500; plus `go_next_item` "Window shadow and corners" | `mod.rs:940-990`; ftl:461-463,473 |
| Colors drawer | accent swatches **48 x 48**, flex_row `.spacing(16)`; background/text/control swatches **48 x 24**; `.spacing(space_xxs)` | `colors_and_style.rs:49-50,209-218,220` |
| Wallpaper tile | **240 x 160**, radius `radius_s`; empty: icon 40 + `text::body("No wallpaper selected")` ("no-wallpaper-selected"), link-class "Change wallpaper" with `go-next-symbolic` 16, `text::heading` section title | `wallpaper.rs:61-143` |

## 6. Displays page (`pages/display/`)

Page info `display`, title "Displays" (ftl:601); sections: arrangement (shown only if more than 1 output), configuration (`mod.rs:208-228`). Night light section is commented out (`:213-222`).

| Part | Metrics / widgets | Source |
|------|-------------------|--------|
| Arrangement | `Container::List` column: `text::body("Drag displays to rearrange them")` padded `[space_xxs, space_m]` = `[8, 24]`, then horizontal-scrollable canvas centered | `mod.rs:1208-1244` |
| Arrangement canvas | 12 logical px per 1 unit (`UNIT_PIXELS 12`); display frame radius **4**, border **3**; id badge 72 x 46 radius **30**; badge fill `neutral_1` | `arrangement.rs:15,325-358` |
| Multi-display | `tab_bar::horizontal` tabs, `list_column` with "Enable display" toggler + "Mirroring" dropdown; `.spacing(space_xs)` 12; single display: `text::heading("Display options")` | `mod.rs:1369-1405` |
| Option rows (order) | Resolution (dropdown), Refresh rate (dropdown), Variable refresh rate (dropdown, if supported), Scale (dropdown), Additional scale options (`spin_button` "N%", step 5, 0..20), Orientation (dropdown: Standard / Rotate 90 / 180 / 270) | `mod.rs:1273-1360`; ftl:601-640 |
| Revert dialog | `widget::dialog` title "Keep these display settings?", body "Settings changes will automatically revert in { $time } seconds.", primary `button::suggested` "Keep changes", secondary `button::standard` revert (ftl `dialog.revert-settings`, text not read) | `mod.rs:462-476`; ftl:645-648 |
## 7. Panel and Dock pages (`pages/desktop/panel/`, `pages/desktop/dock/`)

Both reuse the section builders in `panel/inner.rs`; the dock has its own label strings.
Panel icon `preferences-panel-symbolic` (`panel/mod.rs:138-141`), dock `preferences-dock-symbolic` (`dock/mod.rs:212`); both in icons-cosmic.txt.
| Row (English) | Widget | Source |
|---------------|--------|--------|
| Automatically hide panel / dock | toggler | `panel/inner.rs:119-121`; ftl:506-507 |
| Position on screen | dropdown Top/Bottom/Left/Right | `inner.rs:122-133,364-367`; ftl:492-495,508 |
| Show on display | dropdown, first entry "All displays" | `inner.rs:134-147,44`; ftl:346,509 |
| Gap between panel and screen edges | toggler | `inner.rs:182`; ftl:512 |
| Extend panel to screen edges | toggler | `inner.rs:186`; ftl:514 |
| Appearance | dropdown Match desktop / Light / Dark | `inner.rs:190-200,386-388`; ftl:500-503 |
| Size | discrete slider 0..=4 mapped to XS,S,M,L,XL (Custom shown as 2), labels "Small" / "Large", `.max_width(250)`, spacing 8 | `inner.rs:205-241`; ftl:490,497 |
| Background opacity | percent label width **22** + slider 0..=100 `.max_width(250)`, spacing 8 | `inner.rs:243-268` |
| Configure panel applets | `go_next_item` to applets sub-page | `inner.rs:282-300`; ftl:520-522 |

Applets sub-page (`panel/applets_inner.rs`): search input width **312** (`:137`); row icon 32, spacing `space_xs` (`:263-279`); drag row height **48**, padding 8, radius `radius_s` (`:720-735`). The size slider maps only to XS..XL, never `Custom` (see [panel.md](panel.md)).
Order (panel `panel/mod.rs:114-137`; dock `dock/mod.rs:186-208`): Behavior and positions, Style, Configuration, Reset to default; dock prepends an Enable toggler "Dock"; a missing config shows "Panel configuration is missing" + `button::standard` reset (`panel/inner.rs:313-327`; ftl:524-526).
## 8. Dialogs, typography, shortcuts

Dialogs: `widget::dialog().title().body()` with `button::suggested` as primary and `button::standard` as secondary; no destructive button found in pages read.
Type: `title3` page titles, `title4` bundle titles, `heading` lone labels, `body` rows, `caption` item descriptions; no `.size()` font overrides in pages measured.
Containers: `Container::List`, `Container::custom` with `radius_s`. No key bind table.
## 9. Disagreements with tokens / libcosmic defaults

- Search button `.padding(8)` and 240 search width are literals (`app.rs:284,275`); `[0,0,0,6]` in `search_header` (`widget/mod.rs:61`).
- Preview/card sizes are literal and not density-aware: 191, 100, 204 x 138, 240 x 160, 48 x 48/24, 312, 248, 158, 22.
- `.spacing(8)`/`spacing(16)` literals around token-based sections in style/frosted/colors (`style.rs:79,136`, `colors_and_style.rs:218`).
- Non-theme colors: `WHITE`/`BLACK` display frame (`theme.rs:14,33`), gradient hex stops (`frosted.rs:22-24`), `palette.neutral_9` at alpha 0.1 (`style.rs:32-33`).
- Page content cap 800 and `page_container` is app-local, not libcosmic (`app.rs:1300`).
## Not verified

Did not build or run. Rendered window and nav pixel sizes, visual order of dialog buttons, the English text of
`dialog.revert-settings`, accessibility/input/sound/power/system page layouts (not read), whether
`preferences-desktop-display-symbolic` resolves (absent from icons-cosmic.txt), `app.rs:201` (cited from the audit, not re-read),
`hardcoded` counts for the whole crate, context-drawer titles for appearance.
