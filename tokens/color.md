# Color: theme-derived, never literal

Source `[lib]`: `cosmic-theme/src/model/{theme,cosmic_palette}.rs`,
`dark.ron`, `light.ron`. The theme is generated from a palette plus user
choices (accent, background/text tint, dark/light, high contrast, frosted
panel/windows). Apps must read colors from the active theme so those choices apply.

```rust
let theme = cosmic::theme::active();            // src/theme/mod.rs:56
let c = theme.cosmic();                         // &cosmic_theme::Theme
let accent = c.accent_color();                  // Srgba   (theme.rs:374)
let bg     = c.bg_color();                      // theme.rs:415
let on_bg  = c.on_bg_color();                   // theme.rs:472
let err    = c.destructive_color();             // theme.rs:390
```

Other accessors present at the pin: `success_color`, `warning_color`,
`primary_container_color`, `secondary_container_color`, `*_component_color`,
`on_*`, `accent_text_color`, `success_text_color`, `warning_text_color`,
`destructive_text_color`, `on_accent_color`, `control_0..control_10`.

## Prefer style classes over raw colors

| Need | API (all `[lib]`) |
|------|-------------------|
| Primary / dangerous / neutral button | `widget::button::suggested / destructive / standard`; `theme::Button::{Suggested, Destructive, Standard, Text, Link, Icon, ...}` (`src/theme/style/button.rs:13`) |
| Accent-colored text | `theme::Text::Accent` (`style/iced.rs:1335`) |
| Surface layers | `theme::Container::{Background, Primary, Secondary, Card, List, Dialog(bool), ...}` (`style/iced.rs:383`) |

If you must draw custom: `widget::container(..).class(theme::Container::custom(|t| ...))`
and derive colors from `t.cosmic()`.

## Palette (default accents)

Dark (`dark.ron`) / Light values are `accent_*` fields of `CosmicPaletteInner`.
Dark: blue `#63D0DF`, indigo `#A1C0EB`, purple `#E79CFE`, pink `#FF9CB1`,
red `#FDA1A0`, orange `#FFAD00`, yellow `#F7E062`, green `#92CF9C`,
warm grey `#CABAB4`. Neutrals `neutral_0 #000000` .. `neutral_10 #FFFFFF`.
Light accents differ (blue is dark teal `#00525A`). Computed defaults for dark, light and high-contrast, including
containers, buttons and status colors: `tokens/palette-defaults.md`. Note the default accent labelled "blue" is a
cyan-ish `#63D0DF` in dark mode; do not assume a GNOME-like blue.

## Rules for the linter

`hardcoded-color` flags `Color::from_rgb`, `Color::from_rgba`, `Color::WHITE/BLACK`
and `#RRGGBB` literals in `.rs` files outside theme code. Exceptions: color
pickers, image/media canvases, syntax-highlight themes (document why).
