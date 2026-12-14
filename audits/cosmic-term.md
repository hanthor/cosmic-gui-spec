# Audit: COSMIC Terminal

> **App ID**: com.system76.CosmicTerm · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-term
> **Source commit**: `8fa75e1969875ba3b62dec815771bb8a6f39ed4f` (2026-12-08) · **Audited**: 2026-12-14
> **libcosmic dependency**: unpinned git (`git = "https://github.com/pop-os/libcosmic.git"`, Cargo.toml `[dependencies.libcosmic]`), locked to `be7937d5c2495d002311709d0e68c3f8f845265a` (Cargo.lock:4151) · **UI files**: none (UI is Rust `view()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

Size: `src/main.rs` 3690 lines, `src/terminal_box.rs` 2268 (custom widget), `src/shortcuts.rs` 588, `src/config.rs` 406.
The locked libcosmic rev is a third distinct rev (cosmic-files `ce87e28`, cosmic-edit `b713738`, cosmic-term `be7937d`);
see the `context_drawer` signature deviation below, which is a visible API difference between them.

## Window architecture

Hooks overridden in `impl Application for App` (APP_ID at `src/main.rs:1713`): `core`/`core_mut` (1715), `init` (1724),
`on_escape` (1903), `on_context_drawer` (1929), `update` (1942), `context_drawer` (3257), `dialog` (3297),
`header_start` (3325), `header_end` (3329), `view_window` (3339), `view` (3347), `system_theme_update` (3546),
`subscription` (3554). **Not overridden**: `nav_model`/`nav_bar` (no sidebar), `header_center`, `footer`, `on_nav_select`, `on_app_exit`.

```
Application (APP_ID = "com.system76.CosmicTerm", size_limits min 360x180, main.rs:204; no exit_on_close override)
├── init: core.window.content_container = false; show_headerbar = config.show_headerbar (main.rs:1725-1726)
├── header_start: menu_bar(...) -> responsive_menu_bar()             (main.rs:3325, menu.rs:152)
├── header_end:   "+" new-tab icon button (list-add-symbolic, .padding(8))   (main.rs:3329)
├── nav_model: none
├── view():       PaneGrid< column[ tab_bar::horizontal (only if >1 tab), context_menu(terminal_box), find bar ] >
├── dialog():     Option<ShortcutConflict> -> widget::dialog() (replace shortcut?)   (main.rs:3297)
├── view_window(): file-chooser dialog (cosmic-files Dialog) or text "Unknown window ID"   (main.rs:3339)
└── context_drawer(): Option<ContextDrawer>; None unless core.window.show_context
    pages: About, ColorSchemes(kind), KeyboardShortcuts, Profiles, Settings, [PasswordManager]
```

## Key patterns (3-8)

### `context_drawer()` returns `Option<ContextDrawer>` and uses the `context_drawer::` module helpers
- **API**: `cosmic::widget::context_drawer::{context_drawer, about}`
- **Where**: `src/main.rs:3257-3295`
- **Snippet**:
```rust
    fn context_drawer(&self) -> Option<context_drawer::ContextDrawer<'_, Message>> {
        if !self.core.window.show_context {
            return None;
        }

        Some(match self.context_page {
            ContextPage::About => context_drawer::about(
                &self.about,
                |s| Message::LaunchUrl(s.to_string()),
                Message::ToggleContextPage(ContextPage::About),
            ),
```
- **Why it matters**: differs from cosmic-files (`fn context_drawer(&self) -> ContextDrawer<'_, Message>` returning `widget::context_drawer(widget::about(..), close)`, files app.rs:5378) and cosmic-edit (edit main.rs:2997). A spec must say the signature depends on the libcosmic rev; pin one before copying.

### Pane grid of tabbed terminals with DnD
- **API**: `PaneGrid`, `pane_grid::Content`, `widget::tab_bar::horizontal`, `DndDestination::for_data`
- **Where**: `src/main.rs:3365-3541`
- **Snippet**:
```rust
        let pane_grid = PaneGrid::new(&self.pane_model.panes, |pane, tab_model, _is_maximized| {
            let mut tab_column = widget::column::with_capacity(1);

            if tab_model.iter().count() > 1 {
                tab_column = tab_column.push(
                    widget::container(
                        widget::tab_bar::horizontal(tab_model)
                            .enable_tab_drag(String::from("x-cosmic-term/tab"))
```
- **Why it matters**: each pane owns a tab model (split terminals); tab bar hidden for a single tab; whole pane is a DnD drop target (`Message::Drop`). Pane spacing/resize use `space_xxxs`/`space_xxs` tokens (main.rs:3540, 3532).

### User-remappable keyboard shortcuts (config-backed)
- **API**: `menu::key_bind::{KeyBind, Modifier}`, own `shortcuts::{Binding, Shortcuts, ShortcutsConfig}`; `Config.shortcuts_custom`
- **Where**: `src/shortcuts.rs:171-190`, `src/config.rs:242-243`, capture + dispatch `src/main.rs:2430-2470`
- **Snippet**:
```rust
    pub fn key_binds(&self) -> HashMap<KeyBind, Action> {
        let mut binds = HashMap::new();
        insert_shortcuts(&self.defaults, &mut binds, false);
        insert_shortcuts(&self.custom, &mut binds, true);
        binds
    }
```
- **Why it matters**: unlike cosmic-files/edit (hard-coded `bind!` macro with `//TODO: load from config`), term has a full capture UI (KeyboardShortcuts context page, main.rs:1011), conflict dialog (main.rs:3297), reset, and persists custom bindings in cosmic-config. `src/key_bind.rs` is only a 3-line shim delegating to it.

### Key dispatch before the widget, not filtered by event status
- **API**: `event::listen_with` subscription + widget-level `shell.capture_event()`
- **Where**: `src/main.rs:3558-3566`, `src/terminal_box.rs:944-950`
- **Snippet**:
```rust
            event::listen_with(|event, _status, _window_id| match event {
                Event::Keyboard(KeyEvent::KeyPressed {
```
- **Why it matters**: `_status` is ignored (contrast files/edit which drop `Status::Captured`). The `TerminalBox` itself checks `self.key_binds.keys()` and `capture_event()`s a match so the PTY does not also receive it. Hard-coded Copy/Paste named keys and Escape ("Handled by on_escape") are handled first (main.rs:2432-2442).

### Settings as dropdown/slider sections inside the context drawer
- **API**: `widget::settings::section().title().add().add_maybe()`, `settings::item::builder(..).control(dropdown|slider)`, `widget::popover`, `popup_dropdown`
- **Where**: `src/main.rs:1327` (`settings()`), sections at 1375 (appearance), 1421 (font), 1505 (splits), 1516 (advanced); opacity slider 1412
- **Snippet**:
```rust
            .add_maybe((!t.transparent).then(|| {
                widget::settings::item::builder(fl!("opacity"))
                    .description(format!("{}%", self.config.opacity))
                    .control(widget::slider(0..=100, self.config.opacity, |opacity| {
```
- **Why it matters**: the opacity control is hidden when the compositor reports `theme.transparent` (blur/frosted); in that case the terminal uses `alpha_map.blurred_alpha(frosted)` (main.rs:3414).

### Context menu wrapping a custom widget
- **API**: `widget::context_menu(content, Option<menu>)`, `.item_width(..)`, `.on_surface_action(Message::Surface)`, `.window_id(..)`
- **Where**: `src/main.rs:3439-3447`, items in `src/menu.rs:42`
- **Why it matters**: the menu is only built when the terminal recorded a right-press (`context_link.map(...)`), mirroring cosmic-edit main.rs:3093 (that file).

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | com.system76.CosmicTerm | src/main.rs:1713 |
| Min / default window size | min 360x180; no default size set | src/main.rs:204 |
| Nav bar / tabs / none | No nav bar. Tab bar per pane (shown when >1 tab) inside a split `PaneGrid` | main.rs:3365-3380 |
| Context drawer pages | About, ColorSchemes(ColorSchemeKind), KeyboardShortcuts, Profiles, Settings, PasswordManager (feature-gated) | main.rs:468-476, 3257 |
| Dialogs | One `widget::dialog()` (shortcut-replace conflict, primary suggested + secondary standard); file chooser via cosmic-files `Dialog::new` (main.rs:2000, 2100) rendered in `view_window` | main.rs:3310, 3339 |
| Config | id `com.system76.CosmicTerm`, `CONFIG_VERSION = 1`; `Config` derives `CosmicConfigEntry`; only `Config::new` (no `new_state`); subscription via `config_subscription` (no `watch_config`) | config.rs:16, 219-244; main.rs:163, 3592 |
| i18n | `fl!` line counts: main.rs 65, menu.rs 45, shortcuts.rs 44, password_manager.rs 3, config.rs 1; `i18n.toml` fallback `en`; 78 dirs in `i18n/` (note `es-ES`, `sv-SE`, no plain `es`/`sv`) | i18n.toml:1; src/localize.rs |
| Desktop entry keys | Name, Comment, Exec=`cosmic-term`, StartupNotify=true, Categories=`COSMIC;System;TerminalEmulator;`, Keywords=`Command;Shell;Terminal;CLI;`. No `MimeType`, no `Actions`, no `X-` keys | res/com.system76.CosmicTerm.desktop:1-9 |
| Metainfo `<provides>` | `<id>com.system76.CosmicApplication</id>` + binary `cosmic-term` only (no mimetypes) | res/com.system76.CosmicTerm.metainfo.xml:35-40 |
| Cargo features | libcosmic: `about, autosize, multi-window, tokio, winit, surface-message` (`default-features = false`); app default: `dbus-config, wgpu, wayland, password_manager`. **No `a11y`** (`#TODO: a11y feature crashes file chooser dialog`). No xdg-portal feature | Cargo.toml (libcosmic block, features) |
| Hard-coded sizes vs spacing | Tokens via `self.core().system_theme().cosmic().spacing` (main.rs:899, 1019, 1138) and `cosmic.spacing` (3354); `password_manager.rs:273` uses `theme.cosmic().spacing`; `theme::spacing()` used 0 times. Literals: `.padding(8)` (main.rs:3333), `Length::Fixed(320.0)` (main.rs:3471), `Length::Fixed(290.0)` (password_manager.rs:285), menu.rs `.spacing(4.0)` (155), `.padding(1)` (117), `Length::Fixed(120.0)` (134) | grep |

## Deviations and novel findings

- **Spacing source**: like cosmic-edit, reads `system_theme().cosmic().spacing`, not `cosmic::theme::spacing()` (files). Literal `4.0` menu spacing and `.padding(8)` icon buttons remain.
- **Headerbar is user-toggleable**: `core.window.show_headerbar = flags.config.show_headerbar` (main.rs:1726) with `content_container = false` (1725) so the terminal paints edge to edge; `TerminalBox` also takes `.show_headerbar(..)` and `.sharp_corners(self.core.window.sharp_corners)` (main.rs:3419-3420) to round its own corners.
- **Custom 2268-line `TerminalBox` widget** (`impl Widget`, terminal_box.rs:297) over alacritty_terminal: own mouse reporting (`src/mouse_reporter.rs`), hyperlinks (`on_open_hyperlink`), focus events, opacity; the widget draws its own pane border (`pane_border`, main.rs:3630, with unit tests at the file end — rare in the apps audited).
- **Transparency/blur awareness** in app code: `background(theme.transparent)` (main.rs:3383), explanatory doc comments on divider alpha (main.rs:3615-3630).
- **CLI + daemonize**: hand-parsed args with `clap_lex` (`-e`, `--working-directory`, `--no-daemon`, main.rs:100-135) and `fork::daemon` when stdin is a TTY (main.rs:151). Sets `TERM=xterm-256color` via `unsafe { env::set_var }` (main.rs:198).
- **Optional secret-service password manager** feature (`password_manager`, Cargo.toml default) with its own context page (`src/password_manager.rs`, 500 lines) that clears secrets in `on_context_drawer` (main.rs:1929-1939).
- **Escape handling is layered**: `on_escape` cancels shortcut capture, then conflict dialog, then closes the drawer, then find (main.rs:1903-1926).
- **No wayland-specific code** in `src/` (grep for `wayland` / `xdg` finds nothing); `wayland` is only a Cargo feature forwarded to libcosmic.
- `//TODO: fix text input focus going outside bounds` in keyboard_shortcuts (main.rs:1027) and `//TODO: apply window border radius xs at bottom of window` (main.rs:3535) are acknowledged gaps.

## Not verified

Did not build or run. PTY / alacritty behavior, the secret-service flow, and `terminal_box.rs` beyond the key handling and widget impl lines were not read. Whether the `Option<ContextDrawer>` return is a newer or older libcosmic API than the one cosmic-files/edit use was not determined (revs differ; no changelog consulted).
