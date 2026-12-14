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

## What was actually run (2026-12-14)

- `cargo generate` of the template at `27c431a` (cargo-generate 0.26.1) succeeded; after changing
  the placeholder `APP_ID` (`dev.mmurphy.Test`, not templated) the generated app passed `cargo check`
  (exit 0) against then-current libcosmic with 3 deprecation warnings (the `cosmic::app::context_drawer` path).
  Not run: `cargo build`, launching the app, Flatpak build, screen-reader tests.
- `scripts/lint-app.sh` run on cosmic-calculator, cosmic-app-template, cosmic-edit, cosmic-player,
  the generated app, and the fixtures in `tests/` (`tests/run-tests.sh`); `shellcheck` clean.
