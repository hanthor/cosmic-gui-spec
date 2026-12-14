# cosmic-applets: measured style facts

Repo `cosmic-applets`, commit `c5c3a7ed2cec86305a22fae02832de4b9994ae3d`. Shared sizing code lives in libcosmic
(cited as `libcosmic:` at `82eabc844907f90b8bceee50c3fa5210773d1e19`). Pattern notes:
[audits/cosmic-applets.md](../../audits/cosmic-applets.md). Panel-side numbers: [panel.md](panel.md).
Paths without prefix are relative to the cosmic-applets repo. Token values are Standard density
(`space_xxs` 8, `space_xs` 12, `space_s` 16, `space_m` 24; tokens/spacing.md).
Window size, header bar, nav, shortcuts, settings UI: n/a (applets are layer-shell panel clients).

## Panel button (all applets): sizes come from the panel

From `libcosmic:src/applet/mod.rs`: `suggested_size` = icon size from `PanelSize` (`:121-129`);
`suggested_padding` returns `(shrinkable_padding, padding)` (major, minor) (`:161-169`), or `(12, 8)` for
`Size::Hardcoded` (`:167`). `button_from_element` is fixed `icon + 2*pad` per axis, class `Button::AppletIcon`
(`:226-244`). On a horizontal panel the horizontal pad is the major (shrinkable) one (`:234-237`).

Resulting button box on a horizontal panel, symbolic icon (values from panel.md PanelSize table):

| Panel size | Icon | W pad (shrinkable) | H pad | Button W x H |
|-----------|--:|--:|--:|--:|
| XS | 16 | 12 | 8 | 40 x 32 |
| S | 20 | 14 | 10 | 48 x 40 |
| M | 28 | 18 | 14 | 64 x 56 |
| L | 32 | 20 | 16 | 72 x 64 |
| XL | 48 | 20 | 16 | 88 x 80 |

(Arithmetic is mine from cited inputs; vertical/horizontal swap on Left/Right anchors.) This differs from the
"icon + 2*padding" square implied by `get_applet_icon_size_with_padding` (panel.md); `get_popup_settings`
anchor rect uses the same pads (`libcosmic:src/applet/mod.rs:429-436`). `text_button` pads `[0, horizontal_padding]` (`:259-270`).
`icon_button(name)` always requests a symbolic icon (`:273-284`).

## Popup container and size limits

| Item | Value | Source |
|------|-------|--------|
| `popup_container` width | fixed 360 (`min_width(360).max_width(360)`) | `libcosmic:src/applet/mod.rs:388-393` |
| `popup_container` height | `min 1`, `max 1000` | `libcosmic:src/applet/mod.rs:389,393` |
| `get_popup_settings` `size_limits` | min_h 1, min_w 360, max_w 360, max_h **1080** | `libcosmic:src/applet/mod.rs:439-443` |
| Popup offset from panel | 4 px | `libcosmic:src/applet/mod.rs:414` |
| Popup surface | `grab: true`, `reactive: true`, constraint_adjustment 15 | `libcosmic:src/applet/mod.rs:437-446` |
| Popup background | theme `background.base`, text `background.on`, 1 px border in `background.divider`, radius `radius_m` (16 Round) | `libcosmic:src/applet/mod.rs:366-380` |
| `autosize_window` (panel button) | no fixed size; width/height clamped to panel `suggested_bounds` when > 0 | `libcosmic:src/applet/mod.rs:452-475` |
| `applet::style()` | fully transparent window bg, text/icon `on_bg_color` | `libcosmic:src/applet/mod.rs:646-652` |

Note the 1000 vs 1080 height mismatch between the container limit and positioner limit (libcosmic).

### Per-applet overrides of the 360 x (1..1000) default

Only two applets deviate; every other applet takes the libcosmic default through `popup_container`.

| Applet | Override | Source |
|--------|----------|--------|
| app-list, window list popup | positioner limits: H/V anchors differ. Bottom/Top: min 30w x 100h, max w `192*7 + 8*8 = 1408`, max h `8*2 + 156 = 172`. Left/Right: min 100w x 30h, max w `8*2 + 192 = 208`, max h `156*7 + 8*8 = 1156` | `cosmic-app-list/src/app.rs:984-1003`; consts `TOPLEVEL_BUTTON_WIDTH 192`, `HEIGHT 156` `:432-433`; `max_windows 7`, `window_spacing 8` `:983-984` |
| app-list, context menu popup | `popup_container(...).limits(min 1x1, max_w 300, max_h 1000)`, inner `container.padding(1)` | `cosmic-app-list/src/app.rs:2189-2201` |
| app-list, other popups | `max_h 1000` only (`:2219,2235`); `max 1920 x 1000` (`:2330-2336,2436-2442`) | same file |
| app-list, drag/dnd popup | max = applet icon size * count + 4 * (count-1), min 1 | `cosmic-app-list/src/app.rs:1579-1591,1647-1659` |
| minimize | `Limits::NONE.min_width(1).min_height(1)` then max = panel bounds (panel-button limits, not a 360 popup) | `cosmic-applet-minimize/src/lib.rs:373-394` |
| workspaces | same bounds-limited autosize | `cosmic-applet-workspaces/src/components/app.rs:300-314` |
| network | list scrollable `max_height(300)` (`MAX_LIST_HEIGHT`) inside the 360 popup | `cosmic-applet-network/src/app.rs:75,357` |

Applets with no custom `size_limits`/`max_width` at all (grep over `cosmic-applet-*/src`): a11y, audio, battery,
bluetooth, input-sources, notifications, power, status-area, tiling, time, osk.

## Common popup structure (all popup applets)

`popup_container( column![ rows... ].padding([8, 0]) )`, rows being `menu_button(...)` or `padded_control(...)`,
sections separated by `padded_control(divider::horizontal::default()).padding([space_xxs, space_s])`.

| Piece | Value | Source |
|-------|-------|--------|
| `menu_button` | `Button::AppletMenu`, padding `menu_control_padding()`, width Fill | `libcosmic:src/applet/mod.rs:655-662` |
| `padded_control` | container, same padding, width Fill | `libcosmic:src/applet/mod.rs:664-670` |
| `menu_control_padding()` | `[space_xxs, space_m]` = `[8, 24]` | `libcosmic:src/applet/mod.rs:672-676` |
| Divider row padding | `[space_xxs, space_s]` = `[8, 16]` (inset 8 narrower than rows) | e.g. `cosmic-applet-power/src/lib.rs:270,272`; same string in tiling, network, bluetooth, notifications, audio, battery, a11y, time |
| Column outer padding | hardcoded `[8, 0]` (equals `space_xxs` but not a token) | power `:276`, tiling `:310`, input-sources `:247`, bluetooth `:406`, notifications `:413,538`, time `:758`, audio `:951`, battery `:980`, a11y `:369`, network `:932` (`[8,0,8,0]`) |
| Body text | `text::body` for menu labels (power `:224-243`, audio `:948,974,994`); `text::caption` for secondary (audio `:889,995`) | cited |

Per applet popup metrics (hardcoded unless marked token):

| Applet | Metrics | Source |
|--------|---------|--------|
| power | quick-action buttons width Fill, height **76** fixed, icon 40; row `.padding([0, space_m])` (token); `spacing(space_xxs)` (token) | `cosmic-applet-power/src/lib.rs:266,296-303,235,246` |
| audio | slider rows icon 24, spacing 12; volume text `.size(16)`; album art 56; device rows `menu_button.padding([8, 48])` (indented under heading) | `cosmic-applet-audio/src/lib.rs:788-820,855,978` |
| battery | header icon 24, spacing 8; rows `.padding([space_xxs, space_s])` (token); percent label width 40; process list height 300; text sizes 12/14/16 | `cosmic-applet-battery/src/app.rs:686-694,809,840,961,709,917` |
| bluetooth | device rows icon 16, spacing 12; pairing pin `title3` width 280; pair buttons 105 x 28 padding `[4,0]`; scrollable height 300 | `cosmic-applet-bluetooth/src/app.rs:329-336,452-464,512` |
| network | row icons 24/16/40, spacing 8/12/24; secondary text `.size(12)` and `.size(10)`; airplane icon 48; scrollable max 300 | `cosmic-applet-network/src/app.rs:408-473,504,1681,1896,1952` |
| time | calendar header `.padding([12, 20])`; grid `.padding([0, 12])`; month arrows `button::icon.padding(8)` spacing 8; day cells 44 x 44; date `.size(18)` | `cosmic-applet-time/src/window.rs:725-758,786-787` |
| notifications | empty/card list `.padding([8,0]).spacing(12)`; card header spacing 8, icon 16, secondary `.size(12)` | `cosmic-applet-notifications/src/lib.rs:413-414,444-467` |
| status-area | popup wrapper `padding([pad, 0])` where `pad` is a variable (unverified origin); menu icons 14, spacing 8 | `cosmic-applet-status-area/src/components/app.rs:596`, `status_menu.rs:229-283` |
| tiling / a11y / input-sources | rows via `menu_button`/`padded_control`; input-sources rows `.padding([space_xxs, space_s])` | tiling `window.rs:272-310`, input-sources `lib.rs:263` |
| workspaces | buttons spacing 4; no popup | `cosmic-applet-workspaces/src/components/app.rs:297-298` |
| app-list | own `menu_control_padding` = `[space_xxs, space_s]` = `[8, 16]`, shadowing libcosmic's `[8, 24]`; icon dots, row spacing 4, padding 4 | `cosmic-app-list/src/app.rs:573-575,468-487` |

Empty state (notifications): icon `cosmic-applet-notification-symbolic` size 40 + `text::body(fl!("no-notifications"))`,
centered, `.padding([8,0]).spacing(12)` (`cosmic-applet-notifications/src/lib.rs:400-414`; string key only, English text unverified).

## Token vs hardcoded tally

Lines mentioning `space_*`/`spacing()` per crate (grep, indicative only): network 20, tiling 15, power 9, workspaces 9,
battery 7, audio 5, bluetooth 5, app-list 3, a11y/input-sources/notifications/time 2, minimize 1, status-area 0, osk 0,
panel-button crates 0. Hardcoded `8`, `12`, `16`, `24`, `44`, `76`, `300` literals are common in the same files.

## Disagreements with libcosmic defaults / tokens

- Popup content uses hardcoded `[8, 0]`, `padding(8)`, `spacing(12)`, `spacing(24)` instead of tokens (list above); `12`/`24` coincide with `space_xs`/`space_m` only at Standard density.
- Divider inset `[space_xxs, space_s]` (8,16) differs from row inset `[space_xxs, space_m]` (8,24).
- app-list redefines `menu_control_padding` with `space_s` instead of `space_m`.
- Popup max height: container 1000 vs positioner 1080.
- Panel button box is not square (shrinkable pad on the major axis), unlike the square implied by `get_applet_icon_size_with_padding`.

## Not verified

Did not build or run. Rendered popup heights, which text keys resolve to which English strings (i18n not read except
key names), Cargo.lock libcosmic revision used by cosmic-applets (clone of libcosmic assumed to match), per-applet
panel icon names (not enumerated), `Button::AppletMenu`/`AppletIcon` colors and radii (libcosmic theme, not read here),
status-area `pad` origin.
