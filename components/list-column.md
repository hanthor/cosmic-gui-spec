# List column

`widget::list_column()` (`src/widget/list/list_column.rs:109`) : a card-style
vertical list with dividers; `.add(item)`, `.list_item_padding(..)`,
`.divider_padding(..)`, `.style(..)`. `list::button(content).on_press(msg).selected(bool)`
for selectable rows (`:28-49`). This is the container `settings::section` is
built on. Use for homogeneous rows (accounts, devices). Large or virtual lists
need `widget::table`/scrollable instead (not covered here: unverified).
