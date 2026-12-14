# Popover

`widget::popover(content).popup(element).position(popover::Position::Bottom)`
(`src/widget/popover.rs:16-82`). Other builder methods: `.modal(bool)`,
`.on_close(msg)`, `.id(..)`. `Position::{Center, Bottom, Top, Point(Point)}`.
In-window overlay (e.g. location-bar completions, cosmic-files `tab.rs:3154`;
player controls, cosmic-player `main.rs:1826`). For a panel applet's popup
window use the surface API instead (`skills/applets`). For option lists use
`widget::dropdown(&options, selected, on_selected)` (`dropdown/mod.rs:23`).
