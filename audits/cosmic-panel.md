# Audit: COSMIC Panel (cosmic-panel)

> **App ID**: com.system76.CosmicPanel (config namespace, not an app id) · **Language**: Rust (smithay + sctk, NOT libcosmic Application) · **Source**: https://github.com/pop-os/cosmic-panel
> **Source commit**: `682cd41ba7f586659356de61cd608641a9892e98` (2026-12-10) · **Audited**: 2026-12-14
> **libcosmic dependency**: not an `Application`; no `libcosmic` in the workspace `Cargo.toml`. It depends on `cosmic-config` through `cosmic-panel-config` (`cosmic-panel-config/src/container_config.rs:2-3`) · **UI files**: none

This is a *pattern-harvest* audit, but the panel is **not** a libcosmic app, so this document records only what it does for app/applet authors. Every claim carries a `path:line` reference **at the commit above**. Line numbers drift: re-grep the quoted symbol if the line no longer matches.

The workspace has three crates: `cosmic-panel-bin` (binary named `cosmic-panel`, `cosmic-panel-bin/Cargo.toml:7-8`), `cosmic-panel-config`, `xdg-shell-wrapper-config` (`Cargo.toml:2-4`). The in-repo README is 23 lines and WIP (`README.md:1`); there is no `docs/` directory.

## Window architecture

Not applicable (no `cosmic::Application`). The panel is a Wayland client (wlr layer-shell surface per panel/output) that is also a Wayland *server* to its applets (`cosmic-panel-bin/src/xdg_shell_wrapper/{client,server}/`), and it implements the `cosmic_panel_applet_manager_v1` protocol from `cosmic-protocols` (`cosmic-panel-bin/src/xdg_shell_wrapper/server/handlers/panel_applet.rs:4-7`). It does its own rendering for the panel background and the overflow popup (`cosmic-panel-bin/src/iced/`).

## Key patterns (what app/applet authors need)

### Config schema: a list of profiles, each a cosmic-config entry
- **API**: cosmic-config ids `com.system76.CosmicPanel` (container) and `com.system76.CosmicPanel.<name>` (per panel), both version 1
- **Where**: `cosmic-panel-config/src/container_config.rs:42-43`, `container_config.rs:60-77`, `cosmic-panel-config/src/panel_config.rs:410-412`
- **Snippet** (`container_config.rs:8-12` and `42-43`):
```rust
#[derive(Default, Debug, Deserialize, Serialize, Clone, PartialEq, CosmicConfigEntry)]
#[version = 1]
#[serde(deny_unknown_fields)]
pub struct CosmicPanelContainerConfigEntry {
    pub entries: Vec<String>,
}
...
pub const NAME: &str = "com.system76.CosmicPanel";
pub const VERSION: u64 = 1;
```
- **Why it matters**: the key `entries` lists profile names; each name is loaded as `Config::new("com.system76.CosmicPanel.<name>", 1)` (or `Config::system` for the system default) (`container_config.rs:73-77`). README confirms: "The `com.system76.CosmicPanel` directory contains a key called entries" (`README.md:11`). `CosmicPanelConfig` has `deny_unknown_fields` (`panel_config.rs:412`), so a stray key breaks parsing. Fields include `name`, `anchor`, `layer`, `size`, `output`, `background`, `plugins_wings: Option<(Vec<String>, Vec<String>)>`, `plugins_center: Option<Vec<String>>`, `spacing`, `autohide`, `opacity`, `padding_overlap` (`panel_config.rs:413-467`). `plugins_left/center/right()` return the applet-name lists (`panel_config.rs:670-680`). The `data/default_schema` files mentioned by the README (`README.md:10`) are not in this checkout (only `Cargo.toml` and sources are present), so default contents are unverified.

### Applets are located by desktop-entry file stem, then spawned from Exec
- **API**: entries in `plugins_*` are matched to `<name>.desktop` by file stem across `freedesktop_desktop_entry::default_paths()`
- **Where**: `cosmic-panel-bin/src/space/applets.rs:52-70`, spawn `applets.rs:372-500`
- **Snippet** (`applets.rs:56-62`):
```rust
        for path in Iter::new(freedesktop_desktop_entry::default_paths()) {
            if path.file_stem() != Some(stem.as_os_str()) {
                continue;
            }

            let Ok(bytes) = fs::read_to_string(&path) else {
                continue;
            };
```
- **Why it matters**: the config value for an applet is its desktop id (e.g. `com.system76.CosmicAppletTime`), the entry must have an `Exec` (`applets.rs:67-69`), and the panel runs it via `Shlex` splitting of the Exec line (`applets.rs:415-420`). Applets must therefore be installed as a real `.desktop` on the XDG data path.

### Desktop-entry keys the panel actually reads
- **Where**: `cosmic-panel-bin/src/space/applets.rs:74-92`
- **Keys** (all from that range): `X-HostWaylandDisplay` (presence only; requests a real Wayland display via a privileged security-context socket), `X-OverflowMinSize` (u32), `X-OverflowPriority` (u32), `X-CosmicShrinkable` (`== "true"`), `X-MinimizeApplet` (u32), `X-CosmicHoverPopup` (parsed to `AppletAutoClickAnchor`, falls back to default), `X-NotificationsApplet` (presence only).
- **Why it matters**: `X-CosmicApplet` is NOT read anywhere in this repo (grep `X-CosmicApplet` over `cosmic-panel-bin/src` finds nothing); it is present in every applet desktop file in cosmic-applets, so it is consumed elsewhere: **resolved 2026-12-14**, cosmic-settings `8ae4259` `pages/desktop/panel/applets_inner.rs:571` (applet picker requires the key) and `pages/applications/startup_apps.rs:525` (startup list hides entries that have it). `NoDisplay=true` is likewise not read here.

### What the panel gives each applet at launch (env + protocol)
- **API**: environment variables, an inherited socket fd, and the applet-manager protocol
- **Where**: `cosmic-panel-bin/src/space/applets.rs:392-410`, `applets.rs:424-429`, `applets.rs:436-463`
- **Snippet** (`applets.rs:392-394`, `424-429`):
```rust
        ("COSMIC_PANEL_NAME".to_string(), config.name.clone()),
        ("COSMIC_PANEL_OUTPUT".to_string(), active_output.to_string()),
...
    applet_env.push(("X_MINIMIZE_APPLET".to_string(), panel_client.is_minimize_applet.to_string()));
    let config_size =
        ron::ser::to_string(&config.get_effective_applet_size(side)).unwrap_or_default();
    applet_env.push(("COSMIC_PANEL_SIZE".to_string(), config_size));
```
- **Why it matters**: env set for every applet: `COSMIC_PANEL_NAME`, `COSMIC_PANEL_OUTPUT`, `COSMIC_PANEL_SPACING`, `COSMIC_PANEL_ANCHOR`, `COSMIC_PANEL_BACKGROUND`, `COSMIC_PANEL_PADDING_OVERLAP` (RON-serialized, `applets.rs:392-410`), `COSMIC_PANEL_SIZE`, `X_MINIMIZE_APPLET` (`applets.rs:424-429`). The applet's Wayland connection is `WAYLAND_SOCKET=<fd>` of a private socket to the panel (`applets.rs:462`), not the compositor; with `X-HostWaylandDisplay` it additionally gets `X_PRIVILEGED_WAYLAND_SOCKET` (`applets.rs:443`). libcosmic's `applet::Context::default()` reads exactly these variables (see `audits/cosmic-applets.md`). Flatpak-packaged applets get `--socket=inherit-wayland-socket`, `--die-with-parent` and each var as `--env=K=V` args (`applets.rs:483-490`).

### Applet protocol surface
- **Where**: `cosmic-panel-bin/src/xdg_shell_wrapper/server/handlers/panel_applet.rs:124-150`
- **Why**: the panel tells the applet its anchor (`Left/Right/Top/Bottom`), size (`ExtraSmall/Small/Medium/Large`) and background through the `cosmic_panel_applet_v1` protocol (`panel_applet.rs:124-144`). Popups opened by applets are xdg popups handled by the panel's wrapper (`xdg_shell_wrapper/server/` and `space/popup.rs`); details of positioning were not read.

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | none; config namespace `com.system76.CosmicPanel` | `cosmic-panel-config/src/container_config.rs:42` |
| Binary | `cosmic-panel` (crate `cosmic-panel-bin`) | `cosmic-panel-bin/Cargo.toml:7-8` |
| Config | cosmic-config v1: container + one entry per profile; `#[version = 1]`, `deny_unknown_fields` | `container_config.rs:8-10`, `panel_config.rs:410-412` |
| i18n | none observed (no `fl!`/`i18n` files in tree) | `ls` of repo |
| Desktop entry keys read from applets | see list above | `applets.rs:74-92` |
| Metainfo | none in repo | - |
| Feature flags | not libcosmic; smithay (git rev `0ff0098`, `use_system_lib desktop backend_egl backend_drm renderer_gl`) | `cosmic-panel-bin/Cargo.toml:5-11` |
| Hard-coded sizes vs spacing | not applicable | - |

## Deviations and novel findings

- **Spec-relevant**: an applet author must (1) ship a desktop file whose *stem* is the id users put in `plugins_*`, (2) put a working `Exec=`, (3) use libcosmic `applet::run` so the `COSMIC_PANEL_*` env and `WAYLAND_SOCKET` are honored. `X-CosmicApplet` is not the panel's discriminator.
- The README is minimal and stale-looking ("WIP", `cosmic-panel_0.1.0_amd64.deb`, `README.md:1,7`) versus the crate version 1.12.0 (`cosmic-panel-bin/Cargo.toml:3`).
- `X-CosmicShrinkable` is parsed as the literal string `"true"` while `X-HostWaylandDisplay` / `X-NotificationsApplet` only need to exist (any value, even `false`, enables them) (`applets.rs:74,83-85,92`).

## Not verified

Did not build or run. Did not read the popup/overflow/layout code, `data/default_schema` (absent), the cosmic-protocols XML, or how `X-CosmicHoverPopup` values (`Auto`/`End`) change behavior. `X-CosmicApplet` consumers were later found in cosmic-settings (see above). `X-CosmicHoverPopup` values: `left|right|top|bottom|center|start|end`, anything else (including `Auto`) = default anchor (`space/panel_space.rs:172-200`). Only 5 of the roughly 60 source files were opened.
