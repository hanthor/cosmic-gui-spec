# There is no official COSMIC HIG (state of knowledge)

Checked 2026-12-14:

- libcosmic README links only API docs (`pop-os.github.io/libcosmic/cosmic/`),
  the book, and two templates. No design-guidelines link.
- libcosmic book: fetched copy shows an Introduction chapter only; mentions
  "COSMIC's design language" in passing, no HIG section found.
- `pop-os/cosmic-epoch` contains `docs/DEBUGGING.md` only; no design docs.
- System76 Style & Human Interface Guidelines (https://system76.github.io/shig):
  exists, covers dialog copy ("Primary Text / Secondary Text / Actions"),
  terminology and units, third-party brand names. States it is heavily
  influenced by the elementary HIG. It does **not** mention COSMIC and was
  not found to cover layout, spacing, navigation or widgets.
- System76 blog posts (not fetched in full) describe literal design and
  themeable tokens (spacing, radii, density, accent). Marketing, not spec.

**Consequence.** Every "convention" in this repo is derived from (a) libcosmic
defaults and widget implementations, (b) the app template, (c) what official
apps actually do. Each rule is tagged:

- `[lib]`  enforced or defaulted by libcosmic source (cite file)
- `[tmpl]` what the official template does
- `[apps]` observed in N audited official apps (cite audits/)
- `[derived]` our inference; treat as advice, not law

If System76 publishes a HIG, replace the `[derived]` rules first.
