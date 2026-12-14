# Open questions: resolved and still unknown

Second research pass, 2026-12-14. Sources are shallow clones at the commits in `reference/provenance.md`
plus the additions listed there. "Resolved" means read in source or fetched from the named URL; nothing was
run against a COSMIC session.

| # | Question | Status | Answer / source |
|---|----------|--------|-----------------|
| 1 | Any official COSMIC HIG, design repo, Figma, book chapter? | Resolved: none | `reference/no-official-hig.md` (book read in full, org repo list, issue search, system76.com/cosmic/ux) |
| 2 | Who consumes `X-CosmicApplet`? | Resolved | cosmic-settings applet picker requires it (`pages/desktop/panel/applets_inner.rs:571`); startup-apps page hides entries with it (`pages/applications/startup_apps.rs:525`). Not read by cosmic-panel. `skills/applets` |
| 3 | Values of `X-CosmicHoverPopup` and other panel keys | Resolved | cosmic-panel `space/applets.rs:74-92`, `space/panel_space.rs:172-200`; `skills/applets` |
| 4 | Flatpak: is `--filesystem=xdg-config/cosmic:rw` needed? | Resolved with caveats | `:ro` reads the user theme; `:rw` needed to persist the app's own config because `get_config_dir` ignores the sandbox `XDG_CONFIG_HOME`. No narrower path is used by any of 70 manifests. Behavior with no permission not run. `skills/flatpak-packaging` |
| 5 | Are settings-daemon talk-names required? | Resolved | Optional (live updates only); if used, need both the base name and `.*` because the daemon serves per-config well-known names (`cosmic-settings-daemon/src/main.rs:118-130`). Flathub's own calculator manifest has only the base name: inferred to break live updates, not run |
| 6 | `cosmic-applet-template` | Resolved | read in full at `58f506f`; summary in `skills/applets` |
| 7 | libcosmic book chapters | Resolved | 12 chapters, 3 are 1-line stubs, code is stale; no design content beyond 4 sentences (`reference/no-official-hig.md`) |
| 8 | Flathub / COSMIC runtime versions | Resolved | BaseApp repo: freedesktop 25.08, cosmic-icons `epoch-1.0.9`; Flathub calculator: 26.08 + BaseApp `stable`; desktop `epoch-1.12.0` (2026-12-01). `skills/flatpak-packaging` |
| 9 | 648 px / 1000 px breakpoint, 280/344/360/480 widths | Resolved: correct | `libcosmic/src/core.rs:259-312`; `tokens/sizing.md` updated with line cites |
| 10 | Panel width numbers | See `reference/core-apps/panel.md` | measured from cosmic-panel-config |
| 11 | cosmic-store config subscription variant | Resolved: confirmed | `audits/cosmic-store.md` |
| 12 | calculator copy-paste leftovers | Resolved: confirmed | `audits/cosmic-calculator.md` |
| 13 | a11y status Dec 2026 | Resolved | `skills/accessibility-status` update section; still experimental, no Orca testing possible here |
| 14 | Default palette / radii / spacing numbers | Resolved | compiled and serialized, `tokens/palette-defaults.md`; radii/spacing re-read in `corner.rs`, `spacing.rs` (unchanged) |
| 15 | Does a compiled libcosmic text-scaling / large-text setting exist? | Still unknown | not searched this pass |
| 16 | Orca / AT-SPI behavior of any COSMIC app | Still unknown | needs a running COSMIC session with Orca |
| 17 | Is the template applet building at libcosmic HEAD? | Still unknown | not compiled this pass |
| 18 | Newer first-party apps (`cosmic-viewer`, `cosmic-monitor`, `cosmic-osk`, `cosmic-reader`) | Not covered | present in `cosmic-epoch` submodules / org; core-app pass limited to the ten in `reference/core-apps/` |
