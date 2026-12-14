# COSMIC Store: measured style facts

> Repo `pop-os/cosmic-store` at `1fc9007216325d19fafa87037453e79ca25b3592`. Paths are relative to that repo.
> Pattern notes live in [audits/cosmic-store.md](../../audits/cosmic-store.md); this file adds measured numbers only.
> Tokens resolved at Standard density from [tokens/spacing.md](../../tokens/spacing.md): xxxs=4, xxs=8, xs=12, s=16, m=24, l=32, xl=48.

## 1. Window
| Item | Value | Source |
|------|-------|--------|
| APP_ID | `com.system76.CosmicStore` | `src/main.rs:2115` |
| Default size | not set (`Settings::default()`; libcosmic default applies) | `src/main.rs:147` |
| Min size | 420 x 300 | `src/main.rs:149` |
| exit_on_close | false | `src/main.rs:150` |
| Multi-window | feature on; `view_window` returns empty space | `Cargo.toml:59`, audit |
| Single instance | `run_single_instance` | `src/main.rs:173-174`, `Cargo.toml:78` |

## 2. Header bar
| Slot | Content | Source |
|------|---------|--------|
| start | `system-search-symbolic` icon button, `.padding(8)` (literal); when active becomes `search_input` width `Fixed(240.0)` with clear/input/submit | `src/main.rs:2605-2618` |
| center | not overridden | audit |
| end | optional `indeterminate_circular().size(20.0)` busy spinner, then tooltip (Bottom) `Manage repositories` around `application-menu-symbolic` icon button | `src/main.rs:2627-2645` |
| GStreamer mode | both start and end empty | `src/main.rs:2621`, `2650` |

`system-search-symbolic` and `application-menu-symbolic` exist in `reference/icons-cosmic.txt`. Header density: default (no override).

## 3. Navigation
Nav bar present (`nav_model`, `src/main.rs:2273`), default libcosmic width (no override). No tabs, no segmented control in main UI (one `SingleSelectModel` for the applet placement dialog, `src/main.rs:2173`).
All nav icons are bundled by the app at 16px (`src/icon_cache.rs:25,40`; `src/nav.rs:120-131`). No dividers between items; order is flat (`src/nav.rs:63-76`).

Items in order (flat, no dividers), label then icon `store-<x>-symbolic`: Explore (default, `store-home-symbolic`), Create, Work, Develop, Learn, Game, Relax, Socialize, Utilities, Applets, `Installed apps` (`store-installed-symbolic`), Updates (`src/nav.rs:63-76,85-98,120-131`; strings `i18n/en/cosmic_store.ftl`, keys explore..updates).

## 4. Layout metrics
Constants: `CARD_TEXT_WIDTH`=180, `ICON_SIZE_SEARCH`=64, `ICON_SIZE_PACKAGE`=64, `ICON_SIZE_DETAILS`=128, `MAX_GRID_WIDTH`=1600.0, `MAX_RESULTS`=100 (`src/main.rs:99-104`).

### Token use
| Region | Value | Source |
|--------|-------|--------|
| Page column spacing | `space_xxs` (8) | `src/main.rs:2670` |
| Page content padding | `[0, space_xl, space_m, space_xl]` = 0/48/24/48; back button row `[0, xl, 0, xl]`; `max_width(1600)` centered | `src/main.rs:2674-2683` |
| Section title padding | `[0, space_s]` = 0/16 | `src/view.rs:503` |
| Grid column/row spacing | `space_xxs` (8) | `src/view.rs:148-149`, `src/search.rs:237` |
| Grid width | window width minus `2*space_s` (32) | `src/main.rs:1227` |
| Card width (min item) | 64 + `space_xs` 12 + 180 + `2*space_s` 32 = 288 | `src/view.rs:148`, `src/search.rs:236` |
| Package card inner | `.padding([space_xxs, space_s])` = 8/16; row spacing `space_xs` (12) | `src/view.rs:135,140` |
| Card height (package) | 21+21+`space_xs`+32+2*`space_xxs` = 102 | `src/view.rs:95` |
| Card height (search) | 21+21+`space_xxs`+17+2*`space_xxs` = 83 | `src/search.rs:319` |
| App page sections | `space_m` (24) header gap; buttons `space_xs`; summary-to-buttons spacer `space_s` | `src/view.rs:518,541-548` |
| App page lists | addon/release/license/url columns `space_xxxs` (4); addon row padding `[space_xxs, 0]` | `src/view.rs:693-696,729,751,806` |
| Updates empty state | `.spacing(space_s)`, `.padding([space_l, 0])` = 32/0 | `src/view.rs:1041-1042` |
| Applets empty state spacers | `space_m` (24), `space_l` (32) | `src/view.rs:1218-1226` |
| Progress footer | padding `[space_xxs, space_xs]` = 8/12; spacers `space_xs`, `space_s`; layer Primary | `src/main.rs:2579-2597` |
| Context drawer pages | `space_m` (24) operations; `space_s` (16) release notes; repositories `space_xxs` (8) | `src/main.rs:1803,1864,1910,2076` |

### Hardcoded px
| Value | Use | Source |
|-------|-----|--------|
| 17 | tag row height | `src/view.rs:83` |
| 21 | heading and body line heights in cards | `src/view.rs:100,104` |
| 32 | card controls row height; divider height | `src/view.rs:112,612,620` |
| 4.0 / 16 / 320.0 | progress bar girth (`//TODO: get height from theme?`) / gallery icons / screenshot height | `src/main.rs:1763,2572`; `src/view.rs:418`; `src/view.rs:634` |
| 240.0 | search input width | `src/main.rs:2607` |
| 64 | dialog icon size | `src/main.rs:2416,2426,2482,2702` |

## 5. Typography
| Class | Where | Source |
|-------|-------|--------|
| `title2` | page titles (Installed, Updates, category pages), app name on details page | `src/view.rs:965,1056,1192,538` |
| `title4` | explore section titles, Addons/Release/Licenses headings, system-update heading | `src/view.rs:853,694,730,752`, `src/main.rs:1861` |
| `heading` | card app name, developer value, downloads value, gallery caption | `src/view.rs:98,573,583,413` |
| `body` | card summary, description, release text, empty text | `src/view.rs:102,690,739` |
| `caption` | card tags (downloads, developer), screenshot caption, search result summary | `src/view.rs:56,72,669`, `src/main.rs:2757` |
| plain `widget::text` | summary on details page, status text | `src/view.rs:539`, `src/main.rs:1773` |
No `.size()` font overrides found; cards use `Ellipsize::End(Lines(1))` (`src/view.rs:99,103`).

## 6. Colors and containers
| Item | Value | Source |
|------|-------|--------|
| Card | `theme::Container::Card` around icon area | `src/view.rs:131` |
| Addon list | `.style(theme::Container::Transparent)` on list column | `src/view.rs:697` |
| Progress footer | `layer_container` with `Layer::Primary` | `src/main.rs:2595-2598` |
| Gallery backdrop | `Container::custom`, `bg_color()` alpha 0.9 (non-token alpha) | `src/view.rs:477-485` |
Buttons: `suggested` (Open, Place on desktop, primary Install), `standard` (Update, Uninstall, Install alt, Cancel, Dismiss, Update all), `destructive` (Remove, Uninstall in dialog), `text` (Back, Add, Remove in lists, View more), `link` (Details, license/url links) (`src/view.rs:260-295`, `src/main.rs:2085-2495`).

## 7. Dialogs, drawers, toasts
Dialog: `widget::dialog().title().body().icon(...).primary_action().secondary_action()`; destructive is primary, Cancel secondary (`src/main.rs:2476-2500`).
| Dialog | Title (en) | Buttons | Source |
|--------|-----------|---------|--------|
| Failed operation / repo add error | operation text / `"Failed to add repository"` | Cancel (primary standard); icon dialog-error 64 | `src/main.rs:2414-2429` |
| Repository remove | `Remove "{name}" repository?` + scrollable list | destructive `Remove`, `Cancel` | `src/main.rs:2446-2470`, ftl |
| Uninstall | `Uninstall {name}?`; body `Uninstalling {name} will delete its data.` (flatpak: `...will keep its documents and data.`); checkbox `Permanently delete app data` (flatpak only) | destructive `Uninstall`, `Cancel`; icon is app id 64 | `src/main.rs:2476-2500` |
| Place applet | `Place applet`; `Choose where to add the applet before refining its position.` | suggested `Place and refine`, `Cancel`; segmented `Panel`/`Dock` | `src/main.rs:2503-2515` |
| Codec (GStreamer mode) | `Install additional packages?` | suggested `Install`, `Cancel`/`Close`; dialog-question 64 | `src/main.rs:2702-2805` |
Context drawers (`src/main.rs:2374-2395`): `Operations` (sections Pending/Failed/Complete), `Settings` (section `Appearance`, item `Theme` dropdown Match desktop/Dark/Light, `src/view.rs:374-390`), release notes (title = app name; `Latest version`), `Software repositories` (sections `Recommended Flatpak sources`, `Custom Flatpak sources`, button `Import`).
Menus: none (no menu bar). Toasts: none found. Bottom footer: progress bar + `Details` link + `Dismiss message` button (`src/main.rs:2579-2593`).

## 8. Empty states
| Case | Text | Widget | Source |
|------|------|--------|--------|
| Installed empty | `No installed applications.` | plain text in column | `src/view.rs:972` |
| Updates empty | `All installed applications are up to date.` + `Check for updates` button | centered column body, `space_s` | `src/view.rs:1041-1050` |
| Applets without Flathub | `Please enable Flathub and COSMIC Flatpak to see available applets.` + `Manage repositories` | text + standard button | `src/view.rs:1219-1221` |
| Loading | spinner + text, `space_s` | `loading_indicator` | `src/view.rs:164-172` |

## 9. Keyboard shortcuts (`src/key_bind.rs:55-56`)
| Keys | Action |
|------|--------|
| Ctrl+F | SearchActivate |
| Ctrl+Q | WindowClose |
| Escape | `on_escape`: closes in order gallery, context drawer, search, app page, explore page (`src/main.rs:2307-2335`) |

## 10. Settings
Only the `Settings` context drawer: one section `Appearance` with one item `Theme` (dropdown). Uses `settings::view_column` (`src/view.rs:370`).

## 11. Disagreements with libcosmic defaults / tokens
- Literal px for card internals (17/21/32 line heights) instead of tokens; card heights computed from them (`src/view.rs:95`, `src/search.rs:319`).
- Search icon button `.padding(8)` literal where `space_xxs` is 8 only at Standard density (`src/main.rs:2616`).
- Progress bar girth 4.0 literal with TODO (`src/main.rs:1763`).
- Gallery backdrop alpha 0.9 is not a token (`src/view.rs:480`).
- Content padding of `space_xl` (48) is larger than typical `space_s` page padding in the template.
- 16 px icons for nav are bundled custom `store-*-symbolic` (not in icons-cosmic.txt; unverified there).

## Not verified
- Rendered sizes and nav width (nothing built or run).
- Default window size (libcosmic default not traced); decorations/resizable (no override found).
- No-results widget type; whether `store-*` icons appear in `reference/icons-cosmic.txt`.
