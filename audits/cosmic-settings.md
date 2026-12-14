# Audit: COSMIC Settings

> **App ID**: com.system76.CosmicSettings · **Language**: Rust (libcosmic) · **Source**: https://github.com/pop-os/cosmic-settings
> **Source commit**: `8ae4259182df322271f9f04f4ea5723ec084c0b7` (2026-12-11) · **Audited**: 2026-12-14
> **libcosmic dependency**: workspace git dep `https://github.com/pop-os/libcosmic` (Cargo.toml:`[workspace.dependencies.libcosmic]`, no rev), locked at `3479b2fdd44c91d573628afd28888beefbb62ddc` (Cargo.lock:4551-4553) · **UI files**: none (UI is Rust `view()` code)

This is a *pattern-harvest* audit: what the app does, and which libcosmic
patterns it demonstrates, so skills and components can cite it. Every claim
carries a `path:line` reference **at the commit above**. Line numbers drift:
re-grep the quoted symbol if the line no longer matches.

Scope: workspace members `cosmic-settings` (app shell, `app.rs` 1322 lines), `page` (the `cosmic-settings-page` crate: `Page` trait, `Binder`, `Section`), plus pages `desktop/appearance`, `display`, `desktop/window_management`, and the `desktop` parent page. Paths below are relative to the repo root; app shell is `cosmic-settings/src/`.

## Window architecture

```
Application (APP_ID app.rs:201; Settings size_limits min 360x300 main.rs:242-243)
├── header_start (app.rs:270): search icon button <-> search_input (240px)
├── header_end / header_center: not overridden
├── nav_model (app.rs:266): Some(&self.nav_model); one entry per top-level page, data = page::Entity
├── view (app.rs:944): search_view | page_view(sections) | sub_page_view(sub_pages) | empty space
├── context_drawer (app.rs:963): delegates to active page's context_drawer(), else context_drawer_disabled()
├── dialog (app.rs:977): delegates to active page's dialog()
├── on_search (app.rs:314), on_escape (app.rs:297), on_nav_select (app.rs:306), on_app_exit (app.rs:292)
├── dbus_activation (app.rs:930): ActivateAction -> PageCommands -> activate_page
├── system_theme_update (app.rs:983): forwards new theme to accessibility page
├── view_window (app.rs:959): panic!("unknown window ID")
└── subscription (app.rs:319): wayland output events, type-to-search, panel/dock/comp config watchers, active page's own subscription
```

No `footer` override (not in the `fn` list at app.rs:203-1005). No menu bar.

## Key patterns (3-8)

### Page trait + Binder: pages as registered objects, nav and content generated from them
- **API**: `cosmic_settings_page::{Page, AutoBind, Binder, Info, Insert}`
- **Where**: `page/src/lib.rs:29`, `page/src/binder.rs:12,97,242`, `cosmic-settings/src/app.rs:1077-1099`
- **Snippet** (app shell registers a page and its nav entry in one call):
```rust
        let id = self.pages.register::<P>().id();
        self.navbar_insert(id);

        page::Insert {
            model: &mut self.pages,
            id,
        }
```
- **Why it matters**: a `Page<Message>` (trait with default no-op hooks: `info`, `content`, `context_drawer`, `header`, `dialog`, `file_chooser`, `header_view`, `on_context_drawer_close`, `on_enter`, `on_leave`, `subscription`, `set_id`, `title`, lib.rs:29-96) is the unit; the Binder is a slotmap keyed by `Entity` with typed lookup (`page::<P>()`, binder.rs:142) and sub-page trees (`Insert::sub_page`, insert.rs:29). The app shell stays generic; each page owns its drawer, dialog and subscription. Pages are feature-gated at registration (`#[cfg(feature = "page-display")]` etc., `insert_page` calls at app.rs:232-248).

### Sections: searchable, lazily-viewed units of a page
- **API**: `page::Section::default().title().descriptions(slab).view::<Page>(|binder, page, section| ..)`, `.show_while::<Page>(..)`
- **Where**: `page/src/section.rs:22-35` (struct), `:58` (`search_matches`), `:98` (`view`); `cosmic-settings/src/utils.rs:53` (`slab!` macro)
- **Snippet** (`cosmic-settings/src/pages/desktop/appearance/mod.rs:904-915`):
```rust
    crate::slab!(descriptions {
        comfortable = fl!("interface-density", "comfortable");
        compact = fl!("interface-density", "compact");
        spacious = fl!("interface-density", "spacious");
    });

    Section::default()
        .title(fl!("interface-density"))
        .descriptions(descriptions)
        .view::<Page>(move |_binder, page, section| {
            let descriptions = &section.descriptions;

            settings::section()
                .title(&section.title)
                .add(settings::item::builder(&descriptions[compact]).radio(
```
- **Why it matters**: the `descriptions` slab is the search index: every user-visible label is registered once, used both to render and to match a search regex. A page's `content()` returns `Vec<section::Entity>` (appearance/mod.rs:832-849 returns 7 sections). View closures downcast the `dyn Page` to the concrete model and `panic!` on mismatch (section.rs:77-110).

### Search over sections, results rendered with the real section views
- **API**: `Binder::search(&Regex)`, `Application::on_search`, type-to-search subscription
- **Where**: `page/src/binder.rs:223`, `cosmic-settings/src/app.rs:1159-1228`, `:1236-1268`, `:314`, `:337-344`
- **Snippet** (`app.rs:337-344`):
```rust
                iced::Event::Keyboard(keyboard::Event::KeyPressed {
                    key: keyboard::Key::Character(c),
                    modifiers: m,
                    ..
                }) if status == event::Status::Ignored && !m.control() && !m.alt() && !m.logo() => {
                    Some(Message::SearchActivateWith(c.to_string()))
                }
```
- **Why it matters**: the user input is compiled as a case-insensitive regex with `size_limit(16 * 1024)` (app.rs:1169-1173); invalid regex silently yields no new results. Search results call the very same `view_fn` of each matched section (app.rs:1247-1253), and pages that gain results get `on_enter` called while pages that drop out get `on_leave` (app.rs:1184-1213), so sections work in isolation from their page chrome.

### Context drawer owned by the page, opened by message to the shell
- **API**: `Page::context_drawer`, `widget::context_drawer(content, on_close).title(..)`, `Message::OpenContextDrawer(Entity)`, `cosmic::widget::context_drawer_disabled()`
- **Where**: `cosmic-settings/src/app.rs:905-908`, `:963-975`, `:1067-1075`; appearance `drawer.rs:461-483`, `appearance/mod.rs:460-468,898-901`
- **Snippet** (`app.rs:963-975`):
```rust
    fn context_drawer(&self) -> ContextDrawer<'_, Message> {
        self.active_context_page
            .map(|context_page| {
                let cd = self.pages.context_drawer(context_page).map(Message::from);

                if let Some(title) = self.context_title.as_ref() {
                    cd.title(title)
                } else {
                    cd
                }
            })
            .unwrap_or_else(|| cosmic::widget::context_drawer_disabled())
    }
```
- **Why it matters**: the shell stores only `active_context_page: Option<Entity>`; the page keeps its own `context_view: Option<ContextView>` (appearance/mod.rs:39-52, 58) with 11 variants (colour pickers, font lists, icon/cursor themes, shadow and corners). Closing sends `pages::Message::CloseContextDrawer` (drawer.rs:481; handled app.rs:418), which calls `on_context_drawer_close` on the page (app.rs:1067-1075). `activate_page` closes any open drawer when the page changes (app.rs:1015).

### Sub-page navigation with a back-link header and page-list pages
- **API**: `Insert::sub_page`, `sub_page_header`, `page_list_item`, `go_next_item`
- **Where**: `cosmic-settings/src/pages/desktop/mod.rs:34-62`, `app.rs:1101-1157,1270-1298`, `cosmic-settings/src/widget/mod.rs:164-185`
- **Snippet** (`pages/desktop/mod.rs:34-41`):
```rust
    fn sub_pages(
        mut page: page::Insert<crate::pages::Message>,
    ) -> page::Insert<crate::pages::Message> {
        page = page.sub_page::<wallpaper::Page>();
        page = page.sub_page::<appearance::Page>();

        #[cfg(feature = "wayland")]
        {
```
- **Why it matters**: the nav bar holds only top-level pages; a page with sub-pages and no `content` renders as a list (`sub_page_view`); `activate_navbar` highlights the parent for a sub-page (app.rs:1057-1065). The back header is a link-class icon button labelled with the parent title (widget/mod.rs:169-175).

### Settings widgets and a countdown confirm dialog (display page)
- **API**: `settings::section().title().add(settings::item::builder(..).toggler/.radio/.control)`, `widget::settings::item(label, widget)`, `dropdown::popup_dropdown`, `widget::dialog()`
- **Where**: appearance/mod.rs:904-930 (radio), `:1001` (toggler with description), `:956-967` (`spin_button`); display/mod.rs:1273-1285 (popup_dropdown), `:462-476` (dialog)
- **Snippet** (`display/mod.rs:462-476`):
```rust
    fn dialog(&self) -> Option<Element<'_, pages::Message>> {
        self.dialog?;
        let element = widget::dialog()
            .title(fl!("dialog", "title"))
            .body(fl!("dialog", "change-prompt", time = self.dialog_countdown))
            .primary_action(
                widget::button::suggested(fl!("dialog", "keep-changes"))
                    .on_press(pages::Message::Displays(Message::DialogComplete)),
            )
            .secondary_action(
                widget::button::standard(fl!("dialog", "revert-settings"))
                    .on_press(pages::Message::Displays(Message::DialogCancel)),
            )
            .into();
```
- **Why it matters**: revert-on-timeout confirmation (`dialog_countdown = 10`, display/mod.rs:729, decremented around :533) is the model for risky system changes. Popup dropdowns pass `window::Id::RESERVED` and `Message::Surface` plus a mapping closure (display/mod.rs:1276-1283), the required wiring for `popup_dropdown` in this libcosmic revision. App-level `Message::Surface(a)` is forwarded as `cosmic::Action::Surface(a)` (app.rs:921-923).

## Vitals table

| Property | Value | Where |
|----------|-------|-------|
| APP_ID | `com.system76.CosmicSettings` | cosmic-settings/src/app.rs:201 |
| Min / default window size | min 360x300 via `Limits::NONE.min_width(360.0).min_height(300.0)`; no default size | main.rs:242-243 |
| Nav bar / tabs / none | Nav bar of top-level pages (`nav_bar::Model`, data = `page::Entity`); display page uses a `tab_bar::horizontal` for multi-monitor switching | app.rs:266, 1089-1099; display/mod.rs:1372 |
| Context drawer pages | Per-page; appearance has 11 `ContextView` variants; display's drawer is commented out | appearance/mod.rs:39-52; display/mod.rs:444-450 |
| Dialogs (`dialog()` / `widget::dialog`) | shell delegates to `page.dialog()`; appearance (rename/import theme bundle) and display (revert countdown) | app.rs:977; appearance/mod.rs:821-830; display/mod.rs:462 |
| Config (cosmic-config id, `#[version]`) | hand-written wrapper, no derive/`#[version]`: `Config::new(NAME, 1)` and `Config::new_state(NAME, 1)` with `NAME = "com.system76.CosmicSettings"`; state key `active_page` (default "desktop"), config keys `accent_palette_dark/light`; panics if either handler fails | cosmic-settings/src/config.rs:6-9, 28-40 |
| `watch_config` | 4 call sites: CosmicPanel.Panel, CosmicPanel.Dock, CosmicComp (app.rs:352-381), and `CosmicTheme.Mode` in the appearance page's `subscription` (appearance/mod.rs:887-895) | grep `watch_config` |
| i18n (`fl!`, `i18n/` languages) | own `fl!` macro (localize.rs:27-36) over `i18n_embed_fl::fl!`; `#[folder = "../i18n/"]` shared at repo root; 78 language dirs, single file `i18n/en/cosmic_settings.ftl` (950 non-empty lines); `DesktopLanguageRequester` select (main.rs:256-262) | localize.rs:9-10, i18n.toml |
| Desktop entry keys beyond the basics | Main entry: `OnlyShowIn=COSMIC`, `StartupNotify=true`, `Categories=COSMIC`. 32 files in `resources/applications/`; per-page entries (e.g. `Appearance.desktop`) use `Exec=cosmic-settings appearance`, `NoDisplay=true`, `Keywords` with `COSMIC;` first. No `DBusActivatable`. Generated by `xdgen` from Fluent ids in build.rs | resources/applications/*.desktop, cosmic-settings/build.rs:5-19 |
| Metainfo `<provides>` | only `<binaries><binary>cosmic-settings</binary>` (as shipped; `appstreamcli` wants `<binary>` directly under `<provides>`); `<launchable type="desktop-id">com.system76.CosmicSettings.desktop</launchable>` | resources/com.system76.CosmicSettings.metainfo.xml:45-49, 43 |
| Feature flags in Cargo.toml | libcosmic: `dbus-config desktop multi-window winit tokio qr_code` (workspace). App default: `a11y avif linux single-instance wgpu systemd`; `linux` bundles the `page-*` features plus `xdg-portal wayland`; `pop-os`, `openrc`, `gettext` optional | Cargo.toml `[workspace.dependencies.libcosmic]`; cosmic-settings/Cargo.toml:127-145 |
| Hard-coded sizes vs `theme::spacing()` | Mixed, theme-leaning: 52 `theme::spacing()` occurrences, 8 `theme::active().cosmic()` accesses, 10 `.space_*()` method calls across `cosmic-settings/src`. Literals: 42 `.padding(<n>)`/`.padding([n..])`, 45 `.spacing(<n>)`, 57 `Length::Fixed(<n>)`. Examples: `.padding(8)` (app.rs:284), `.spacing(16)` (appearance/colors_and_style.rs:218), `.spacing(22)` (wallpaper/mod.rs:1524), `.spacing(8)`/`.spacing(16)` (input/keyboard/shortcuts/common.rs:911,916), `.spacing(4)`/`.spacing(6)` in `sub_page_header` (widget/mod.rs:173,182) | grep counts over `cosmic-settings/src` |

## Keyboard shortcut handling

There is no app-level key bind table and no `menu::KeyBind`. Two mechanisms: (1) the `Application::on_search` hook (app.rs:314), which libcosmic presumably triggers from its own search shortcut (unverified: the trigger lives in libcosmic, not read here); (2) a global `event::listen_with` that turns any plain character key (no ctrl/alt/logo) with `Status::Ignored` into `SearchActivateWith(c)` (app.rs:337-344), handled at app.rs:404-405 by `on_search().chain(search_changed(phrase))`. `on_escape` only cancels search (app.rs:297-304).

## Deviations and novel findings

- **Layout helper uses hard-coded zeros plus theme spacing**: `page_container` caps content at `max_width(800)` and switches padding between `space_s` and `space_l` on `core.is_condensed()` (app.rs:1300-1321), a good responsive reference. The same file hard-codes `Length::Fixed(240.0)` for the search field (app.rs:275) and `.padding(8)` for the search button (app.rs:284), the same values as cosmic-store's search UI.
- **Nav bar is the only navigation**; sub-pages are reached via list pages and back-link headers, not via nav items. Last page persists in a separate `cosmic-config` *state* file (`new_state`, config.rs:35) rather than the config.
- **Config handlers `panic!` on failure** (config.rs:28-41), unlike cosmic-store's graceful fallback.
- **Pages write other apps' configs directly** (e.g. `Config::new("com.system76.CosmicComp", 1).unwrap()`, window_management.rs:46; `cosmic::config::CosmicTk::config()` set_show_maximize, window_management.rs:173-177), with a debounced write for the focus-follows-cursor delay (comment at window_management.rs:145).
- **Wide use of `cfg(feature = ...)` per page**, so the shell compiles with a subset of pages; the type `Message` enum in `pages/mod.rs:28+` has one variant per page/sub-page message type (e.g. `Appearance`, `AppearanceTheme` both map to appearance messages, pages/mod.rs:40-41).
- **Executor is `executor::single::Executor`** (app.rs:197), where cosmic-store uses `executor::multi::Executor` (store main.rs:2106).
- **`view_window` panics** on unknown window IDs (app.rs:959-961); the store returns an empty widget instead.
- **Mixed `on_enter` definitions**: the display page defines `on_enter` twice under `#[cfg(feature = "test")]` / `not(...)` (display/mod.rs:237 and 392).
- **CLI subcommands double as deep links**: `PageCommands` (main.rs) -> `subtask_to_page` for both CLI arg and D-Bus `ActivateAction` (app.rs:74, 211-241, 930-941), and appearance `import/export` runs headless before the GUI starts (main.rs:229-238).
- **Window title updated per page** via a message round-trip (`SetWindowTitle`, app.rs:396, 1042-1055): "<page> - COSMIC Settings".

## Not verified

Did not build or run. Only appearance, display, window_management and desktop pages were read; the remaining ~20 pages (networking, sound, input, power, etc.) were not opened. Which libcosmic shortcut calls `on_search` was not checked. Counts of hard-coded literals are raw grep line counts over `cosmic-settings/src` (including `pages/`), not deduplicated or AST-based; the pattern `\.padding\(\[?[0-9]` includes array forms. The workspace crates `pages/sound`, `pages/wallpapers` and `subscriptions/*` were not audited.
