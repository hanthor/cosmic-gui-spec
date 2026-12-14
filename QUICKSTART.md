# Quickstart: zero to a native COSMIC app

Details live in the skills; this is the order of operations.

1. **Toolchain.** Rust >= 1.93 (libcosmic `rust-version` at the pin), plus system libs
   (libcosmic README, Debian/Pop!_OS): `sudo apt install cargo cmake just libexpat1-dev libfontconfig-dev libfreetype-dev libxkbcommon-dev pkgconf`; then `cargo install cargo-generate`.
   Test on a COSMIC session (Pop!_OS 24.04 or another distro's COSMIC packages); other Wayland desktops work for development.
2. **Pick an id.** RDNN, e.g. `io.github.you.MyApp`. Third parties avoid `com.system76.` and `cosmic-` (trademark policy; `skills/scaffold-app`).
3. **Generate.** `cargo generate gh:pop-os/cosmic-app-template`. Then fix `APP_ID` in `src/app.rs` (template placeholder). -> `skills/scaffold-app/SKILL.md`
4. **Run.** `just run`. Check the first build is long: libcosmic compiles iced and wgpu.
5. **Shape the app.** Pages in `nav_model`, state in `AppModel`, all changes via `Message`. -> `skills/app-model/SKILL.md`; widgets -> `components/`.
6. **Persist and translate.** `skills/cosmic-config-state`, `skills/i18n-fluent`.
7. **Lint.** `scripts/lint-app.sh .` (add `--cargo` for clippy pedantic) and `scripts/check-icons.sh .`.
8. **Package.** `skills/desktop-entry-metainfo`, then `skills/flatpak-packaging` (Flathub for apps; `cosmic-flatpak` for applets).
9. **Audit before release.** `skills/cosmic-audit/SKILL.md`; record the accessibility status honestly (`skills/accessibility-status`).

Applet instead of app: skip 3-5 and read `skills/applets/SKILL.md`; the template for it is
`pop-os/cosmic-applet-template` (not verified here).
