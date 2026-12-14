# Text inputs

`widget::text_input(placeholder, value)` plus variants (`src/widget/text_input/input.rs`):
`search_input` (:91, search style `theme::TextInput::Search`), `secure_input` (:114),
`inline_input` (:159), `editable_input` (:66). Builder: `.label() .helper_text()
.error() .on_input() .on_submit() .on_clear() .leading_icon() .trailing_icon() .id()`.

```rust
widget::text_input::search_input("", term)   // cosmic-files src/dialog.rs:1220
```
Search convention `[lib]`: Ctrl+F triggers `Application::on_search()` via the
global keyboard subscription (`src/keyboard_nav.rs`). Override `on_search` to
focus your search input; `on_escape` to clear/close.
Validation: set `.error(msg)`; never validate only on submit if feedback can be earlier.
