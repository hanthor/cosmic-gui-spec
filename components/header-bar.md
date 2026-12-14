# Header bar

COSMIC draws the header bar for you: `Application::view_main` renders it
(`src/app/mod.rs`, `core.window.show_headerbar`). You fill three slots by
overriding trait methods (all default to empty `Vec`, `src/app/mod.rs`):

| Slot | Method | Typical content |
|------|--------|-----------------|
| start | `header_start()` | menu bar (`menu::bar`), back button |
| center | `header_center()` | search input, tab bar |
| end | `header_end()` | icon buttons (search, view toggles) |

Title: `set_header_title(String)` / `set_window_title(..)` (`ApplicationExt`).
Window controls and drag are provided; do not draw your own.

```rust
fn header_start(&self) -> Vec<Element<'_, Self::Message>> {
    let menu_bar = menu::bar(vec![menu::Tree::with_children(
        menu::root(fl!("view")).apply(Element::from),
        menu::items(&self.key_binds,
            vec![menu::Item::Button(fl!("about"), None, MenuAction::About)]),
    )]);
    vec![menu_bar.into()]
}
```
(verbatim from cosmic-app-template `src/app.rs`, `[tmpl]`).

Standalone `widget::header_bar()` exists (`src/widget/header_bar.rs:13`:
`.title() .start() .center() .end()`) for secondary windows/dialogs that you
build yourself; for the main window prefer the trait hooks.

Rules: `[derived]` icon-only header buttons use `widget::button::icon(...)`
with a tooltip/name; keep <= ~3 end items; put overflow in a menu.
