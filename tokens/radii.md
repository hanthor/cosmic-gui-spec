# Corner radii

Source `[lib]`: `cosmic-theme/src/model/corner.rs`. Accessors:
`theme.cosmic().radius_s()` etc. return `[f32; 4]` (`theme.rs:729-769`).

| Token | Round (default) | Slightly round | Square |
|-------|----------------:|---------------:|-------:|
| `radius_0` | 0 | 0 | 0 |
| `radius_xs` | 4 | 2 | 2 |
| `radius_s` | 8 | 8 | 2 |
| `radius_m` | 16 | 8 | 2 |
| `radius_l` | 32 | 8 | 2 |
| `radius_xl` | 160 | 8 | 2 |

The user picks `Roundness::{Round, SlightlyRound, Square}`. Never hard-code a
radius in a custom container style; read it from the theme:

```rust
let radius = cosmic::theme::active().cosmic().radius_s();   // [f32; 4]
```

Window corners: `view_main` uses `radius_s` for content corners unless
`sharp_corners` (`src/app/mod.rs`, search `window_corner_radius`).
Use `radius_xl` (160) only for pill/circular shapes.
