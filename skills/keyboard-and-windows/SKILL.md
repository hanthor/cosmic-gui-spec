---
name: cosmic-keyboard-and-windows
description: Keyboard shortcuts, focus, search/escape handling, window sizing, client-side decorations, tiling and multi-window behavior for COSMIC apps. Use when adding shortcuts, menus with accelerators, window size limits, fullscreen, multi-window, or when the app misbehaves under COSMIC's tiling.
---

# Keyboard model and windows

## Built in (`[lib]`, `src/keyboard_nav.rs`, `src/app/cosmic.rs:890-895`)

| Key | Effect |
|-----|--------|
| Tab / Shift+Tab (no Ctrl) | focus next/previous |
| Esc | `Application::on_escape()` |
| Ctrl+F | `Application::on_search()` |
| F11 | toggle maximize (`toggle_maximize`; the enum calls it `Fullscreen`) |

These only fire if no widget captured the event (`Status::Ignored`). Everything
else is yours.

## App shortcuts

Pattern in cosmic-files/edit/term `[apps]`: a `HashMap<menu::KeyBind, MenuAction>`
shared by the menu bar (`menu::items(&key_binds, ..)` renders the accelerator
hint) and a keyboard subscription that dispatches the same `MenuAction`.
cosmic-term makes bindings user-remappable in cosmic-config; files/edit hard-code
them with a `//TODO: load from config` (audits). Drop events with `Status::Captured`
(files/edit do; term ignores `Status`: avoid that, it fires while typing in inputs).

Chords bound in official apps (`[apps]`; cosmic-files `src/key_bind.rs`, cosmic-edit `src/key_bind.rs`):
Ctrl+Q quit (files: `WindowClose`; edit: `Quit`), Ctrl+W close tab, Ctrl+T new tab (edit: new file),
Ctrl+N new window, Ctrl+Tab / Ctrl+Shift+Tab next/prev tab, Ctrl+1..9 activate tab (edit),
Ctrl+O open (edit), Ctrl+S save, Ctrl+Shift+S save as, Ctrl+Z / Ctrl+Shift+Z undo/redo,
Ctrl+F find, Ctrl+H find-and-replace (edit), Ctrl+, settings, Ctrl+= / Ctrl++ / Ctrl+- / Ctrl+0 zoom,
Ctrl+L edit location, Alt+Left/Right history, F2 rename, F5 reload, Delete / Shift+Delete.
Match these before inventing new ones.
`[derived]` Do not bind Super: COSMIC's compositor owns it (tiling, workspaces, launcher).

## Window

- `Settings::size_limits(Limits::NONE.min_width(360.0).min_height(180.0))` (template).
  Default size 1024x768. Content must work at 360 px (metainfo promises it).
- `Settings::client_decorations` defaults to `true` (`app/settings.rs:98`): libcosmic draws the
  header bar and window controls and handles drag/maximize/minimize through `Core`.
- Tiling: the compositor tiles windows. Apps must tolerate arbitrary sizes and
  not assume a fixed size or position (Wayland forbids positioning anyway). The `Settings`
  `resizable` border, `transparent`, `autosize` options exist; use autosize only for popups/applets.
- Multi-window: feature `multi-window` (default); open with iced window actions,
  render in `view_window(id)`, title per window (`set_window_title(title, id)`).
  Example: `libcosmic/examples/multi-window`.
- Overlay-style apps (launcher, app library) use `no_main_window` + layer-shell
  surfaces (audits `cosmic-launcher`, `cosmic-applibrary`): `view()` is then unreachable.
- Close handling: `on_close_requested(id)` can veto; `on_app_exit` for last window.
