---
name: cosmic-i18n-fluent
description: Localize a COSMIC app with Fluent (.ftl) via i18n-embed and the fl! macro, including desktop entry and metainfo strings. Use when adding user-visible text, translations, plurals, or when strings appear hard-coded in Rust.
---

# i18n with Fluent

Verified: `cosmic-app-template` (`src/i18n.rs`, `i18n.toml`, `i18n/en/*.ftl`, `build.rs`).

## Setup (already in the template)

- `Cargo.toml`: `i18n-embed = { version = "0.16", features = ["fluent-system","desktop-requester"] }`, `i18n-embed-fl = "0.10"`, `rust-embed = "8.8.0"`.
- `i18n.toml`: `fallback_language = "en"`, `[fluent] assets_dir = "i18n"`.
- `src/i18n.rs`: `LANGUAGE_LOADER`, `init(&requested_languages)`, and the `fl!` macro.
- `main.rs`: `i18n::init(&i18n_embed::DesktopLanguageRequester::requested_languages())` before running the app.

## Use

```rust
use crate::fl;
fl!("welcome")                       // simple
fl!("page-id", num = 1)              // variable -> `page-id = Page { $num }`
```
The message id must exist in `i18n/en/<crate>.ftl` (compile-time checked by `i18n-embed-fl`).
Add other languages as `i18n/<lang>/<crate>.ftl` (official apps ship ~78 locale dirs, e.g. cosmic-files). Weblate/translations are managed outside the repo, `[unverified]`.

## Rules

- Every user-visible string goes through `fl!`: labels, tooltips, dialog text,
  toasts, window titles, error strings shown to users. Exceptions: debug logs,
  protocol identifiers, product names. Lint: `missing-i18n` finds string literals
  passed to `text(`, `button::*(`, `.title(`, `.body(`, `.tooltip(`; see the
  Failed operation example in `audits/cosmic-files.md`.
- Build sentences as one message with variables, not by concatenating pieces
  (the template's own `["Watch: ", time].concat()` is a demo shortcut, not a model).
- Desktop entry / metainfo strings: `app-title`, `app-comment`, `app-keywords`
  in the same .ftl, expanded by `xdgen` in `build.rs` (`skills/desktop-entry-metainfo`).
- libcosmic has its own `fl!` (`src/localize.rs`): do not use it for app strings.
