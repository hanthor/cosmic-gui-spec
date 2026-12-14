# Dialog (in-window modal)

Two entry points `[lib]`:
1. `Application::dialog() -> Option<Element>`: rendered centered over the
   window when `Some` (`src/app/mod.rs`; cosmic-files `app.rs:5446`).
2. `cosmic::widget::dialog()` builder (`src/widget/dialog.rs`):
   `.title() .icon() .body() .control() .primary_action() .secondary_action()
   .tertiary_action() .width() .height() .max_width() .max_height() .is_overlay()`.

```rust
widget::dialog()
    .title(fl!("empty-trash-title"))
    .body(fl!("empty-trash-warning"))
    .primary_action(widget::button::suggested(fl!("empty-trash")).on_press(Message::DialogComplete))
    .secondary_action(widget::button::standard(fl!("cancel")).on_press(Message::DialogCancel))
```
(cosmic-files `src/app.rs:5573-5582`, `[apps]`).

Conventions `[apps]`: model open dialogs as an enum queue (`dialog_pages`)
and close the front one in `on_escape` (cosmic-files `app.rs:2742`). Primary
action = `suggested` (or `destructive` for destructive confirmations),
secondary = `standard` "Cancel". Error dialog: `.icon(icon::from_name("dialog-error").size(64))`
(`app.rs` FailedOperation). Native file chooser: feature `xdg-portal` and
`cosmic::dialog::file_chooser` (`src/dialog/`, example `open-dialog`).
Copy: SHIG "primary text / secondary text / actions".
