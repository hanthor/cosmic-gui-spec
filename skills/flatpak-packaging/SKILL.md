---
name: cosmic-flatpak-packaging
description: Package a COSMIC/libcosmic app as a Flatpak (com.system76.Cosmic.BaseApp) with just recipes, vendored cargo sources, and the right finish-args; decide Flathub vs cosmic-flatpak. Use when asked to Flatpak, publish, vendor, or install a COSMIC app.
---

# Flatpak and just packaging

Evidence (2026-12-14): the community `cosmic-utils/calculator` manifest, the Flathub copy of it
(`flathub/dev.edfloreshz.Calculator`), and the 70 JSON manifests (plus 2 YAML, not tallied) in `pop-os/cosmic-flatpak` (`b242308`) tallied
for finish-args. System76's own apps are not on Flathub (API 404 for CosmicFiles/Edit/Term/Store) and ship
`just`/deb packaging. Treat manifests below as **working examples, not policy** (`reference/no-official-hig.md`).

## Where to publish (libcosmic README)

- Apps: Flathub. Applets / desktop components: `pop-os/cosmic-flatpak` (Flathub forbids them).
- Metainfo `<provides><id>com.system76.CosmicApplication</id></provides>` marks a COSMIC app
  (applets: `com.system76.CosmicApplet`). The template includes it.
- Trademark: third-party names avoid "cosmic-"/`com.system76.` (use `cosmic-ext-`), see `skills/scaffold-app`.

## Manifest essentials (calculator example)

```json
"runtime": "org.freedesktop.Platform", "runtime-version": "25.08",   // see versions below
"base": "com.system76.Cosmic.BaseApp", "base-version": "stable",
"sdk": "org.freedesktop.Sdk",
"sdk-extensions": ["org.freedesktop.Sdk.Extension.rust-stable", "org.freedesktop.Sdk.Extension.llvm18"],
"finish-args": ["--share=ipc","--socket=fallback-x11","--socket=wayland","--device=dri",
  "--talk-name=com.system76.CosmicSettingsDaemon","--talk-name=com.system76.CosmicSettingsDaemon.*",
  "--filesystem=xdg-config/cosmic:rw"]
```
Build module: `cargo --offline build --release` with a generated `cargo-sources.json`
(the repo has `flatpak/fcg.py`, flatpak-cargo-generator), then `install -Dm0755`
binary, icon to `/app/share/icons/hicolor/scalable/apps/<id>.svg`, metainfo to
`/app/share/metainfo/<id>.metainfo.xml`, desktop to `/app/share/applications/<id>.desktop`.

Versions (2026-12-14): `pop-os/cosmic-flatpak-runtime` `c155df0` (2026-04-13) builds
`com.system76.Cosmic.BaseApp` + `.Sdk` on `org.freedesktop.Platform` **25.08**, bundling `cosmic-icons`
`epoch-1.0.9` and `pop-icon-theme` 3.5.1; its `flathub/com.system76.Cosmic.BaseApp` repo has one branch
(`master`, pushed 2026-04-13). The in-repo calculator manifest uses 25.08 but the **Flathub** copy uses
`runtime-version` **26.08** with `base-version` `stable` and llvm23; 3 `cosmic-flatpak` manifests also pair
`base-version: stable` with runtime 26.08, so that combination is in use (not built here). Top-level `runtime-version` across the 70 `cosmic-flatpak` JSON manifests: 25.08 x57, 26.08 x4, 24.08 x3, GNOME `50` x1
(the rest nest it); 51 declare `base: com.system76.Cosmic.BaseApp` (re-grep before relying). COSMIC desktop release at the time: `epoch-1.12.0` (2026-12-01).

Sandbox notes `[lib]` (read at libcosmic `82eabc8`, cosmic-settings-daemon `ce59aed`):
- Inside Flatpak (`FLATPAK_ID` set) `cosmic_config::get_config_dir` returns `$HOST_XDG_CONFIG_HOME` if set, else
  `$HOME/.config` (`cosmic-config/src/lib.rs:15-36`; state likewise `:38-56`), never the sandbox's `XDG_CONFIG_HOME`.
  Your app's own config therefore lives at the host `~/.config/cosmic/<APP_ID>/`.
- `--filesystem=xdg-config/cosmic:rw` is needed to **persist** settings (writes go to that path) and
  `:ro` is enough to **read** the user's theme and accent (`cosmic_theme::Theme::get_entry`; on failure libcosmic
  silently falls back to the built-in default theme, `src/theme/mod.rs:88-114`). 56 of 70 `cosmic-flatpak`
  manifests use `:rw`, 8 use `:ro`. Granting `:rw` exposes every COSMIC config (including the user's theme and
  shortcuts). `[derived, untested]` narrower: `xdg-config/cosmic:ro` plus `xdg-config/cosmic/<APP_ID>:create`.
  What happens with no filesystem permission at all was not run (unverified).
- Settings daemon talk-names are **optional, for live updates only**. libcosmic tries
  `settings_daemon_proxy()` at start (`src/app/cosmic.rs:123`, `.ok()`); with a proxy,
  `Core::watch_config/watch_state` use the daemon's D-Bus watchers (feature `dbus-config`, on by default), else
  an inotify file watcher on the config dir (`src/core.rs:462-500`, `cosmic-config/src/lib.rs:360-399`).
  The daemon serves per-config objects under well-known names
  `com.system76.CosmicSettingsDaemon.{Config|State}.<id>.V<n>` (`cosmic-settings-daemon/src/main.rs:118-130`),
  so a sandbox needs both `--talk-name=com.system76.CosmicSettingsDaemon` and `--talk-name=com.system76.CosmicSettingsDaemon.*`
  (58 and 21 of 70 manifests; 5 use `.Config.*`). If the first is granted without the second, watcher creation
  fails and retries with backoff (`cosmic-config/src/dbus.rs:100-125`): inferred, not run. **Note** the Flathub
  calculator manifest has only the first. Safe choices: both names, or neither (inotify fallback, needs the filesystem permission).
Add `--socket=pulseaudio` etc. only if used. File pickers: feature `xdg-portal` (no extra filesystem).

## just recipes (template `justfile`)

`just` (build-release) | `run` | `check` (clippy pedantic) | `install` | `uninstall` |
`vendor` / `build-vendored` / `vendor-extract` | `tag <version>` (bumps Cargo versions, commits, tags).
Note the template installs metainfo to `share/appdata/`; use `share/metainfo/`
(AppStream's current path; the calculator's justfile uses it) when you package.
Packaging variables: `rootdir`, `prefix` (default `/usr`), `cargo-target-dir`.

Validate before submitting: `appstreamcli validate --pedantic <id>.metainfo.xml`,
`desktop-file-validate <id>.desktop` (both are run by `scripts/lint-app.sh` when installed).

## Distro packages (RPM/deb) from the same recipes

`just build-vendored` (offline, from `vendor.tar`) then
`just install rootdir=$DESTDIR prefix=/usr` is the shape all official repos use
(cosmic-applets `justfile` takes `rootdir`/`prefix`/`vendor`/`debug` variables).
Run `just vendor` on a networked machine, ship `vendor.tar` with the source tarball.
Expect Rust >= 1.93 (libcosmic `rust-version` at the pin) and `edition = "2024"`:
older distro toolchains will not build current libcosmic.
