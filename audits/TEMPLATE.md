# Audit: <App Name>

> **App ID**: com.system76.Example · **Language**: Rust (libcosmic) · **Source**: <repo url>
> **Source commit**: `<full sha>` (<commit date>) · **Audited**: YYYY-MM-DD
> **libcosmic dependency**: <git ref / rev from Cargo.toml or Cargo.lock> · **UI files**: none (UI is Rust `view()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

## Window architecture

Which `cosmic::Application` hooks the app overrides and what each returns
(`nav_model`, `header_start/center/end`, `context_drawer`, `dialog`, `footer`,
`view`, `subscription`, `on_escape`, ...). Top 3-4 levels only:

```
Application (APP_ID, Settings size_limits min WxH)
├── header_start: ...
├── nav_model: ... | none
├── view(): ...
└── context_drawer(): ...
```

## Key patterns (3-8)

### <Pattern name>
- **API**: `cosmic::widget::...`
- **Where**: `src/app.rs:42`
- **Snippet** (<=15 lines, quoted verbatim):
```rust
```
- **Why it matters / when to copy it**: one sentence.

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | | |
| Min / default window size | | |
| Nav bar / tabs / none | | |
| Context drawer pages | | |
| Dialogs (`dialog()` / `widget::dialog`) | | |
| Config (cosmic-config id, `#[version]`) | | |
| i18n (`fl!`, `i18n/` languages) | | |
| Desktop entry keys beyond the basics | | |
| Metainfo `<provides>` | | |
| Feature flags in Cargo.toml (`a11y`, `wgpu`, `xdg-portal`, ...) | | |
| Hard-coded sizes vs `theme::spacing()` | | |

## Deviations and novel findings

Things that contradict or extend the skills/tokens (and whether they look
deliberate). Write "none found" rather than padding.

## Not verified

What you could not check (did not build, did not run, behaviour inferred).
