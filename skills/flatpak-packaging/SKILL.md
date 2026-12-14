---
name: cosmic-flatpak-packaging
description: Package a COSMIC/libcosmic app as a Flatpak (com.system76.Cosmic.BaseApp) with just recipes, vendored cargo sources, and the right finish-args; decide Flathub vs cosmic-flatpak. Use when asked to Flatpak, publish, vendor, or install a COSMIC app.
---

# Flatpak and just packaging

Evidence: one real manifest, the community `cosmic-utils/calculator`
(`dev.edfloreshz.Calculator.json`), plus the libcosmic README's publishing section.
No official System76 manifest was found among the cloned repos (they ship
`just`/deb packaging); treat the manifest below as a **working example, not policy**.

## Where to publish (libcosmic README)

- Apps: Flathub. Applets / desktop components: `pop-os/cosmic-flatpak` (Flathub forbids them).
- Metainfo `<provides><id>com.system76.CosmicApplication</id></provides>` marks a COSMIC app
  (applets: `com.system76.CosmicApplet`). The template includes it.
- Trademark: third-party names avoid "cosmic-"/`com.system76.` (use `cosmic-ext-`), see `skills/scaffold-app`.

## Manifest essentials (calculator example)

```json
"runtime": "org.freedesktop.Platform", "runtime-version": "25.08",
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
Verify the runtime/base versions are current before use (not checked against Flathub).

Sandbox minimality `[derived]`: `--filesystem=xdg-config/cosmic:rw` grants write to
every COSMIC config (including the user's theme). Prefer read-only
(`:ro`) unless your app must change shared COSMIC settings; the settings-daemon
talk-name is what delivers live theme/config updates in the sandbox
(libcosmic `get_config_dir`/`get_state_dir` have explicit Flatpak handling, `cosmic-config/src/lib.rs:15-56`).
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
