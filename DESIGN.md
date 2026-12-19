# Marlow design rules

Rules learned from corrections. Each one holds app-wide unless it names a screen. Tokens live in `Marlow/App/Theme.swift`, shared components in `Marlow/Shared/Components.swift`, and icon rules in `design/ICONS.md`.

Run `scripts/design-check.sh` after UI changes. It flags violations that can be found in code. Mark a deliberate exception with `// design-check: allow (<reason>)` on the flagged line.

## Surfaces

- **Fills are flat: no gradients on buttons, tiles, badges or backgrounds.** Gradients are allowed only for glow and fade effects, such as the note-scan laser and the fade behind the welcome-screen text.
  Why: gradients read dated next to flat Liquid Glass.
  <!-- 2026-11-26: "everything that's a gradient should be flat" -->
  Exception: the header band at the top of an info card (`CardHeader`) fades from the card's white to a warm off-white (`cardHeaderFill`). Dark mode runs the other way: lighter at the top, fading into the card.
  <!-- 2026-12-16: "add this gradient on that header section" · 2026-12-19: dark mode "feel a bit off, can you invert the gradient" -->

- **Cards use `.card()`: `cardFill` with `layeredShadow`. Default padding 16pt. Onboarding cards are flat (`flatCards`, outline only). Never use a gray-fill card or a solid border.**
  Why: the shadow lifts cards off `pageBackground`. Onboarding doesn't need it.
  <!-- 2026-12-01: "add drop shadow on all cards" · "remove the shadow from the cards in onboarding, they don't need them" -->

- **Outlines and dividers are `Hairline` width (0.5pt, pixel-snapped), never 1pt.**
  <!-- 2026-12-01: "the outline around cards should be 0.5px" · "make dividers 0.5px as well" -->

- **Stacked cards sit 16pt apart.**
  <!-- 2026-12-04: "make it 16pt" (Me, Pet Profile, edit sheets); confirmed as the standard -->

- **Sheets use `pageBackground` with cards on top, the same as pages (`.solidSheet()`). Never the system's grouped gray or glass.**
  Why: consistency with the rest of the app.
  <!-- 2026-12-01: "the sheet should match the same background/card styling as the rest of the app" · 2026-12-04: "the same light gray as other backgrounds" -->

- **A badge overlaid on another element (avatar, unread dot, check, modifier icon) sits in the bottom-right corner, with a ring in the color of the surface behind it. Never a fixed white ring.**
  Why: the ring separates the badge cleanly in both light and dark mode.
  <!-- 2026-12-04: "the ring around the squares should be the same color as the background" · "in dark mode, can the rings around the circles be dark gray" -->

## Color

- **Every color is an adaptive token from Theme.swift. Never a raw `.white`, `.black` or `Color(red:)` for text, fills or rings.** Check every change in dark mode.
  <!-- 2026-12-01: toast "unreadable since it stays white" · outline "not visible" in dark mode -->

- **Primary buttons are brand orange (`PrimaryButton`), in sheets too. Ink is for icons on glass, menu icons and emphasis, not primary buttons.**
  <!-- 2026-12-01: "make primary buttons brand orange again" · "the primary buttons in the sheets should be orange as well" -->

- **Secondary and utility controls (copy, share, call, text, ellipsis, spinners, secondary CTAs, glass buttons, unselected chips) are `controlInk` on `fieldFill` or glass. Never orange, ink or `textSecondary`.**
  Why: keeps orange and ink for the one main action. `controlInk` sits between ink (15:1, too heavy) and `textSecondary` (5:1, read as disabled) at 7.6:1, so every gray button reads the same and passes AAA.
  <!-- 2026-12-05: "make it consistent if we want black on gray or gray on gray for buttons, figure out what's accessible then meet in the middle" -->
  <!-- 2026-11-27: copy/share "make them gray" · 2026-12-02: "make the ellipses gray" -->

- **Selected: a `marlowOrange` outline or check, a light orange fill, and `marlowOrangeText` for the text. Unselected: gray icon and text.**
  <!-- 2026-12-04: "add a light orange background on the selected state" · "make the text a dark orange when selected" · 2026-12-02: non-selected "make the icon and text gray" -->

- **Text on a tinted fill uses the dark shade of that tint (`onGreenTint`, `marlowOrangeText`), never ink or black.**
  <!-- 2026-11-27: "black text on green banners, can you make it a dark green instead?" -->

## Typography

- **Text always uses a `MarlowTextStyle` role (`.marlow` / `.marlowFont`). Gray text uses `.marlowSecondary`. No text goes below Allo 450. When something reads thin, make it heavier (text, chevrons, strokes).**
  Why: Allo reads thin on screen.
  <!-- 2026-11-27: "this isn't using our text styles properly" · "too thin in places" · 2026-12-04: "the chevron icon is too thin across the board" -->

- **Every text field, search bars included, uses `fieldStyle()` / `.alloInput`. Only name and phone use the big onboarding input.**
  Why: consistency. This correction came up five times.
  <!-- 2026-11-27: "match the phone number text input across the board" · "only keep the name and phone number as big text inputs" -->

- **Key/value rows: the label is `callout` semibold in `textSecondary`, the value is `callout` regular in ink (as in `KeyValueRow`).**
  Why: the value is what people come to read.
  <!-- 2026-12-01: "the titles should be a lighter gray and the content should be black" -->

- **Side-by-side rows (label on the left, value or picker on the right, as in the Edit pet card, `MenuRow` and Me's setting rows): the label is ink, the value is `marlowSecondary` in `textSecondary`.**
  Why: the label says what the row is; the value is a setting, read at a glance. The stacked `KeyValueRow` above is the exception: there the content is the point.
  <!-- 2026-12-05: "the content on the right should be secondary, not the title/label" · "this should be the pattern for all instances of this" -->

## Motion

- **When a selection or content changes, the new state appears instantly (`InstantSelectStyle`, `.selectionPop`, `.changePop`). Never use a plain opacity fade-in, `.easeInOut` or `.linear` for a state change.** Scale combined with opacity (a pop) is fine. Dim scrims, the launch screen dissolving away and the blinking text cursor may fade.
  Why: "feels sluggish since there's a fade… make it a light haptic instead."
  <!-- 2026-11-26 … 2026-12-04: about nine fade corrections; "i meant any animation that's just a fade in" -->

- **Content that changes as a group (day swipe, calendar, list, sheet rows) moves as one unit. Children get no stagger and no animation of their own.**
  Why: separate motions at once feel overwhelming and dizzying.
  <!-- 2026-12-01: "should feel like they're all moving on one plane" · 2026-12-04: checkboxes "should be enjoined with the list" -->

- **All motion uses the `Animation.marlow*` springs. Character animation (the mascot) uses springs with bounce, never linear curves.**
  Why: linear motion reads as mechanical.
  <!-- 2026-12-04: "the in and out of the tongue is too linear" · "the tail wag feels too mechanical" -->

- **Back transitions move in the opposite direction from forward ones.**
  <!-- 2026-11-26: "the animation still makes it look like you're going forward" -->

## Interaction

- **Everything tappable shrinks on press, even on a quick tap: `PressableStyle`, `InstantSelectStyle` or `CardPressStyle`. Never use a plain button style on a tappable custom view.**
  Why: a tap with no visible press feels unresponsive.
  <!-- 2026-11-27: "they only shrink when i long press" · 2026-12-04: "the same shrink animation" -->

- **Play haptics only through `Haptics.play` / `.marlowFeedback` with a `MarlowHaptic`. Never use `UIImpactFeedbackGenerator` or `.sensoryFeedback` directly.** Use `marlowPrimary` for the main CTA, `marlowSelect` for picking, `marlowTick` for small adjustments and thresholds, and `marlowError` for failures.
  Why: "all the haptics should be subtle, soft ones," with "the primary cta… heavier."
  <!-- 2026-11-27 -->

- **Selection changes, tab switches, drawer open/close and gesture commit thresholds each play a `MarlowHaptic`.**
  Why: the haptic confirms the action, standing in for an animation.

- **Drag gestures follow the finger 1:1, can be interrupted, play `marlowTick` at the commit threshold, and start only on real movement (a tap on a card never turns into a swipe). Anything a gesture opens, the reverse gesture closes.**
  <!-- 2026-11-27: "partially swipe… haptic for when i hit the swipe threshold" · 2026-12-02: "swipe back gesture… needs to be interruptible" -->

- **Show the pressed and selected state before a sheet or drawer dismisses. Results appear before the surface that produced them closes.**
  <!-- 2026-12-01: "i don't see the pressed state and the selected state before the drawer closes" -->

- **Sheets: title in the header, close on the left, a check on the right for edit sheets. Single-choice pickers save and dismiss on tap, with no confirm button. Sheet height fits the content.**
  <!-- 2026-11-27: "move the title to the header of the sheet" · 2026-12-04: "tapping an option selects and saves it automatically" -->

- **Selection marks: cards show no mark when unselected. List rows show an empty `circle` when unselected and a `check-circle` when selected.**
  <!-- 2026-11-27: "don't show the unselected checkmark" (cards) · 2026-12-01: "keep the empty check circles" (list rows) -->

- **Destructive actions have red text and a red icon, and confirm through a native `confirmationDialog`.**
  <!-- 2026-12-01: "make both text and icon red" · 2026-12-04: sign out "native ios dialog… red" -->

- **Developer and prototype tools live only in the debug menu, never on user-facing screens.**
  <!-- 2026-12-01: "place it in the debug menu" · "we don't need the prototype card in the Me tab" -->

## Icons

See `design/ICONS.md`. In short: custom symbols only, never SF Symbols.

- **Status and remove glyphs use circle variants (`check-circle`, `cross-circle`), never a bare check or x.**
  Why: matches the round, friendly icon set.
  <!-- 2026-12-01 … 2026-12-04: five corrections -->

## Layout

- **Empty states, centered: a base icon with a bottom-right modifier badge, then a title, a one-line subtitle and a medium CTA.**
  Why: one recognizable pattern.
  <!-- 2026-12-04: no tasks, notifications, emergency info, breed search -->

- **Onboarding screens: a back button on each, the CTA pinned above the keyboard while content stays still, scrolled to the top on entry, and the keyboard up on text-entry screens.**
  Why: every onboarding screen should be consistent.
  <!-- 2026-12-03/04 -->

## Copy

- **By default, add no eyebrows, card titles, field labels, hint text or chrome (chevrons, separator dots). Add them only when the content is ambiguous without them.**
  Why: "they're not useful."
  <!-- 2026-12-03/04: "Remove the titles from the cards" · "remove the little text underneath the text inputs"; supersedes 2026-12-01 "add labels above the fields" -->

- **Copy names the pet and the people, never "Marlow" or "your pet". Keep it short, in sentence case.**
  Why: personal and warmer.
  <!-- 2026-12-04: "replace 'anything else Marlow needs' with the name of the pet" -->
