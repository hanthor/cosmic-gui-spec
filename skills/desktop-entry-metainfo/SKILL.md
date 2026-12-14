---
name: cosmic-desktop-entry-metainfo
description: Write the .desktop file, AppStream metainfo and app icon for a COSMIC app using the template's xdgen/Fluent flow. Use when adding or fixing app metadata, categories, MIME types, store listing, or when the launcher/Store shows the app wrongly.
---

# Desktop entry + metainfo

Verified from `cosmic-app-template` (`resources/app.desktop`, `app.metainfo.xml`, `build.rs`).

## Flow

`build.rs` uses `xdgen` (`xdgen = "0.1"` build-dependency): `Context::new("i18n", CARGO_PKG_NAME)`,
`App::new(FluentString("app-title")).comment(FluentString("app-comment")).keywords(FluentString("app-keywords"))`,
then `expand_desktop("resources/app.desktop")` and `expand_metainfo("resources/app.metainfo.xml")`
into `target/xdgen/`. `just install` installs those expanded files, so
translations of name/comment/keywords come from your `.ftl`, not from hand-edited `Name[xx]=` lines.

## Desktop entry (template, after generation)

```ini
[Desktop Entry]
Name=...            # expanded by xdgen
Type=Application
Icon=<APP_ID>
Exec=<binary> %F
Terminal=false
StartupNotify=true
Categories=COSMIC
Keywords=COSMIC
MimeType=
```
Rules: file name `<APP_ID>.desktop`; `Icon` = APP_ID (icon file `<APP_ID>.svg`,
`hicolor/scalable/apps`); `Exec` binary on PATH; set real `MimeType=` or remove the
empty key; `Categories`: the template uses `COSMIC` alone: `[derived]` add a
registered main category (Utility, Office, ...) for non-COSMIC launchers.
Wayland `app_id` is `Application::APP_ID` (`iced.id`/`platform_specific.application_id`,
`src/app/mod.rs` `iced_settings`), so it must equal the desktop file stem or
the launcher/taskbar will not associate the window with its icon.
Applets: see `skills/applets`.

## Metainfo (template)

Required-by-template facts: `<id>` = APP_ID; `<launchable type="desktop-id">APP_ID.desktop`;
`<provides><id>com.system76.CosmicApplication</id><binary>NAME</binary></provides>` (the `<binary>` goes
directly under `<provides>`; a `<binaries>` wrapper is rejected by `appstreamcli` as `unknown-provides-item-type`); `<categories><category>COSMIC`;
`<requires><display_length compare="ge">360</display_length>` (matches the 360 px min
width); `<supports>` keyboard, pointing, touch; `<content_rating type="oars-1.1"/>`;
`<icon type="remote">` URL to the raw SVG. Before Flathub: add `<description>`,
`<screenshots>`, `<releases>`, `<developer>` (the template omits them, so
`appstreamcli validate --pedantic` will warn), and a license pair
(`metadata_license` CC0-1.0, `project_license` your SPDX id).

Check: `desktop-file-validate`, `appstreamcli validate --pedantic`, and
`scripts/lint-app.sh` `app-id-consistency`.
