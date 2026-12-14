# Context drawer (side panel for secondary content)

Override `Application::context_drawer()` and toggle with
`set_show_context(bool)` / `toggle_show_context()` (`ApplicationExt`).
Default returns `widget::context_drawer_disabled()` (`src/app/mod.rs`).

```rust
fn context_drawer(&self) -> context_drawer::ContextDrawer<'_, Self::Message> {
    match self.context_page {
        ContextPage::About => widget::context_drawer(
            widget::about(&self.about, |url| Message::LaunchUrl(url.to_string())),
            Message::ToggleContextPage(ContextPage::About),
        ),
    }
}
```
(`[tmpl]`). Builder methods `.title() .actions() .header() .footer()`
(`src/widget/context_drawer.rs:59-80`). Second arg is the *close* message.

**API drift `[lib]`**: `cosmic::app::context_drawer` and
`cosmic::app::ContextDrawer` are `#[deprecated]` re-exports
(`src/app/context_drawer.rs`); use `cosmic::widget::context_drawer` /
`cosmic::widget::ContextDrawer`. The template's return type still names
`context_drawer::ContextDrawer` via the deprecated module path: expect warnings.

Toggle pattern (template): same page => toggle visibility, different page =>
swap page and show. Width: clamp 344..480 (`tokens/sizing.md`). Use it for
About, properties, settings of the current item; use `dialog()` for decisions
that block the app.
