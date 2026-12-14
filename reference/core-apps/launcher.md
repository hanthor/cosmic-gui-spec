# COSMIC Launcher: measured style facts

> Repo `pop-os/cosmic-launcher` at `778f8945de7ed348c27f46ce640a3ecb28de993a`. Paths relative to that repo.
> Pattern notes: [audits/cosmic-launcher.md](../../audits/cosmic-launcher.md). Tokens: [tokens/spacing.md](../../tokens/spacing.md) (Standard: xxs=8, m=24), [tokens/radii.md](../../tokens/radii.md) (Round: radius_s=8, radius_m=16).
> The launcher is a layer-shell overlay: no header bar, no nav, no tabs, no dialogs, no settings, no menu bar. Sections 2, 3, 10 are n/a.

## 1. Window
| Item | Value | Source |
|------|-------|--------|
| APP_ID | `com.system76.CosmicLauncher` | `src/app.rs:372` |
| Surface | wlr layer surface, `Anchor::TOP`, `KeyboardInteractivity::Exclusive`, `exclusive_zone: -1`, namespace `launcher` | `src/app.rs:257-267` |
| Size limits | min 1x1, max_width 600 | `src/app.rs:264` |
| Top margin | `margin + 16` (px literal; margin pushed below overlapping layers) | `src/app.rs:358`, `313-325` |
| Main window | none: `no_main_window(true)`, `view()` is `unreachable!` | `src/app.rs:120`, `926` |
| Settings | `client_decorations(true)`, `default_text_size(16.0)`, `scale_factor(1.0)`, `exit_on_close(false)` | `src/app.rs:114-121` |
| Single instance | `run_single_instance` | `src/app.rs:113` |
| Context menu | xdg popup, max 300 x 800, anchor/gravity Right, grab | `src/app.rs:551-558` |
| Hidden dummy | bottom layer surface anchored TOP, no keyboard | `src/app.rs:227-239` |

## 4. Layout metrics
### Hardcoded px (the launcher uses almost no tokens)
| Value | Use | Source |
|-------|-----|--------|
| 600 | search input width, content column `max_width` and fixed width in alt-tab | `src/app.rs:944,1134-1140` |
| 16 | column spacing between input and list (both modes); also top margin | `src/app.rs:1135,1143,358` |
| `[24, 32]` | outer window container padding (vertical 24, horizontal 32) | `src/app.rs:1178` |
| `[8, 24]` | result button padding | `src/app.rs:1063` |
| 8 | spacing inside a result row | `src/app.rs:1058` |
| 32 x 32 | app icon (requested at size 64 and downscaled) | `src/app.rs:1024-1025`, `618-642` |
| 16 x 16 | category/window-kind icon (hidden in alt-tab) | `src/app.rs:1011-1012` |
| 504 | list `max_height` once more than `SCROLL_MIN`=8 results | `src/app.rs:66,1146-1148` |
| `[8, 0]` | context menu list padding | `src/app.rs:1207` |
| 1.0 | context menu border width; window border width | `src/app.rs:1217,1171` |
| 1 x 1 | empty placeholder surfaces | `src/app.rs:1197-1199,1236` |

### Token use
| Value | Use | Source |
|-------|-----|--------|
| `[space_xxs, space_m]` = 8/24 | context menu item padding (`menu_control_padding`) | `src/app.rs:135-139` |
| `radius_s` mapped `x < 4 ? x : x + 4` = 12 at Round | outer window radius (non-token adjustment) | `src/app.rs:1161` |
| `radius_s` (8) | result button hover/focus radius | `src/app.rs:1067,1081,1096,1107` |
| `radius_m` (16) | context menu radius | `src/app.rs:1219` |
Result list: `components::list::column`, spacing 0, padding zero by default (`src/components/list.rs:41-42`), rows separated by `divider::horizontal::light()` except after the last (`src/app.rs:1125-1128`).

## 5. Typography
| Class | Where | Source |
|-------|-------|--------|
| `text::body` | result name (one line per `\n`, ellipsized 1 line) | `src/app.rs:960-962` |
| `text::caption` | result description (ellipsized 1 line) | `src/app.rs:976-978` |
| `text::body` | shortcut label `Ctrl + N` right-aligned, first 10 rows only (`(i+1)%10`) | `src/app.rs:1033-1034` |
| `text::body` | context menu entries | `src/app.rs:1203` |
For window results name and description are swapped (`item.window.is_some()`, `src/app.rs:950-953`). Default text size forced to 16.0 (`src/app.rs:118`).

## 6. Colors and containers
| Item | Value | Source |
|------|-------|--------|
| Window container | `Container::Custom`: bg `background(transparent).base`, text/icon `on_bg_color`, border 1px `bg_divider()`, no shadow | `src/app.rs:1159-1176` |
| Text color | custom `Text::Custom` with `on_bg_color`, selection fill `accent_color`, selected text `on_accent_color` | `src/app.rs:964-970` |
| Category icon | `Svg::Custom` tinted `on_bg_color` | `src/app.rs:1013-1017` |
| Search input | `TextInput::Custom` forcing the focused Search style in every state (`disabled` uses disabled), `.always_active()` | `src/app.rs:937-947` |
| Result button | `Button::Custom` built from `Button::Text` hovered/active/disabled/pressed with radius_s; focused row (keyboard or hover) uses hovered style | `src/app.rs:1064-1120` |
| Context menu item | `Button::AppletMenu` | `src/app.rs:130` |
| Context menu box | custom container: background base, `radius_m`, 1px divider, no shadow | `src/app.rs:1210-1226` |

## 7. Menus
Right-click (`on_right_release`, `src/app.rs:1123`) opens a popup whose items are the pop-launcher context options (`option.name`); content is dynamic, no fixed English list. No toasts, no dialogs.

## 8. Empty state
No results: the list is simply omitted (`!buttons.is_empty()`, `src/app.rs:1149`); only the input remains. Placeholder text: `Type to search apps or type “?” for more options...` (`i18n/en/cosmic_launcher.ftl`, key `type-to-search`, used at `src/app.rs:932`).
Alt-tab mode: no input, content column fixed 600, 16 spacing (`src/app.rs:1131-1137`).

## 9. Keyboard (`src/app.rs:1263-1297`)
| Keys | Action |
|------|--------|
| Up / Down | focus previous / next |
| Ctrl+P, Ctrl+K | focus previous |
| Ctrl+N, Ctrl+J | focus next |
| Ctrl+1 .. Ctrl+9, Ctrl+0 | activate result 1..10 (`((n+10)%10)-1`) |
| Enter | activate (text_input `on_submit`, `src/app.rs:935`) |
| Tab | TabPress |
| Backspace | Backspace when event ignored and no modifiers |
| Escape | Hide |
| Alt/Super/Control release | AltRelease (alt-tab dismiss) |

## 11. Disagreements with tokens / libcosmic defaults
- All paddings and spacings are literals (`[24,32]`, `[8,24]`, 16, 8) instead of tokens: they do not follow density (`hardcoded-spacing`).
- Window radius `radius_s + 4` (12 at Round) is a bespoke formula; 2 at Square stays 2 (`src/app.rs:1161`).
- Forces text size 16 and scale factor 1.0 (`src/app.rs:118-119`).
- Search input forced into the focused style in all states (`src/app.rs:938-942`).
- Result row uses a hand-built `Button::Custom` rather than `button::custom` + `Button::MenuItem`.

## Not verified
- Rendered pixel sizes; popup placement behaviour; actual 600 content width after autosize.
- Source of context menu item strings (pop-launcher, outside this repo).
- Whether `menu` style differs between Slightly round / Square beyond the formulas above.
- Alt-tab trigger path (`src/app.rs:888,904`) not traced.
