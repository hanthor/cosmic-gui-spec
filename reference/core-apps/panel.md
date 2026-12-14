# cosmic-panel: measured style facts

Repo `cosmic-panel`, commit `682cd41ba7f586659356de61cd608641a9892e98`. Pattern notes live in
[audits/cosmic-panel.md](../../audits/cosmic-panel.md); this file adds only measured numbers.
All paths are relative to the cosmic-panel repo. Pixel values are logical px. cosmic-panel is a
compositor-side wrapper (smithay), not a libcosmic app: no window size, header bar, nav, dialogs,
menus, shortcuts or settings UI (all n/a).

## PanelSize presets (applet sizing)

`PanelSize` = `XS | S | M | L | XL | Custom(u32)` (`cosmic-panel-config/src/panel_config.rs:128-141`).
"Symbolic" = applet shows a symbolic icon (most applets); "Full-color" = app icon (app list, launcher).

| Size | Icon symbolic | Padding symbolic | Button box symbolic (icon + 2*pad) | Icon full-color | Padding full-color | Button box full-color | Bar thickness range (`8+gap .. N+gap`) |
|------|--:|--:|--:|--:|--:|--:|--:|
| XS | 16 | 8 | 32 | 24 | 4 | 32 | 8..61 |
| S | 20 | 10 | 40 | 32 | 4 | 40 | 8..81 |
| M | 28 | 14 | 56 | 40 | 8 | 56 | 8..101 |
| L | 32 | 16 | 64 | 48 | 8 | 64 | 8..121 |
| XL | 48 | 16 | 80 | 56 | 12 | 80 | 8..141 |

Sources: icon `panel_config.rs:145-170`, padding `:173-199`, thickness `:714-724`. Button box is
`icon + padding*2` (`:229-231`); the arithmetic is mine, the two inputs are cited. The bar-thickness range
is a min..max constraint (max exclusive end), not the rendered size; rendered size is unverified.

Derived rows:
- Shrinkable padding (used when `X-CosmicShrinkable`, see audit): symbolic XS/S/M/L/XL = 12/14/18/20/20,
  full-color 8/8/12/12/16 (`panel_config.rs:201-227`).
- `Custom(s)`: `s' = max(s,16)/4*4`; symbolic icon `s'/2`, padding `s'/4`; full-color icon `s'*7/10`,
  padding `s'*3/20`; shrinkable adds 4; thickness `8+gap .. s'*2+1+gap` (`panel_config.rs:153-157,181-185,
  209-213,720-723`; `Custom` arms of the same functions).
- Per-region override: `size_wings: Option<(Option<PanelSize>,Option<PanelSize>)>`, `size_center`
  (`panel_config.rs:436-438`), resolved by `get_effective_applet_size` (`:549-573`).

## Config field defaults

Two sources disagree; both are measured here.

| Field | `CosmicPanelConfig::default()` | Built-in container: Panel | Built-in container: Dock | Shipped schema Panel | Shipped schema Dock |
|-------|--:|--:|--:|--:|--:|
| anchor | Top | Top | Bottom | Top | Bottom |
| anchor_gap | false | false | false | false | **true** |
| size | M | **XS** | **L** | XS | **M** |
| expand_to_edges | true | true | false | true | false |
| exclusive_zone | true | true | **false** | true | true |
| margin | 4 | 0 | 0 | 0 | **4** |
| opacity | 0.8 | 1.0 | 1.0 | 1.0 | 1.0 |
| spacing | 0 | 0 | 0 | 0 | 0 |
| padding_override | None | None | None | None | None |
| border_radius_override | None | None | None | None | None |
| border_width | 0.0 | 0.0 | 0.0 | n/a (key absent) | n/a (key absent) |
| autohover_delay_ms | Some(500) | Some(500) | Some(500) | Some(500) | Some(500) |
| padding_overlap | 0.5 | 0.5 | 0.5 | n/a (key absent) | n/a (key absent) |
| layer | Top | Top | Top | Top | Top |
| keyboard_interactivity | None | OnDemand | OnDemand | OnDemand | OnDemand |
| background | ThemeDefault | ThemeDefault | ThemeDefault | ThemeDefault | ThemeDefault |
| autohide | Never | Never | Never | Never | Never |

Sources: `Default` impl `panel_config.rs:504-535`; built-in container `cosmic-panel-config/src/container_config.rs:131-217`
(Panel `:135-178`, Dock `:180-216`); schema files `data/default_schema/com.system76.CosmicPanel.Panel/v1/*`
and `.../com.system76.CosmicPanel.Dock/v1/*` (installed by `justfile:47`; entry list
`data/default_schema/com.system76.CosmicPanel/v1/entries` = `["Panel","Dock"]`).
Which one wins at runtime (schema vs in-code default) is unverified; the schema is what a packaged
install ships, the in-code default is the fallback when config load fails (`container_config.rs:51,65`).

Autohide behavior defaults: `wait_time 1000` ms, `transition_time 200` ms, `handle_size 4` px,
`unhide_delay 200` ms (`panel_config.rs:307-309` (struct `:294-303`); same in schema files).

## Default plugin layout

| Panel | Region | Plugins (in order) | Source |
|-------|--------|--------------------|--------|
| Panel | left wing | WorkspacesButton, AppButton | `container_config.rs:145-149` |
| Panel | center | AppletTime | `container_config.rs:163` |
| Panel | right wing | InputSources, A11y, StatusArea, Tiling, Audio, Bluetooth, Network, Battery, Notifications, Power | `container_config.rs:150-162` |
| Dock | center only (wings None) | PanelLauncherButton, PanelWorkspacesButton, PanelAppButton, AppList, AppletMinimize | `container_config.rs:191-197` |

Ids are prefixed `com.system76.` (`CosmicPanelWorkspacesButton`, `CosmicAppletTime`, ...).

## Derived panel styling (theme-driven, not config)

| Value | Rule | Source |
|-------|------|--------|
| Corner radius | `border_radius_override` if set; else theme `radius_xl`; if `anchor_gap` that value, else if not `expand_to_edges` min(value,12), else 0 | `cosmic-panel-bin/src/space/panel_space.rs:765-777` |
| `radius_xl` per roundness | Round 160, SlightlyRound 8, Square 2 | libcosmic `cosmic-theme/src/model/corner.rs:28,55,63` (libcosmic `82eabc844907f90b8bceee50c3fa5210773d1e19`) |
| Effective dock radius (Round) | min(160,12)=12 when `anchor_gap` is false and not expanded; 160 when `anchor_gap` true (clamped further by half the smaller panel dimension, `panel_space.rs:783-786`) | derived |
| Padding (inner inset) | `padding_override` if set; else name == "Dock": Round/SlightlyRound 4, Square 0; every other panel 0 | `panel_space.rs:788-802` |
| Gap to screen edge | `margin` if `anchor_gap` else 0 | `panel_config.rs:628-629` |
| On maximize | opacity 1.0 always; unless autohide: expand_to_edges true, margin 0, radius 0, border 0, anchor_gap false (skipped if `keep_style_on_maximize`) | `panel_config.rs:741-753` |
| Overflow popup radius | theme `radius_m` | `cosmic-panel-bin/src/iced/elements/overflow_popup.rs:55` |

Note the Dock padding keys off the literal name "Dock" (`panel_space.rs:792`), so a renamed dock loses the 4 px inset.

## Disagreements with tokens/*.md

- The panel uses `PanelSize` literals, not `spacing()` tokens: 4/8/10/12/14/16 paddings do not map 1:1 onto
  `space_*` (Standard 4/8/12/16); 10 and 14 are not tokens (`panel_config.rs:176-178`).
- `radius_xl` Square = 2 matches tokens/radii.md:13; but the panel dock padding treats Square as 0 inset (`panel_space.rs:797`), so Square is not "2" everywhere.

## Not verified

Did not build or run. Rendered panel thickness (vs the min..max range), which default (schema vs code) is
active on a real install, `padding_overlap` semantics, applet-side use of these numbers (see cosmic-applets.md),
and whether Dock `size`/`anchor_gap` in the schema differs from what cosmic-settings writes.
