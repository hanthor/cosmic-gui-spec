---
name: cosmic-native-ness
description: What makes an app feel native on COSMIC versus a GTK/Qt/Electron port: theming, density and roundness, icons, portals, config storage, window chrome, shortcuts, packaging. Use when deciding whether to port an existing app to libcosmic or judging a non-libcosmic app's fit on COSMIC.
---

# Native-ness on COSMIC

`[lib]` = verified in libcosmic source; `[derived]` = inference.

| Area | Native (libcosmic) | Typical port problem |
|------|--------------------|----------------------|
| Theme | Reads COSMIC theme from cosmic-config at runtime (`theme::system_preference`, live `system_theme_update`). Honors dark/light, accent, tints, **density** (`Spacing`), **roundness** (`CornerRadii`), frosted/transparent windows, high contrast, user fonts | GTK/Qt apps only get a static CSS/QSS export. COSMIC can write GTK4 CSS (`cosmic-theme/src/output/gtk4_output.rs: apply_gtk`) and has Qt output files, so GTK4 apps recolor but do not follow density/roundness `[lib]`; quality of the result is unverified |
| Non-COSMIC session | `xdg-portal` feature subscribes to the freedesktop Settings portal for color scheme, accent, contrast (`src/theme/portal.rs`) | |
| Layout | Header bar via trait hooks, nav bar 280 px, context drawer 344-480 px, condensed under 648 px | Menu-bar-less GNOME header patterns, hamburger-only menus, fixed pixel layouts |
| Icons | COSMIC icon theme + `-symbolic` names recolored | Bundled icon packs, mismatched stroke style |
| Dialogs | In-window `widget::dialog`; file choosers via portal (`cosmic::dialog::file_chooser`, feature `xdg-portal`) | Separate GTK dialogs |
| Settings storage | cosmic-config (RON per key, versioned, watched) `skills/cosmic-config-state` | GSettings/dconf, JSON in `~/.config/<app>` |
| Window | Compositor tiles windows; CSD header drawn by libcosmic (`client_decorations` default true); min width 360 | Fixed-size windows, own title bars, X11-only assumptions |
| Keyboard | Tab/Esc/Ctrl+F/F11 framework-level; Ctrl-based chords; Super reserved `skills/keyboard-and-windows` | Alt-heavy or app-global Super bindings |
| Activation | `single-instance` over D-Bus (`run_single_instance`) | Multiple processes per click |
| Packaging | RDNN id == desktop file == Wayland app_id; metainfo provides `com.system76.CosmicApplication`; Flathub (apps) / cosmic-flatpak (applets) | Mismatched app_id breaks icon grouping |
| Applets | `applet::run`, panel-provided env/sockets | A tray icon (StatusNotifier) is the fallback; cosmic-applets has a status-area applet |

## Port-or-not decision `[derived]`

- New app or small tool: build with libcosmic (`skills/scaffold-app`).
- Existing GTK4/Qt app with heavy toolkit-specific functionality: keep it, polish
  fit (accent via portal, symbolic icons, correct app_id, dark mode follows
  `color-scheme`), and state honestly that it will not follow COSMIC density/roundness.
- Embedded web content (Electron/webview): libcosmic has none; stay Electron/GTK-webkit.

## Smell tests (fast native-ness review)

1. Does it follow a theme change live (toggle dark mode in COSMIC Settings)?
2. Change density to Compact/Spacious: do paddings follow? (`hardcoded-spacing` lint)
3. Change roundness to Square: do custom containers follow?
4. Does window grouping/icon in the panel match the app? (`app-id-consistency`)
5. Works at 360 px wide and tiled half-screen?
6. Keyboard-only walkthrough of main flow.
