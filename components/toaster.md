# Toaster (transient feedback, with optional undo)

Keep `toasts: widget::toaster::Toasts<Message>` in state, constructed with a
close message: `Toasts::new(Message::CloseToast)`. Wrap the content in the
view: `widget::toaster(&self.toasts, content)` (cosmic-files `app.rs:6497`
passes `widget::space::horizontal()`).

```rust
self.toasts.push(
    widget::toaster::Toast::new(description)
        .action(fl!("undo"), move |tid| Message::UndoTrash(tid, paths.clone())),
).map(cosmic::Action::App)
```
(cosmic-files `app.rs:1334-1340`.) `push` returns a `Task` that schedules
dismissal (`src/widget/toaster/mod.rs:174`); you must return it from `update`.
Handle `CloseToast(id)` with `self.toasts.remove(id)` (`mod.rs:204`).
`Toast::duration(..)` overrides the default. `[apps]` pattern: undo toast
instead of confirm dialog for reversible deletes.
