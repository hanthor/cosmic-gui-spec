# Icons

Mechanism `[lib]`: `cosmic::widget::icon::from_name("name")` resolves through
the XDG icon theme chain at runtime (`src/widget/icon/named.rs`); a name ending
`-symbolic` is treated as symbolic and recolored to the text color.
`icon::from_svg_bytes(...)` embeds your own SVG. `Named` has `.size(u16)`,
`.symbolic`, `.fallback`, `.prefer_svg`.

Default icon theme name: `Cosmic` (`cosmic-theme/src/model/theme.rs:29`
`DEFAULT_ICON_THEME`). The COSMIC theme `index.theme` has `Inherits=Pop,hicolor`
(cosmic-icons at pin), so a name missing from COSMIC may still resolve from
Pop or hicolor; absence from our
catalog is a **warning, not proof of breakage**.

## Rules

- `[apps]` Toolbar/nav/list icons: freedesktop-named `-symbolic` icons
  (`go-previous-symbolic`, `system-search-symbolic`, `window-close-symbolic`,
  `view-more-symbolic`, `object-select-symbolic`... all present in the catalog).
  Large status icons in dialogs: non-symbolic `dialog-error` with `.size(64)` (cosmic-files).
- `[lib]` Do not put icon files for stock names in your app; only your own app
  icon `<app-id>.svg` (and `<app-id>-symbolic.svg` for applets, see `skills/applets`).
- Catalog: `reference/icons-cosmic.txt` (665 names, generated from
  `cosmic-icons@f1a282a`: `freedesktop/` + `extra/`). Validate with
  `scripts/check-icons.sh <dir>`.
- Icon-only buttons need an accessible name/tooltip (see `skills/accessibility-status`).
- cosmic-icons assets are CC-BY-SA-4.0 (`cosmic-icons/README.md`); do not copy
  them into an app with an incompatible license, reference by name.
