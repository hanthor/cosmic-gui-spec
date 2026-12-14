# Sizing and breakpoints

All `[lib]` unless noted. Source: `src/core.rs`, `src/app/settings.rs`.

| Quantity | Value | Where |
|----------|------:|-------|
| Default window size | 1024 x 768 | `app/settings.rs:109` |
| Default `size_limits` | min 1 x 1 (effectively none) | `app/settings.rs:110` |
| Template minimum | width 360, height 180 | `[tmpl]` cosmic-app-template `src/main.rs`; metainfo `display_length >= 360` |
| Default text size | 14 | `app/settings.rs:102` |
| Nav bar max width | 280 | `core.rs` `nav_bar_max_width` |
| Context drawer width | clamp(window - reserved, 344, 480) | `core.rs` `context_width` |
| Content minimum before collapsing | 360 | `core.rs` `is_condensed_update` |
| **Condensed breakpoint** | 280 + 8 + 360 = **648 px** (x scale); **+352 = 1000 px** while a non-overlay context drawer is open | `core.rs` `is_condensed_update` |
| Window border padding | 7 (8 when maximized), overridable `window.border_padding` | `app/mod.rs` `view_main` |
| Settings page content width | `[tmpl]` 600 for the centered content column | cosmic-app-template `src/app.rs` view() |
| Header-bar toggle / icons | uses theme spacing; do not fix | |

When condensed, `Core::is_condensed()` is true: the nav bar is toggled (hidden by default,
`toggled_condensed`), and nav bar and context drawer are not kept open together
(`condensed_conflict`, `core.rs`). Build layouts that work at 360 px content width.
Pass `size_limits` in `Settings` (see `skills/scaffold-app`).
