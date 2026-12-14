# COSMIC Player: measured style facts

> Repo `pop-os/cosmic-player` at `bce2f146f6a9f0750459a8376e8e17045953765e`. Paths relative to that repo.
> Pattern notes: [audits/cosmic-player.md](../../audits/cosmic-player.md). Tokens at Standard density from [tokens/spacing.md](../../tokens/spacing.md): xxs=8, xs=12, s=16, m=24, xxxs=4.

## 1. Window
| Item | Value | Source |
|------|-------|--------|
| APP_ID | `com.system76.CosmicPlayer` | `src/main.rs:919` |
| Default size | not set (`Settings::default()`) | `src/main.rs:179` |
| Min size | 360 x 180 | `src/main.rs:181` |
| Border padding | `core.window.border_padding = Some(0)` (video touches window edge) | `src/main.rs:931` |
| Fullscreen | toggles `core.window.show_headerbar = !fullscreen`; Escape exits fullscreen | `src/main.rs:1233`, `1003-1008` |
| Multi-window / single instance | unverified (not grepped in Cargo features) | n/a |

## 2. Header bar
| Slot | Content | Source |
|------|---------|--------|
| start | `menu::menu_bar(...)`: menu roots `File`, `Playback`; `ItemHeight::Dynamic(40)`, `ItemWidth::Uniform(320)`, spacing `space_xxxs` (4) | `src/main.rs:1697-1706`, `src/menu.rs:119-139` |
| center / end | not overridden (empty) | grep `fn header_` shows only `header_start` |
Hidden while fullscreen (above).

## 3. Navigation
Nav bar holds opened media folders as a tree (`nav_model`, `src/main.rs:999`), hidden by default (`nav_bar_set_toggled(false)`, `src/main.rs:971`) and shown when a folder opens (`src/main.rs:603,1050,1225`). Static entry: `Open folder` with `folder-open-symbolic` 16 (`src/main.rs:976-979`); folder/file nodes inserted with indent (`src/main.rs:618,648`). Width: libcosmic default. No tabs/segmented UI.

## 4. Layout metrics
### Token use
| Region | Value | Source |
|--------|-------|--------|
| Control bar container | `.padding([space_xxs, space_xs])` = 8/12, class `WindowBackground`; row spacing `space_xxs` (8) | `src/main.rs:2106-2107,1983` |
| Condensed second row (time + slider) | same padding/spacing | `src/main.rs:2119-2132` |
| Audio-only art layout | spacers `space_s` (16) above/below title block | `src/main.rs:1780,1793` |
| Dropdown item padding | `[space_xxs, space_m]` = 8/24 (not for Speed) | `src/main.rs:1940-1944` |
| Speed row | icon/label spacing `space_xs` (12) | `src/main.rs:1884` |
| Menu item spacing | `space_xxxs` (4) | `src/menu.rs:138` |
| Reserved height under overlay | `space_xxs + 32 + space_xxs` = 48 (+ `space_xxs + 32` = 40 more when condensed) | `src/main.rs:1807-1810` |

### Hardcoded px
| Value | Use | Source |
|-------|-----|--------|
| 24 / 8 | empty-state column spacing / icon-text spacing (`// TODO: use space variables`) | `src/main.rs:1730-1738` |
| 64 | empty-state icon size | `src/main.rs:1739` |
| 256 | audio-only placeholder icon `audio-x-generic-symbolic` | `src/main.rs:1778` |
| 320 | audio-only content column width | `src/main.rs:1815` |
| 240.0 | audio/subtitle/speed popup width | `src/main.rs:1972` |
| `[12.0, 8.0]` | speed row button padding | `src/main.rs:1905` |
| 1 | popup container padding | `src/main.rs:1955` |
| 8.0 / 1.0 | popup border radius / width (non-token; `//TODO: move style to libcosmic`) | `src/main.rs:1953,1965-1966` |
| 16 | all control icon sizes | `src/main.rs:1848,1996,2006,2036,2067,2079,2099` |
| 32 | control height assumed (button height) | `src/main.rs:1807` |
| 0.1 / 0.01 | slider steps (seek / volume) | `src/main.rs:2057` / `src/main.rs:1853` |
| 648 (280+8+360) | condensed breakpoint is libcosmic, not app code | libcosmic `src/core.rs:261` |

## 5. Typography
| Class | Where | Source |
|-------|-------|--------|
| `body` | empty-state text, artist, album, year, Unknown Author | `src/main.rs:1740,1787-1801` |
| `title4` | track title (or `Untitled`) | `src/main.rs:1782-1784` |
| `heading` | popup section labels `Audio`, `Subtitles` | `src/main.rs:1914,1925` |
| plain `text` + `font::mono()` | elapsed/remaining time `HH:MM:SS` | `src/main.rs:2054,2061` |
| plain `text` + `font::bold()` | active speed item | `src/main.rs:1878` |
No `.size()` overrides on text.

## 6. Colors and containers
| Item | Value | Source |
|------|-------|--------|
| Window content bg | `Color::BLACK` for video; `Color::TRANSPARENT` + theme `background.on` text for audio-only | `src/main.rs:1762-1767` |
| Container | custom style via `theme::Container::Custom` | `src/main.rs:2150-2157` |
| Controls bar | `Container::WindowBackground` | `src/main.rs:2107` |
| Popup | custom: component base bg, `on` text, `divider` border 1px, radius 8 | `src/main.rs:1957-1970` |
| Active speed | `accent_color()` for icon and text | `src/main.rs:1889-1893` |
| Speed rows | `theme::Button::MenuItem` | `src/main.rs:1906` |
| Controls | `button::icon` (no explicit class); `suggested` only for `Open file` | `src/main.rs:1742` |

## 7. Dialogs, menus
No `widget::dialog`, no toasts, no context drawer (grep `ContextPage` empty). File pickers use `cosmic::dialog::file_chooser` (`src/main.rs:1108,1172`); picker titles `Open media...`/`Open media folder...` via `.title(fl!(...))` (`src/main.rs:1109,1173`). `settings`/`appearance`/`theme` strings exist in ftl but no consumer found: unverified.

Menu bar (`src/menu.rs:99-137`, strings from `i18n/en/cosmic_player.ftl`):
| Menu | Items |
|------|-------|
| File | Open media... ; Open recent media (submenu, `Clear recent list`) ; Close file ; --- ; Open media folder... ; Open recent media folder (submenu) ; Close media folder (submenu of names) ; --- ; Quit |
| Playback | Next Frame, Previous Frame (video only) ; `A-B Repeat (A)` / `A-B Repeat (B)` / `Clear A-B Repeat` |

## 8. Empty state
Centered column: `folder-symbolic` 64 icon, `text::body` `No video or audio file open`, `button::suggested` `Open file`, with vertical spacers above and below (`src/main.rs:1729-1745`).

## Controls bar (icons)
Order: skip-back (`media-skip-backward-symbolic`, audio) or bundled `jump-backward-10-symbolic` (video); play/pause (`media-playback-start/pause-symbolic`); skip-forward or `jump-forward-10-symbolic`; repeat toggle with Top tooltip (`media-playlist-no-repeat-symbolic` / `media-playlist-repeat-song-symbolic`, tooltips `Repeat disabled`/`Repeat track`); time, Slider, remaining (hidden when condensed, moved to second row); `media-view-subtitles-symbolic`; bundled `playback-speed-symbolic`; `view-fullscreen-symbolic`; volume icon `audio-volume-{muted,low,medium,high}-symbolic` (thresholds 1/3, 2/3) (`src/main.rs:1985-2100`). Speeds: 0.75, 1, 1.25, 1.5, 1.75, 2, 2.25 (`src/main.rs:1861`). Bundled: `res/icons/hicolor/16x16/apps/{jump-backward-10,jump-forward-10,playback-speed}-symbolic.svg` (`src/main.rs:51-57`).
`media-playlist-no-repeat-symbolic`, `-repeat-song-symbolic` and `media-view-subtitles-symbolic` are NOT in `reference/icons-cosmic.txt` (only `media-playlist-repeat-symbolic`).

## 9. Keyboard shortcuts (`src/key_bind.rs:23-30`)
| Keys | Action |
|------|--------|
| F | Fullscreen |
| Alt+Enter | Fullscreen |
| Space | PlayPause |
| Left / Right | SeekBackward / SeekForward |
| `.` / `,` | NextFrame / PreviousFrame |
| A | AbRepeat |
| Escape | leave fullscreen (`src/main.rs:1003`) |
Mouse wheel changes volume (`src/main.rs:1314`); click toggles controls, double-click fullscreen (`src/main.rs:1822-1824`). Menu entries show no accelerators in the bar items list except via `menu::items(key_binds, ..)`.

## 11. Disagreements
- Empty-state spacing 24/8 literals despite `space_m`/`space_xxs` (`src/main.rs:1730`).
- Popup styled by hand (radius 8, 1px divider border) instead of a libcosmic popup class (`src/main.rs:1953`).
- Icon sizes 16 explicit everywhere; icon names missing from the icons list (see Controls).
- Menu item width 320 / height 40 are fixed (`src/menu.rs:136-137`).

## Not verified
- Default window size; nav bar width; multi-window/single-instance features.
- Whether `settings` ftl strings are used anywhere.
- Rendered sizes (nothing built or run).
