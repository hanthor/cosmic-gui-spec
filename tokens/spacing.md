# Spacing tokens

Source `[lib]`: `cosmic-theme/src/model/spacing.rs`. Read at runtime with
`cosmic::theme::spacing()` (returns `cosmic_theme::Spacing`, fields `u16`;
`src/theme/mod.rs:69`) or `theme.cosmic().space_s()` style accessors
(`cosmic-theme/src/model/theme.rs:649+`).

| Token | Compact | **Standard (default)** | Spacious |
|-------|--------:|-----------------------:|---------:|
| `space_none` | 0 | 0 | 4 |
| `space_xxxs` | 4 | 4 | 8 |
| `space_xxs` | 4 | 8 | 12 |
| `space_xs` | 8 | 12 | 16 |
| `space_s` | 8 | 16 | 24 |
| `space_m` | 16 | 24 | 32 |
| `space_l` | 24 | 32 | 48 |
| `space_xl` | 32 | 48 | 64 |
| `space_xxl` | 48 | 64 | 128 |
| `space_xxxl` | 64 | 128 | 160 |

The user picks density in COSMIC Settings (`Density::{Compact, Standard, Spacious}`),
so literal pixel values do not follow the user's choice. That is the whole
reason for the lint rule `hardcoded-spacing`.

## Usage

```rust
let cosmic::cosmic_theme::Spacing { space_xxs, space_s, .. } = cosmic::theme::spacing();
widget::column::with_capacity(2).spacing(space_s).padding(space_xxs)
```

Template does exactly this (`cosmic-app-template/src/app.rs`: `let space_s = cosmic::theme::spacing().space_s;`).

## Which token where `[lib]` (what libcosmic's own widgets use)

| Context | Token | Evidence |
|---------|-------|----------|
| Header bar element gap | `space_xxs` | `src/widget/header_bar.rs:416` |
| Nav bar button spacing/padding | `space_xxs` / `[space_s, space_xxs]` | `src/widget/nav_bar.rs:172-181` |
| List row padding | `[space_xxs, space_m]` | `src/widget/list/list_column.rs:115-119` |
| Segmented control button padding | `space_s` horizontal, spacing `space_xxs` | `src/widget/segmented_control.rs:24-31` |
| Settings item row gap | `space_xs` | `src/widget/settings/item.rs` (`item_row`) |
| Page-level column spacing | `space_s` | `[tmpl]` `cosmic-app-template/src/app.rs` view() |

Fixed exceptions that are literals inside libcosmic: settings item
title/description gap `2`, window border padding `7`/`8` (maximized), nav bar
width `280`, see `tokens/sizing.md`. App code should not copy these.
