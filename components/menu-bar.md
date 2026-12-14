# Menu bar and key binds

Not a native/global menu: an in-window `menu::bar` in `header_start`.
Types: `menu::Tree` (tree node), `menu::root(label)`, `menu::items(&key_binds, vec![menu::Item::Button(label, icon_opt, Action)])`,
`menu::KeyBind`, `menu::Action` trait (`src/widget/menu.rs:57-76`).

Implement `menu::action::MenuAction` for your action enum, mapping to
`Message` (see template bottom of `app.rs`). Keep a
`HashMap<menu::KeyBind, MenuAction>` and match it in a keyboard subscription so
shortcuts shown in menus are the ones that work (cosmic-files/edit/term do this
`[apps]`; see their audits for the exact subscription code).
`menu::Item` variants (`menu_tree.rs:172`): `Button(label, Option<icon>, action)`,
`ButtonDisabled`, `CheckBox(label, Option<icon>, bool, action)`, `Folder(label, items)`,
`Divider`, `Entry(Entry)`.
Overflow: `widget::responsive_menu_bar()` (`src/widget/responsive_menu_bar.rs:11`)
collapses the bar when narrow; the audited cosmic-files, cosmic-edit and
cosmic-term all use it in `header_start` (see audits). A menu bar is optional.
