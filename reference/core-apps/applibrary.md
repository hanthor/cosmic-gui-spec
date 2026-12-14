# COSMIC App Library: measured style facts

> Repo `pop-os/cosmic-applibrary` at `dec4bd678f8cd2c2eb7458c0ae07d876d9fabedf`. Paths relative to that repo.
> Pattern notes: [audits/cosmic-applibrary.md](../../audits/cosmic-applibrary.md). Tokens at Standard density from [tokens/spacing.md](../../tokens/spacing.md): none=0, xxs=8, xs=12, s=16, l=32, xxl=64; [tokens/radii.md](../../tokens/radii.md): radius_s=8.
> Layer-shell overlay: no header bar, nav bar, tabs, menu bar, settings or toasts. Sections 2, 3, 10 are n/a ("group row" at the bottom plays the nav role).

## 1. Window
| Item | Value | Source |
|------|-------|--------|
| APP_ID | `com.system76.CosmicAppLibrary` | `src/app.rs:695` |
| Surface | layer surface `Anchor::all()`, `KeyboardInteractivity::Exclusive`, namespace `app-library`, `exclusive_zone: -1` | `src/app.rs:380-389` |
| Visible panel | 1200 wide x 690 tall box (`max_height(690)`, `max_width(1200.0)`), centered; top gap `margin + 16` | `src/app.rs:1801-1803,1822,1831` |
| Layer padding | top `margin+16`, left/right `(width-1200)/2`, bottom `height-690-16-margin` | `src/app.rs:448-455` |
| Settings | `client_decorations(true)`, `default_text_size(16.0)`, `scale_factor(1.0)`, `no_main_window(true)`, `exit_on_close(false)` | `src/app.rs:179-185` |
| Instancing | `run_single_instance`; `run` subcommand uses plain `app::run` | `src/app.rs:189-193` |
| Click outside | full-screen `mouse_area` sends `Message::Hide`; Escape (key release) also hides | `src/app.rs:1825-1829,1851-1856` |
| Hidden dummy | bottom layer surface 1200x200 anchored TOP | `src/app.rs:337-352` |
| Popups | context menu max 300 x 800 (Right anchor); dialogs are separate layer surfaces (namespace `dialog`, `Anchor::empty()`) | `src/app.rs:1134,1053-1057` |

## 4. Layout metrics
### Token use
| Region | Value | Source |
|--------|-------|--------|
| App grid | 7 per row (`chunks(7)`), row spacing `space_xxs` (8), column spacing `space_xxs` (8) | `src/app.rs:1663,1673,1681` |
| Grid padding | `[4, space_xxl, space_xxs, space_xxl]` = 4/64/8/64 (top 4 literal, comment: avoids focus clipping) | `src/app.rs:1683` |
| App tile padding | `space_s` (16); icon-to-label spacing `space_xxs` (8) | `src/widgets/application.rs:118,110` |
| Group row | spacing `space_xxs` (8), padding `[space_s, space_none]` = 16/0 | `src/app.rs:1780-1781` |
| Group button padding | `[space_none, h_padding, space_xxs, h_padding]`; `h_padding` = `space_s` (16) or `space_xxs` (8) when >15 groups | `src/app.rs:1735,1692-1696` |
| Group icon container | `.padding(space_xxs)` (8) | `src/app.rs:1711` |
| Divider above group row | `horizontal_rule(1)` with `[space_none, space_xxl]` = 0/64 | `src/app.rs:1792-1795` |
| Group-name header | row padding `[0, space_l]` = 0/32; spacing `space_xxs` | `src/app.rs:1620,1617` |
| Header icon buttons | `.padding(space_xs)` (12), 32x32 icon, `Button::Icon` | `src/app.rs:1588,1585-1586` |
| Dialog buttons | `.padding([space_xxs, space_s])` = 8/16 | `src/app.rs:1507,1513,1530,1536` |
| Context menu item | `[space_xxs, space_m]` = 8/24 (`space_m`=24); row spacing `space_xxs` | `src/app.rs:547-551,1456` |

### Hardcoded px
| Value | Use | Source |
|-------|-----|--------|
| 1200 x 690 | panel size | `src/app.rs:1801-1822` |
| 444.0 | scrollable grid `max_height` | `src/app.rs:1689` |
| 96.0 | top row height (search / group header) | `src/app.rs:1558,1594,1611` |
| 400.0 | search input width | `src/app.rs:1553` |
| 200.0 | rename input width | `src/app.rs:1573` |
| 120 x 120 | app tile content size | `src/widgets/application.rs:108-109` |
| 72 x 72 | app icon | `src/widgets/application.rs:96-97,126-127` |
| 40.0 | label area height (two text lines at 14) | `src/widgets/application.rs:106` |
| 24 x 24 | source badge (Flatpak/Snap/etc.), 16 px icon inside | `src/widgets/application.rs:66-67,441` |
| 32 / 16 | group icon size (32; 16 when more than 15 groups incl. Home) | `src/app.rs:1692-1696` |
| 128 / 96 | group button width (same condition) | `src/app.rs:1692-1696` |
| group_height | icon + 21.0 + 0 + 8 + 16 (= 77 at 32 icon) | `src/app.rs:1698-1699` |
| 432.0 | dialog width and text input width | `src/app.rs:1499,1516,1539` |
| 142 | dialog button width | `src/app.rs:1508,1514,1531,1537` |
| 16.0 | pin check-mark spacer / icon size | `src/app.rs:1446,1452` |
| 48 | delete dialog icon | `src/app.rs:1522` |
| `1` | context menu container padding | `src/app.rs:1477` |
Comment `// TODO use the spacing variables from the theme` marks the group sizing block (`src/app.rs:1691`).

## 5. Typography
| Class | Where | Source |
|-------|-------|--------|
| `text(name).size(14.0)` | app tile label (plain text, centered, Shrink) | `src/widgets/application.rs:99-102` |
| `text::body` | group button label, context menu entries, dialog buttons | `src/app.rs:1712,1403-1428,1504` |
| `text(...).size(24)` | current group name header | `src/app.rs:1577` |
| `.size(14)` | search input, new-group input, rename input | `src/app.rs:1500,1554,1574` |
Font-size overrides are literals (14, 24), not theme classes.

## 6. Colors and containers
| Item | Value | Source |
|------|-------|--------|
| Panel | `Container::Custom`: bg `background(transparent).base`, `on_bg_color` text/icons, border 1px `bg_divider()`, radius `radius_s` mapped `x<4 ? x : x+4` (12 at Round), no shadow | `src/app.rs:1804-1818` |
| App tile | `Button::IconVertical`, `.selected(selected)` while its menu is open | `src/widgets/application.rs:117,98` |
| Active group | `Button::Custom` using `pressed` IconVertical style for active/pressed, `hovered` for hover | `src/app.rs:1719-1733` |
| Source badge | `Container::Card` | `src/widgets/application.rs:65` |
| Context menu | `Container::Dropdown`, padding 1; items `Button::MenuItem`; `divider::horizontal::light()` between sections | `src/app.rs:1477-1478,542,1440-1466` |
| Pinned mark | `Svg::Custom` accent color on `checkbox-checked-symbolic` 16 | `src/app.rs:1446-1447` |
| Dialog primary | `Button::Suggested` (Save), `Button::Destructive` (Delete); secondary default | `src/app.rs:1505,1528` |
| Header icon buttons | `Button::Icon` (rename / delete) | `src/app.rs:1589,1608` |

## 7. Dialogs and menus
Dialogs use `widget::dialog::dialog()` with hand-built `button::custom(text::body(..).center().width(Fill))` buttons.
| Dialog | Content | Source |
|--------|---------|--------|
| Create folder | title `Create new folder`; text input labeled `Folder Name`; primary suggested `Save`, secondary `Cancel` | `src/app.rs:1492-1518`, ftl `create-new`, `new-group-placeholder` |
| Delete folder | icon `edit-delete-symbolic` 48; title `Delete folder?`; body `Deleting this folder will move the application icons to Library home.`; primary destructive `Delete`, secondary `Cancel` (Delete is focused on open: `button::focus(SUBMIT_DELETE_ID)`) | `src/app.rs:1521-1540,1061` |

Context menu order (`src/app.rs:1385-1480`): optional GPU entries `Run on {gpu}` with `(Default)` marker (when multiple GPUs; exact gating unverified) or `Run`; desktop action names (from the .desktop file); divider; `Pin to App Tray` with accent check when pinned, 16 spacer otherwise; if inside a custom group: divider + `Move to library home`.
Tooltips (Bottom): `Rename`, `Delete` on the group header buttons (`src/app.rs:1597,1613`). Toasts: none.

## 8. Empty states / placeholders
Search input placeholder `Type to search apps…` (`src/app.rs:1550`, ftl `search-placeholder`). No dedicated empty-grid text found (grid is just empty): unverified beyond grep.
Default groups: `Library Home` (`user-home-symbolic`, `src/app_group.rs:13-14`), `Office`, `System`, `Utilities` (all `folder-symbolic`, `src/app_group.rs:282-309`); user folders default `folder-symbolic` (`src/app_group.rs:189`). Add-group button: icon `folder-new-symbolic`, label `Add group` (`src/app.rs:1756,1761`). All icons above exist in `reference/icons-cosmic.txt` (`edit-symbolic`, `edit-delete-symbolic`, `folder-new-symbolic`, `checkbox-checked-symbolic`); `user-home-symbolic` not checked.
Header: no folder selected = search box (400 wide, in 96 high row); folder selected = name (24px) with rename and delete icon buttons.

## 9. Keyboard (`src/app.rs:1851-1905`)
| Keys | Action |
|------|--------|
| Escape (release) | Hide |
| Ctrl+P / Ctrl+K | previous row |
| Ctrl+N / Ctrl+J | next row |
| Ctrl+F / Ctrl+L | focus next |
| Ctrl+B / Ctrl+H | focus previous |
| Ctrl+Tab / Ctrl+Shift+Tab | next / previous group |
| Up / Down | previous / next row (only if not consumed) |
| Left / Right | focus previous / next (only if not consumed) |
Right-click on a tile opens the context menu (`src/widgets/application.rs:315-319`); drag starts a DnD to groups (`MIME_TYPE` `text/uri-list`, `src/widgets/application.rs:25`).

## 11. Disagreements with tokens / libcosmic defaults
- Panel 1200x690, grid cap 444, rows 96, tiles 120x120, icons 72: all literals; none scale with density.
- Group buttons use literal sizes with a `TODO use the spacing variables` (`src/app.rs:1691`); 21.0 is a literal text-line height.
- Text sizes 14 and 24 are literal `.size()` overrides instead of `text::body`/`title*`.
- Dialog buttons are hand-built with fixed width 142 instead of `button::standard/suggested/destructive`.
- Same non-token window radius formula as the launcher (`radius_s + 4`).
- Top padding `4` literal in grid (`src/app.rs:1683`).

## Not verified
- Exact GPU entry gating in the context menu; `user-home-symbolic` in icon list.
- Rendered sizes (nothing built or run); behaviour at density other than Standard.
- Whether an empty grid renders a message (none found in `app.rs`).
