# Audit: COSMIC Files

> **App ID**: com.system76.CosmicFiles · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-files
> **Source commit**: `6f249f97ed7fb4931ab21d3da51dc61c1188e024` (2026-12-08) · **Audited**: 2026-12-14
> **libcosmic dependency**: unpinned git (`git = "https://github.com/pop-os/libcosmic.git"`, Cargo.toml:75), locked to `ce87e281b371afc89f346cf3e1afaa9b3b73bcbc` (Cargo.lock:4300) · **UI files**: none (UI is Rust `view()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

Size: `src/app.rs` 7235 lines, `src/tab.rs` 5708, `src/dialog.rs` 2119 (the last is a *second*
`cosmic::Application` used as the file-chooser dialog, `src/dialog.rs:987`).

## Window architecture

Hooks overridden in `impl Application for App` (`src/app.rs:2304`): `core`/`core_mut`, `init` (2326),
`nav_bar` (2481), `nav_context_menu` (2513), `nav_model` (2614), `on_nav_select` (2621), `on_app_exit` (2724),
`on_close_requested` (2728), `on_context_drawer` (2732), `on_escape` (2742), `update` (2791),
`context_drawer` (5378), `dialog` (5446), `footer` (6275), `header_start` (6389), `header_end` (6400),
`view` (6436), `view_window` (6506), `subscription` (6592). `header_center` is NOT overridden.

```
Application (APP_ID = "com.system76.CosmicFiles", Settings size_limits min 360x180, src/lib.rs:130)
├── header_start: menu::menu_bar(...) -> responsive_menu_bar()   (app.rs:6389, menu.rs:599)
├── header_end:   search icon button <-> text_input::search_input (240px; icon only when core.is_condensed())
├── nav_model:    Some(&self.nav_model) in Mode::App, None in Mode::Desktop (app.rs:2614)
│   └── nav_bar() overridden to add DnD, middle-click, context menu, eject close icon (app.rs:2481)
├── view():       column[ (condensed search), tab_bar::horizontal if >1 tab, Tab::view, toaster ]
├── footer():     operation progress bar, None when no operations (app.rs:6275)
├── dialog():     gallery mode OR front of dialog_pages queue (app.rs:5446)
└── context_drawer(): match ContextPage { About, EditHistory, NetworkDrive, Preview, Settings }
```

## Key patterns (3-8)

### Responsive menu bar driven by a shared key-bind map
- **API**: `cosmic::widget::responsive_menu_bar()`, `menu::Item::{Button,CheckBox}`, `menu::key_bind::KeyBind`, `menu::action::MenuAction`
- **Where**: `src/menu.rs:599`, `src/key_bind.rs:9`, `src/app.rs:3326`
- **Snippet**:
```rust
    responsive_menu_bar()
        .item_height(ItemHeight::Dynamic(40))
        .item_width(ItemWidth::Uniform(360))
        .spacing(theme::spacing().space_xxxs.into())
        .into_element(
            core,
            key_binds,
            MENU_ID.clone(),
            Message::Surface,
```
- **Why it matters**: the same `HashMap<KeyBind, Action>` renders accelerator hints in menus and dispatches key presses; menu popups go through `Message::Surface` (surface-message feature).

### Central keyboard dispatch via `event::listen_with`
- **API**: `cosmic::iced::event::listen_with`, `KeyBind::matches`
- **Where**: subscription `src/app.rs:6592-6620`; handler `src/app.rs:3319-3330`
- **Snippet**:
```rust
                    for (key_bind, action) in &self.key_binds {
                        if key_bind.matches(modifiers, &key, Some(&physical_key)) {
                            return self.update(action.message(Some(entity)));
                        }
                    }
```
- **Why it matters**: only events with `Status::Ignored` reach it (app.rs:~6614), so focused text inputs win over shortcuts. Binds are built with a local `bind!` macro (`src/key_bind.rs:12`) and carry `//TODO: load from config` (key_bind.rs:9).

### Builder-style `widget::dialog()` queued as a `DialogPage` enum
- **API**: `cosmic::widget::dialog()`, `.title().body().primary_action().secondary_action()`
- **Where**: `src/app.rs:5573` (queue popped in `on_escape`, app.rs:2746)
- **Snippet**:
```rust
            DialogPage::EmptyTrash => widget::dialog()
                .title(fl!("empty-trash-title"))
                .body(fl!("empty-trash-warning"))
                .primary_action(
                    widget::button::suggested(fl!("empty-trash"))
                        .on_press(Message::DialogComplete)
                        .id(EMPTY_TRASH_BUTTON_ID.clone()),
                )
```
- **Why it matters**: dialogs are a `VecDeque` of typed pages (`self.dialog_pages.pop_front()`); ~18 `widget::dialog()` call sites in `app.rs` (grep).

### Context drawer with title/header/footer/actions variants
- **API**: `widget::context_drawer(content, on_close).title().header().footer().actions()`
- **Where**: `src/app.rs:5378-5444`
- **Snippet**:
```rust
            ContextPage::Settings => widget::context_drawer(
                self.settings(),
                Message::ToggleContextPage(ContextPage::Settings),
            )
            .title(fl!("settings")),
```
- **Why it matters**: shows all four optional slots (`.header(text_input)`+`.footer(row)` for NetworkDrive, `.actions(..)` for Preview, no title for About/Preview). `on_context_drawer` (app.rs:2732) persists the preview-open state to config.

### Settings page as `settings::view_column` of sections
- **API**: `settings::view_column`, `settings::section().title().add()`, `settings::item::builder(..).control/.radio/.toggler`
- **Where**: `src/app.rs:2169-2216`
- **Snippet**:
```rust
        settings::view_column(vec![
            settings::section()
                .title(fl!("appearance"))
                .add({
                    ...
                    settings::item::builder(fl!("theme")).control(widget::dropdown(
```
- **Why it matters**: settings live in a context drawer, not a dialog/window; uses `.radio(...)` and `.toggler(...)` item helpers (app.rs:2198, 2220).

### Config split: `Config::new` + `Config::new_state`, plus a foreign applet's config
- **API**: `CosmicConfigEntry` derive, `cosmic_config::Config::new_state`, `config_state_subscription`, `config_subscription`
- **Where**: `src/config.rs:150-199` (State), `src/config.rs:201-243` (Config), `src/config.rs:423-428` (TimeConfig), `src/app.rs:6658`
- **Snippet**:
```rust
        match cosmic_config::Config::new_state(App::APP_ID, CONFIG_VERSION) {
```
- **Why it matters**: user prefs (`Config`, version const `CONFIG_VERSION: u64 = 1`, config.rs:20) vs volatile state (`State`: sort order per dir; same id and version) are separate stores; app also watches `com.system76.CosmicAppletTime` v1 (`TIME_CONFIG_ID`, config.rs:422) to follow the user's 12/24h setting. Config uses plain `config_subscription` rather than a `core.watch_config` call (no `watch_config` occurrence in src; verified by grep).

### Tabs via `tab_bar::horizontal` with drag-and-drop
- **API**: `widget::tab_bar::horizontal(&model)`, `.enable_tab_drag`, `.on_reorder`, `.on_dnd_drop`
- **Where**: `src/app.rs:6461-6477` (tab bar only shown when `tab_model.len() > 1`)
- **Why it matters**: file-manager specific; reference for DnD on both nav_bar (app.rs:2487-2495) and tab bar.

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | com.system76.CosmicFiles | src/app.rs:2315 |
| Min / default window size | min 360x180 (`Limits::NONE.min_width(360.0).min_height(180.0)`); no explicit default size found | src/lib.rs:130, 233 |
| Nav bar / tabs / none | Nav bar (places/favorites/mounts, `nav_model`) AND a tab bar for folder tabs; nav hidden in `Mode::Desktop` | app.rs:2614, 6461 |
| Context drawer pages | About, EditHistory, NetworkDrive, Preview, Settings | app.rs:489-495 |
| Dialogs | `widget::dialog()` queue (`DialogPage`, enum at app.rs:524); gallery mode also via `dialog()` hook | app.rs:5446, 5471 |
| Config | id `com.system76.CosmicFiles`, `CONFIG_VERSION = 1` for both `Config` and `State` (new_state); `TimeConfig` `#[version = 1]` | config.rs:20, 173, 218, 423 |
| i18n | `fl!` (grep -c lines: app.rs 169, menu.rs 125, tab.rs 36, dialog.rs 22); `i18n.toml` fallback `en`; 78 dirs under `i18n/` (af ... zh-TW, incl. en-GB, es-419, sr-Cyrl, yue-Hant); single file `cosmic_files.ftl` | i18n.toml:1, src/localize.rs:12 |
| Desktop entry keys | Name, Comment, Exec=`cosmic-files %U`, StartupNotify=true, Categories=`COSMIC;Utility;FileManager;`, Keywords, MimeType=`inode/directory;`. No `X-` keys. Localized fields injected by `xdgen` in build.rs | res/com.system76.CosmicFiles.desktop:1-10, build.rs:5-24 |
| Metainfo `<provides>` | `<id>com.system76.CosmicApplication</id>`, mimetype `inode/directory`, binary `cosmic-files` | res/...metainfo.xml (`<provides>` lines 32-40) |
| Cargo features | libcosmic: `about, advanced-shaping, autosize, multi-window, tokio, winit, surface-message`, `default-features = false`. App features default: `bzip2, dbus-config, desktop, gvfs, io-uring, lzma-rust2, notify, wayland, wgpu`. **No `a11y`** (comment `#TODO: a11y feature crashes`) | Cargo.toml:75-87 (libcosmic), 118-127 (default features), 78 (a11y TODO) |
| Hard-coded sizes vs `theme::spacing()` | ~31 `theme::spacing()`/`cosmic_theme::Spacing` call sites (app 12, tab 13, dialog 4, menu 2) vs 16 literal `.padding(N)`/`.spacing(N)` (mostly `.padding(8)` on icon buttons, e.g. app.rs:6341, menu.rs:440) and many `Length::Fixed(..)` (54 incl. literals, e.g. `Length::Fixed(240.0)` search box app.rs:6416) | grep counts |

## Deviations and novel findings

- **Spacing mix**: spacing tokens are destructured (`let cosmic_theme::Spacing { space_xxs, space_s, .. } = theme::spacing();`, app.rs:6437) for layout but icon-button padding is a literal `8` (app.rs:2034, 6341, 6350). Looks like habit, not deliberate.
- **Untranslated string**: `.title("Failed operation")` is a raw literal, not `fl!` (app.rs:5590, next to a `//TODO: nice description of error`).
- **No `a11y` feature**, explicitly disabled with a TODO (Cargo.toml:78).
- **No `watch_config` call**: config is watched with `config_subscription` inside `subscription()` (app.rs:6658, config.rs:191).
- **Key binds hard-coded** (`//TODO: load from config`, key_bind.rs:9); no user-remappable shortcuts.
- **One crate, several modes**: `Mode::App` vs `Mode::Desktop` (desktop icons window: `show_headerbar=false`, `content_container=false`, etc., app.rs:2332-2338), a file-chooser `Application` (dialog.rs:987, `DialogKind` dialog.rs:58), and a `desktop-applet` feature using `no_main_window(true)` (lib.rs:135) and wayland layer-surfaces (`app_layer_shell`, app.rs:5228; `destroy_layer_surface`, app.rs:5264). Sub-crates `cosmic-files-applet`, `cosmic-files-thumbnailer` exist.
- **Custom widgets**: `src/mouse_area.rs` (own `impl Widget`, 811 lines, mouse_area.rs:320), `src/load_image.rs:47` (Widget impl), `src/large_image.rs` (GPU atlas tiling for huge images, references iced wgpu atlas size).
- **Custom nav context menu** built from `widget::menu::Tree` rather than a `NavMenuAction`-less default (app.rs:2513).
- Transparent window: `settings.transparent(true)` is set in `desktop()` (the desktop-icons entry, lib.rs:105/132); the normal `main()` (lib.rs:155, settings at 230-234) does not set it.
- `exit_on_close(false)` so the app handles close itself (`on_close_requested`, app.rs:2728).
- Toasts via `widget::toaster` layered inside `view()` (app.rs:6491, 1336).

## Not verified

Did not build or run. libcosmic exact feature behavior (e.g. what `autosize` or `surface-message` do) inferred from names. `Mode::Desktop`/applet behavior read from code only.
