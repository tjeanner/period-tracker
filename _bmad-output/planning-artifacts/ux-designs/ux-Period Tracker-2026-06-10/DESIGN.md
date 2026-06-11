---
title: "Period Tracker — Design"
status: final
created: 2026-06-10
updated: 2026-06-10

colors:
  primary: "#800080"
  primary_flutter: "0xff800080"
  primary_light: "#CC80CC"
  primary_surface_tint: "#F5EAF5"
  primary_dark: "#5C005C"
  secondary: "#E8729A"
  secondary_light: "#F5B8CE"
  secondary_surface: "#FDF0F5"
  phase_menstruation: "#D4547A"
  phase_menstruation_tint: "#FDEDF2"
  phase_follicular: "#7986CB"
  phase_follicular_tint: "#EEF0FB"
  phase_ovulation: "#FF8A65"
  phase_ovulation_tint: "#FFF0EB"
  phase_luteal: "#AB47BC"
  phase_luteal_tint: "#F8EBF9"
  neutral_900: "#1A1225"
  neutral_700: "#4A3D56"
  neutral_500: "#7A6D85"
  neutral_300: "#BDB4C6"
  neutral_100: "#EDE8F2"
  neutral_50: "#FAF7FC"
  error: "#C62828"
  warning: "#E65100"
  success: "#2E7D32"
  irregular_flag: "#FF5722"
  dark_background: "#0F0A14"
  dark_surface: "#1C1224"
  dark_surface_elevated: "#271A33"
  dark_surface_highest: "#31224A"

typography:
  font_family: "Nunito"
  font_source: "Google Fonts"
  display_large: { size: 57, weight: 400, line_height: 64, letter_spacing: -0.25 }
  display_medium: { size: 45, weight: 400, line_height: 52, letter_spacing: 0 }
  display_small: { size: 36, weight: 400, line_height: 44, letter_spacing: 0 }
  headline_large: { size: 32, weight: 700, line_height: 40, letter_spacing: 0 }
  headline_medium: { size: 28, weight: 700, line_height: 36, letter_spacing: 0 }
  headline_small: { size: 24, weight: 600, line_height: 32, letter_spacing: 0 }
  title_large: { size: 22, weight: 600, line_height: 28, letter_spacing: 0 }
  title_medium: { size: 16, weight: 600, line_height: 24, letter_spacing: 0.15 }
  title_small: { size: 14, weight: 600, line_height: 20, letter_spacing: 0.1 }
  body_large: { size: 16, weight: 400, line_height: 24, letter_spacing: 0.5 }
  body_medium: { size: 14, weight: 400, line_height: 20, letter_spacing: 0.25 }
  body_small: { size: 12, weight: 400, line_height: 16, letter_spacing: 0.4 }
  label_large: { size: 14, weight: 600, line_height: 20, letter_spacing: 0.1 }
  label_medium: { size: 12, weight: 600, line_height: 16, letter_spacing: 0.5 }
  label_small: { size: 11, weight: 600, line_height: 16, letter_spacing: 0.5 }

rounded:
  xs: 4
  sm: 8
  md: 12
  lg: 16
  xl: 24
  pill: 9999

spacing:
  base_unit: 8
  screen_horizontal_padding: 20
  section_gap: 24
  component_gap: 12
  dense_gap: 8
  card_internal_padding: 16
  sheet_internal_padding: 20

components:
  CalendarCell:
    shape: sm
    min_size: 44
    has_phase_tint: true
    has_bleeding_dot: true
    has_symptom_dot: true
    has_prediction_border: true
  PhaseChip:
    shape: pill
    text_style: label_medium
    has_color_background: true
  DayDetailSheet:
    shape_top: xl
    elevation: medium
    drag_handle: true
  LogFAB:
    shape: pill
    size: 56
    color: primary
  PredictionCard:
    shape: lg
    elevation: 1
    has_surface_tint: true
  TrendChart:
    irregular_indicator: irregular_flag_dot
    line_color: primary
  SymptomTile:
    shape: md
    grid_columns: 3
    has_icon: true
    has_toggle: true
  NotificationRow:
    divider: none
    toggle_track_color: primary
  AppLockScreen:
    layout: centered
    icon_size: 80
    background: dark_background_adaptive
  PrivacyScreen:
    layout: scroll_with_fixed_cta
    background: primary_surface_tint
  InfoCard:
    shape: lg
    elevation: 1
---

# Period Tracker — Design

## Brand & Style

Period Tracker is a trusted personal companion: warm, calm, and non-judgmental. It helps people understand a deeply personal rhythm of their body. That relationship requires a visual language that feels safe and honest — never clinical and cold, never playful and dismissive.

**Purple as identity anchor.** The primary color `#800080` is bold enough to be memorable and distinctive in the health app category, yet its rounded, organic application keeps it from feeling aggressive. Purple has cultural resonance with wellness and the menstrual health community. It is used with discipline: always on white or `neutral_50` in light mode, always on dark surfaces in dark mode, never layered on itself.

**Doux & organique, with a clinical touch.** The dominant visual register is soft, warm, and rounded — generous corner radii, a humanist typeface with soft letterforms, phase colors drawn from warm natural hues. The "clinical touch" arrives through typography discipline (clean hierarchy, no decorative type), rigorous grid alignment, and the unambiguous presentation of cycle data. This combination communicates: *this app is both caring and accurate*.

**Privacy through restraint.** The privacy-first identity is expressed by what the app does not do: no permission dialogs beyond storage, no badge badgering, no dark-pattern nudges toward upgrades, no persistent empty-state guilt loops. The visual design reinforces this restraint — screens breathe, actions are clearly intentional, and the absence of distraction is itself a design statement.

**Emotional register:** The app should feel like a well-designed personal journal — not a medical dashboard, not a social app, not a subscription product. Intimate without being precious. Data-forward without being cold.

---

## Colors

All colors are used in both Light and Dark themes unless noted. The semantic palette is derived from the primary `#800080` and validated for WCAG 2.1 Level AA contrast throughout.

### Primary

| Token | Hex | Use |
|---|---|---|
| `colors.primary` | `#800080` | Primary actions, FAB, toggle active state, selected indicators |
| `colors.primary_light` | `#CC80CC` | Hover states, secondary indicators in light mode |
| `colors.primary_surface_tint` | `#F5EAF5` | Card tints, section backgrounds, privacy screen background |
| `colors.primary_dark` | `#5C005C` | Pressed states, dark mode primary text-on-surface |

### Secondary / Accent

| Token | Hex | Use |
|---|---|---|
| `colors.secondary` | `#E8729A` | Accent highlights, secondary actions, decorative touches |
| `colors.secondary_light` | `#F5B8CE` | Secondary hover states |
| `colors.secondary_surface` | `#FDF0F5` | Secondary surface tint, alternative card backgrounds |

**Contrast note:** `colors.secondary` (`#E8729A`) on white yields 3.2:1 — sufficient for large text and UI components (≥3:1), not for body text. Do not use secondary color for inline body copy.

### Phase Colors

Phase colors are used on calendar cells, phase chips, and the Trends screen. Each color must achieve ≥3:1 contrast against its paired surface tint (large UI component requirement).

| Phase | Color token | Hex | Tint token | Tint hex |
|---|---|---|---|---|
| Menstruation | `colors.phase_menstruation` | `#D4547A` | `colors.phase_menstruation_tint` | `#FDEDF2` |
| Follicular | `colors.phase_follicular` | `#7986CB` | `colors.phase_follicular_tint` | `#EEF0FB` |
| Ovulation window | `colors.phase_ovulation` | `#FF8A65` | `colors.phase_ovulation_tint` | `#FFF0EB` |
| Luteal | `colors.phase_luteal` | `#AB47BC` | `colors.phase_luteal_tint` | `#F8EBF9` |

**Predicted future days:** Apply the respective phase color at 30% opacity as a background overlay on `colors.neutral_50` (light) or `colors.dark_surface` (dark). Use a dashed 1dp border in the phase color at 60% opacity to distinguish predicted from confirmed.

### Neutrals

| Token | Hex | Use |
|---|---|---|
| `colors.neutral_900` | `#1A1225` | Primary body text (light mode) |
| `colors.neutral_700` | `#4A3D56` | Secondary text, labels |
| `colors.neutral_500` | `#7A6D85` | Disabled text, placeholders, captions |
| `colors.neutral_300` | `#BDB4C6` | Borders, dividers, unselected indicators |
| `colors.neutral_100` | `#EDE8F2` | Subtle backgrounds, alternating rows |
| `colors.neutral_50` | `#FAF7FC` | App background (light mode) |

**Contrast validation (light mode):**
- `neutral_900` on `neutral_50`: 14.9:1 — passes AAA
- `neutral_700` on `neutral_50`: 7.4:1 — passes AA
- `neutral_500` on `neutral_50`: 3.8:1 — passes AA for large text only; do not use for body copy

### Semantic

| Token | Hex | Use |
|---|---|---|
| `colors.error` | `#C62828` | Validation errors, destructive actions |
| `colors.warning` | `#E65100` | Non-critical warnings (e.g., clock skew) |
| `colors.success` | `#2E7D32` | Confirmation messages, completed actions |
| `colors.irregular_flag` | `#FF5722` | Irregularity indicator dot on calendar and Trends chart |

**Red discipline:** `colors.error` (`#C62828`) is the only red-family color in the system. It is used exclusively for validation errors, destructive confirmation dialogs, and data errors. Never use red for menstruation phase colors — phase colors are semantic and distinct from error state.

### Dark Mode Surfaces

Dark mode uses Material 3 tonal elevation (surface color shifts with elevation level) rather than physical shadow.

| Token | Hex | Elevation equivalent |
|---|---|---|
| `colors.dark_background` | `#0F0A14` | Background |
| `colors.dark_surface` | `#1C1224` | Level 0 surface (cards, bottom nav) |
| `colors.dark_surface_elevated` | `#271A33` | Level 1 (elevated cards, sheets) |
| `colors.dark_surface_highest` | `#31224A` | Level 3 (modals, top surface) |

In dark mode, `colors.primary` lightens to `colors.primary_light` (`#CC80CC`) for text and icon roles to maintain contrast. Phase color tints are replaced by their respective phase color at 15% opacity on `colors.dark_surface`.

---

## Typography

**Font:** Nunito (Google Fonts, SIL Open Font License). Nunito's rounded letterforms align with the organic visual register without sacrificing legibility. Its weight range (300–900) provides the full hierarchy needed for Material 3's type scale. Nunito Regular (400) and SemiBold (600) are the primary weights; Bold (700) is used for headline-level emphasis only.

**Minimum body text size:** 14sp/dp (body_medium). Never render user-facing content below this size.

**Type scale (Material 3 with Nunito):**

| Role | Size | Weight | Line height | Letter spacing | Use |
|---|---|---|---|---|---|
| Display Large | 57sp | 400 | 64sp | −0.25sp | Not used in V1 |
| Display Medium | 45sp | 400 | 52sp | 0 | Not used in V1 |
| Display Small | 36sp | 400 | 44sp | 0 | Not used in V1 |
| Headline Large | 32sp | 700 | 40sp | 0 | Screen titles (Privacy, Info) |
| Headline Medium | 28sp | 700 | 36sp | 0 | Section headers |
| Headline Small | 24sp | 600 | 32sp | 0 | Bottom sheet titles |
| Title Large | 22sp | 600 | 28sp | 0 | Card primary text |
| Title Medium | 16sp | 600 | 24sp | 0.15sp | List tile headers, day headers |
| Title Small | 14sp | 600 | 20sp | 0.1sp | Chip labels, small card headers |
| Body Large | 16sp | 400 | 24sp | 0.5sp | Primary body content |
| Body Medium | 14sp | 400 | 20sp | 0.25sp | Standard body text — minimum |
| Body Small | 12sp | 400 | 16sp | 0.4sp | Captions (accessible use only — see Accessibility) |
| Label Large | 14sp | 600 | 20sp | 0.1sp | Button labels, FAB label |
| Label Medium | 12sp | 600 | 16sp | 0.5sp | Chip labels, tag text |
| Label Small | 11sp | 600 | 16sp | 0.5sp | Calendar day number |

**Text scaling:** All text containers use flexible height. No fixed-height text containers. The layout must not clip or truncate text at system font scale up to 200%.

**Language note:** Nunito includes full Latin Extended character coverage. French diacriticals (é, è, ê, à, ù, î, ô, û, ç, œ, æ) are fully supported.

---

## Layout & Spacing

**Grid:** 8pt base grid. All spacing values are multiples of 8 (or 4 for internal dense spacing).

| Token | Value | Use |
|---|---|---|
| `spacing.base_unit` | 8dp | Grid unit |
| `spacing.screen_horizontal_padding` | 20dp | Left/right content inset on all screens |
| `spacing.section_gap` | 24dp | Vertical gap between major sections |
| `spacing.component_gap` | 12dp | Vertical gap between sibling components |
| `spacing.dense_gap` | 8dp | Dense internal spacing (within chips, within list rows) |
| `spacing.card_internal_padding` | 16dp | Padding inside cards |
| `spacing.sheet_internal_padding` | 20dp | Padding inside bottom sheets |

**Screen layout:**
- Status bar: respects system insets (flutter SafeArea)
- Navigation bar (bottom): respects system insets
- Content area: 20dp horizontal padding applied to all scrollable content
- Calendar grid: fills available width with 7-column grid; horizontal padding reduced to 16dp on screens < 360dp wide

**Touch targets:** All interactive elements minimum 44×44pt (iOS) / 48×48dp (Android). Calendar cells must reach minimum 44dp tap target even if visual rendering is smaller — use invisible tap extension where necessary.

**Responsive behavior:** The app targets mobile portrait as the primary orientation. Landscape is supported but not optimized for V1. The calendar grid, bottom sheet, and card layouts use LayoutBuilder to adapt to available width. [ASSUMPTION: tablet layout is not a V1 requirement; phone-width portrait is the reference form factor.]

---

## Elevation & Depth

Elevation is used sparingly. The visual language is flat-with-intention — depth communicates hierarchy, not decoration.

**Light mode:**

| Surface | Elevation | Shadow |
|---|---|---|
| App background | 0 | None |
| Cards (PredictionCard, InfoCard) | 1dp | Soft shadow: 0 1dp 2dp rgba(0,0,0,0.08) |
| Bottom navigation bar | 0dp (no shadow) | Top border 1dp `neutral_100` |
| Day Detail Bottom Sheet | 4dp | Soft shadow: 0 −2dp 8dp rgba(0,0,0,0.12) |
| Dialogs / Modals | 8dp | Standard Material 3 dialog shadow |

**Dark mode (Material 3 tonal elevation):**

| Surface | Tonal surface token |
|---|---|
| Background | `colors.dark_background` |
| Cards | `colors.dark_surface` |
| Bottom navigation bar | `colors.dark_surface` |
| Bottom sheet | `colors.dark_surface_elevated` |
| Dialogs / Modals | `colors.dark_surface_highest` |

No heavy drop shadows in dark mode. Tonal color shift is the sole elevation signal.

---

## Shapes

All shapes use Flutter's `RoundedRectangleBorder` or `StadiumBorder` (for pill). Corner radii from the shape scale:

| Token | Radius | Applied to |
|---|---|---|
| `rounded.xs` | 4dp | Small inline indicators, bleeding intensity bar segments |
| `rounded.sm` | 8dp | Calendar cells |
| `rounded.md` | 12dp | Buttons (text, outlined, elevated), SymptomTile, NotificationRow |
| `rounded.lg` | 16dp | Cards (PredictionCard, InfoCard), settings list sections |
| `rounded.xl` | 24dp | Bottom sheet top corners (DayDetailSheet, App Lock setup modal) |
| `rounded.pill` | 9999dp | PhaseChip, LogFAB, system notification toggle pills |

**Shape intent:** rounded corners are a warmth signal, not a decoration. The progression from xl (sheets) → lg (cards) → md (buttons) → sm (cells) creates intentional rhythm. Avoid mixing non-adjacent steps on the same surface.

---

## Components

### CalendarCell

The fundamental unit of the calendar. 7-column grid, fills screen width.

**Visual anatomy:**
- Background: phase tint fill (`colors.phase_*_tint`) for confirmed days; 30% phase color overlay on neutral for predicted days; `colors.primary_surface_tint` for today (when no phase active)
- Day number: `typography.label_small`, centered, `colors.neutral_900` in light mode / `colors.neutral_100` in dark mode
- Bleeding intensity dot: 6dp circle, `colors.phase_menstruation`, positioned bottom-center; dot size increases with intensity (spotting 4dp, light 6dp, medium 8dp, heavy 10dp)
- Symptom dot: 4dp circle, `colors.secondary`, positioned bottom-right; appears if any symptom logged
- Today indicator: 2dp ring in `colors.primary` around the cell (not a filled background, to remain legible)
- Prediction border: dashed 1.5dp border in phase color at 60% opacity; replaces solid border for predicted future days
- Selected state: 2dp solid border `colors.primary`
- Min tap target: 44dp × 44dp (see Layout & Spacing)

**States:** default / today / selected / in-phase (confirmed) / in-phase (predicted) / has-symptoms / disabled (future beyond prediction window)

### PhaseChip

Pill-shaped label communicating the current phase. Used in the Day Detail Sheet header and as calendar legend.

**Visual anatomy:**
- Background: phase color (opaque, not tint)
- Label: `typography.label_medium`, white (`#FFFFFF`), centered
- Shape: `rounded.pill`
- Height: 28dp; horizontal padding 12dp
- White text on phase colors contrast check: `phase_menstruation` #D4547A on white reverse = white on #D4547A = 3.9:1 (passes for UI component). `phase_follicular` #7986CB: white on it = 3.1:1 (borderline — verify and consider darkening to #6673BE if failing). `phase_ovulation` #FF8A65: white on it = 2.9:1 — FAILS. Use `colors.neutral_900` text on ovulation chips. `phase_luteal` #AB47BC: white on it = 4.0:1 — passes. [ASSUMPTION: ovulation chip uses dark label; all others use white label — validate at implementation.]

### DayDetailSheet

A bottom sheet providing cycle logging and symptom entry for a specific date.

**Visual anatomy:**
- Shape: `rounded.xl` top corners; full-width
- Drag handle: 32dp wide × 4dp tall, `colors.neutral_300`, centered at top with 8dp padding above/below
- Header: date as `typography.title_large`; current phase chip inline (if phase active)
- Two sections with `typography.title_medium` section headers: "Cycle" and "Symptoms"
- Cycle section: period start/end toggle buttons (outlined style when unselected, filled primary when selected); bleeding intensity row (4 pill chips: Spotting / Light / Medium / Heavy)
- Symptoms section: 3-column grid of SymptomTiles; free-form note TextField at bottom
- Save button: full-width filled button, `colors.primary`, `rounded.md`, label_large text, 52dp height
- Background: `neutral_50` (light) / `colors.dark_surface_elevated` (dark)
- Elevation: 4dp (light) / tonal `dark_surface_elevated` (dark)
- Sheet height: up to 90% of screen height; internally scrollable

### LogFAB

The primary action entry point on the Calendar screen.

**Visual anatomy:**
- Shape: `rounded.pill` (extended FAB when label visible, circular when collapsed)
- Size: 56dp diameter (circular); extended: 56dp height, auto-width with 20dp horizontal padding
- Background: `colors.primary`
- Icon: `+` (24dp, white)
- Label (extended state): "Log today", `typography.label_large`, white
- Position: bottom-right, 16dp above bottom navigation bar, 16dp from right edge
- First-launch state: single attention pulse animation (scale 1.0→1.08→1.0, 600ms, once)

### PredictionCard

Appears above the calendar when ≥1 complete cycle logged. Absent when data is insufficient.

**Visual anatomy:**
- Shape: `rounded.lg`
- Background: `colors.primary_surface_tint` (light) / `colors.dark_surface` (dark)
- Top accent bar: 3dp, `colors.primary`, full width, `rounded.lg` top corners
- Primary text: `typography.title_medium`, `colors.neutral_900`; e.g. "Period expected around Jun 24–26"
- Secondary text: `typography.body_medium`, `colors.neutral_700`; e.g. "Based on 3 cycles · avg 28 days"
- Insufficient data variant: secondary text reads "Based on 1 cycle — predictions improve with more data"
- Active period variant: replaces prediction with "Period started · Day 3", phase chip inline
- Elevation: 1dp (light) / `dark_surface` tonal (dark)
- Padding: `spacing.card_internal_padding` (16dp)
- Interactive: tappable; tapping scrolls calendar to the predicted date range

### TrendChart

Two sub-views accessed via tab: Cycle Length and Symptom Overlay.

**Cycle Length chart:**
- Type: line chart with point markers
- X-axis: cycle number (1, 2, 3…) or month abbreviation
- Y-axis: cycle length in days; range auto-scaled with min 14, max 45 visible
- Line: 2dp, `colors.primary`
- Point markers: 8dp circle, `colors.primary`, filled
- Irregular points: `colors.irregular_flag` fill + 12dp circle; supplemented by a text label below the point ("42 days — irregular")
- Average reference line: 1dp dashed, `colors.neutral_300`
- Grid lines: 1dp, `colors.neutral_100`
- Empty state: friendly illustration + "Log 2 or more cycles to see trends" prompt

**Symptom Overlay chart:**
- Type: bar chart grouped by cycle phase
- X-axis: 4 phase groups (Menstruation / Follicular / Ovulation / Luteal)
- Y-axis: symptom occurrence count
- Bar color: respective phase color
- Symptom filter: horizontal scrollable chip row above chart (Mood, Cramps, Headache, Acne, Appetite — single-select)
- Empty symptom state: "No symptom data yet for this type"

### SymptomTile

Grid item for quick symptom selection in DayDetailSheet.

**Visual anatomy:**
- Shape: `rounded.md`
- Size: fills 1/3 of available width (minus gaps); height matches width (square aspect)
- Unselected: background `colors.neutral_100`, icon `colors.neutral_500`, label `colors.neutral_700`
- Selected: background `colors.primary_surface_tint`, icon `colors.primary`, label `colors.primary`, 2dp border `colors.primary`
- Icon: 24dp, centered in upper 60% of tile
- Label: `typography.label_small`, centered, bottom 40% of tile
- Haptic: light impact on toggle

### NotificationRow

Used in Notification Settings screen for each notification type.

**Visual anatomy:**
- Height: 56dp minimum
- Left section: icon 20dp `colors.neutral_700` + label `typography.title_medium` `colors.neutral_900`
- Right section: Material 3 Switch (track color `colors.primary` when active)
- Below the toggle row (animated expand when enabled): lead-time selector — horizontal scrollable chip row: 2h / 6h / 12h / 1 day / 3 days; selected chip filled `colors.primary`, others outlined `colors.neutral_300`
- Permission denied state: switch disabled, inline text "Enable notifications in Settings" with system settings link

### AppLockScreen

Shown on launch and background-resume (per grace period). Full-screen, no navigation chrome.

**Visual anatomy:**
- Background: adaptive — `colors.neutral_50` (light) / `colors.dark_background` (dark)
- App icon: 80dp centered, vertically centered with slight upward bias (40% from top)
- App name: `typography.headline_small`, `colors.neutral_700`, below icon, 16dp gap
- Auth prompt: `typography.body_medium`, `colors.neutral_500`; biometric: "Tap to authenticate"; PIN/password: PIN entry grid or password field below
- PIN grid: 3-column number pad, 60dp × 60dp cells, `rounded.md`, standard Material 3 key pad layout
- Password field: outlined `TextFormField`, obscured, with show/hide toggle, `rounded.md`
- Biometric auto-trigger: triggered immediately on screen display; fallback to PIN/password shown if biometric is unavailable or fails

### PrivacyScreen

First-launch only. Full-screen. No back navigation.

**Visual anatomy:**
- Background: `colors.primary_surface_tint`
- Top area: App icon (80dp) + app name `typography.headline_large` `colors.primary`
- Body (scrollable): 3–4 short content blocks, each with a leading icon (`colors.primary`, 24dp) and paragraph `typography.body_large`; covers: local-only storage, no internet permission, no account, encryption, no cost, open source
- Medical disclaimer: `typography.body_small`, `colors.neutral_500`, below main content
- CTA: fixed bottom, full-width filled button "Continue", `colors.primary`, `rounded.md`, 52dp height, 20dp horizontal margin
- No "Skip" or "Back" — this screen has exactly one action

### InfoCard

Scrollable content card used in the Info screen.

**Visual anatomy:**
- Shape: `rounded.lg`
- Background: `colors.neutral_50` (light) / `colors.dark_surface` (dark)
- Elevation: 1dp (light) / tonal dark (dark)
- Section header: `typography.title_large`, `colors.primary`
- Body: `typography.body_large`, `colors.neutral_900`
- Bug reporting card: includes a tappable "Report a bug" row with external link icon; opens system browser via url_launcher

---

## Do's and Don'ts

### Do's

**Phase color consistency.** Use each phase's assigned color and tint exclusively for that phase across the entire app — calendar cells, chips, charts, and detail views must always agree. The palette is the phase legend.

**Accessible labels on all interactive elements.** Every CalendarCell, SymptomTile, PhaseChip, and chart data point must have a semantic accessibility label. Never rely on color alone to communicate state.

**Prediction language as estimates.** Always use softened future tense: "expected around," "estimated," "based on X cycles." Never use definitive future language for predictions.

**Haptic feedback on confirmations.** Provide medium impact haptic when logging cycle start or end, light impact on symptom tile toggle, success notification haptic pattern on first complete cycle logged.

**Empty states as helpful prompts.** Never leave a screen blank. Every empty state has a short plain-language prompt, a relevant illustration or icon, and (where appropriate) a clear next action.

**Contrast validation in both themes.** All color-on-color combinations must pass WCAG 2.1 AA in both light and dark mode independently. Run contrast checks after any palette adjustment.

**Rounded corners on all interactive surfaces.** Flat-edged surfaces feel hard and institutional — inconsistent with the organic register. Every interactive surface uses at least `rounded.sm`.

**Dark text on ovulation-window phase color.** The warm peach `#FF8A65` does not achieve 3:1 contrast with white text. Use `colors.neutral_900` for text and icons on ovulation-phase backgrounds.

### Don'ts

**Don't use red except for error/irregular states.** Red carries alarm. `colors.error` (`#C62828`) and `colors.irregular_flag` (`#FF5722`) are the only red-family colors in the system. The menstruation phase is rose-red `#D4547A` — visually warm, not alarming.

**Don't show empty states as blank screens.** A blank calendar with no prompt is confusing and discouraging. An empty trends screen with no explanation reads as broken. Always provide context.

**Don't use alarming language for predictions or irregularity flags.** Irregularity flags are informational, not clinical alerts. Never use language like "overdue," "late," or "missed." Use "period expected around X" and "cycle length outside your usual range."

**Don't use purple on purple.** Never place `colors.primary` text or icons on `colors.primary_surface_tint` without checking contrast. Never use primary color backgrounds behind primary color text. Always verify contrast ≥ 4.5:1 for text roles.

**Don't request notification permission proactively.** The system permission dialog is triggered only when the user enables their first notification in Settings. Never pre-request, never show a persuasion screen before the user has opted in.

**Don't use countdown language with alarming framing.** "X days until your period" is acceptable and useful. "Your period is 2 days late" or "overdue" is not. Frame predictions as helpful context, never as missed obligations.

**Don't use fixed heights on text containers.** All text containers that display user content or localized strings must use flexible height to support text scaling up to 200% without truncation.

**Don't mix shape scale steps on adjacent components.** Using `rounded.xl` next to `rounded.sm` within the same surface creates visual incoherence. Follow the shape progression — sheets (xl) → cards (lg) → buttons (md) → cells (sm).

**Don't rely on animation to communicate state.** Animations are transitions — they support comprehension but must not be the sole carrier of information. Irregularity flags, selection states, and confirmations must be legible at zero animation (accessibility reduced motion setting).
