# Audit: COSMIC Text Editor

> **App ID**: com.system76.CosmicEdit · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-edit
> **Source commit**: `6af05023c17178c96834ec05dd286329100a4f45` (2026-12-11) · **Audited**: 2026-12-14
> **libcosmic dependency**: unpinned git (`git = "https://github.com/pop-os/libcosmic.git"`, Cargo.toml `[dependencies.libcosmic]`), locked to `b713738bb8d950d951d95b7b4b56da9839bffd73` (Cargo.lock:4460) · **UI files**: none (UI is Rust `view()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

Size: `src/main.rs` 3490 lines (almost everything), `src/text_box.rs` 1503, `src/menu.rs` 346, `src/tab.rs` 484.
Note the libcosmic locked rev differs from the one cosmic-files locks (`ce87e28...`); cosmic-edit also depends on the
`cosmic-files` crate (git, `default-features = false`) for its file-chooser `Dialog`.

## Window architecture

Hooks overridden in `impl Application for App` (APP_ID at `src/main.rs:1395`): `core`/`core_mut` (1397), `init` (1406),
`nav_bar` (1537), `nav_model` (1567), `on_app_exit` (1571), `on_context_drawer` (1575), `on_escape` (1581),
`on_nav_select` (1594), `dialog` (1648), `update` (1718), `context_drawer` (2997), `header_start` (3026),
`view` (3043), `view_window` (3323), `subscription` (3330). **Not overridden**: `header_center`, `header_end`, `footer`.

```
Application (APP_ID = "com.system76.CosmicEdit", size_limits min 360x180, main.rs:184)
├── header_start: menu_bar(...) -> responsive_menu_bar()          (main.rs:3026, menu.rs:212)
├── header_end / header_center / footer: none
├── nav_model:   Some(&self.nav_model)  -- project file tree (ProjectNode folders toggle open on select, main.rs:1594-1600)
│   └── nav_bar() fully custom: segmented_button::vertical + FileNav style + scrollable (main.rs:1537)
├── view():      column[ row[tab_bar::horizontal, "+" button], context_menu(text_box), vim status / find bar ]
├── dialog():    Option<DialogPage> -> widget::dialog() (save-on-close, save-on-quit)  (main.rs:1648)
└── context_drawer(): match ContextPage { About, DocumentStatistics, GitManagement, ProjectSearch, Settings }
```

## Key patterns (3-8)

### Fully custom nav_bar for a project tree
- **API**: `segmented_button::vertical`, `theme::SegmentedButton::FileNav`, `nav_bar::nav_bar_style`
- **Where**: `src/main.rs:1537-1565`
- **Snippet**:
```rust
        let mut nav = segmented_button::vertical(&self.nav_model)
            .button_height(space_xxxs + 20 /* line height */ + space_xxxs)
            .button_padding([space_s, space_xxxs, space_s, space_xxxs])
            .button_spacing(space_xxxs)
            .on_activate(|entity| action::cosmic(cosmic::app::Action::NavBar(entity)))
            .spacing(space_none)
            .style(theme::SegmentedButton::FileNav)
```
- **Why it matters**: shows how to override `nav_bar()` to get a tree-style sidebar (still routes selection through `Action::NavBar` -> `on_nav_select`), with `max_width(280)` unless `is_condensed()` (main.rs:1556-1558). Note `//+ 20 /* line height */` is a literal.

### Keyboard shortcuts: one `KeyBind` map, menu + dispatch
- **API**: `cosmic::widget::menu::key_bind::{KeyBind, Modifier}`, `KeyBind::matches`
- **Where**: map `src/key_bind.rs:8-73` (`//TODO: load from config`), dispatch `src/main.rs:2141-2147`, source `src/main.rs:3330-3346`
- **Snippet**:
```rust
            Message::Key(modifiers, physical, key) => {
                for (key_bind, action) in self.key_binds.iter() {
                    if key_bind.matches(modifiers, &key, Some(&physical)) {
                        return self.update(action.message(None));
                    }
                }
            }
```
- **Why it matters**: identical architecture to cosmic-files (local `bind!` macro); keys only arrive when `event::Status::Ignored` (main.rs:3344). Editor note: Ctrl+0/-/= zoom comment says these are free for terminals (key_bind.rs:41).

### Right-click context menu around a custom widget
- **API**: `widget::context_menu(content, Some(menu))`, `widget::menu::items(&key_binds, vec![...])`, `.on_surface_action(Message::Surface)`
- **Where**: `src/main.rs:3093-3101` (view), `src/menu.rs:151-163`
- **Snippet**:
```rust
                let mut context_menu = widget::context_menu(
                    text_box,
                    Some(menu::context_menu(&self.key_binds, tab_id, has_selection)),
                )
                .on_close(Message::TabContextMenu(tab_id, false))
                .on_surface_action(Message::Surface);
```
- **Why it matters**: canonical wrapping of a non-libcosmic widget in a popup context menu; `window_id` is attached when `core().main_window_id()` exists (main.rs:3100).

### Three config subscriptions including the system theme mode
- **API**: `cosmic_config::config_subscription`, `config_state_subscription`, `cosmic_theme::ThemeMode`
- **Where**: `src/main.rs:3388-3460`; load at 151-180
- **Snippet**:
```rust
            cosmic_config::config_subscription::<_, cosmic_theme::ThemeMode>(
                TypeId::of::<ThemeSubscription>(),
                cosmic_theme::THEME_MODE_ID.into(),
                cosmic_theme::ThemeMode::version(),
            )
```
- **Why it matters**: `Config` (`CONFIG_VERSION = 1`, config.rs:11) and `ConfigState` (recent files/projects, config.rs:115) share APP_ID and version but use `new` vs `new_state`; theme-mode change triggers `update_config()` -> `cosmic::command::set_theme(...)` (main.rs:721-729, 2720). No `watch_config` use (grep).

### Save-prompt dialogs with tertiary action and embedded control
- **API**: `widget::dialog().title().body().icon().control().primary_action().secondary_action().tertiary_action()`
- **Where**: `src/main.rs:1648-1717`; `DialogPage` enum (2 variants) main.rs:447
- **Snippet**:
```rust
                let dialog = widget::dialog()
                    .title(fl!("prompt-save-changes-title"))
                    .body(fl!("prompt-unsaved-changes"))
                    .icon(icon::from_name("dialog-warning-symbolic").size(64))
                    .primary_action(save_button)
                    .secondary_action(discard_button)
                    .tertiary_action(cancel_button);
```
- **Why it matters**: Save(suggested) / Discard(destructive) / Cancel(text) triple; the quit variant adds `.control(column)` listing each unsaved tab. Single `Option<DialogPage>` (`dialog_page_opt`), not a queue.

### Reusing cosmic-files' chooser as an in-app dialog
- **API**: `cosmic_files::dialog::{Dialog, DialogKind, DialogMessage, DialogResult, DialogSettings}`
- **Where**: import `src/main.rs:24-25`, create `main.rs:2314`, `2402`; subscription `main.rs:3460-3463`
- **Why it matters**: file open/save is not the XDG portal; the app embeds cosmic-files as a library and forwards `dialog.subscription()` (main.rs:3460).

### Settings in a context drawer using `widget::settings`
- **API**: `widget::settings::view_column`, `settings::section().title().add()`, `settings::item::builder(..).control(dropdown)/.toggler(..)`
- **Where**: `src/main.rs:1293-1395` (toggler at 1375)
- **Why it matters**: same shape as cosmic-files; dropdowns for theme/syntax themes/font/size/zoom; vim bindings toggler.

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | com.system76.CosmicEdit | src/main.rs:1395 |
| Min / default window size | min 360x180; no explicit default size | src/main.rs:184 |
| Nav bar / tabs / none | Nav bar (project tree) + horizontal `tab_bar` for documents (button_height 32, drag reorder `x-cosmic-edit/tab`) | main.rs:1567, 3051-3070 |
| Context drawer pages | About, DocumentStatistics, GitManagement, ProjectSearch (`//TODO: Move search to pop-up`), Settings | main.rs:437-444, 2997 |
| Dialogs | `widget::dialog()` x2 (PromptSaveClose, PromptSaveQuit); cosmic-files `Dialog` for open/save | main.rs:1661, 1704, 2314 |
| Config | id `com.system76.CosmicEdit`, `CONFIG_VERSION = 1`; `Config` (+`ConfigState` via `new_state`, same version); fields incl. app_theme, font_name, font_size, tab_width, vim_bindings, word_wrap | config.rs:11, 38-54, 115; main.rs:151, 166 |
| i18n | `fl!` 109 lines (grep -c) (main.rs 55, menu.rs 53, tab.rs 1); `i18n.toml` fallback `en`; 78 dirs in `i18n/` (note `ko-KR`, `sv-SE` where cosmic-files has `ko`, `sv`) | i18n.toml:1; src/localize.rs |
| Desktop entry keys | Name, Comment, Exec=`cosmic-edit %F`, StartupNotify=true, MimeType=`text/plain;application/x-zerosize;application/json;`, Categories=`COSMIC;Utility;TextEditor;`, Keywords. No `X-` keys. Localized via `xdgen` (build.rs) | res/com.system76.CosmicEdit.desktop:1-10 |
| Metainfo `<provides>` | `<id>com.system76.CosmicApplication</id>`, mimetype `text/plain`, binary `cosmic-edit`; has `<screenshots>` | res/com.system76.CosmicEdit.metainfo.xml:83-91 |
| Cargo features | libcosmic: `about, multi-window, tokio, winit, surface-message` (`default-features = false`); app default: `dbus-config, gvfs, wgpu, wayland`. **No `a11y`** (comment `#TODO: a11y feature crashes file choser dialog` [sic]). No xdg-portal feature | Cargo.toml (libcosmic block, features) |
| Hard-coded sizes vs spacing | Tokens read from `self.core().system_theme().cosmic().spacing` (5 sites in main.rs: 1029, 1209, 1543, 1651, 3048); `theme::spacing()` used 0 times. Literals: `.spacing(4.0)` (menu.rs:215), `Length::Fixed(320.0)` (main.rs:3210, 3257), `max_width(280)` (1557), `.button_height(32)` (3057), icon sizes 16/64 | grep |

## Deviations and novel findings

- **Spacing source differs from cosmic-files**: uses `self.core().system_theme().cosmic().spacing` (main.rs:1029) rather than `cosmic::theme::spacing()`. Both yield `cosmic_theme::Spacing`; a spec should note both exist. Menu bar spacing is a literal `4.0` (menu.rs:215) where cosmic-files uses `space_xxxs`.
- **Custom text widget**: `TextBox` implements `iced::core::Widget` (text_box.rs:287) on top of cosmic-text (vi mode, syntect), with IME support imports (`input_method::{Event, InputMethod, Preedit, Purpose}`, text_box.rs imports) and scrollbar width taken from `space_xxs` (text_box.rs:414).
- **No wayland-specific code** in `src/` (grep for `wayland` returns nothing); `wayland` is only a Cargo feature forwarding to libcosmic/cosmic-files.
- **No header_end**: search is not in the header; find/replace is an inline bar in `view()` (`text_input::text_input(fl!("find-placeholder"), ...)`, main.rs:3199) and project search is a context-drawer page using `text_input::search_input` (main.rs:1211).
- **Icon cache**: bundled icons via `IconCache` with a `bundle!` macro (src/icon_cache.rs) rather than only named icons.
- `on_escape` has a known caveat: `//TODO: currently the first escape unfocuses, and the second calls this function` (main.rs:1580).
- File watcher subscription is unhooked: `//TODO: how to properly kill this task?` busy loop with 1s sleep (main.rs:3417), and `//TODO: debounce`.
- Auto-scroll uses `iced::time::every(10ms)` subscription only while `auto_scroll` is Some (main.rs:3479).

## Not verified

Did not build or run. Behaviour of `Dialog` internals lives in the cosmic-files crate (not audited here). Did not check per-language completeness of `i18n/`.
