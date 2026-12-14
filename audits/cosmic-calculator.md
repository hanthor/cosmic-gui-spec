# Audit: Calculator (cosmic-ext-calculator, community app)

> **App ID**: dev.edfloreshz.Calculator · **Language**: Rust (libcosmic) · **Source**: https://github.com/cosmic-utils/calculator
> **Source commit**: `dad043203b6c54c8c4aeb40c71de92378d8cf387` (2026-12-13) · **Audited**: 2026-12-14
> **libcosmic dependency**: git `https://github.com/pop-os/libcosmic.git`, no ref in Cargo.toml (`Cargo.toml:17-18`); Cargo.lock pins `b713738bb8d950d951d95b7b4b56da9839bffd73` (`Cargo.lock:3038-3040`, version 1.0.0) · **UI files**: none (UI is Rust `view()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

This is a **community app** from the `cosmic-utils` org (crate name `cosmic-ext-calculator`, `Cargo.toml:2`), not a System76 first-party app. It is a small, recent, single-file app (`src/app.rs`, 830 lines) that is a good reference for the "history in nav bar" idiom.

## Window architecture

Hooks overridden in `impl Application for CosmicCalculator` (`src/app.rs:166`): `core`, `core_mut`, `nav_model`, `on_nav_select`, `init`, `header_start`, `nav_context_menu`, `view`, `update`, `context_drawer`, `subscription`. NOT overridden (grep found no match): `header_end`, `header_center`, `dialog`, `footer`, `on_escape`.

```
Application (APP_ID dev.edfloreshz.Calculator, size_limits min 270x450, default 270x450)
├── header_start: menu::bar with a single "View" root (mode toggle, clear history, divider, about)
├── nav_model: Some(&self.nav)  -- calculation HISTORY entries, restored on select
│   └── nav_context_menu: per-entry "Delete" via menu::nav_context
├── view(): text(previous) + text_input(expression) + keypad of widget::button::custom; toaster row at bottom
└── context_drawer(): single page ContextPage::About -> widget::about(...)
```

## Key patterns (3-8)

### History as nav bar model
- **API**: `cosmic::widget::nav_bar::Model`, `nav.insert().text().data()`, `nav.active_data::<T>()`
- **Where**: `src/app.rs:183`, `src/app.rs:187`, `src/app.rs:199-206`
- **Snippet**:
```rust
        let mut nav = nav_bar::Model::default();

        for entry in &flags.config.history {
            nav.insert()
                .text(history_label(&entry.expression))
                .data(entry.clone());
        }
```
- **Why it matters / when to copy it**: shows nav used as a persisted list of items (not as page navigation); `on_nav_select` restores state from `active_data` (`src/app.rs:187-196`) and history is stored in cosmic-config.

### Header menu bar with key binds
- **API**: `cosmic::widget::menu::{bar, items, Item, Tree, root}`, `menu::key_bind::KeyBind`, `menu::action::MenuAction`
- **Where**: `src/app.rs:256-298`, `src/core/key_binds.rs:9-26`, `src/app.rs:103-107`
- **Snippet** (`src/app.rs:272-275`, `292-295`):
```rust
        let menu_bar = menu::bar(vec![menu::Tree::with_children(
            RcElementWrapper::new(menu::root(fl!("view")).into()),
            menu::items(
                &self.key_binds,
...
        .item_height(ItemHeight::Dynamic(40))
        .item_width(ItemWidth::Uniform(240))
        .spacing(4.0);
```
- **Why it matters / when to copy it**: standard COSMIC menu-in-header pattern; icons come from a bundled `icons::get_handle("...-symbolic", 14)` cache (`src/core/icons.rs`, `res/icons/bundled/*.svg`). The `spacing(4.0)` literal is hard-coded.

### Keyboard shortcuts via event::listen_with, not on_key
- **API**: `cosmic::iced::event::listen_with`, `KeyBind::matches`
- **Where**: `src/app.rs:760-777` (subscription), `src/app.rs:638-648` (handler), `src/core/key_binds.rs:24-25`
- **Snippet**:
```rust
            Message::Key(modifiers, key, text) => {
                for (key_bind, action) in &self.key_binds {
                    if key_bind.matches(modifiers, &key, None) {
                        return self.update(action.message());
                    }
                }

                // Ignore modified keys so menu keybinds keep working.
                if modifiers.control() || modifiers.alt() || modifiers.logo() {
                    return Task::batch(tasks);
                }
```
- **Why it matters / when to copy it**: binds are only `Ctrl+Shift+C` (clear history) and `Ctrl+I` (about) (`src/core/key_binds.rs:24-25`); digits/operators are matched on the layout-resolved `text` field with `key` as fallback (`src/app.rs:649-655`). Only `Status::Ignored` key events are forwarded (`src/app.rs:766-770`).

### About context drawer
- **API**: `cosmic::widget::about::About`, `widget::about(&about, |url| ...)`, `widget::context_drawer(content, on_close)`
- **Where**: `src/app.rs:208-226` (builder), `src/app.rs:747-754`, toggle at `src/app.rs:544-555`
- **Snippet**:
```rust
            ContextPage::About => widget::context_drawer(
                widget::about(&self.about, |url| Message::Open(url.to_string())),
                Message::ToggleContextDrawer,
            ),
```
- **Why it matters / when to copy it**: needs the `about` libcosmic feature (`Cargo.toml:21`). The only drawer page. The `About` version is a hard-coded string `"0.2.1"` (`src/app.rs:211`), duplicating `Cargo.toml:3` rather than using `env!("CARGO_PKG_VERSION")`.

### Toasts for errors
- **API**: `widget::toaster::Toasts`, `widget::toaster(&toasts, content)`, `Toast::new`
- **Where**: `src/app.rs:236`, `src/app.rs:485-488`, `src/app.rs:534-541`
- **Snippet**:
```rust
            .push(widget::row(vec![widget::toaster(
                &self.toasts,
                widget::space::horizontal(),
            )]))
```
- **Why it matters / when to copy it**: lightweight feedback instead of a `dialog()`; note the "Failed to save history" toast text is a hard-coded English string, not `fl!` (`src/app.rs:730`).

### Responsive sizing from Resized events
- **Where**: `src/app.rs:738-741` (event at `src/app.rs:777`)
- **Snippet**:
```rust
                self.button_font_size = (size.height / 22.0).clamp(10.0, 48.0);
                self.input_font_size = (size.height * 0.065).clamp(14.0, 32.0);
```
- **Why it matters / when to copy it**: font sizes scale with window height; keypad buttons are `widget::button::custom` with `Length::Fill`/`FillPortion` (`src/app.rs:143-163`) and `.max_width(1000.0)` on the outer column (`src/app.rs:489`).

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | `dev.edfloreshz.Calculator` (not `com.system76.*`) | `src/app.rs:173` |
| Min / default window size | min 270x450, default 270x450 | `src/app/settings.rs:35-36` |
| Nav bar / tabs / none | nav bar = history list; no tabs | `src/app.rs:183`, `src/app.rs:199-206` |
| Context drawer pages | 1 (`ContextPage::About`) | `src/app.rs:747-754` |
| Dialogs (`dialog()` / `widget::dialog`) | none; toasts only | grep `dialog` in `src/` found nothing |
| Config (cosmic-config id, `#[version]`) | id = APP_ID, `CONFIG_VERSION: u64 = 1`, derive `CosmicConfigEntry` with fields `app_theme`, `history`; no `#[version]` attribute, version passed to `Config::new` | `src/app/config.rs:10-20` |
| i18n (`fl!`, `i18n/` languages) | fluent via `i18n-embed` + `rust-embed`, own `fl!` macro wrapper; fallback `en`; 14 language dirs | `src/core/localization.rs:11-27`, `i18n.toml:1`, `i18n/` |
| Desktop entry keys beyond the basics | `Categories=COSMIC;Utility;`, `StartupNotify=true`, `MimeType=` (empty), `Exec=cosmic-ext-calculator %F` (takes `%F` though app takes no files); `Keywords=Folder;Manager;` (copy-paste error, unrelated to a calculator; re-read 2026-12-14 at `dad0432`, `res/app.desktop` still has `Keywords=Folder;Manager;`); no `X-` keys | `res/app.desktop:17-28` |
| Metainfo `<provides>` | `<id>com.system76.CosmicApplication</id>` and `<binary>cosmic-ext-calculator</binary>`; launchable desktop-id | `res/metainfo.xml:134-137`, `res/metainfo.xml:61` |
| Feature flags in Cargo.toml | `about`, `multi-window`, `single-instance`, `tokio`, `winit`, `wgpu`. No `a11y`, no `xdg-portal`, no `dbus-config`, no `desktop` | `Cargo.toml:19-32` |
| Hard-coded sizes vs `theme::spacing()` | 14 `spacing.space_*` uses (from `cosmic::theme::active().cosmic().spacing`, `src/app.rs:318`); literals: `.spacing(2)` (`src/app.rs:517`), `.spacing(4.0)` (`src/app.rs:295`), `.padding(0)` (`src/app.rs:158`); `button_font_size 20.0`/`input_font_size 32.0` (`src/app.rs:238-239`) | `src/app.rs` |

## Deviations and novel findings

- **Spacing source**: reads `cosmic::theme::active().cosmic().spacing` once per `view()` (`src/app.rs:318`) rather than `cosmic::theme::spacing()`. Same data, different accessor.
- **No settings UI for theme**: `AppTheme { Dark, Light, System }` exists with a `theme()` mapper (`src/app/config.rs:37-56`) and is applied at startup (`src/app/settings.rs:34`) and in `update_config` (`src/app.rs:818`), but grep finds no view that changes it; it is config-file-only.
- **Config subscription mismatch**: the first `config_subscription` is keyed on `APP_ID`/`CONFIG_VERSION` but maps updates with the type `Update<ThemeMode>` (`src/app.rs:780-785` (typed at `785`)), i.e. the wrong type parameter for an app config; only used to trigger `SystemThemeModeChange`. Looks like a copy-paste from the template, probably accidental. **Re-read 2026-12-14 at `dad0432`: confirmed**; the explicit annotation `update: Update<ThemeMode>` is at `src/app.rs:785`, same as the second subscription at `:800`.
- **Metainfo provides** lists `com.system76.CosmicApplication` as an `<id>` (`res/metainfo.xml:135`), which is the template's convention, not the app's own id.
- **Locale probe by shelling out**: `uses_decimal_comma` runs `locale -ck decimal_point` (`src/app/operations.rs:211-216`); not a libcosmic pattern.
- `version("0.2.1")` hard-coded in About (above).

## Not verified

Did not build or run. libcosmic API names were read from call sites only; I did not check them against the pinned libcosmic revision. The two copy-paste findings (config subscription type, `Keywords=Folder;Manager;`) and the `com.system76.CosmicApplication` provides were re-read 2026-12-14 and hold. Number of languages counted from directory listing, not completeness of translations.
