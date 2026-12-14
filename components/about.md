# About

Cargo feature `about` required. Build `widget::about::About` once, show it in
the context drawer.

```rust
let about = About::default()
    .name(fl!("app-title"))
    .icon(widget::icon::from_svg_bytes(APP_ICON))
    .version(env!("CARGO_PKG_VERSION"))
    .links([(fl!("repository"), REPOSITORY)])
    .license(env!("CARGO_PKG_LICENSE"));
```
(`[tmpl]`). Also `.developers() .designers() .artists() .documenters()
.translators()` take `(name, email)` pairs (`src/widget/about.rs:55-79`);
`.copyright() .license_url()`. Render with `widget::about(&about, |url| Message::LaunchUrl(..))`
and open links with the `open` crate (template).
