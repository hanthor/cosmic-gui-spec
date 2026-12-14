# Segmented button / tab bar

Model-driven widgets (`src/widget/segmented_button/`). Build a model, keep it
in state, render:

- `widget::segmented_control::horizontal(&model)` / `vertical` : conjoined
  choice control; defaults height 32, dividers, `theme::SegmentedButton::Control`
  (`src/widget/segmented_control.rs:17-55`).
- `widget::tab_bar::horizontal(&model)` / `vertical` : document tabs.
- `widget::segmented_button::horizontal(&model)` : raw, unstyled.

Model: `segmented_button::Model::<SingleSelect>::builder().insert(|b| b.text(..).data(..).activate()).build()`
(`model/builder.rs`); mutate with `model.insert()`, `.activate(id)`,
`.data::<T>(id)`, `.remove(id)`, `.text(id)` (`model/mod.rs`).

```rust
widget::tab_bar::horizontal(&self.tab_model)
    .button_height(32)
    .button_spacing(space_xxs)
    .close_icon(icon_cache_get("window-close-symbolic", 16))
    .on_activate(Message::TabActivate)
    .on_close(Message::TabClose)
    .width(Length::Shrink)
```
(cosmic-edit `src/main.rs:3056-3068`, abridged: drag/reorder options omitted).
Use `[derived]` 2-5 labels for segmented control; tabs for documents.
