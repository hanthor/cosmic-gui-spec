# Audit: COSMIC Store

> **App ID**: com.system76.CosmicStore · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-store
> **Source commit**: `1fc9007216325d19fafa87037453e79ca25b3592` (2026-12-12) · **Audited**: 2026-12-14
> **libcosmic dependency**: git `https://github.com/pop-os/libcosmic.git`, locked at `b713738bb8d950d951d95b7b4b56da9839bffd73` (Cargo.lock:3766-3768; Cargo.toml has no rev) · **UI files**: none (UI is Rust `view()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

## Window architecture

Single `cosmic::Application` in `src/main.rs` (3181 lines; `update` bodies live in `src/update.rs`, `view` helpers in `src/view.rs`). No menu bar. `multi-window` feature is on and a second "no main window" mode exists for a GStreamer codec installer.

```
Application (APP_ID main.rs:2115; Settings size_limits min 420x300 main.rs:149)
├── header_start (main.rs:2603): search button -> search_input when active; empty in GStreamer mode
├── header_end (main.rs:2623): indeterminate spinner + "application-menu-symbolic" icon button -> ContextPage::Repositories
├── nav_model (main.rs:2273): Some(&self.nav_model) of NavPage categories; None in GStreamer mode
├── view (main.rs:2655): grid/list pages, selected-app page, search results
├── footer (main.rs:2522): progress bar for pending operations, None when idle
├── context_drawer (main.rs:2374): Operations | Settings | ReleaseNotes | Repositories
├── dialog (main.rs:2399): screenshot gallery overlay first, then dialog_pages queue front
├── on_escape (main.rs:2307), on_nav_select (main.rs:2337), on_app_exit (main.rs:2303)
├── dbus_activation (main.rs:2281, single-instance feature)
├── view_window (main.rs:2816): returns empty widget::space() (multi-window)
└── subscription (main.rs:2821): keyboard/mouse/close events + two cosmic-config subscriptions + timers
```

Hooks NOT overridden (verified by the fn grep over main.rs:2100+): `header_center`, `on_context_drawer`. No `menu_bar`/`menu::bar` usage: `grep menu src/main.rs` only hits the icon name `application-menu-symbolic` (main.rs:2627) and `dbus_activation`.

## Key patterns (3-8)

### Nav bar built from an enum with `data::<T>`
- **API**: `widget::nav_bar::Model`, `.insert().icon().text().data::<T>().id()`, `Application::on_nav_select`
- **Where**: `src/main.rs:2156`, `src/main.rs:2337`
- **Snippet**:
```rust
        let mut nav_model = widget::nav_bar::Model::default();
        for &nav_page in NavPage::all() {
            let id = nav_model
                .insert()
                .icon(nav_page.icon())
                .text(nav_page.title())
                .data::<NavPage>(nav_page)
                .id();
            if nav_page == NavPage::default() {
                //TODO: save last page?
                nav_model.activate(id);
            }
        }
```
- **Why it matters**: canonical enum-backed nav; `on_nav_select` reads `self.nav_model.active_data::<NavPage>()` (main.rs:2348) to decide what to load.

### Context drawer driven by a page enum, toggled by re-sending the same page
- **API**: `widget::context_drawer(content, on_close).title(..)`, `core.toggle_show_context()`, `core.set_show_context()`
- **Where**: `src/main.rs:2374-2397`, toggle at `src/update.rs:952-959`
- **Snippet**:
```rust
            ContextPage::Settings => widget::context_drawer(
                self.settings(),
                Message::ToggleContextPage(ContextPage::Settings),
            )
            .title(fl!("settings")),
```
```rust
            Message::ToggleContextPage(context_page) => {
                //TODO: ensure context menus are closed
                if self.context_page == context_page {
                    self.core.toggle_show_context();
                } else {
                    self.context_page = context_page;
                    self.core.set_show_context(true);
                }
            }
```
- **Why it matters**: the close callback is the same toggle message, so one message handles open, switch, and close. Four pages, one with a dynamic title (`.title(app_name)`, main.rs:2390).

### Dialog queue with `widget::dialog()` and a gallery overlay taking precedence
- **API**: `Application::dialog`, `widget::dialog().title().body().icon().primary_action()`
- **Where**: `src/main.rs:2399-2412`; `DialogPage` enum at `src/main.rs:378`; 6 `widget::dialog()` call sites (grep count)
- **Snippet**:
```rust
        // Screenshot gallery overlay takes precedence over other dialogs
        if let Some(gallery) = self.screenshot_gallery_view() {
            return Some(gallery);
        }

        let dialog_page = self.dialog_pages.front()?;
```
- **Why it matters**: `dialog_pages` is a queue (`pop_front` in `DialogCancel`, update.rs:145-146); a full-screen custom overlay is smuggled through the same hook.

### Layered Escape handling via `on_escape`
- **API**: `Application::on_escape`
- **Where**: `src/main.rs:2307-2335`
- **Snippet**:
```rust
        if let Some(selected) = &mut self.selected_opt
            && selected.screenshot_gallery
        {
            selected.screenshot_gallery = false;
            return Task::none();
        } else if self.core.show_context() {
            // Close context drawer if open
            self.core.set_show_context(false);
        } else if self.search_active {
```
- **Why it matters**: gallery, then drawer, then search, then app page, then explore page: a precise "back one level" ladder. Dialogs are instead closed from the raw key handler (update.rs:383-392), see Deviations.

### Settings drawer with `settings::view_column` / `section` / `item::builder`
- **API**: `widget::settings::view_column`, `settings::section().title().add()`, `settings::item::builder(..).control(widget::dropdown(..))`
- **Where**: `src/view.rs:366-391`
- **Snippet**:
```rust
        widget::settings::view_column(vec![
            widget::settings::section()
                .title(fl!("appearance"))
                .add(
                    widget::settings::item::builder(fl!("theme")).control(widget::dropdown(
                        &self.app_themes,
                        Some(app_theme_selected),
```
- **Why it matters**: the entire settings UI is one section with one dropdown (match-desktop/dark/light, main.rs:2154); a minimal reference for the pattern. `update_check_interval_minutes` exists in `Config` (config.rs:31) but is not exposed here (only that one section is in `settings()`).

### Config: derive, handler, `config_set!` macro
- **API**: `CosmicConfigEntry` derive, `cosmic_config::Config::new(APP_ID, CONFIG_VERSION)`, generated `set_<field>`
- **Where**: `src/config.rs:9`, `src/config.rs:28`, `src/main.rs:130`, `src/update.rs:36-60`
- **Snippet**:
```rust
    let (config_handler, config) = match cosmic_config::Config::new(App::APP_ID, CONFIG_VERSION) {
        Ok(config_handler) => {
            let config = match Config::get_entry(&config_handler) {
```
- **Why it matters**: graceful degradation when the handler cannot be created (`None, Config::default()`, main.rs:140-143); setters via `paste::paste!` `self.config.[<set_ $name>](..)` (update.rs:40).

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | `com.system76.CosmicStore` | main.rs:2115 |
| Min / default window size | min 420x300 via `Limits::NONE.min_width(420.0).min_height(300.0)`; no default size set; `exit_on_close(false)` | main.rs:149-150 |
| Nav bar / tabs / none | Nav bar, 12 `NavPage` entries (Explore, Create, Work, Develop, Learn, Game, Relax, Socialize, Utilities, Applets, Installed, Updates); hidden in GStreamer mode | main.rs:2273, nav.rs:68-82 |
| Context drawer pages | `Operations`, `Settings`, `ReleaseNotes(i, app_name)`, `Repositories` | main.rs:2374-2397 |
| Dialogs | `dialog()` hook; `DialogPage`: FailedOperation, RepositoryAddError, RepositoryRemove, Uninstall, Place | main.rs:378-384, 2399 |
| Config (cosmic-config id, `#[version]`) | id = APP_ID, `CONFIG_VERSION: u64 = 1` (const, no `#[version]` attribute); fields `app_theme`, `update_check_interval_minutes` | config.rs:9, 28-31 |
| i18n (`fl!`, `i18n/` languages) | own `fl!` wrapper macro over `i18n_embed_fl::fl!` with `LANGUAGE_LOADER`; 78 dirs in `i18n/` (fallback `en`, single file `cosmic_store.ftl`) | localize.rs:52-60, i18n.toml:1, `ls i18n` |
| Desktop entry keys beyond the basics | `StartupNotify=true`, `Exec=cosmic-store %u`, `Keywords`, `MimeType` (deb, flatpak ref, rpm, appstream/mime schemes). No `DBusActivatable`, no `X-` keys, no `Actions`. Generated by `xdgen` in build.rs from `res/*.desktop` + Fluent strings | res/com.system76.CosmicStore.desktop, build.rs:4-27 |
| Metainfo `<provides>` | `<id>com.system76.CosmicApplication</id>`, binary `cosmic-store`, 3 mimetypes | res/com.system76.CosmicStore.metainfo.xml:34-44 |
| Feature flags in Cargo.toml | libcosmic features fixed: `multi-window`, `tokio`, `winit`, `default-features = false`. App default features: `dbus-config`, `desktop-systemd`, `flatpak`, `logind`, `notify`, `single-instance`, `wgpu`, `wayland`, `xdg-portal`. `a11y` is optional and NOT default (comment "todo : add a11y back to default") | Cargo.toml:59-60, 71-96 |
| Hard-coded sizes vs `theme::spacing()` | Predominantly theme: 5 `theme::spacing()` in main.rs, 2 in view.rs, 3 `theme::active().cosmic().spacing` (main.rs:1233, 1248; view.rs:403); `space_*` identifiers 27 (main.rs) / 56 (view.rs) / 9 (search.rs). Literals: `.padding(0)` x3, `.padding(8)` (main.rs:2616), `Length::Fixed` literals e.g. 240.0 (main.rs:2607), 4.0 progress bars (main.rs:1763, 2572, 2716), 21.0 (search.rs:293), 32.0 (view.rs:612), 320.0 (view.rs:634). No `.spacing(<int>)` or other `.padding(<non-zero int>)` | see left |

## Keyboard shortcuts

Hand-rolled, not `cosmic::widget::menu::KeyBind`. `src/key_bind.rs` defines its own `KeyBind`/`Modifier`/`Action` map (key_bind.rs:10-63) with only two bindings, Ctrl+F (`SearchActivate`) and Ctrl+Q (`WindowClose`) (key_bind.rs:58-59). A `//TODO: load from config` sits above `key_binds()` (key_bind.rs:42). Dispatch is a global `event::listen_with` subscription that forwards `KeyPressed` when `status == Ignored` (main.rs:2824-2836), matched in `Message::Key` (update.rs:358, loop at update.rs:379). Mouse Back button maps to `SelectNone` (main.rs:2837-2840). Uncaptured shift-only keys are redirected to the search box (update.rs:400-413, comment "Uncaptured keys with only shift modifiers go to the search box").

## Deviations and novel findings

- **Likely dead / mis-typed app-config subscription**: `Message::Config(Config)` is declared (main.rs:295) and handled (update.rs:137) but never constructed anywhere (`grep 'Config('` finds only those two). The `config_subscription` keyed on `APP_ID`/`CONFIG_VERSION` is mapped with `Message::SystemThemeModeChange(update.config)` (main.rs:2845-2853), and that variant carries `cosmic_theme::ThemeMode` (main.rs:358). So external edits to the app's own config are apparently not applied via `Message::Config`; only writes made through `config_set!` take effect. Looks like an upstream bug, not a pattern to copy. **Re-read 2026-12-14 at the same commit (`1fc9007`): confirmed.** `main.rs:2843-2853` calls `config_subscription` without a turbofish and maps `update.config` into `Message::SystemThemeModeChange`, whose payload is `cosmic_theme::ThemeMode` (`main.rs:358`); the type checker therefore forces `T = ThemeMode`, so the app's own config id is deserialized as a `ThemeMode`. `Message::Config` is still never constructed (`main.rs:295`, `update.rs:137` only). Not compiled; the inference is forced by the types and the crate builds upstream.
- `on_escape` is used for the ladder but dialogs are dismissed by raw key handling (update.rs:383-392), so Escape works two ways.
- Own keybind module instead of libcosmic's `menu::KeyBind` (no menu bar means no shortcut display in menus).
- `view_window` returns an empty `space()` (main.rs:2816-2819) with a comment about the main window being unset during close; needed with `multi-window` + `exit_on_close(false)`.
- Window decorations handled manually when reopening via D-Bus: `decorations: false` plus `core.set_main_window_id` (main.rs:2285-2292).
- Background-capable: `on_app_exit` returns `Message::WindowClose` (main.rs:2303) and a `notify` subscription exists only when `core.main_window_id().is_none()` (`NotificationSubscription`, main.rs:2899-2902); a `logind` inhibit subscription runs while operations are pending (main.rs:2877ff).
- Search UI lives in `header_start`, not in a nav-bar or content header; collapses to an icon button when inactive (main.rs:2603-2619).
- Metainfo `<provides>` uses `com.system76.CosmicApplication` as the id, not the app ID (metainfo:35).
- Uses `edition = "2024"`, `rust-version = "1.90"` (Cargo.toml:4-5) with let-chains (`if let ... && ...`) in `on_escape`.

## Not verified

Did not build or run. The exact Spacing/hard-coded counts are grep line counts over `src/main.rs src/view.rs src/search.rs src/explore.rs`, not an exhaustive AST count. The `notify` and `logind` subscription bodies were only skimmed. The `fl!` macro definition is at localize.rs:52 but I did not open the `en/cosmic_store.ftl` to count keys.
