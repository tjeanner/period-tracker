---
title: "Period Tracker — Experience"
status: final
created: 2026-06-10
updated: 2026-06-10
design_ref: "DESIGN.md"
---

# Period Tracker — Experience

---

## Foundation

**Platform:** iOS (App Store), Android (Play Store + F-Droid)
**Framework:** Flutter, Material 3 with custom theme. The visual identity is defined in DESIGN.md; this document governs behavior, structure, and interaction.
**Privacy model:** No internet permission. No accounts. Local-only encrypted storage. All behaviors documented here must be achievable without network access — including notifications, predictions, and app lock.

### Platform behavioral deltas

The feature set is identical across platforms. Platform differences are limited to navigation chrome and system integrations:

| Concern | iOS | Android |
|---|---|---|
| Navigation pattern | HIG-style bottom tab bar with `CupertinoTabBar` appearance; swipe-back gesture on pushed routes | Material 3 `NavigationBar`; back button / gesture for pushed routes |
| Biometric auth | Face ID (primary) / Touch ID (fallback) via `local_auth` | Fingerprint / Face unlock via `local_auth` |
| Notification scheduling | `flutter_local_notifications` with UNUserNotificationCenter | `flutter_local_notifications` with AlarmManager / exact alarms |
| Safe area | Dynamic Island / notch / home indicator insets | System gesture insets |
| Haptics | `HapticFeedback.mediumImpact()` / `.lightImpact()` / `.vibrate()` | Same API — behavior may vary by device |

No platform-specific feature gates. A user on F-Droid receives identical functionality to a user on the App Store.

---

## Information Architecture

### Top-level navigation — 4-tab bottom bar

| # | Tab | Icon | Screen |
|---|---|---|---|
| 1 | Calendar | calendar_month | Home Calendar Screen |
| 2 | Trends | show_chart | Trends Screen |
| 3 | Info | info_outline | Info Screen |
| 4 | Settings | settings | Settings Screen |

The Calendar tab is the default landing tab on every app open (except when gated by App Lock Screen or First Launch Privacy Screen).

### Surfaces inventory

| Surface | Type | Navigation path |
|---|---|---|
| First Launch Privacy Screen | Full-screen, modal, one-time | Shown before main nav on first install |
| App Lock Screen | Full-screen gate | Shown on launch + background-resume (per grace period) when app lock enabled |
| Home Calendar Screen | Tab root | Tab 1 |
| Day Detail Bottom Sheet | Bottom sheet | From calendar cell tap or FAB tap |
| Trends Screen | Tab root | Tab 2 |
| Trends — Cycle Length sub-view | Tab within Trends | Default Trends sub-tab |
| Trends — Symptom Overlay sub-view | Tab within Trends | Second Trends sub-tab |
| Info Screen | Tab root | Tab 3 |
| Settings Screen | Tab root | Tab 4 |
| Notification Settings Screen | Pushed route | From Settings → Notifications row |
| App Lock Setup Flow | Modal multi-step | From Settings → App Lock row |

### FAB and logging entry points

There are exactly two entry points for logging:

1. **LogFAB** on Calendar Screen → opens Day Detail Sheet for today
2. **Tap any calendar cell** → opens Day Detail Sheet for that specific date

The Day Detail Sheet is the sole logging surface. There is no separate "logging screen" pushed onto the navigation stack.

---

## Voice and Tone

The app speaks in the second person ("Your period," "Your cycles") but never as a corporate "we." There is no organization here — just data, on your device, about your body.

### Principles

**Warm and direct.** Short sentences. Plain words. No jargon unless it is genuinely the clearest term (e.g., "luteal phase" is used with a brief inline explanation on first appearance).

**Non-judgmental.** The app never implies a correct cycle length, a correct number of symptoms, or a correct emotional state. Mood options are presented neutrally. Irregular cycles are flagged informationally, not as a problem.

**Matter-of-fact about privacy.** Privacy features are stated plainly and early. The app does not belabor them on every screen or use them as marketing copy. "Your data never leaves your device" appears in the Privacy Screen and Info view — and that is sufficient.

**Predictions as estimates, not facts.** The cycle is an estimate of a biological process with natural variation. Every prediction surface uses hedged language:
- "Period expected around Jun 24–26" — correct
- "Your period will start June 24" — incorrect, never use
- "Based on your last 3 cycles" — correct (provides basis)
- "Prediction may be less accurate with irregular cycles" — correct (transparent about limitation)

**Irregular flags are information, not alarms.**
- "This cycle was longer than your usual range" — correct
- "Cycle outside typical range — consider seeing a doctor" — incorrect for V1 (no medical advice)
- "Irregular cycle detected" — correct as a factual label; avoid alarming punctuation or color (the `{colors.irregular_flag}` dot is sufficient)

**The medical disclaimer is stated once, not repeated.**
- Appears in full on First Launch Privacy Screen
- Appears in compressed form in the Info Screen privacy section
- Never appears inline on cycle data screens or predictions

### Copy samples by context

| Context | Correct | Incorrect |
|---|---|---|
| Empty calendar | "Log your first period to get started." | "You haven't logged anything yet!" |
| Prediction | "Period expected around Jun 24–26" | "Your period is coming in 2 days!" |
| Irregular flag | "This cycle was longer than your usual range (42 days vs. avg 28)" | "WARNING: Irregular cycle detected" |
| First cycle in progress | "Cycle in progress — log your end date to unlock predictions." | "Waiting for your period to end..." |
| Insufficient data notice | "Based on 1 cycle — predictions improve with more data." | "Not enough data! Log more cycles." |
| Haptic save confirmation | (no text — haptic + visual update is sufficient) | "Saved!" toast (redundant) |
| Notification permission denied | "Enable notifications in your device settings to use reminders." | "You've denied notifications. You're missing out!" |

---

## Component Patterns

This section defines behavioral specifications for each component. Visual specifications (color, shape, typography tokens) are in DESIGN.md.

### CalendarCell

The calendar is a 7-column month grid. Each cell represents one day.

**Visual states and what triggers them:**

| State | Trigger | Visual signal |
|---|---|---|
| Default | No data, not today, not predicted | Neutral background |
| Today | Is today's date | `{colors.primary_surface_tint}` background + `{colors.primary}` ring border |
| Confirmed phase | Cycle data logged for this date | Phase tint fill (`{colors.phase_*_tint}`) |
| Predicted phase | Future date within prediction window | 30% phase color overlay + dashed phase-colored border |
| Has bleeding log | Menstruation data with intensity logged | Bleeding intensity dot, bottom-center |
| Has symptoms | Any symptom logged this day | `{colors.secondary}` dot, bottom-right |
| Irregular cycle day | Day falls within an irregular cycle | `{colors.irregular_flag}` ring (subtle, 1.5dp) |
| Selected | User tapped the cell | `{colors.primary}` 2dp solid border |

**Interaction:**
- Single tap: opens Day Detail Sheet for that date
- Long-press (on a day with existing data): shows contextual menu with "Edit" and "Delete" options

**Semantic label (VoiceOver/TalkBack):**
Format: `"[Day of week], [Month] [Day] — [Phase if known], [bleeding detail if any], [symptom count if any], [prediction note if applicable]"`
Example: `"Tuesday, June 10 — Menstruation day 2, moderate bleeding, 2 symptoms logged"`
Example: `"Friday, June 21 — Predicted ovulation window"`
Example: `"Monday, June 3 — No data logged"`

**Navigation:**
- Calendar navigates month-by-month via left/right swipe (see Interaction Primitives)
- VoiceOver/TalkBack traverses the grid left-to-right, top-to-bottom
- Row headers: week number or "Week of [date]" announced at the start of each row
- Column headers: day abbreviations (Mon/Tue etc.) announced on first focus

### Day Detail Sheet

Bottom sheet surface for all cycle and symptom logging. Opened by tapping any calendar cell or the LogFAB.

**Structure:**
1. Drag handle (top)
2. Header row: date label (left) + active PhaseChip (right, if a phase is active on this date)
3. Divider
4. "Cycle" section
   - Period start toggle (outlined → filled `{colors.primary}` when active)
   - Period end toggle (appears after period start is set; grayed when period not started)
   - Bleeding intensity row (4 chips: Spotting / Light / Medium / Heavy — visible only after period start toggled)
5. Divider
6. "Symptoms" section
   - 3-column SymptomTile grid: Mood / Cramps / Headache / Acne / Appetite / Note
   - Mood tile: tapping opens a sub-row of 5 mood options (Happy / Neutral / Sad / Anxious / Irritable) inline below the tile grid [ASSUMPTION: inline expansion rather than dialog]
   - Cramp tile: tapping opens intensity sub-row (None / Mild / Moderate / Severe) inline
   - Note tile: tapping opens the free-form note TextField
   - Free-form note: multiline TextField, `{typography.body_medium}`, 3-line initial height, expands to fit content
7. "Save" button (fixed bottom, full-width)

**Behaviors:**
- Sheet is draggable; drag handle is always present. Pull-down (drag below threshold) dismisses without saving.
- If unsaved changes exist and the user attempts to dismiss (drag or tap outside), show a confirmation alert: "Discard changes?" with "Discard" (destructive) and "Keep editing" actions.
- On save: medium impact haptic, sheet animates down, calendar cell updates immediately (no loading state — all local).
- For a past date with no data: sheet opens in "add" mode (all fields empty).
- For a date with existing data: sheet opens pre-populated. "Save" is replaced by "Update."
- Period end cannot be set before period start — the end toggle is disabled and annotated until start is set.
- If the user sets an end date earlier than the start date, show inline validation: "End date must be on or after start date."

**Accessibility:**
- Sheet title announced as bottom sheet on open: "[Date] — Log entry"
- Each section announced as a group
- Intensity chips announced with full label: "Light bleeding — selected" / "Medium bleeding — not selected"

### LogFAB

- Positioned bottom-right, 16dp above the navigation bar, 16dp from screen edge
- On first-ever app open (post-privacy screen, no data yet): performs a single scale pulse animation (scale 1.0 → 1.08 → 1.0 over 600ms). Plays once, never again.
- Always opens Day Detail Sheet for today — regardless of what month is currently displayed in the calendar
- Collapses to icon-only if the calendar is scrolled far into past or future months [ASSUMPTION: FAB remains expanded (with "Log today" label) while viewing the current month; collapses to circular FAB for other months]

### PredictionCard

Displayed above the calendar grid, below the month navigation header. Visibility governed by data state (see State Patterns).

**Variants:**

| State | Content |
|---|---|
| No cycles logged | Hidden |
| Period in progress (start logged, no end) | "Cycle in progress — Day [N]" + PhaseChip (Menstruation) |
| 1 complete cycle | "Period expected around [date range]" + "Based on 1 cycle — predictions improve with more data" |
| ≥2 complete cycles | "Period expected around [date range]" + "Based on [N] cycles · avg [X] days" |
| Period overdue (predicted date passed, no new start logged) | "Period was expected around [date range]" — no alarming language; no "overdue" framing |

Interaction: tapping the card scrolls the calendar to the predicted date range and briefly highlights the predicted cells (subtle scale animation on the cells).

### PhaseChip

Used in:
- Day Detail Sheet header (showing today's phase)
- Calendar legend (horizontal chip row below month header)
- PredictionCard (showing current phase)

Always pill shape. Text label is the phase name: "Menstruation" / "Follicular" / "Ovulation window" / "Luteal" / "Predicted [phase]" (for future days).

Text color rule: white on Menstruation, Follicular, Luteal phase colors; `{colors.neutral_900}` on Ovulation window phase color (see DESIGN.md contrast note).

Semantic label: "[Phase name] phase" — do not rely solely on background color.

### SymptomTile

3-column grid layout in DayDetailSheet. Each tile represents one symptom category.

**States:**
- Unselected: neutral background, neutral icon and label
- Selected: `{colors.primary_surface_tint}` background, `{colors.primary}` icon and label, `{colors.primary}` 2dp border
- Disabled: not applicable — all tiles are always available regardless of cycle phase

**Special tiles:**
- Mood tile: opens an inline mood selector row on tap (not a dialog). The selected mood is displayed as a sub-label below the tile icon.
- Cramps tile: opens an inline intensity selector row on tap. Same pattern.
- Note tile: opens the free-form TextField at the bottom of the Symptoms section. If a note exists, displays "Note added" as sub-label.

Haptic: `{HapticFeedback.lightImpact()}` on each toggle.

Semantic label: "[Symptom name] — [selected/not selected]" — e.g., "Headache — not selected" / "Mood: Anxious — selected"

### TrendChart

Accessed via Trends tab. Two sub-views via top tab indicator (not the main bottom nav).

**Cycle Length sub-view:**
- Line chart: each data point = one complete cycle
- X-axis label: "Cycle [N]" or month abbreviation if more than 8 cycles
- Y-axis label: "Days"
- Irregular data points rendered with `{colors.irregular_flag}` — both the point marker AND a text annotation ("42d — irregular")
- Average reference line: dashed horizontal line at the user's average cycle length; labeled "Avg [X] days"
- Tap on any data point: shows a tooltip with cycle start date, cycle length in days, irregular flag if applicable
- Empty state (< 2 complete cycles): illustration + "Complete at least 2 cycles to see your trend."

**Symptom Overlay sub-view:**
- Bar chart: 4 groups (one per phase), each group has one bar
- Y-axis: symptom occurrence count (not frequency; raw count per phase)
- Symptom filter: scrollable chip row above chart, single-select (default: Mood)
- Tapping a bar: shows tooltip with exact count and phase name
- Note: phase bar heights represent total occurrences across all logged cycles — this is cumulative, not per-cycle-average [ASSUMPTION: cumulative is simpler and more transparent for V1]
- Empty state for selected symptom: "[Symptom] not yet logged. Start logging symptoms to see patterns."

Accessibility: chart axes, data points, and bars must all be navigable via VoiceOver/TalkBack with spoken values (e.g., "Cycle 3, 42 days, irregular"). Charts are not navigable by color alone.

### NotificationRow

Each notification type in Notification Settings has its own row with a toggle.

**Notification types (each has its own row):**
- Predicted cycle start
- Predicted ovulation window
- Predicted cycle end
- (Future V1 addition: Medication/supplement reminders — each as individually named rows) [ASSUMPTION: medication reminders are separate rows, user-created; this component pattern covers both cycle event alerts and custom reminders]

**Behavior:**
- Toggle off → on (first time, globally): triggers system permission request. If granted, toggle activates. If denied, toggle returns to off and an inline prompt appears.
- Toggle on → off: immediately disables, cancels scheduled notifications for that type. No confirmation needed.
- Lead-time selector: animates in (expand) below the row when toggle is on; animates out (collapse) when off. Options: 2h / 6h / 12h / 1 day / 3 days. Default: 1 day.
- Permission permanently denied state: toggle is not disabled (user may have re-enabled in system settings); instead, show inline informational text "Notifications may be disabled in your device settings" with a "Check settings" link that opens the app's system settings page.

### AppLockScreen

Full-screen surface, no navigation chrome, no tab bar, no back button.

**Sequence:**
1. Screen appears (on launch or background-resume).
2. If biometric is configured and available: biometric prompt fires automatically (no user tap required).
3. If biometric succeeds: app unlocks with a fade transition to the Calendar tab.
4. If biometric fails or is unavailable: PIN pad or password field appears inline (no navigation — it was already there, hidden, as a fallback).
5. If PIN/password succeeds: app unlocks with fade transition.
6. If PIN/password fails 5 times: 30-second lockout with countdown timer visible. [ASSUMPTION: 5 attempts before lockout, 30 seconds lockout duration — security default, not user-configurable in V1.]

**No "Forgot PIN" option in V1** — the implication is data loss; surfacing this prominently creates a false recovery expectation. The Info screen notes this limitation. [ASSUMPTION: PIN reset requires uninstalling the app; this is acceptable for V1's threat model and solo developer constraints.]

### PrivacyScreen

Shown once: the very first time the app launches after a clean install. Never shown again.

**Content (4 blocks):**
1. Local-only storage — icon: `lock_outline` — "All your data is stored on this device. It never leaves."
2. No internet permission — icon: `wifi_off` — "The app has no internet permission. Your data cannot be transmitted, by design."
3. No account required — icon: `person_off` — "No account, no email, no sign-up. Nothing is collected."
4. Encrypted — icon: `enhanced_encryption` — "Your data is encrypted on-device using your device's secure storage."

Medical disclaimer (below the 4 blocks, smaller text): "Period Tracker is not a medical device and must not be relied upon as a method of contraception."

Single CTA: "Continue" — proceeds to Calendar tab. The "Continue" button is the only action; there is no skip, no dismiss, no back navigation out of this screen.

**State persistence:** A boolean flag stored locally (`hasSeenPrivacyScreen`) is set to true when "Continue" is tapped. If the app is killed before tapping Continue, the screen shows again on next launch.

### InfoCard

Three InfoCards in the Info Screen, each covering one content section:
1. **Privacy commitments** — plain language version of the privacy guarantees (mirrors PrivacyScreen content, in more depth)
2. **Developer manifesto** — why this project exists; the problem with data-selling period apps; the value of open source and local-only architecture
3. **Bug reporting** — brief explanation that the app opens GitHub Issues in the system browser; a "Report a bug" tappable row with an external link icon

Bug reporting row taps `url_launcher` to open the project issue tracker URL in the system browser. Since the app has no internet permission, it cannot make the network request itself — the system browser handles it outside the app's process.

---

## State Patterns

### 1. Empty — no cycles logged

- Calendar: shows current month with today highlighted; all other cells default neutral
- PredictionCard: hidden
- FAB: present and visible; single pulse animation plays once on first calendar view
- Prompt card (appears above calendar grid, below month header): "Log your first period to get started."
- Trends tab: empty state on both sub-views; message: "Log at least 2 cycles to see trends."
- No modal, no tour, no onboarding overlay beyond the prompt card

### 2. First cycle in progress (start logged, no end)

- Calendar: days from start to today filled with `{colors.phase_menstruation_tint}`
- PredictionCard: shows "Cycle in progress — Day [N]" with Menstruation PhaseChip; no predicted next date shown
- Trends tab: still empty state — a partial cycle does not generate trend data
- Prompt card replaced by PredictionCard variant (in-progress)

### 3. First cycle complete (1 complete cycle logged)

- Calendar: full menstruation range filled; follicular/luteal/ovulation phases estimated and shown as predicted
- PredictionCard: shows predicted next period start as a date range + "Based on 1 cycle — predictions improve with more data" notice
- Trends tab: Cycle Length chart shows 1 data point (visible but no trend line yet); prompt "Log more cycles to see trends."
- Symptom Overlay: available if symptoms were logged during that cycle

### 4. Sufficient data (≥2 complete cycles)

- Full predictions: next period, fertility window, cycle length variation (min/max/avg) shown
- PredictionCard: full variant with cycle count ("Based on [N] cycles · avg [X] days")
- Trends tab: Cycle Length line chart fully active; Symptom Overlay available
- Insufficient-data notices removed

### 5. Irregular cycle flagged

- `{colors.irregular_flag}` ring on the affected calendar cells (subtle 1.5dp border)
- In Trends — Cycle Length: the affected data point rendered in `{colors.irregular_flag}` with text annotation
- PredictionCard: no change — irregular flag does not affect the prediction display unless the irregular cycle distorts the average significantly [ASSUMPTION: a single irregular cycle does not suppress prediction display; prediction continues with the updated average]
- No modal dialog, no push notification about the flag. It is informational only, discoverable on the calendar and confirmed on Trends.
- Semantic accessibility label for the flagged cell includes "irregular cycle" in the announced text

### 6. App locked

- App Lock Screen shown immediately on launch (or after grace period on resume)
- Rest of app is not accessible — no navigation chrome visible
- If the device supports biometric: biometric prompt fires automatically
- All other app states (calendar content, cycle data) are masked — not visible until authenticated

### 7. Notification permission denied

- Notification Settings screen: toggle for affected notification type returns to off
- Inline text below the toggle row: "Enable notifications in your device settings to receive reminders."
- "Check settings" link opens the app's system settings page via `AppSettings.openAppSettings()`
- The app never calls `requestPermission()` again automatically — the user must either tap "Check settings" or re-enable and toggle the switch again
- No banner, no alert dialog re-requesting permission

### 8. Theme state (light / dark / system)

- Applied globally at app initialization from settings store
- User-configurable in Settings → Appearance: three options (Light / Dark / System default)
- System default follows `MediaQuery.platformBrightness`
- No per-screen theme overrides — theme is global and consistent
- Theme change takes effect immediately without app restart

---

## Interaction Primitives

### Month navigation on Calendar

- Swipe left: advance to next month (slide-left animation, ~250ms, ease-in-out)
- Swipe right: return to previous month (slide-right animation)
- Momentum: swipe velocity influences whether the gesture commits to a full month change or snaps back
- Month header with `<` and `>` chevron buttons provides an alternative navigation path for accessibility
- There is no upper or lower bound on navigation — users can scroll arbitrarily far past or future [ASSUMPTION: a "Today" button or chip appears in the header when the user has navigated away from the current month]

### Long-press on calendar cell

- Long-press (≥400ms) on a cell with existing data: shows a contextual action menu (Material 3 `ModalBottomSheet` or `PopupMenuButton` style): "Edit entry" / "Delete entry"
- Edit: opens Day Detail Sheet pre-populated
- Delete: shows confirmation alert ("Delete entry for [date]?" with "Delete" destructive action and "Cancel")
- Long-press on a cell with no data: no action (or silently opens Day Detail Sheet for that date as a shortcut — [ASSUMPTION: long-press on empty cell opens Day Detail Sheet, same as tap, for discoverability])

### Day Detail Sheet dismissal

- Drag handle or body drag downward below 40% of sheet height: dismisses
- Tap outside the sheet (scrim tap): dismisses
- If unsaved changes: confirmation alert before dismissal
- Pull-down velocity: fast flick down dismisses immediately regardless of position threshold

### Trends tab switching

- Left/right swipe within the Trends screen switches between Cycle Length and Symptom Overlay sub-tabs
- Top tab indicator updates to reflect active tab
- Chart re-renders on tab switch (no cached DOM — Flutter rebuilds)

### Haptic feedback

| Event | Haptic type |
|---|---|
| Cycle start logged (save) | Medium impact |
| Cycle end logged (save) | Medium impact |
| Symptom tile toggle | Light impact |
| First complete cycle (first time end date logged) | Success notification pattern |
| Confirmation dialog destructive action | Medium impact |
| App unlock successful | Light impact |

All haptics are skipped silently if the device is in silent mode or if the platform does not support the requested haptic type.

### Animations

| Interaction | Animation |
|---|---|
| Month change | Horizontal slide, 250ms, ease-in-out |
| Day Detail Sheet open | Bottom-up slide, 300ms, ease-out |
| Day Detail Sheet close | Bottom slide-out, 200ms, ease-in |
| Calendar cell phase update after save | Fade-in of phase tint, 200ms |
| PredictionCard appearance | Fade + slight upward slide, 300ms |
| SymptomTile selection | Background color cross-fade, 150ms |
| FAB first-open pulse | Scale 1.0→1.08→1.0, 600ms, once |
| Lead-time selector expand/collapse | AnimatedSize vertical, 200ms |

**Reduced motion:** All animations respect `AccessibilityFeatures.reduceMotion`. When reduced motion is active, all transitions use simple opacity fades (150ms) instead of slide or scale animations. State changes remain instant and legible.

### Pull-to-refresh

Not implemented. All data is local; there is nothing to refresh. No pull-to-refresh gesture is registered on any scrollable surface to avoid false affordance.

---

## Accessibility Floor

WCAG 2.1 Level AA is the minimum requirement throughout. The following specifications are non-negotiable.

### Touch targets

- Minimum 44×44pt on iOS / 48×48dp on Android for all interactive elements
- Calendar cells must meet minimum touch target size even on small screens (≤360dp width). If the visual cell is smaller than 44dp, use `GestureDetector` with a minimum hit test size extending beyond the visual bounds — do not reduce the target.
- Bottom navigation items: minimum 48dp height
- SymptomTiles in 3-column grid: minimum 44dp height; grid columns must not shrink below this threshold

### Semantic labels

Every interactive and informational element must have a semantic label. Explicit requirements:

- CalendarCell: full date + phase + bleeding detail + symptom count (see Component Patterns)
- PhaseChip: "[Phase] phase" — not just the color
- SymptomTile: "[Symptom] — [selected/not selected]"
- Bleeding intensity chip: "[Intensity] bleeding — [selected/not selected]"
- LogFAB: "Log today"
- PredictionCard: full text of displayed content, read as a group (use `Semantics(container: true)`)
- TrendChart data points: announced in traversal order with all data (date, value, irregular flag if applicable)
- TrendChart bars: "[Phase] phase — [N] occurrences of [symptom]"
- Irregularity flag: communicated via label, not color alone ("Irregular cycle — this cycle was [X] days, longer than your average of [Y] days")

### Calendar grid navigation

- Row and column headers announced at screen-reader focus
- Column headers: day abbreviations (Mon through Sun or locale-appropriate)
- Row headers: "Week of [Month Day]" at each row start
- Grid cells traversable left-to-right, top-to-bottom in reading order
- Past months reachable via the `<` navigation button (announced: "Previous month")
- Today's cell includes "today" in the semantic label

### Text resizability

- All text containers use flexible height (no `SizedBox` with fixed height on text containers that show user content or localized strings)
- Layout tested at 200% system font scale without content truncation or overflow
- Multiline overflow is allowed (content grows vertically); horizontal clipping is not
- `OverflowBox` is prohibited on text content — use `FittedBox` only for non-text elements (icons, illustrations)

### Contrast

All color combinations are independently validated in both light and dark modes. Specific requirements:
- Body text: ≥4.5:1 in all contexts
- Large text (≥18sp or ≥14sp bold): ≥3:1
- UI components and focus indicators: ≥3:1
- Phase chip text on phase color background: verified per chip (see DESIGN.md PhaseChip section for the ovulation window special case)
- `{colors.irregular_flag}` dot: supplemented with text label — color alone does not carry the communication

### Focus order and keyboard navigation

- Focus order follows reading order (top-to-bottom, left-to-right)
- Modals (Day Detail Sheet, AppLockScreen, PrivacyScreen) trap focus — no background content accessible while modal is open
- On modal dismiss, focus returns to the element that triggered the modal
- No keyboard traps — escape / back gesture always dismisses modal surfaces

### Screen reader behavior on dynamic updates

- Calendar cell update after save: announced as a live region change ("Entry saved for [date]")
- PredictionCard update: announced via `Semantics(liveRegion: true)` wrapper
- Phase change: announced when calendar month first renders or when a new phase begins

---

## Key Flows

---

### Flow 1 — Stéphanie's first launch

**Protagonist:** Stéphanie, 31. She just uninstalled Flo after reading about its data-selling practices. She installed this app from F-Droid five minutes ago.

**Entry point:** Fresh install, first launch.

**Step-by-step:**

1. App opens. The tab bar and calendar do not appear. Instead, the **First Launch Privacy Screen** takes the full screen — no navigation bar, no back button, no skip.

2. Stéphanie reads, top to bottom:
   - App icon and name at the top
   - Four short blocks with icons: local storage only / no internet permission / no account / encrypted
   - Medical disclaimer in small text below
   - A single "Continue" button at the bottom, fixed, always visible

3. She taps **"Continue."** No email prompt. No onboarding quiz. No "set up your cycle length" wizard.

4. The Calendar Screen appears. The calendar shows the current month. Today's cell is highlighted with a primary-color ring. All other cells are neutral. A soft prompt card above the calendar reads: "Log your first period to get started." The LogFAB is visible bottom-right; it performs its single pulse animation.

5. **Climax beat:** Stéphanie realizes there is nothing to configure. No account to verify. No permission dialog waiting. No paywall asking her to upgrade. The app is simply ready. She taps the FAB and the Day Detail Sheet slides up. She taps "Period start." She taps "Save." Haptic. Three taps from empty state to first log.

**Exit point:** Calendar Screen with first partial cycle visible.

**Error / edge cases:**
- If Stéphanie kills the app before tapping Continue, the Privacy Screen will appear again next launch (`hasSeenPrivacyScreen` flag not yet set).
- If the device locale is French, the Privacy Screen and all subsequent content render in French.

---

### Flow 2 — Stéphanie logs a period start mid-morning

**Protagonist:** Stéphanie, at work. Her period arrived overnight earlier than expected.

**Entry point:** She opens the app. App lock is enabled with Face ID.

**Step-by-step:**

1. App opens. The **App Lock Screen** appears — full-screen, minimal. App icon centered. Face ID fires automatically (no tap required). Authentication succeeds in under a second. Fade transition to Calendar.

2. **Calendar Screen.** Today is highlighted. The PredictionCard above the calendar reads: "Period expected around Jun 12–14" — today is June 10. The prediction was close.

3. Stéphanie taps today's cell. The **Day Detail Sheet** slides up. The header shows "Today, June 10." No PhaseChip yet (no logged data for today).

4. In the **Cycle section**: she taps "Period start." The button fills with `{colors.primary}`. A bleeding intensity row appears below: Spotting / Light / Medium / Heavy. She taps "Light."

5. She taps **"Save."** Medium impact haptic fires. The sheet slides down.

6. **Climax beat:** The calendar updates instantly. Today's cell fills with the menstruation rose tint (`{colors.phase_menstruation_tint}`). A small bleeding-intensity dot appears at the bottom of the cell. The PredictionCard transitions: its content changes to "Period started · Day 1" with a Menstruation PhaseChip. The next predicted cycle start recalculates in the background — the new prediction will reflect this cycle's start date. All of it happened in the instant between the haptic and the sheet's close animation completing. No loading indicator. No network spinner. No delay.

**Exit point:** Calendar Screen showing cycle day 1.

**Error / edge cases:**
- If Face ID fails: PIN fallback appears inline on the Lock Screen.
- If Stéphanie taps "Period start" then changes her mind and drags the sheet down: no unsaved changes dialog (no data was saved), sheet dismisses cleanly.
- If she had already logged a period start today (e.g., logged early morning from home): the Day Detail Sheet opens pre-populated; she sees "Period start — set" already active.

---

### Flow 3 — Stéphanie checks her trends after 4 months

**Protagonist:** Stéphanie, 4 months in. She's been logging consistently. She's curious whether her low mood clusters around her period, or whether it's just random.

**Entry point:** She taps the **Trends** tab (bottom navigation, second item).

**Step-by-step:**

1. **Trends Screen** loads with the **Cycle Length** sub-tab active by default. A line chart shows 4 data points — her 4 complete cycles. Cycles 1, 2, and 4 cluster around 28–30 days. Cycle 3 is marked with an `{colors.irregular_flag}` dot at 42 days, with a text annotation: "42 days — longer than your usual range."

2. The average reference line runs horizontally at 29 days, labeled "Avg 29 days." Stéphanie notices cycle 3 visually: it spikes upward from the trend, the flag dot clearly differentiated from the regular markers.

3. She swipes left — or taps the **Symptom Overlay** tab label. The chart transitions. She is now on the **Symptom Overlay** sub-view.

4. The default symptom filter is "Mood." A horizontal chip row at the top shows mood types; she notices the default is "Mood (all)" — it aggregates all mood entries. She selects "Mood: Sad / Anxious" from the filter [ASSUMPTION: mood sub-types are filterable individually in the symptom overlay view].

5. A bar chart renders: 4 bars, one per cycle phase (Menstruation / Follicular / Ovulation window / Luteal). The **Luteal** bar is visibly taller than the others — 14 occurrences versus 3–4 for the other phases.

6. **Climax beat:** Stéphanie sees the pattern clearly for the first time. Her low mood is concentrated in the luteal phase — not random, not tied to events, not post-period. It's pre-period. She has logged 14 days of "sad or anxious" mood in her luteal phases across 4 cycles. This is her own data, from her own device, processed on-device. No algorithm decided to show her this. No server saw her mood data. She screenshots the chart. The app gave her a genuine insight about her body using nothing but her honest logs — and kept those logs entirely private.

**Exit point:** Trends Screen — Symptom Overlay view.

**Error / edge cases:**
- If Stéphanie had never logged mood symptoms: the Symptom Overlay shows an empty state for the selected symptom type: "Mood: Sad/Anxious not yet logged. Start logging symptoms to see patterns."
- If Cycle 3 (the irregular one) had unusual symptom distribution: the chart reflects that cycle's phase data accurately within its longer-than-average phase durations.
- Tapping the irregular cycle data point on the Cycle Length chart shows a tooltip: "Cycle 3 — Jun 15 to Jul 26 — 42 days — longer than your usual range."
