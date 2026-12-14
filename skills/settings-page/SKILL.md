---
name: cosmic-settings-page
description: Build a settings/preferences UI in a COSMIC app (sections, items, toggles, dropdowns, spin buttons, persistence) and, for system-level settings, follow cosmic-settings' page/binder pattern. Use when adding preferences, a settings page, or a configuration screen.
---

# Settings / preferences UI

## App-level preferences (most apps)

COSMIC has no separate preferences window convention in libcosmic: show settings
either as a nav page, or in the context drawer opened with Ctrl+, and a menu item
(cosmic-files and cosmic-edit bind Ctrl+, `Settings`/`ToggleSettingsPage`,
see `skills/keyboard-and-windows`). Build with `components/settings-section.md`:

```rust
widget::settings::view_column(vec![
    widget::settings::section().title(fl!("appearance"))
        .add(widget::settings::item(fl!("dark-mode"), widget::toggler(self.config.dark).on_toggle(Message::SetDark)))
        .add(widget::settings::item(fl!("font-size"), widget::dropdown(&self.sizes, self.selected, Message::SetSize)))
        .into(),
])
```
(composed from verified signatures: `settings::view_column` `settings/mod.rs:15`,
`section().title().add()`, `item(title, widget)`, `toggler(bool).on_toggle(..)`,
`dropdown(selections, selected, on_selected)`; not compiled here.)

Rules `[derived]`: apply changes immediately and persist (no Apply button) via
`cosmic_config` (`skills/cosmic-config-state`); one section = one concept;
descriptions via `item::builder(..).description(..)`; destructive/reset actions
use `button::destructive` plus a dialog.

## System settings pages (cosmic-settings style)

cosmic-settings is built on its own `page` crate: `Page`, `Binder`, `Section`,
`AutoBind` generate the nav bar, sub-pages, search (user text compiled as a regex
over section descriptions) and per-page drawers/dialogs (`audits/cosmic-settings.md`).
It is an application-internal framework, not a libcosmic API: copy the idea only
for apps with 10+ settings pages. Warning from that audit: it writes other
components' configs directly; third-party apps should not.
