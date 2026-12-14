# Default theme values (computed)

Source `[lib]`: `cosmic-theme` at libcosmic `82eabc844907f90b8bceee50c3fa5210773d1e19`.
Values below are NOT hand-derived: `Theme::{dark,light,high_contrast_dark,high_contrast_light}_default()`
(`cosmic-theme/src/model/theme.rs:205,211`) were compiled and serialized to JSON on 2026-12-14 (an example
calling `serde_json::to_string_pretty` on each), then tabulated. Alpha is shown as `#RRGGBBAA` only when not opaque.
These are what an app gets with no user customization; users change accent, tint, density, roundness, frosting
(`tokens/color.md`, `tokens/spacing.md`, `tokens/radii.md`), so read from the theme, never copy these hexes.

## Layout defaults (identical in all four defaults)

| Field | Value |
|-------|-------|
| Spacing | Standard density table in `tokens/spacing.md` (`space_xxs` 8, `space_s` 16, `space_m` 24, ...) |
| Corner radii | Round: 0 / 4 / 8 / 16 / 32 / 160 (`radius_0..xl`) |
| `gaps` (cosmic-comp outer, inner) | (0, 8) |
| `active_hint` (focused window outline px) | 3 |
| Font / mono font | Open Sans / Noto Sans Mono (Normal weight) |
| Icon theme | `Cosmic` |
| `frosted` | `Medium` (a strength; the per-surface `frosted_*` flags decide where it applies) |

## Surface containers (`background`, `primary`, `secondary`)

Layering: window = `background`; content panes / lists = `primary`; cards inside = `secondary`
(`theme::Container::{Background, Primary, Secondary}`). "comp" = the container's `component` (controls on that surface).

| Surface | Dark base | Dark on | Dark comp (base/hover/pressed) | Light base | Light on | Light comp (base/hover/pressed) |
|---------|-----------|---------|--------------------------------|-----------|----------|--------------------------------|
| background | #1B1B1B | #E7E7E7 | #2E2E2E / #434343 / #585858 | #D7D7D7 | #121212 | #F5F5F5 / #F6F6F6 / #C4C4C4 |
| primary | #272727 | #FFFFFF | #363636 / #4A4A4A / #5E5E5E | #EBEBEB | #000000 | #DADADA / #DEDEDE / #E2E2E2 |
| secondary | #343434 | #C7C7C7 | #3B3B3B / #4F4F4F / #626262 | #FCFCFC | #2C2C2C | #F5F5F5 / #F6F6F6 / #F7F7F7 |

Dividers (opaque, composited over base): dark #444444 / #525252 / #515151 (bg/primary/secondary), light #B0B0B0 / #BCBCBC / #D2D2D2.
High contrast raises divider contrast only (dark: #818181 / #939393 / #7D7D7D; light: #747474 / #757575 / #949494);
all other values equal the non-HC theme. Component border: dark #BEBEBE, light #161616. `shade` (scrim): dark `#00000052`, light `#00000014`.

## Accent and status colors

| Role | Dark base / hover / pressed / on | Light base / hover / pressed / on |
|------|----------------------------------|-----------------------------------|
| accent (default "blue") | #63D0DF / #63BAC6 / #3C737A / #000000 | #00525A / #14555C / #5F888C / #FFFFFF |
| success | #5EDB8C / #5FC384 / #3A7851 / #000000 | #00572C / #145937 / #5F8A75 / #FFFFFF |
| warning | #FFA37D / #E09678 / #8A5C49 / #000000 | #792C00 / #753714 / #9B755F / #FFFFFF |
| destructive | #FFA09A / #E0948F / #8A5B58 / #000000 | #890418 / #811727 / #A3616B / #FFFFFF |

Focus ring and `selected_text` follow the accent (#63D0DF dark, #00525A light). `accent_button` equals accent except
`on`: dark #030303, light #E1E1E1. Note the light accent is a dark teal, not a bright blue.

## Button components

| Class (`theme::Button::...`) | Dark base / hover / pressed / on | Light base / hover / pressed / on |
|------------------------------|----------------------------------|-----------------------------------|
| `button` (Standard) | #9E9E9E40 / #63636366 / #2B2B2B9F / #C0C0C0 | #2E2E2E40 / #2B2B2B66 / #6868689F / #272727 |
| `icon_button` (Icon) | transparent / #63636333 / #16161680 / #BEBEBE | transparent / #63636333 / #BEBEBE80 / #161616 |
| `text_button` (Text) | transparent / #63636333 / #16161680 / #63D0DF | transparent / #63636333 / #BEBEBE80 / #00525A |
| `list_button` | transparent / transparent / #16161680 / #C0C0C0 | transparent / transparent / #BEBEBE80 / #272727 |
| `link_button` | transparent all states / on #63D0DF | transparent all states / on #00525A |
| disabled (standard) | base alpha 0x20 (about 12.5%) | same |

## Neutral ramp and accent palette (`CosmicPaletteInner`)

Dark neutrals 0..10: #000000 #030303 #161616 #2E2E2E #484848 #636363 #808080 #9E9E9E #BEBEBE #DEDEDE #FFFFFF
(light is the same ramp reversed, with `neutral_1` #DEDEDE ... `neutral_10` #000000); `gray_1` #1B1B1B / `gray_2` #262626 (dark),
#D7D7D7 / #E4E4E4 (light).

| Accent | Dark | Light |
|--------|------|-------|
| blue | #63D0DF | #00525A |
| indigo | #A1C0EB | #2E496D |
| purple | #E79CFE | #68217C |
| pink | #FF9CB1 | #86043A |
| red | #FDA1A0 | #78292E |
| orange | #FFAD00 | #624000 |
| yellow | #F7E062 | #534800 |
| green | #92CF9C | #185529 |
| warm grey | #CABAB4 | #554742 |

Bright status: red/green/orange dark #FFA09A / #5EDB8C / #FFA37D, light #890418 / #00572C / #792C00.
`alpha_map` (14 steps 0.90 down to 0.60) feeds translucency (frosted surfaces); values in the compiled JSON.

## Not verified

Values for user-customized themes (tints, other accents); how cosmic-comp uses `gaps`/`active_hint`
(only the theme field defaults were read); contrast ratios were not computed here.
