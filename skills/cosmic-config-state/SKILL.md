---
name: cosmic-config-state
description: Persist app settings and window/UI state with cosmic-config (not GSettings or ad-hoc JSON), versioned, watched live, and shared with the COSMIC theme. Use when adding preferences, saving state, reading system theme/config, or migrating config versions.
---

# cosmic-config: settings and state

Verified at libcosmic `82eabc8`: `cosmic-config/src/lib.rs`, template `src/config.rs`.

## Model

A "config" is a directory of one-RON-file-per-key under
`$XDG_CONFIG_HOME/cosmic/<APP_ID>/v<VERSION>/<key>` (`Config::new(name, version)`
joins `cosmic`; `lib.rs:231-250`); system defaults are also looked up under
XDG data dirs `cosmic/` (`lib.rs:208`). Separate **state** (`Config::new_state`,
`lib.rs:307`) lives under `$XDG_STATE_HOME/cosmic/...` for ephemeral/UI state
(window size, last tab); use config for user preferences, state for what the
user would not call a setting.

## Define

```rust
use cosmic::cosmic_config::{self, CosmicConfigEntry, cosmic_config_derive::CosmicConfigEntry};

#[derive(Debug, Default, Clone, CosmicConfigEntry, Eq, PartialEq)]
#[version = 1]
pub struct Config { demo: String }
```
(template `src/config.rs`). Each field becomes a key. Bump `#[version]` when
fields change incompatibly; `new()` falls back to the previous version dir
(`lib.rs:326`, state variant) so write a migration.

## Load + watch (template pattern)

```rust
config: cosmic_config::Config::new(Self::APP_ID, Config::VERSION)
    .map(|ctx| match Config::get_entry(&ctx) { Ok(c) => c, Err((_errs, c)) => c })
    .unwrap_or_default(),
// subscription():
self.core().watch_config::<Config>(Self::APP_ID)
    .map(|update| Message::UpdateConfig(update.config))
```
Write one key: `config_handler.set("key", value)` via `ConfigSet`
(`lib.rs:158`); batch with `config.transaction()` ... `.commit()` (`:337,484`).
Audit note: cosmic-store maps its APP_ID watcher to the wrong message variant
(see `audits/cosmic-store.md`): after wiring, change a key with `cosmic-config`-
compatible tooling (or edit the file) and confirm the UI updates.

## System theme

`cosmic::theme::system_preference()` loads mode+theme (`src/theme/mod.rs:118`);
apps receive live updates through `Application::system_theme_update` /
`system_theme_mode_update`. Do not store your own dark-mode flag.

## Not GSettings

COSMIC has no dconf/GSettings layer. `[derived]` Do not ship a `.gschema.xml`;
Flatpak needs filesystem access only if you read other apps' config:
`--filesystem=xdg-config/cosmic:rw` plus `--talk-name=com.system76.CosmicSettingsDaemon`
appears in the community calculator manifest (see `skills/flatpak-packaging`).
Never write another app's config (cosmic-settings does for system settings; you should not).
