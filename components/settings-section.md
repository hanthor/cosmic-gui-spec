# Settings section and item (the "preferences" look)

`widget::settings::section()` returns a titled list card; add rows with
`settings::item(title, widget)` or the builder (`src/widget/settings/`).

```rust
let section = widget::settings::section().title(fl!("general")).add(
    widget::settings::item::builder(label)
        .description(fl!("hint"))                 // optional caption line
        .control(widget::button::text("Start").on_press(Message::ToggleWatch)),
);
```
(base form `[tmpl]` `src/app.rs` view()). `item(title, widget)` = title left,
control right (`item.rs:17`); `flex_item` wraps on narrow widths (`item.rs:48`);
`item::builder(..).icon(..).description(..).control()/flex_control()`
(`item.rs:82+`). `section().title()` renders `text::heading`; rows live in a
`ListColumn` with `[space_xxs, space_m]` padding. `settings::view_column(vec)`
stacks sections (`settings/mod.rs:15`).

`[apps]` use controls `toggler`, `dropdown`, `spin_button`, `segmented_control`,
`text_input`, `button::text/standard`. One section = one concept. There is no
separate "preferences window": settings live in your content area or context
drawer, or in the system cosmic-settings if they are system-wide.
