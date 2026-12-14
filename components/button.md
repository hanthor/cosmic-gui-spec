# Buttons

Constructors (`src/widget/button/`), all return `Button` with `.on_press(msg)`,
`.on_press_maybe(Option)`, `.class(theme::Button)`, `.padding`, `.width`, `.id`:

| Constructor | Look / use |
|-------------|-----------|
| `button::suggested(label)` | primary affirmative action (dialog default) |
| `button::destructive(label)` | destructive confirmation |
| `button::standard(label)` | neutral / Cancel |
| `button::text(label)` | flat text button (toolbars, rows) |
| `button::icon(handle)` | icon-only; add `.class(theme::Button::Icon)` when composing |
| `button::link(label)` | hyperlink style (`link.rs:24`) |
| `button::image(handle)` / `custom_image_button` | thumbnails |
| `button::custom(content)` | wrap any element (`mod.rs:47`) |

Accessibility: `.name()`, `.description()`, `.label()` exist **only with
feature `a11y`** (`widget.rs` `#[cfg(feature = "a11y")]`). See
`skills/accessibility-status` before relying on them.

Disabled = omit `on_press` (iced convention) or `on_press_maybe(None)`.
Order in dialogs: secondary (Cancel) then primary; the dialog builder places
them, you do not lay them out.
