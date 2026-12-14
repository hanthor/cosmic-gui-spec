---
name: cosmic-applets
description: Build a COSMIC panel applet (libcosmic applet feature, popups via surface actions, desktop-entry keys the panel reads, env the panel provides). Use when creating or reviewing an applet, a panel button, or anything run by cosmic-panel.
---

# Panel applets

Verified: `libcosmic/examples/applet` and `src/applet/mod.rs` at `82eabc8`;
`audits/cosmic-applets.md` and `audits/cosmic-panel.md` (read those for line refs).
Official template: `pop-os/cosmic-applet-template` `58f506fd800724fd64e1056f36a745800a1a6d52`
(2026-08-13), read in full, not compiled (see "Template" below).

## Shape

An applet is a `cosmic::Application` run with `cosmic::applet::run::<App>(flags)`
(not `app::run`), feature `applet` (+ `applet-token` for activation tokens):
```toml
libcosmic = { git = "https://github.com/pop-os/libcosmic", default-features = false,
  features = ["applet", "applet-token", "tokio", "wayland", "winit", "multi-window"] }
```
(feature set copied from the cosmic-applets workspace `Cargo.toml`; the libcosmic
example uses only `["applet-token"]` with defaults off).

Required pieces (example `window.rs`):
- `type Executor = cosmic::SingleThreadExecutor;`
- `view()`: `self.core.applet.icon_button("name-symbolic").on_press_with_rectangle(..)`
  wrapped in `self.core.applet.applet_tooltip(btn, "text", self.popup.is_some(), |a| Message::Surface(a), None)`.
- `style()` returns `Some(cosmic::applet::style())`.
- `on_close_requested(id)` -> message that clears `self.popup`.
- `view_window(id)` renders popup content: `self.core.applet.popup_container(content)`.
- A `Message::Surface(cosmic::surface::Action<Message>)` variant, forwarded in `update`
  with `cosmic::task::message(cosmic::Action::Surface(a))`.

## Popups

Open: `Message::Surface(app_popup::<App>(|_| Default::default(), move |state| { let id = Id::unique(); state.popup = Some(id); let mut s = state.core.applet.get_popup_settings(state.core.main_window_id().unwrap(), id, None, None, None); s.positioner.anchor_rect = ...; s }, Some(Box::new(move |state| ... content ...))))`
(shape from the example; imports `cosmic::surface::action::{app_popup, destroy_popup}`).
Close: `destroy_popup(id)`. Anchor the popup to the button with the rectangle
from `on_press_with_rectangle` (example) or `rectangle_tracker` (time/audio applets).
Popup content rows: `cosmic::applet::{menu_button, padded_control, menu_control_padding}`
(`[space_xxs, space_m]`), dividers inside `padded_control`.

## Desktop entry

Keys seen in `cosmic-applet-time/data/com.system76.CosmicAppletTime.desktop`:
`NoDisplay=true`, `Categories=COSMIC;`, `Icon=<id>-symbolic`, `X-CosmicApplet=true`,
`X-CosmicShrinkable=true`, `X-HostWaylandDisplay=true`, `X-CosmicHoverPopup=Auto`.
What **cosmic-panel actually reads** (`applets.rs:74-92`): `X-HostWaylandDisplay`,
`X-OverflowMinSize`, `X-OverflowPriority`, `X-CosmicShrinkable`, `X-MinimizeApplet`,
`X-CosmicHoverPopup`, `X-NotificationsApplet`. The panel finds an applet by the
**desktop file stem** listed in its `plugins_*` config and runs its `Exec`.
`X-CosmicApplet` is not read by the panel. Its consumers (`cosmic-settings` `8ae4259`): the panel-applets
picker lists a desktop entry only if the key is present (`pages/desktop/panel/applets_inner.rs:571`, else "Not an applet"),
and the Startup Applications page hides entries that have it (`pages/applications/startup_apps.rs:525`).
Without it, users cannot add your applet from Settings: always set it. Only the key's presence is tested, not its value.
`X-CosmicHoverPopup` parses (case-insensitively) `left|right|top|bottom|center|start|end`; any other value,
including the template's `Auto`, falls back to the default `Auto` anchor (`cosmic-panel` `682cd41`,
`space/panel_space.rs:172-200`, `space/applets.rs:89`); presence alone enables popup-on-hover.
`X-CosmicShrinkable` must be exactly `true`; `X-OverflowPriority`, `X-OverflowMinSize` and `X-MinimizeApplet` are `u32`.

Icon: ship `<app-id>-symbolic.svg` (hicolor scalable) for the panel icon.

## Env the panel gives (libcosmic reads it; you rarely touch it)

`COSMIC_PANEL_NAME, _OUTPUT, _SPACING, _ANCHOR, _BACKGROUND, _PADDING_OVERLAP, _SIZE`,
`X_MINIMIZE_APPLET`, private `WAYLAND_SOCKET`. Therefore: always `applet::run`,
never open your own Wayland connection assumptions. Run outside the panel only for dev (see example `just run applet`).

## Template (`cosmic-applet-template`)

- Uses `cosmic::Application` with `type Executor = cosmic::executor::Default` (not the example's `SingleThreadExecutor`),
  `cosmic::applet::run::<AppModel>(())`, `style()` = `cosmic::applet::style()` (`src/app.rs`, `src/main.rs`).
- Panel button: `self.core.applet.icon_button("display-symbolic").on_press(Message::TogglePopup)`.
- Popup content: `widget::list_column()` with `widget::settings::item(fl!("example-row"), toggler)` wrapped by
  `self.core.applet.popup_container(..)`.
- Popup limits: `Limits::NONE.max_width(372.0).min_width(300.0).min_height(200.0).max_height(1080.0)`
  (`src/app.rs`, TogglePopup). The book's applet chapter shows 100..500 x 100..400 instead; the template is newer.
- Config: `cosmic_config::Config::new(APP_ID, Config::VERSION)` + `self.core().watch_config::<Config>(APP_ID)`;
  Cargo features `applet`, `applet-token`, `dbus-config`, `multi-window`.
- `resources/app.desktop`: `NoDisplay=true`, `Categories=COSMIC` (no `;`), `X-CosmicApplet=true`,
  `X-CosmicHoverPopup=Auto`, `Icon={{appid}}` (the cosmic-applets crates use `<id>-symbolic`); metainfo
  `provides` = `com.system76.CosmicApplet`, `display_length >= 360`. justfile installs metainfo to `share/appdata/`.
- Uses the older `get_popup`/`destroy_popup` commands, not the `Message::Surface` + `app_popup` shape of the libcosmic
  example; both are present at the pinned libcosmic (template compile status unverified).

## Distribution

Applets cannot go on Flathub; submit to `pop-os/cosmic-flatpak` (libcosmic README).
Flatpak applets get `--socket=inherit-wayland-socket` from the panel (audit).
Metainfo `<provides><id>com.system76.CosmicApplet</id></provides>`.

## Pitfalls (from audits)

- Do not hard-code popup paddings (`[8, 0]` appears in all three audited applets): use `menu_control_padding()`/spacing tokens.
- Skip `autosize_window` only when inside overflow popup (audio applet).
- Popup + `Application::view_window` must handle ids other than the popup (example returns "oops").
