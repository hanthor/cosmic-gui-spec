# Audit: COSMIC Applets (workspace; dispatch binary + time, power, audio)

> **App ID**: com.system76.CosmicAppletTime / ...Power / ...Audio (one per applet) · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-applets
> **Source commit**: `c5c3a7ed2cec86305a22fae02832de4b9994ae3d` (2026-12-12) · **Audited**: 2026-12-14
> **libcosmic dependency**: workspace git dep `https://github.com/pop-os/libcosmic`, `default-features = false`, features `applet applet-token dbus-config multi-window tokio wayland winit` (`Cargo.toml:47-55`); Cargo.lock pins `3479b2fdd44c91d573628afd28888beefbb62ddc` (`Cargo.lock:4015-4017`) · **UI files**: none

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

Citations into `libcosmic` below (`libcosmic/src/applet/mod.rs`) come from a separate local clone at commit `82eabc844907f90b8bceee50c3fa5210773d1e19`, which is NOT the rev these applets are locked to (`3479b2f...`); treat those as indicative only.

## Window architecture

Applets are `cosmic::Application`s launched with `cosmic::applet::run::<App>(())` (`cosmic-applet-time/src/lib.rs:15`, `cosmic-applet-power/src/lib.rs:39`, `cosmic-applet-audio/src/lib.rs:57`). `applet::run` forces the window to be an applet: no header bar, sharp corners, no min/max, `AppType::Applet` (`libcosmic/src/applet/mod.rs:586-611`). Hooks overridden by all three: `core`, `core_mut`, `init`, `update`, `view`, `view_window`, `subscription`, `style`, `on_close_requested`. Not used: `nav_model`, `header_*`, `context_drawer`, `dialog`, `footer`.

```
cosmic-applets binary (argv[0] dispatch)
└── <applet>::run() -> cosmic::applet::run::<App>(())
    ├── view():        panel button  (core.applet.icon_button(..) / button::custom + Button::AppletIcon)
    │                  wrapped in core.applet.autosize_window(..) or autosize::autosize(..)
    ├── update():      TogglePopup -> surface::action::app_popup(..) with core.applet.get_popup_settings(..)
    └── view_window(): core.applet.popup_container(content)   // content = menu_button / padded_control rows
```

## Key patterns (3-8)

### One multi-call binary, argv[0] dispatch, symlinks per applet
- **API**: `std::env::args().next()`, `match cmd`, justfile `ln -sf`
- **Where**: `cosmic-applets/src/main.rs:10-33`, `justfile:34-35`, `justfile:49`
- **Snippet** (`cosmic-applets/src/main.rs:10-19`):
```rust
    let Some(applet) = std::env::args().next() else {
        return Ok(());
    };

    let start = applet.rfind('/').map_or(0, |v| v + 1);
    let cmd = &applet.as_str()[start..];

    tracing::info!("Starting `{cmd}` with version {VERSION}");

    match cmd {
        "cosmic-app-list" => cosmic_app_list::run(),
```
- **Why it matters**: each applet crate is a lib exposing `pub fn run() -> cosmic::iced::Result` (e.g. `cosmic-applet-time/src/lib.rs:12`) AND has its own thin `src/main.rs`; the shipped binary is only `cosmic-applets`, with each `Exec=` name installed as a symlink (`_install_applet`: icons + desktop + `_link_applet`, `justfile:49`). Unknown names silently `Ok(())` (`main.rs:36`). Default workspace members are only `cosmic-applets` and `cosmic-panel-button` (`Cargo.toml:2`).

### Popup creation through the surface API (no manual window ids in the view)
- **API**: `cosmic::surface::action::app_popup`, `destroy_popup`, `core.applet.get_popup_settings(parent, id, size, w_pad, h_pad)`
- **Where**: `cosmic-applet-power/src/lib.rs:114-136`, `cosmic-applet-time/src/window.rs:519-555`, `cosmic-applet-audio/src/lib.rs:342-375`
- **Snippet** (`cosmic-applet-power/src/lib.rs:120-135`):
```rust
                    return cosmic::surface::surface_task(cosmic::surface::action::app_popup(
                        |_| Default::default(),
                        |app: &mut Power| {
                            let new_id = window::Id::unique();
                            app.popup.replace(new_id);

                            app.core.applet.get_popup_settings(
                                app.core.main_window_id().unwrap(),
                                new_id,
                                None,
                                None,
                                None,
                            )
                        },
                        None,
                    ));
```
- **Why**: toggling is `popup.take()` -> destroy else create (`power/src/lib.rs:115-117`). Time and audio additionally overwrite `positioner.anchor_rect` with the rectangle from `rectangle_tracker` so the popup anchors to the actual button (`time/src/window.rs:545-550`, `audio/src/lib.rs:369-375`); time also sets `popup_settings.positioner.size = None` (`window.rs:552`). `on_close_requested` maps compositor closes to a message (`power/src/lib.rs:108-110`, `time/src/window.rs:766-768`).

### Panel button: icon_button + autosize
- **API**: `core.applet.icon_button(name)`, `core.applet.autosize_window`, `Button::AppletIcon`, `core.applet.suggested_padding(true)`
- **Where**: `cosmic-applet-power/src/lib.rs:203-213`, `cosmic-applet-time/src/window.rs:681-709`
- **Snippet** (`power/src/lib.rs:204-212`):
```rust
        self.core
            .applet
            .autosize_window(
                self.core
                    .applet
                    .icon_button(&self.icon_name)
                    .on_press(Message::TogglePopup),
            )
            .into()
```
- **Why**: power is the minimal applet (icon only). Time builds a text button, branches on `core.applet.anchor` (`PanelAnchor::Top|Bottom` = horizontal, `window.rs:682-686`) for padding, and uses `.class(cosmic::theme::Button::AppletIcon)` (`window.rs:697`). Audio skips `autosize_window` when `suggested_bounds` is set, i.e. when inside the overflow popup (`audio/src/lib.rs:740-746`).

### Popup content: popup_container + menu_button + padded_control
- **API**: `core.applet.popup_container`, `cosmic::applet::{menu_button, padded_control, menu_control_padding}`
- **Where**: `cosmic-applet-power/src/lib.rs:268-278`, `cosmic-applet-audio/src/lib.rs:938-953`, `cosmic-applet-time/src/window.rs:753-763`
- **Snippet** (`power/src/lib.rs:269-278`):
```rust
            let content = column![
                settings,
                padded_control(divider::horizontal::default()).padding([space_xxs, space_s]),
                session,
                padded_control(divider::horizontal::default()).padding([space_xxs, space_s]),
                power
            ]
            .align_x(Alignment::Start)
            .padding([8, 0]);

            self.core.applet.popup_container(content).into()
```
- **Why**: libcosmic defines `menu_button` = `button::custom(..).class(Button::AppletMenu).padding(menu_control_padding()).width(Fill)`, `padded_control` = `container(..).padding(menu_control_padding()).width(Fill)`, and `menu_control_padding()` = `[space_xxs, space_m]` (`libcosmic/src/applet/mod.rs:655-675`). Dividers are always wrapped as `padded_control(divider::horizontal::default()).padding([space_xxs, space_s])` (time `window.rs:754`, audio `lib.rs:822,926,939,947`). `popup_container` aligns by panel anchor and draws the rounded, bordered background (`libcosmic/src/applet/mod.rs:352-375`). Audio shows richer controls inside: `slider` rows, `toggler` in `padded_control` (`audio/src/lib.rs:940-945`), MPRIS buttons built from `core.applet.icon_button(..)`. Settings links go through the activation-token subscription: `activation_token_subscription` + `TokenRequest { app_id, exec }` (`power/src/lib.rs:142-145`, `time/src/window.rs:613-615`) so the launched `cosmic-settings` gets `XDG_ACTIVATION_TOKEN`.

### Applet style and config watching
- **API**: `fn style() -> Some(cosmic::applet::style())`, `core.watch_config::<T>(APP_ID)`, `#[version = 1]`
- **Where**: `power/src/lib.rs:289-291`, `time/src/window.rs:359-361`, `time/src/window.rs:508-513`; configs `cosmic-applets-config/src/time.rs:6-8`, `cosmic-applet-audio/src/config.rs:23-25`
- **Why**: `style()` returns a fully transparent background with theme text/icon colors (`libcosmic/src/applet/mod.rs:646-652`), which is required so the layer-shell surface has no window background. Config id equals APP_ID (`self.core.watch_config(Self::APP_ID)`); structs derive `CosmicConfigEntry` with `#[version = 1]`. Audio also reads a *different app's* config id `com.system76.CosmicAudio` (`audio/src/config.rs:8-12`). Power has no config.

### Applet desktop entries
- **API**: `.desktop` keys read by the panel (not by libcosmic: grep for `X-Cosmic` in libcosmic `src/` returns nothing)
- **Where**: `cosmic-applet-power/data/com.system76.CosmicAppletPower.desktop:11-15`, `cosmic-applet-time/data/com.system76.CosmicAppletTime.desktop:10-14`, `cosmic-applet-audio/data/com.system76.CosmicAppletAudio.desktop:11-15`
- **Snippet** (power):
```ini
Icon=com.system76.CosmicAppletPower-symbolic
StartupNotify=true
NoDisplay=true
X-CosmicApplet=true
X-CosmicShrinkable=true
X-CosmicHoverPopup=Auto
X-OverflowPriority=10
```
- **Why**: `X-CosmicApplet=true` is present on all three but is NOT read by cosmic-panel (see `audits/cosmic-panel.md`); `X-CosmicShrinkable`, `X-CosmicHoverPopup` (values seen: `Auto` for time and power, `End` for audio), `X-OverflowPriority=10` (audio, power; time has a comment "No shrink priority, as this applet is always visible when configured") are panel behavior hints. Time alone has `X-HostWaylandDisplay=true` (`time ...desktop:13`). Icon name is the app id plus `-symbolic`, installed from `<applet>/data/icons/scalable/apps/<id>-symbolic.svg` (e.g. `cosmic-applet-power/data/icons/scalable/apps/com.system76.CosmicAppletPower-symbolic.svg`, 16x16 viewBox).

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | `com.system76.CosmicAppletTime`, `...Power`, `...Audio` | `time/src/window.rs:321`, `power/src/lib.rs:86`, `audio/src/lib.rs:269` |
| Min / default window size | none; panel assigns size (`suggested_size`) | `time/src/window.rs:250-251` |
| Nav bar / tabs / none | none | - |
| Context drawer pages | none | - |
| Dialogs | none (power delegates to `cosmic-osd` process: `Command::new("cosmic-osd").arg("log-out")`) | `power/src/lib.rs:151` |
| Config (cosmic-config id, `#[version]`) | time: `TimeAppletConfig` `#[version = 1]` id APP_ID; audio: `AudioAppletConfig` `#[version = 1]`; power: none | `cosmic-applets-config/src/time.rs:6-8`, `audio/src/config.rs:23-25` |
| i18n | per-applet `i18n.toml`, `fl!`, per-applet `i18n/` dirs (time has about 75 language dirs, not counted exactly) and a top-level `i18n/` (78 entries) used by xdgen for desktop-entry Name/Comment/Keywords | `cosmic-applet-time/i18n.toml:1-4`, `cosmic-applets/build.rs:5,119-125` |
| Desktop entry keys beyond the basics | `X-CosmicApplet`, `X-CosmicShrinkable`, `X-CosmicHoverPopup`, `X-OverflowPriority`, `X-HostWaylandDisplay`, `NoDisplay=true`; desktop files are templates expanded by xdgen into `target/xdgen/<id>.desktop` | `cosmic-applets/build.rs:119-130`, `justfile:49` |
| Metainfo `<provides>` | ONE metainfo for the whole workspace: `<id>com.system76.CosmicApplet</id>` + 15 `<binary>` entries + mimetypes | `data/com.system76.CosmicApplets.metainfo.xml:72-94` |
| Feature flags in Cargo.toml | libcosmic `default-features=false` + `applet applet-token dbus-config multi-window tokio wayland winit` (no `wgpu`, no `xdg-portal`, no `a11y`); `panic = "abort"`, thin LTO | `Cargo.toml:47-55,67-70` |
| Hard-coded sizes vs `theme::spacing()` | each `view_window` destructures `theme::active().cosmic().spacing` (time `window.rs:712-714`, power `lib.rs:216-221`, audio `lib.rs:751-753`) but also mixes literals: `.padding([8, 0])` (time 758, power 276, audio 951), `.spacing(8)` (time 741), `.padding([12, 20])` (time 752), `.padding(8)` month buttons (time 735,738), `Length::Fixed(76.0)` (power 302) | see left |

## Deviations and novel findings

- **Spacing accessor**: applets use `theme::active().cosmic().spacing` (not `cosmic::theme::spacing()`), with literal paddings alongside. The popup list padding `[8, 0]` is hard-coded in all three.
- **Executor**: all three set `type Executor = cosmic::SingleThreadExecutor` (`time/src/window.rs:318`, `power/src/lib.rs:83`, `audio/src/lib.rs:267`).
- **Metainfo drift (likely stale)**: launchables in the metainfo (`CosmicAppletAppList.desktop`, `CosmicAppletAppButton.desktop`, `CosmicApplet.desktop`, `data/...metainfo.xml:50,64,67`) do not match the installed desktop ids in `justfile:66` (`com.system76.CosmicAppList`, `com.system76.CosmicPanelAppButton`...). And `<binary>cosmic-applet-cosmic-panel-button</binary>` (`metainfo.xml:82`) does not match the dispatch name `cosmic-panel-button` (`main.rs:35`).
- **View for unknown window ids**: power returns empty `widget::text("")` instead of panicking, with a commented-out panic (`power/src/lib.rs:279-281`).
- **Panel-injected environment** is read by libcosmic, not by the applet: `COSMIC_PANEL_SIZE`, `COSMIC_PANEL_ANCHOR`, `COSMIC_PANEL_SPACING`, `COSMIC_PANEL_BACKGROUND`, `COSMIC_PANEL_OUTPUT`, `COSMIC_PANEL_NAME`, `COSMIC_PANEL_PADDING_OVERLAP` (`libcosmic/src/applet/mod.rs:91-111`) and `X_PRIVILEGED_WAYLAND_SOCKET` (`mod.rs:587`). Applet authors normally never touch them; use `core.applet.*`.
- **Applet authoring must-knows**: use `applet::run` not `app::run`; keep `style()` override; wrap panel button in `autosize_window`; create popups only through `app_popup`/`get_popup_settings`; `view_window` must handle ids other than the popup.

## Not verified

Did not build or run. Did not audit the other 13 applets or `cosmic-panel-button`. Parsing of the `X-*` keys is now read (cosmic-panel `682cd41` `space/applets.rs:74-92`: `X-OverflowPriority` is a `u32`, `X-CosmicShrinkable` must equal `true`, `X-CosmicHoverPopup` takes `left|right|top|bottom|center|start|end`, other values such as `Auto` mean the default anchor); how overflow priority orders applets in `space/layout.rs` was not traced. a11y behavior was not checked. libcosmic line numbers are from a different commit than the lockfile pin.
