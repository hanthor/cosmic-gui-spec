# Icon widget

`widget::icon::from_name("name")` -> `Named` (`.size(u16)`, `.symbolic(bool)`,
`.fallback(..)`; `src/widget/icon/named.rs`), convertible to a widget with `.into()` /
`.icon()`; `widget::icon::from_svg_bytes(bytes)` for embedded art. Names and
rules: `tokens/icons.md`. Used for nav items, buttons and dialogs.
