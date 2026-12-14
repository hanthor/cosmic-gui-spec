# Typography

Source `[lib]`: `src/widget/text.rs` (presets), `cosmic-theme/src/model/font.rs`
(default families), `src/app/settings.rs:102` (`default_text_size: 14.0`).

| Constructor | Size / line-height (px) | Font | Use |
|-------------|------------------------:|------|-----|
| `widget::text::title1` | 35 / 52 | default | page hero, welcome |
| `widget::text::title2` | 29 / 43 | default | |
| `widget::text::title3` | 24 / 36 | default | page title in a content pane |
| `widget::text::title4` | 20 / 30 | default | |
| `widget::text::heading` | 14 / 21 | bold | section header (`settings::section().title()` uses it) |
| `widget::text::caption_heading` | 12 / 17 | semibold | small group header |
| `widget::text::body` | 14 / 21 | default | body, settings item titles |
| `widget::text` (plain) | iced default (14 via Settings) | default | |
| `widget::text::caption` | 12 / 17 | default | secondary/description line |
| `widget::text::monotext` | 14 / 20 | mono | code, paths |

Default families: `Open Sans` (UI), `Noto Sans Mono` (mono)
(`font.rs` `DEFAULT_FONT_FAMILY`, `DEFAULT_MONOSPACE_FONT_FAMILY`); the user can
override both in theme config, so never hard-code a font: use
`cosmic::font::default() / bold() / semibold() / mono()` (`src/font.rs`).

Rules:
- `[lib]` Use the preset constructors, not `.size(N)` on raw text. A numeric
  `.size()` ignores the user's font/density preferences and breaks the scale. (Lint: `hardcoded-text-size`.)
- `[derived]` Sentence case for labels, descriptions, menu items, dialog
  bodies (examples seen: `fl!("empty-trash")`, `fl!("create-archive")` in cosmic-files; the exact English strings were not exhaustively checked). Title-case product names only.
- `[derived]` Ellipsis `…` (U+2026) on actions that open further UI.
- SHIG dialog copy (primary text / secondary text / actions) is the only
  published System76 copy guidance; see `reference/no-official-hig.md`.
