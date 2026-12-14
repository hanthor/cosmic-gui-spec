# Nav bar (side navigation)

Enable by returning a model from `Application::nav_model()`; libcosmic builds
the widget, slide animation, condensed toggle and context menu
(`src/app/mod.rs` `nav_bar`, `nav_bar_enabled`).

```rust
let mut nav = nav_bar::Model::default();
nav.insert()
    .text(fl!("page-id", num = 1))
    .data::<Page>(Page::Page1)
    .icon(icon::from_name("applications-science-symbolic"))
    .activate();
```
(`[tmpl]` `init`). Handle selection in `on_nav_select(&mut self, id: nav_bar::Id)`
and call `self.nav.activate(id)`; read page with `self.nav.active_data::<Page>()`.

Optional: `nav_context_menu()` + `on_nav_context(id)` for a right-click menu
(example `libcosmic/examples/nav-context`), `nav_bar_dnd` for drag-and-drop
(`widget/nav_bar.rs:36`), `Core::nav_bar_toggle()` / `nav_bar_set_toggled`
(`core.rs:391,406`).

Geometry `[lib]`: max width 280, collapses below 648 px window width (see
`tokens/sizing.md`). `[derived]` Use it for 3+ top-level sections; for 2-5
peer views of one document use `segmented_button`/`tab_bar` instead. Items
need icons only if they are meaningful; cosmic-settings uses icons throughout.
