# Audit: COSMIC Media Player

> **App ID**: com.system76.CosmicPlayer · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-player
> **Source commit**: `bce2f146f6a9f0750459a8376e8e17045953765e` (2026-12-10) · **Audited**: 2026-12-14
> **libcosmic dependency**: git `https://github.com/pop-os/libcosmic.git` (no rev in Cargo.toml), locked at `be7937d5c2495d002311709d0e68c3f8f845265a` (Cargo.lock:3679-3681) · **UI files**: none (UI is Rust `view()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

Single-binary app: `src/main.rs` (2227 lines) holds the `Application`; `src/menu.rs` (menu bar), `src/key_bind.rs`, `src/config.rs`, `src/mpris.rs`, `src/xdg_portals.rs`, `src/thumbnail.rs`. Video via the `iced_video_player` fork (branch `iced-rebase`, Cargo.toml:29-31) and GStreamer.

## Window architecture

```
Application (APP_ID main.rs:919; Settings size_limits min 360x180 main.rs:181)
├── header_start (main.rs:1697): menu::menu_bar(...)  -- File, Playback
├── header_center / header_end: not overridden
├── nav_model (main.rs:999): project/folder tree (nav_bar::Model, ProjectNode data); hidden at start
├── view (main.rs:1709): VideoPlayer in mouse_area in popover; controls as popover popup
├── on_escape (main.rs:1003): leaves fullscreen
├── on_nav_select (main.rs:1011): expands/collapses folders, loads files
├── subscription (main.rs:2161): keys, mouse, 3 cosmic-config subscriptions, 64 ms tick for audio, mpris
├── context_drawer: not overridden
├── dialog: not overridden (no widget::dialog anywhere in main.rs)
└── footer: not overridden
```

Verified by `grep -n 'context_drawer\|fn dialog\|fn footer\|header_end\|header_center\|widget::dialog' src/main.rs`: no matches. Nothing in the app uses `settings::section/item` either (no `settings::` hit): there is no settings UI at all.

## Key patterns (3-8)

### Application menu bar in `header_start` driven by the same Action enum as shortcuts
- **API**: `widget::menu::{MenuBar, Tree::with_children, items, root, Item::{Button, Folder, Divider}}`, `menu::key_bind::{KeyBind, Modifier}`, `MenuAction`
- **Where**: `src/menu.rs:11-140`, `src/main.rs:218-243` (`impl MenuAction for Action`), `src/main.rs:1697-1706`
- **Snippet** (menu.rs:117-132):
```rust
    MenuBar::new(vec![
        menu::Tree::with_children(
            RcElementWrapper::new(Element::from(menu::root(fl!("file")))),
            menu::items(
                key_binds,
                vec![
                    menu::Item::Button(fl!("open-media"), None, Action::FileOpen),
                    menu::Item::Folder(fl!("open-recent-media"), recent_files),
                    menu::Item::Button(fl!("close-file"), None, Action::FileClose),
                    menu::Item::Divider,
```
- **Why it matters**: canonical libcosmic menu bar; passing `&key_binds` to `menu::items` makes the menu show each action's shortcut. Menus are rebuilt per `view` from state (recent files/folders with Divider + "Clear", dynamic A-B repeat label, frame-step items only `if has_video`, menu.rs:66-96). Bar sizing: `ItemHeight::Dynamic(40)`, `ItemWidth::Uniform(320)`, `.spacing(theme::active().cosmic().spacing.space_xxxs.into())` (menu.rs:135-138).

### Key binds use libcosmic's `menu::key_bind::KeyBind` with physical-key fallback
- **API**: `cosmic::widget::menu::key_bind::{KeyBind, Modifier}`, `KeyBind::matches(modifiers, &key, Some(&physical))`
- **Where**: `src/key_bind.rs:7-35`, `src/main.rs:1244-1250`, subscription at `src/main.rs:2167-2173`
- **Snippet** (key_bind.rs:22-29):
```rust
    bind!([], Key::Character("f".into()), Fullscreen);
    bind!([Alt], Key::Named(Named::Enter), Fullscreen);
    bind!([], Key::Character(" ".into()), PlayPause);
    bind!([], Key::Named(Named::ArrowLeft), SeekBackward);
    bind!([], Key::Named(Named::ArrowRight), SeekForward);
    bind!([], Key::Character(".".into()), NextFrame);
    bind!([], Key::Character(",".into()), PreviousFrame);
    bind!([], Key::Character("a".into()), AbRepeat);
```
- **Why it matters**: eight bindings, all unmodified keys except Alt+Enter; the global `listen_with` forwards every `KeyPressed` including `physical_key` and ignores event `status` (`|event, _status, _window_id|`, main.rs:2167), so shortcuts fire even when a widget captured the key. `//TODO: load from config` (key_bind.rs:10). Contrast: cosmic-store defines its own KeyBind type.

### Auto-hiding chrome: header bar and controls tied to cursor activity
- **API**: `core.window.show_headerbar`, `core.window.border_padding`, `core.nav_bar_set_toggled`, `core.is_condensed()`
- **Where**: `src/main.rs:663-679`, `:931`, `:971`, `:1227-1240`
- **Snippet** (main.rs:663-679):
```rust
    fn update_controls(&mut self, in_use: bool) {
        if in_use
            || self.controls_hovered
            || !self
                .video_opt
                .as_ref()
                .is_some_and(|video| video.has_video())
        {
            self.core.window.show_headerbar = !self.fullscreen;
            self.controls = true;
            self.controls_time = Instant::now();
        } else if self.controls && self.controls_time.elapsed() > CONTROLS_TIMEOUT {
            self.core.window.show_headerbar = false;
            self.controls = false;
        }
```
- **Why it matters**: a video-player pattern: the CSD header (which holds the menu bar) is hidden after `CONTROLS_TIMEOUT` = 2 s (main.rs:45) and shown on `CursorMoved` -> `Message::ShowControls` (main.rs:2168). `border_padding = Some(0)` removes window border padding for edge-to-edge video (main.rs:931). Fullscreen toggles `show_headerbar` and calls `set_mode(window_id, window::Mode::Fullscreen)` (main.rs:1227-1240); `on_escape` exits fullscreen (main.rs:1003-1009).

### Nav bar as a lazily-expanded file tree, opened on demand
- **API**: `nav_bar::Model::builder().build()`, `.insert().icon().text()`, `data_mut::<ProjectNode>`, `indent`, `position`, `entity_at`, `icon_set`
- **Where**: `src/main.rs:952`, `:970-979`, `:1011-1068`
- **Snippet** (main.rs:1048-1051):
```rust
                        // Prevent nav bar from closing when selecting a
                        // folder in condensed mode.
                        self.core_mut().nav_bar_set_toggled(true);
```
- **Why it matters**: the nav bar starts hidden (`nav_bar_set_toggled(false)`, main.rs:971) and holds a single "Open folder" item until a project is opened (main.rs:974-979); folders insert/remove children by indent level in `on_nav_select`. A reference for non-flat, mutable nav models.

### Popover controls with a custom-styled floating menu (no dropdown widget)
- **API**: `widget::popover(content).position(Position::Bottom).popup(..)`, `widget::mouse_area`, `theme::Container::custom`
- **Where**: `src/main.rs:1822-1830` (setup), `:1940-1976` (styled popup), `:2140-2147`
- **Snippet** (main.rs:1948-1958):
```rust
                            //TODO: move style to libcosmic
                            .class(theme::Container::custom(|theme| {
                                let cosmic = theme.cosmic();
                                let component = &cosmic.background(theme.transparent).component;
                                widget::container::Style {
                                    icon_color: Some(component.on.into()),
                                    text_color: Some(component.on.into()),
                                    background: Some(Background::Color(component.base.into())),
                                    border: Border {
                                        radius: 8.0.into(),
```
- **Why it matters**: audio/speed/subtitle menus are three `DropdownKind` variants (main.rs:255) drawn as popover items rather than `widget::dropdown`; the author explicitly flags the container style as belonging in libcosmic. Hard-coded radius 8.0 and width 240.0 here.

### Config + separate config *state*, both with live subscriptions
- **API**: `CosmicConfigEntry` derive, `cosmic_config::Config::new` / `new_state`, `config_subscription`, `config_state_subscription`, `write_entry`
- **Where**: `src/config.rs:10,26-31,57-62`; `src/main.rs:146-177`, `:655-661`, `:2178-2199`
- **Snippet** (main.rs:163-164):
```rust
    let (config_state_handler, config_state) =
        match cosmic_config::Config::new_state(App::APP_ID, CONFIG_VERSION) {
```
- **Why it matters**: `Config` (user prefs: only `app_theme`) vs `ConfigState` (recent files, recent projects, repeat state) split into config vs state dirs; both handled with graceful fallback to defaults. `Message::Config` is actually produced by the subscription (main.rs:2187) and applied (main.rs:1073-1079): the correct wiring, in contrast to cosmic-store.

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | `com.system76.CosmicPlayer` | main.rs:919 |
| Min / default window size | min 360x180 via `Limits::NONE.min_width(360.0).min_height(180.0)`; no default size | main.rs:181 |
| Nav bar / tabs / none | Nav bar (project file tree), hidden by default | main.rs:999, 971 |
| Context drawer pages | none | no `context_drawer` in main.rs |
| Dialogs (`dialog()` / `widget::dialog`) | none in-app; file picking via portal dialog `cosmic::dialog::file_chooser::open::Dialog` (second use at main.rs:1172, folder) | main.rs:1108-1111 |
| Config (cosmic-config id, `#[version]`) | id = APP_ID, `CONFIG_VERSION: u64 = 1` const (no `#[version]` attr) shared by Config and ConfigState (`#[serde(default)]` on Config) | config.rs:10, 26-31, 57-62; main.rs:146, 163 |
| i18n (`fl!`, `i18n/` languages) | own `fl!` wrapper (localize.rs:49-56); 78 dirs under `i18n/`; one file `i18n/en/cosmic_player.ftl`; `i18n.toml` fallback `en`, `assets_dir = "i18n"` | localize.rs, i18n.toml:1-5 |
| Desktop entry keys beyond the basics | `StartupNotify=true`, `Exec=cosmic-player %U`, very long `MimeType` list (video/*, audio/x-pn-realaudio, x-scheme-handler/*), `Keywords`. No `DBusActivatable`, no `OnlyShowIn`. Plus a separate `.thumbnailer` file (`Exec=cosmic-player --thumbnail %o --size %s %u`) | res/com.system76.CosmicPlayer.desktop; res/com.system76.CosmicPlayer.thumbnailer |
| Metainfo `<provides>` | `<id>com.system76.CosmicApplication</id>`, binary `cosmic-player` | res/com.system76.CosmicPlayer.metainfo.xml:42-47 |
| Feature flags in Cargo.toml | app default: `mpris-server xdg-portal wgpu wayland`. libcosmic features fixed: `advanced-shaping tokio winit multi-window` (default-features = false). No `a11y` feature at all; no `dbus-config`, no `single-instance` | Cargo.toml:42, 53-56 |
| Hard-coded sizes vs `theme::spacing()` | Zero `theme::spacing()` calls; one `theme.cosmic().spacing` destructure at the top of `view()` (main.rs:1711-1717) giving `space_xxs/xs/s/m`, 14 uses of `space_*` identifiers in main.rs; menu.rs uses `theme::active().cosmic().spacing.space_xxxs`. Literals: `.spacing(24)` and `.spacing(8)` in the empty state (main.rs:1731, 1738, with comment `// TODO: use space variables` at 1728), `.padding([12.0f32, 8.0f32])` (1905), `.padding(1)` (1955), `Length::Fixed(16.0)` (1873), `Length::Fixed(240.0)` (1972), radius 8.0 (1965). Icon `.size(<n>)` x13 | main.rs |

## Deviations and novel findings

- **Daemonizes on start**: on unix the process calls `fork::daemon(true, true)` before building the UI and the parent exits (main.rs:134-141), so launching from a terminal returns immediately. Unusual for a GUI app; not seen in the other two audited apps.
- **Dual role binary**: `--thumbnail %o --size %s %u` makes the same executable a thumbnailer, handled before any GUI init (main.rs:117-129).
- **No a11y feature and no settings UI**: `Config.app_theme` is read (main.rs:180, 682) but nothing in the UI sets it (`grep app_theme src/main.rs` shows only those two reads), so the theme follows the system. Not a pattern to copy for a settings-bearing app.
- **Shortcuts ignore event status** (main.rs:2167), unlike cosmic-store which only handles `Status::Ignored` keys (store main.rs:2829-2835). Bare-letter shortcuts such as `f`, `a`, `,`, `.` fire regardless of focus (no text inputs exist in this app to conflict, so likely deliberate).
- **Menu bar has no shortcut for Quit/Open**: `bind!` has no entries for `FileOpen` or `WindowClose`, though the menu offers them (menu.rs:125-130); `Action::WindowClose` exists (main.rs:240).
- **Idle inhibit via XDG portal** with an explicit comment that only `Idle` is inhibited because COSMIC defaults to the GTK portal (xdg_portals.rs:9-11); controlled with a `tokio::sync::watch` channel spawned in `init` (main.rs:934-938).
- **Missing GStreamer plugins** pause playback and call `gst_pbutils::InstallPluginsContext` with the app's desktop id from `spawn_blocking` (main.rs:1587-1599).
- **Window title is a constant** `"COSMIC Media Player"` with `//TODO: filename?` (main.rs:874-878).
- **`FileOpen` is compiled only with `xdg-portal`** (`#[cfg(feature = "xdg-portal")] return Task::perform(...)`, main.rs:1105-1106); what the arm does without the feature was not read.
- **Spacing derived from `theme.cosmic().spacing` once per `view`**, not `theme::spacing()`, while colours come from `theme.cosmic().background(theme.transparent)` (main.rs:1765) for audio-only backgrounds.

## Not verified

Did not build or run. Not read: `src/mpris.rs`, `src/video.rs`, `src/project.rs`, `src/argparse.rs`, `src/thumbnail.rs` beyond header comments. Behaviour of `FileOpen` without `xdg-portal` unknown. Which libcosmic version is "iced-rebase" compatible was not checked. The hard-coded counts are line-count greps over `src/main.rs` only.
