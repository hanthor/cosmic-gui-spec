# Provenance: what was verified, against what

All API, token and widget claims in this repo were checked by reading source
at these commits (shallow clones, 2026-12-14). Nothing was compiled against
them unless a file says so. Re-verify with `scripts/verify-pin.sh` (prints the
current upstream HEAD so you can see drift).

| Repo | Commit | Commit date | Notes |
|------|--------|-------------|-------|
| pop-os/libcosmic | `82eabc844907f90b8bceee50c3fa5210773d1e19` | 2026-12-14 | `Cargo.toml` says `version = "1.0.0"`, `edition = "2024"`, `rust-version = "1.93"` |
| pop-os/cosmic-app-template | `27c431a790746315cf56eaf72f60ce441b37b281` | 2026-12-07 | what `cargo generate gh:pop-os/cosmic-app-template` produces |
| pop-os/cosmic-icons | `f1a282a0822aed1f0083dd2ab2e6c65bd5b401eb` | 2026-09-30 | source of `reference/icons-cosmic.txt` |
| pop-os/cosmic-epoch | `8653f82a0094894ef69c685923e5f78371b70f8c` | 2026-11-24 | trademark policy, component list |
| pop-os/cosmic-applets | `c5c3a7ed2cec86305a22fae02832de4b9994ae3d` | 2026-12-12 | |
| pop-os/cosmic-applet-template | `58f506fd800724fd64e1056f36a745800a1a6d52` | 2026-08-13 | read, not compiled |
| pop-os/libcosmic-book | `1800d38d53f103466547d3df770067f91726b956` | 2026-04-29 | all 17 files read |
| pop-os/cosmic-flatpak-runtime | `c155df005a274008411e870cd01bd20dfdae4934` | 2026-04-13 | BaseApp/Sdk manifests |
| pop-os/cosmic-flatpak | `b242308e890ca7a228b1c4daeab942f0dccfd595` | 2026-12-09 | 70 JSON manifests tallied |
| pop-os/cosmic-settings-daemon | `ce59aedbff6b427094cfee094d9baaf76263967a` | 2026-12-07 | config watch D-Bus names |
| pop-os/cosmic-settings, cosmic-panel | `8ae4259182df322271f9f04f4ea5723ec084c0b7`, `682cd41ba7f586659356de61cd608641a9892e98` | 2026-12-11, 2026-12-10 | X-CosmicApplet consumers, panel keys |
| core apps (second pass) | same commits as the matching `audits/*.md` | | `reference/core-apps/` |
| app audits | see each `audits/*.md` header | | each records its own commit |

## Epoch / versioning caveats

- COSMIC "Epoch 1" is the first stable release (cosmic-epoch README, "Pop!_OS
  24.04"). libcosmic itself has no release tags that apps pin to: the template
  and every audited app depend on `git = "https://github.com/pop-os/libcosmic.git"`
  and are pinned only by their `Cargo.lock`. **Your `Cargo.lock` is your
  libcosmic version.** Check `cargo tree -p libcosmic` before trusting any snippet here.
- libcosmic master moves fast (iced rebases, API renames, deprecations such as
  `cosmic::app::context_drawer` -> `cosmic::widget::context_drawer`). Snippets
  in this repo are from the pinned commit; compile errors against an older or
  newer lock mean drift, not a typo.
- The libcosmic "book" (https://pop-os.github.io/libcosmic-book/) exists but
  the fetched copy showed only an Introduction chapter linking to an MVU
  chapter; its depth was not verified. Treat source + examples as truth.

## Source reading rule

Prefer, in order: libcosmic source at the pinned commit > `examples/` in
libcosmic > cosmic-app-template > official apps (audits/) > docs/blogs.

## What was actually run (second pass, 2026-12-14)

- `cosmic-theme` at `82eabc8` (with the `iced` submodule at `911a6de`) was compiled and an example serialized
  `Theme::{dark,light,high_contrast_dark,high_contrast_light}_default()` to JSON: source of `tokens/palette-defaults.md`.
  Nothing else was compiled or launched.

## What was actually run (2026-12-14)

- `cargo generate` of the template at `27c431a` (cargo-generate 0.26.1) succeeded; after changing
  the placeholder `APP_ID` (`dev.mmurphy.Test`, not templated) the generated app passed `cargo check`
  (exit 0) against then-current libcosmic with 3 deprecation warnings (the `cosmic::app::context_drawer` path).
  Not run: `cargo build`, launching the app, Flatpak build, screen-reader tests.
- `scripts/lint-app.sh` run on cosmic-calculator, cosmic-app-template, cosmic-edit, cosmic-player,
  the generated app, and the fixtures in `tests/` (`tests/run-tests.sh`); `shellcheck` clean.
