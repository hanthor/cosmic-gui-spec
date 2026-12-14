---
name: cosmic-scaffold-app
description: Create a new COSMIC desktop app (libcosmic/iced, Rust) from the official cargo-generate template and make it release-ready. Use when asked to start, bootstrap, scaffold or "make a new" COSMIC app, or when a project lacks the template's structure (i18n.toml, justfile, resources/).
---

# Scaffold a COSMIC app

Verified against `pop-os/cosmic-app-template@27c431a` (2026-12-07). `cargo-generate`
was **installed but the generation/compile was not run** in this repo's verification
unless `reference/provenance.md` says otherwise.

## 1. Generate

```bash
sudo apt install cargo cmake just libexpat1-dev libfontconfig-dev libfreetype-dev libxkbcommon-dev pkgconf   # libcosmic README, Pop!_OS/Debian
cargo install cargo-generate just
cargo generate gh:pop-os/cosmic-app-template
```
Prompts (`cargo-generate.toml`): `appid` (RDNN, regex-enforced, e.g.
`io.github.you.MyApp`), `description`, `license` (default MPL-2.0),
`repository-url`. Project name is the cargo name. Naming: the COSMIC trademark
policy asks third parties to avoid `cosmic-` package names and `com.system76.`
IDs and suggests `cosmic-ext-` (cosmic-epoch `TRADEMARK.md` section 5).

## 2. Fix the known template gap immediately

At the pinned commit `src/app.rs` hard-codes `const APP_ID = "dev.mmurphy.Test"`
instead of the `appid` you entered. Set it to your RDNN id. It must equal: the
desktop file name, `Icon=`, metainfo `<id>`, `cosmic_config::Config::new(APP_ID, ..)`
and Flatpak id. `scripts/lint-app.sh` check `app-id-consistency` catches this.

## 3. What you get

| Path | Purpose |
|------|---------|
| `src/main.rs` | i18n init, `Settings` with `size_limits` min 360x180, `cosmic::app::run::<AppModel>(settings, ())` |
| `src/app.rs` | `AppModel`, `Message`, `impl cosmic::Application`; nav bar, about drawer, menu, watch subscription |
| `src/config.rs` | `#[derive(CosmicConfigEntry)] #[version = 1] struct Config` -> `skills/cosmic-config-state` |
| `src/i18n.rs`, `i18n.toml`, `i18n/en/*.ftl` | Fluent + `fl!` -> `skills/i18n-fluent` |
| `build.rs` + `resources/app.desktop`, `app.metainfo.xml` | `xdgen` expands them from the .ftl into `target/xdgen/` -> `skills/desktop-entry-metainfo` |
| `justfile`, `cargo.just` | build/run/check/install/vendor/tag |
| `Cargo.toml` | libcosmic from git (unpinned: your `Cargo.lock` pins) with features `about single-instance markdown qr_code wgpu xdg-portal` |

Template `Cargo.toml` does not set `default-features = false`, so libcosmic's
defaults (`winit tokio a11y dbus-config x11 wayland multi-window`) apply. The
official apps mostly use `default-features = false` and drop `a11y`, see
`skills/accessibility-status`.

## 4. Edit loop

```bash
just run          # cargo run
just check        # cargo clippy --all-features -- -W clippy::pedantic
scripts/lint-app.sh .
```
Strip the demo (3 pages, watch timer) down to your own pages, keep `Message`
as the only way to change state (`skills/app-model`). Remove unused Cargo
features (`markdown`, `qr_code` cost compile time) once you know you do not need them.

## 5. Ship

`just install` places binary, desktop file, metainfo and icon under `/usr`
(`justfile`: note it installs the metainfo to `share/appdata`, while Flathub and
AppStream prefer `share/metainfo`: check `skills/flatpak-packaging`). Release:
`just tag 0.1.0`; vendoring: `just vendor` / `just build-vendored`.
