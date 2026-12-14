# There is no official COSMIC HIG (state of knowledge)

Re-checked 2026-12-14 (second pass). Result unchanged: **no official COSMIC HIG exists**.

- libcosmic README links only API docs, the book, and two templates; no design link
  (`libcosmic` `82eabc8`, `README.md`).
- libcosmic book (`pop-os/libcosmic-book` `1800d38d`, 2026-04-29, cloned and read in full):
  `src/SUMMARY.md` has 12 chapters: Introduction, MVU, Application Trait (+Tasks, Subscriptions), Structure
  (+Modules, States, Mono), COSMIC Concepts (+Nav Bar, Menu Bar, Context Drawer), Panel Applets, Dialogs.
  `cosmic-concepts.md` is the only "design" text, 4 sentences: apps "adhere to COSMIC's design language and
  interface guidelines", header bar / nav bar / context drawer are derived by default, "apps developed for COSMIC
  should strive to utilize them". No measurements, no spacing, no widget-choice rules. `dialogs.md`,
  `creating-a-widget.md`, `creating-an-overlay.md` are 1-line stubs. The book's code is stale
  (`Command<>`, `Space::with_width`): prefer source.
- `pop-os/cosmic-epoch` `8653f82a`: `docs/` holds only `DEBUGGING.md`; `TRADEMARK.md` is the only policy doc.
- `pop-os/docs` (Pop!_OS user manual, last commit 2023-05-12) is end-user help, not design guidance.
- `pop-os/cosmic-design-demo` (last commit 2024-01-08) is an old iced demo, not a spec.
- GitHub org listing (`pop-os`, 347 repos, 2026-12-14): no repo named for design, HIG, guidelines or Figma
  (`cosmic-theme`, `cosmic-theme-bundles`, `cosmic-theme-editor` are theming code). The only HIG request found,
  `pop-os/gnome-shell-extension-pop-cosmic#188` (2021, "Human interface guidelines (HIG) guide for Cosmic / Pop_OS!"),
  is closed with 2 comments and no deliverable. `pop-os/cosmic-epoch#175` (third-party developer docs) is closed.
- system76.com/cosmic/ux: marketing for panels, theming, applets; no design-doc, Figma or HIG link.
- System76 Style & Human Interface Guidelines (https://system76.github.io/shig): copy and terminology only; it does not mention COSMIC and does not cover layout, spacing, navigation or widgets.
- System76 blog describes "literal design" and themeable tokens (spacing, radii, density, accent): marketing, not spec.
- Public Figma files: none found by web search (2026-12-14); absence of evidence, not proof.

**Consequence.** Every "convention" in this repo is derived from (a) libcosmic
defaults and widget implementations, (b) the app template, (c) what official
apps actually do. Each rule is tagged:

- `[lib]`  enforced or defaulted by libcosmic source (cite file)
- `[tmpl]` what the official template does
- `[apps]` observed in N audited official apps (cite audits/)
- `[derived]` our inference; treat as advice, not law

If System76 publishes a HIG, replace the `[derived]` rules first.
