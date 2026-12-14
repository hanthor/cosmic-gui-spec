# Audit: COSMIC App Library (cosmic-applibrary)

> **App ID**: com.system76.CosmicAppLibrary · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-applibrary
> **Source commit**: `dec4bd678f8cd2c2eb7458c0ae07d876d9fabedf` (2026-12-09) · **Audited**: 2026-12-14
> **libcosmic dependency**: git `https://github.com/pop-os/libcosmic` with no ref (`Cargo.toml:21`); Cargo.lock pins `3479b2fdd44c91d573628afd28888beefbb62ddc` (`Cargo.lock:3090-3092`) · **UI files**: none (UI is Rust `view_window()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

Like the launcher, this is a **window-less layer-shell app**: a full-screen overlay (the "Applications" grid with user-defined groups). Crate name is `cosmic-app-library` (`Cargo.toml:2`); binary in metainfo is `cosmic-app-library` (`data/com.system76.CosmicAppLibrary.metainfo.xml:37`).

## Window architecture

Hooks overridden in `impl cosmic::Application` (`src/app.rs:691`): `core`, `core_mut`, `update`, `dbus_activation`, `view` (`unimplemented!()`), `view_window`, `subscription`, `init`. NOT overridden: `nav_model`, `header_*`, `context_drawer`, `footer`, `dialog` (grep finds no such `fn`); `on_escape` is called as `self.on_escape()` (`src/app.rs:762`) but no definition exists in this crate, so it is the libcosmic `Application` default (unverified what it does).

```
Application (APP_ID com.system76.CosmicAppLibrary, Settings.no_main_window(true))
├── init(): core.set_keyboard_nav(false); core.set_app_type(AppType::System); dummy Bottom layer surface
├── activate(): app_layer_shell, SurfaceId::RESERVED, Anchor::all(), Exclusive keyboard, namespace "app-library"
├── view_window(RESERVED): search + group bar (reorderable_flex_row) + app grid (hand-built rows of ApplicationButton)
├── view_window(MENU_ID): per-app context menu, an xdg popup (simple_popup)
└── view_window(NEW_GROUP_WINDOW_ID / DELETE_GROUP_WINDOW_ID): dialogs as separate layer surfaces (namespace "dialog")
```

## Key patterns (3-8)

### Fullscreen overlay via layer shell, standalone fallback
- **API**: `cosmic::surface::action::app_layer_shell`, `SctkLayerSurfaceSettings`, `cosmic::app::run` vs `run_single_instance`
- **Where**: `src/app.rs:177-193`, `src/app.rs:373-392`
- **Snippet** (`src/app.rs:380-390`):
```rust
                move |_: &mut CosmicAppLibrary| SctkLayerSurfaceSettings {
                    id: SurfaceId::RESERVED,
                    keyboard_interactivity: KeyboardInteractivity::Exclusive,
                    anchor: Anchor::all(),
                    namespace: "app-library".into(),
                    size: Some((None, None)),
                    exclusive_zone: -1,
                    ..Default::default()
                },
```
- **Why it matters**: `Anchor::all()` + `size (None, None)` = fullscreen. `run()` uses `run_single_instance` unless the `Run` subcommand is given, in which case plain `run` (`src/app.rs:187-192`). Padding around panels comes from overlap-notify (`layer_padding`, `src/app.rs:448`; `handle_overlap`, `src/app.rs:395`), same dummy-surface trick as the launcher (`src/app.rs:328-346`).

### Dialogs are `widget::dialog::dialog()` inside their own layer surface
- **API**: `widget::dialog::dialog()`, `.title`, `.control`, `.primary_action`, `.secondary_action`, `autosize`, `get_layer_surface`
- **Where**: `src/app.rs:1492-1518` (create-group), `src/app.rs:1521-1541` (delete-group), surface creation `src/app.rs:1053-1060`, `src/app.rs:1089-1096`
- **Snippet** (`src/app.rs:1492-1498`):
```rust
            let dialog = widget::dialog::dialog()
                .title(CREATE_NEW.as_str())
                .control(
                    text_input("", group_name)
                        .label(&*NEW_GROUP_PLACEHOLDER)
                        .on_input(Message::NewGroup)
                        .on_submit(|_| Message::SubmitNewGroup)
```
- **Why**: because there is no toplevel, `Application::dialog()` cannot be used; each dialog is a `Anchor::empty()` layer surface with `namespace: "dialog"` (`src/app.rs:1056-1057`) wrapped in `autosize(dialog, ..AUTOSIZE_ID)` (`src/app.rs:1518`). The text input is hard-coded `.width(Length::Fixed(432.0))`, `.size(14)` (`src/app.rs:1499-1500`); buttons are `.width(142)` (`src/app.rs:1508`).

### Context menu as popup from a layer surface
- **API**: `simple_popup`, `SctkPopupSettings`, `SctkPositioner`, `destroy_popup`
- **Where**: `src/app.rs:1126-1157`, `menu_button` helper `src/app.rs:538-551`
- **Why**: `grab: false`, `close_with_children: true` (`src/app.rs:1147-1149`); anchor rect is the clicked button's rect minus scroll offset (`src/app.rs:1135-1136`). A mouse-press on the root surface closes the menu (`src/app.rs:1857-1859`). Same hand-rolled `menu_button` / `menu_control_padding` (`[space_xxs, space_m]`, `src/app.rs:550`) as the launcher, using `Button::AppletMenu`.

### Group persistence with cosmic-config
- **API**: `#[derive(CosmicConfigEntry)]`, `cosmic_config::Config::new(APP_ID, version)`, `write_entry`
- **Where**: `src/app_group.rs:168-180`, load at `src/app.rs:1952-1961`, saves e.g. `src/app.rs:1042`
- **Snippet**:
```rust
#[derive(Debug, Clone, Serialize, Deserialize, CosmicConfigEntry)]
pub struct AppLibraryConfig {
    pub(crate) groups: Vec<AppGroup>,
}

impl AppLibraryConfig {
    pub fn version() -> u64 {
        1
    }
```
- **Why**: config id = APP_ID, version 1 via a `version()` fn (no `#[version = N]` attribute). It also *watches another app's config*: `self.core.watch_config::<AppListConfig>(cosmic_app_list_config::APP_ID)` (`src/app.rs:1917-1921`) and writes pinned favorites to the applet's config (`src/app.rs:1269-1271`); dep `cosmic-app-list-config` comes from the `cosmic-applets` repo (`Cargo.toml:51`).

### Group bar uses reorderable_flex_row + drag-and-drop
- **API**: `widget::reorderable_flex_row`, `dnd_destination_for_data`, `ApplicationButton` (custom widget `src/widgets/application.rs:29`)
- **Where**: `src/app.rs:1779`, `src/app.rs:1703`, `src/app.rs:1748`
- **Why**: shows libcosmic's DnD (`end_dnd` import `src/app.rs:69`) with a custom draggable app button; there is no grid widget (`// TODO grid widget in libcosmic`, `src/app.rs:1624`).

### Esc and keyboard navigation
- **Where**: `src/app.rs:1852-1856` (Escape KeyReleased -> `Message::Hide`), `src/app.rs:1916` (`keyboard_nav::subscription()`), `src/app.rs:1949` (`core.set_keyboard_nav(false)`).
- **Why**: app disables libcosmic's built-in keyboard nav and feeds its own `keyboard_nav::Action` values from `listen_with` (`src/app.rs:1875-1904`), then handles `FocusNext/Previous/Escape/Search` (`src/app.rs:746-763`).

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | `com.system76.CosmicAppLibrary` (also `src/config.rs:1`) | `src/app.rs:695` |
| Min / default window size | no toplevel; fullscreen layer surface; inner `max_height(444.0)` on the grid | `src/app.rs:380-390`, `src/app.rs:1689` |
| Nav bar / tabs / none | none (group bar of buttons) | `src/app.rs:1779` |
| Context drawer pages | none | - |
| Dialogs | custom layer-surface dialogs (create/delete group) using `widget::dialog::dialog()` | `src/app.rs:1492,1521` |
| Config (cosmic-config id, `#[version]`) | `AppLibraryConfig`, id APP_ID, `version()` returns 1 | `src/app_group.rs:168-180` |
| i18n (`fl!`, `i18n/` languages) | fluent, `fl!` 22 lines in app.rs, 4 in app_group.rs; 78 entries in `i18n/`; `xdgen` build expands desktop/metainfo | `src/localize.rs`, `build.rs:3-7` |
| Desktop entry keys beyond the basics | `NoDisplay=true`, `Categories=COSMIC;`, `StartupNotify=true`; no `X-` keys | `data/com.system76.CosmicAppLibrary.desktop` (12 lines) |
| Metainfo `<provides>` | `<id>com.system76.CosmicApplication</id>` + binary `cosmic-app-library` | `data/com.system76.CosmicAppLibrary.metainfo.xml:34-39` |
| Feature flags in Cargo.toml | libcosmic: `dbus-config desktop winit wayland tokio single-instance xdg-portal`; `cosmic-launch` (`systemd`,`tokio`); own `wgpu` default. No `multi-window`, no `autosize` feature (but the `autosize` widget is used - unverified how it's gated), no `a11y` | `Cargo.toml:9-12,21-30` |
| Hard-coded sizes vs `theme::spacing()` | destructures `theme::spacing()` once (`space_none, space_xxs, space_xs, space_s, space_l, space_xxl`, `src/app.rs:1374-1382`); about 21 lines mix tokens and literals; literals include `.padding(1)` (1477), `[4, space_xxl, space_xxs, space_xxl]` (1683), `(16.0, .., 96.0)`/`(32.0, .., 128.0)` icon/group sizes under an explicit `// TODO use the spacing variables from the theme` (1691-1695), `Fixed(432.0)` (1499,1516), `.width(142)` (1508) | `src/app.rs` |

## Deviations and novel findings

- **Best spacing discipline of the three shell apps**: uses `theme::spacing()` destructuring (the idiom the spec wants), still with TODO-marked hard-coded group sizes (`src/app.rs:1691`).
- **`VERSION` is a hard-coded `"0.1.0"`** (`src/config.rs:2`) although the crate is 1.12.0 (`Cargo.toml:3`).
- **`view()` is `unimplemented!()`** (`src/app.rs:1366-1368`) rather than `unreachable!` in launcher.
- Dialog strings are static `LazyLock` values (`CREATE_NEW.as_str()`, `SAVE.as_str()`) built once from `fl!` (`src/app.rs:112-116`, used at `src/app.rs:1493,1504`).
- No settings page, no header bar, no a11y work found.

## Not verified

Did not build or run. Did not read `src/widgets/application.rs` in depth or `src/subscriptions/desktop_files.rs`. Whether the `autosize` feature is needed is unverified. `desktop` file keys read via `cat`, not line-cited individually.
