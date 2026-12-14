# Audit: COSMIC Launcher

> **App ID**: com.system76.CosmicLauncher · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-launcher
> **Source commit**: `778f8945de7ed348c27f46ce640a3ecb28de993a` (2026-12-09) · **Audited**: 2026-12-14
> **libcosmic dependency**: git `https://github.com/pop-os/libcosmic/`, no ref in `Cargo.toml:31`; Cargo.lock pins `3479b2fdd44c91d573628afd28888beefbb62ddc` (`Cargo.lock:3364-3366`) · **UI files**: none (UI is Rust `view_window()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

The launcher is the reference for a **layer-shell, window-less COSMIC app**: it is a `cosmic::Application` with no main window whose only surfaces are a wlr layer surface (the search box) and an xdg popup (the context menu). It is a frontend for `pop-launcher` (`README.md:3`; deps `Cargo.toml:49-50`).

## Window architecture

Hooks overridden in `impl Application` (`src/app.rs:368`): `init`, `core`, `core_mut`, `update`, `dbus_activation`, `view` (unreachable), `view_window`, `subscription`. NOT overridden: `nav_model`, `header_*`, `context_drawer`, `dialog`, `footer`, `on_escape` (grep for `nav_model|header_|context_drawer|dialog` in `src/app.rs` finds nothing).

```
Application (APP_ID com.system76.CosmicLauncher, Settings.no_main_window(true), run_single_instance)
├── init(): creates a 200x200 "dummy" Bottom layer surface (namespace cosmic_launcher_dummy) to receive overlap-notify events
├── show(): app_layer_shell -> Layer surface, anchor TOP, KeyboardInteractivity::Exclusive, namespace "launcher", max_width 600
├── view_window(window_id): search_input + custom column of result buttons, wrapped in autosize
├── view_window(MENU_ID): xdg popup (right-click menu), grab: true
└── view(): unreachable!("No main window")
```

## Key patterns (3-8)

### Window-less app + single instance
- **API**: `cosmic::app::run_single_instance`, `Settings::no_main_window(true)`, `.exit_on_close(false)`
- **Where**: `src/app.rs:111-124`, `src/app.rs:925-928`
- **Snippet**:
```rust
    cosmic::app::run_single_instance::<CosmicLauncher>(
        Settings::default()
            .antialiasing(true)
            .client_decorations(true)
            .debug(false)
            .default_text_size(16.0)
            .scale_factor(1.0)
            .no_main_window(true)
            .exit_on_close(false),
        args,
    )
```
- **Why it matters / when to copy it**: shell-like apps never show a toplevel; `view()` is `unreachable!("No main window")` (`src/app.rs:926`) and all UI is in `view_window(id)`. Needs `single-instance` + `multi-window` features (`Cargo.toml:36,39`).

### Layer surface shown/hidden on demand via dbus activation
- **API**: `cosmic::surface::action::app_layer_shell`, `LiveSettings`, `SctkLayerSurfaceSettings`, `destroy_layer_surface`
- **Where**: `src/app.rs:249-271` (show), `src/app.rs:273-295` (hide), `src/app.rs:848-860` (`dbus_activation`)
- **Snippet** (`src/app.rs:257-267`):
```rust
            move |app: &mut CosmicLauncher| SctkLayerSurfaceSettings {
                id: app.window_id,
                keyboard_interactivity: KeyboardInteractivity::Exclusive,
                anchor: Anchor::TOP,
                margin: app.layer_margin(),
                namespace: "launcher".into(),
                size: None,
                size_limits: Limits::NONE.min_width(1.0).min_height(1.0).max_width(600.0),
                exclusive_zone: -1,
                ..Default::default()
            },
```
- **Why it matters**: `Details::Activate` toggles visibility (`src/app.rs:852-856`); a state machine `SurfaceState {Visible, Hidden, WaitingToBeShown}` (`src/app.rs:142-146`) gates showing until launcher results arrive. The surface is destroyed (not hidden) on `hide()` (`src/app.rs:286`). A 100 ms debounce `last_hide` avoids reopening when the panel button click causes an unfocus (`src/app.rs:857-858`).

### Dummy layer surface for overlap-notify
- **API**: `simple_layer_shell`, `overlap_notify`, `Anchor::TOP`, `IcedMargin`
- **Where**: `src/app.rs:215-247`, `src/app.rs:311-362`
- **Why**: a 1-layer `Layer::Bottom`, `input_zone: Some(Vec::new())` (no input) surface is created at startup (`src/app.rs:229-232`) and the app listens to `OverlapNotify` events (`src/app.rs:1247-1249`) to push the launcher below panels (`top: self.margin as i32 + 16`, `src/app.rs:358`). Also toggles compositor blur via `BlurSurface` when `frosted_system_interface` is set (`src/app.rs:327`). Niche, but the only in-tree example of overlap-notify use.

### Popup (context menu) from a layer surface
- **API**: `commands::popup::get_popup`, `SctkPopupSettings`, `SctkPositioner`, `destroy_popup`
- **Where**: `src/app.rs:546-566`
- **Snippet**:
```rust
                        return commands::popup::get_popup(SctkPopupSettings {
                                    parent: self.window_id,
                                    id: *MENU_ID,
                                    positioner: SctkPositioner {
                                        size: None,
                                        size_limits: Limits::NONE.min_width(1.0).min_height(1.0).max_width(300.0).max_height(800.0),
                                        anchor_rect: rect,
                                        ...
                                    grab: true,
```
- **Why**: raw sctk popup settings (not the applet-helper API); anchor rect is a 1x1 rect at the cursor position (`src/app.rs:540-546`). `view_window(MENU_ID)` renders it (`src/app.rs:1195`).

### Menu rows reuse Button::AppletMenu
- **API**: `button::custom(..).class(Button::AppletMenu)`, `cosmic.space_xxs()`, `cosmic.space_m()`
- **Where**: `src/app.rs:126-139`
- **Snippet**:
```rust
pub fn menu_button<'a, Message: Clone + 'a>(
    content: impl Into<Element<'a, Message>>,
) -> cosmic::widget::Button<'a, Message> {
    button::custom(content)
        .class(Button::AppletMenu)
        .padding(menu_control_padding())
        .width(Length::Fill)
}
```
- **Why**: the launcher hand-rolls `menu_button` / `menu_control_padding` (`[space_xxs, space_m]`) rather than calling `cosmic::applet::menu_button`; copy this when building popup menus outside the applet module.

### Keyboard handling via raw subscription
- **API**: `listen_raw`, `keyboard_nav::Action`
- **Where**: `src/app.rs:1239-1308`, `src/app.rs:756-759`
- **Why**: Escape -> `Message::Hide` (`src/app.rs:1288`); Ctrl+n/j, Ctrl+p/k navigate; Ctrl+1..9 activate item n (`src/app.rs:1275-1281`); Alt/Super/Control release ends alt-tab mode (`src/app.rs:1253-1256`). `core.set_keyboard_nav(false)` disables libcosmic's own nav (`src/app.rs:396`) and `core.set_app_type(AppType::System)` marks it a system surface (`src/app.rs:394`).

### Result list is a custom column
- **Where**: `src/components/list.rs:13`, used in `view_window`; search box is `text_input::search_input(fl!("type-to-search"), ..)` (`src/app.rs:932`) with custom `TextInput::Custom` styles forcing the focused look in every state (`src/app.rs:933-939`); the window is wrapped in `autosize::autosize(.., AUTOSIZE_ID)` (`src/app.rs:1181-1193`, needs `autosize` feature `Cargo.toml:32`).

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | `com.system76.CosmicLauncher` | `src/app.rs:372` (overridable at build via `APP_ID` env, `build.rs:6`) |
| Min / default window size | no toplevel; layer surface width fixed 600 (`.width(600.)`, `src/app.rs:944`), max_width 600 | `src/app.rs:264` |
| Nav bar / tabs / none | none | - |
| Context drawer pages | none | - |
| Dialogs | none | - |
| Config (cosmic-config id, `#[version]`) | none for the app; `src/config.rs` only holds `VERSION` and `profile()`. `dbus-config` feature enabled | `src/config.rs:1-8`, `Cargo.toml:33` |
| i18n (`fl!`, `i18n/` languages) | fluent, own `fl!` macro in `src/localize.rs:26-30`; only one `fl!` call in app.rs (`type-to-search`); 78 entries in `i18n/`; `xdgen` build step expands `xdg-name/comment/keywords` into desktop + metainfo | `src/app.rs:932`, `build.rs:7-23`, `i18n/en/*.ftl` |
| Desktop entry keys beyond the basics | `NoDisplay=true`, `X-HostWaylandDisplay=true`, `Categories=COSMIC;`, `StartupNotify=true` | `data/com.system76.CosmicLauncher.desktop` (keys listed from `cat`, lines 1-12) |
| Metainfo `<provides>` | `<id>com.system76.CosmicApplication</id>` + `<binaries><binary>cosmic-launcher</binary></binaries>` (as shipped; `appstreamcli` wants `<binary>` directly under `<provides>`) | `data/com.system76.CosmicLauncher.metainfo.xml:30-35` |
| Feature flags in Cargo.toml | libcosmic: `autosize dbus-config desktop winit multi-window wayland tokio single-instance xdg-portal`; separate dep `cosmic-launch` (`systemd`, `tokio`); own features `wgpu` (default), `console` | `Cargo.toml:9-12,20-23,31-41` |
| Hard-coded sizes vs `theme::spacing()` | 0 uses of `theme::spacing()`/`spacing.space_*`; 2 uses of method form `cosmic.space_xxs()/space_m()` (`src/app.rs:138`); hard-coded: `.spacing(8)` (1058), `.padding([8, 24])` (1063), `.spacing(16)` x2 (1135, 1143), `.padding([24, 32])` (1178), `.padding([8, 0])` (1207), margin `+ 16` (358) | `src/app.rs` |

## Deviations and novel findings

- **No theme spacing tokens** for layout: almost all gaps are literals (see vitals). Launcher is a shell component, not a good model for spacing discipline.
- **Cargo.toml has a second libcosmic-family git dep** `cosmic-launch` pointing at the libcosmic repo (`Cargo.toml:20-23`) used for GPU enumeration (`cosmic_launch::gpu::enumerate`, `src/app.rs:384`) and launching with `ActivationToken` env vars `XDG_ACTIVATION_TOKEN` / `DESKTOP_STARTUP_ID` (`src/app.rs:770-771`).
- **`init` blocks** with `futures::executor::block_on` for dbus + GPU enumeration (`src/app.rs:375-392`). Deliberate for shared zbus connections (`SHARED_ZBUS_SESSION`).
- Metainfo `<provides>` lists `com.system76.CosmicApplication` as in all COSMIC apps.
- No hand-written a11y, no settings UI, no persisted config.

## Not verified

Did not build or run. Line numbers for `desktop` file taken from `cat` output (file is 12 lines). I did not read `src/subscriptions/launcher.rs` (pop-launcher IPC) beyond the file list.
