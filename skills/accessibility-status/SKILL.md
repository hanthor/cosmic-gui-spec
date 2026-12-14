---
name: cosmic-accessibility-status
description: What accessibility support COSMIC apps actually have today (iced a11y/AccessKit feature, known crashes, keyboard focus) and what an app author must do anyway. Use when asked about screen readers, a11y compliance, accessible names, focus order, high contrast or large text in a COSMIC app.
---

# Accessibility: honest status (re-checked 2026-12-14)

**Do not claim a COSMIC app is screen-reader accessible without testing it.**

## Evidence

- libcosmic README: feature `a11y` = "Experimental accessibility support".
- `Cargo.toml` default features include `a11y` (`a11y = ["iced/a11y", "iced_accessibility"]`),
  but `cosmic-files`, `cosmic-edit`, `cosmic-term` build with `default-features = false`
  and the comment `#TODO: a11y feature crashes (file chooser dialog)`; `cosmic-store`:
  `#todo : add a11y back to default` (off by default, optional feature);
  `cosmic-settings` has `a11y` in its default features; `cosmic-player`, launcher,
  calculator: not enabled (see audits' Vitals tables).
  Net: the flagship file/editor/terminal apps ship **without** the a11y tree.
- The template does not set `default-features = false`, so a fresh scaffold has `a11y` **on**
  (and inherits its crash risk): test the file chooser (`xdg-portal`) path.
- Accessible metadata API exists only with the feature: `Button::name()/.description()/.label()`
  (`src/widget/button/widget.rs`, `#[cfg(feature = "a11y")]`).
- COSMIC ships user-facing a11y settings (a `cosmic-applet-a11y` applet exists in cosmic-applets;
  its depth was not audited) and theme options for high contrast (`ThemeType::HighContrast*`,
  `Theme::to_high_contrast`).
- Whether Orca can read libcosmic widgets: **unverified** (no screen reader run in this repo).

## Update (second pass, 2026-12-14)

- Pin `82eabc8`: `a11y` is still in libcosmic's default features (`Cargo.toml:14,22`) and 20 widget files define
  `fn a11y_nodes`, but `src/widget/text_input/` has none, so text fields emit no accessibility node
  (`pop-os/libcosmic#1429`, open, 2026-09-10, checked at a different rev; re-confirmed at `82eabc8` by grep).
- `pop-os/libcosmic#1400` (open, 2026-08-23, no comments) is the tracking checklist: directional navigation, what
  works in Orca, Orca keybindings in libcosmic, compositor support, password fields (give AccessKit the circle
  character), complete control labelling. Nothing on it is marked done.
- `pop-os/cosmic-epoch#918` "Orca & Cosmic" (open; reporter: screen-reader accessibility "in a pretty dire state") and
  `#2290` (open, updated 2026-11-30: Orca reads only "frame" on Super, terminal unusable with Orca) are the user-side reports.
- Still true at the audited commits: cosmic-files / edit / term set `default-features = false` with the
  `#TODO: a11y feature crashes` comment (file chooser); cosmic-store keeps `#todo : add a11y back to default`;
  cosmic-settings has `a11y` in `default` (`Cargo.toml:127`); cosmic-launcher and cosmic-applibrary keep libcosmic's default features (no `default-features = false`), so `a11y` is on; cosmic-player sets `default-features = false` without `a11y`.
- Conclusion: no evidence COSMIC's own flagship apps are screen-reader usable as of Epoch 1.12.0; keep "experimental".
  Not run: Orca against any app (no COSMIC session here).

## What you can do regardless (`[derived]`)

1. Everything reachable by keyboard: Tab/Shift+Tab focus is handled by the framework
   (`keyboard_nav`), Esc via `on_escape`. Give interactive custom widgets focus handling; test with the mouse unplugged.
2. Icon-only buttons: add a tooltip (`widget::tooltip`) so sighted keyboard/mouse users learn them; add `.name()` under `cfg(feature="a11y")`.
3. Never encode meaning in color alone; use theme colors (`tokens/color.md`) so high-contrast works.
4. Respect density/roundness/text size from theme: no literal sizes.
5. Text scaling: unverified whether libcosmic scales text with a system setting.
6. Record the status in your README: "a11y: experimental, <date>, tested with <tool>".
