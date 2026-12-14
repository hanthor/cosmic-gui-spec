---
name: cosmic-app-model
description: How a libcosmic app is structured (cosmic::Application trait, Core, Message/update/view, Task, Subscription, windows). Use when writing or reviewing app logic, adding async work, background events, multiple windows, or when confused by cosmic::Action vs app Message.
---

# Application model (MVU on iced)

Verified at libcosmic `82eabc8` (`src/app/mod.rs`, `src/core.rs`).

## Required trait items

```rust
impl cosmic::Application for AppModel {
    type Executor = cosmic::executor::Default;   // template; applets use cosmic::SingleThreadExecutor
    type Flags = ();
    type Message = Message;                      // Clone + Debug + Send + 'static
    const APP_ID: &'static str = "io.github.you.MyApp";
    fn core(&self) -> &cosmic::Core;
    fn core_mut(&mut self) -> &mut cosmic::Core;
    fn init(core: cosmic::Core, flags: Self::Flags) -> (Self, Task<cosmic::Action<Self::Message>>);
    fn view(&self) -> Element<'_, Self::Message>;
}
```
Everything else is optional hooks with empty defaults: `update`, `subscription`,
`header_start/center/end`, `nav_model` (+`on_nav_select`, `on_nav_context`),
`context_drawer`, `dialog`, `footer`, `on_escape`, `on_search`,
`on_close_requested`, `on_app_exit`, `on_window_resize`, `system_theme_update`,
`system_theme_mode_update`, `view_window` (extra windows), `style`.

## Two Task types: the one gotcha

- Template code returns `Task<cosmic::Action<Message>>` from `init`/`update`
  (`[tmpl]`). In libcosmic `cosmic::app::Task<M> = iced::Task<cosmic::Action<M>>`
  (`src/app/mod.rs`: `pub type Task<M> = iced::Task<crate::Action<M>>`). The trait's own method signatures are written `Task<Self::Message>`, which
  in that module resolves to the alias above. Applets/examples import
  `cosmic::app::{Core, Task}`. If a signature from another libcosmic version
  does not compile, let the compiler arbitrate.
- Wrap a plain app `Message` task with `.map(cosmic::Action::App)` (seen in
  cosmic-files toast code); `cosmic::task::message(cosmic::Action::Surface(a))`
  sends framework actions (applet example).

## State rules

1. All state mutation happens in `update`; widgets only emit `Message`.
2. Long work: return a `Task` (`cosmic::task::future(async {..})` /
   `Task::perform`) that resolves to a `Message`. Never block in `update`/`view`.
3. Background streams: `subscription()` returns `Subscription::batch([...])`;
   conditionally include entries by state (template: timer only while
   `watch_is_active`). Config watching: `skills/cosmic-config-state`.
4. Title: `set_window_title(title, id)` with `core.main_window_id()` (template
   `update_title`).
5. `Core` helpers: `is_condensed()`, `system_is_dark()`, `watch_config/state`,
   `main_window_id()`, `drag/maximize/minimize/toggle_maximize`.
6. Single instance: feature `single-instance` + `cosmic::app::run_single_instance`
   (needs `Flags: CosmicFlags`); otherwise `run`. The template enables the feature
   but calls `run` (`src/main.rs`): switch if you want focus-existing-window behavior.
7. `Settings` knobs (`src/app/settings.rs`): `.size()`, `.size_limits()`, `.client_decorations`,
   `.transparent`, `.exit_on_close`, `.no_main_window`, `.theme()`, `.antialiasing`.
