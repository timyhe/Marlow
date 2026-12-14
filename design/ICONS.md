# Marlow icons

## Origin

"Soft line": friendly, round outline icons modeled on the Family wallet app's settings icons. They replace every SF Symbol in the app. Round ends, round joins and soft corners follow Allo, which the app sets at roundness (ROND) 75. The weight sits near Allo's regular/semibold stems at row-label sizes. Candidates B (2.25 stroke) and C (duotone, body at 22%) were shown and dropped in favor of this lighter line.

## Rules (24-unit canvas)

- Live area 2–22. Round containers (circle, check-circle, clock, info, smiley, person) use a ring of r 9.25 centered at 12,12. Square-ish bodies are about 14–15 wide with corner radius 3–3.5; small parts (clips, handles) use radius 1.5–1.8.
- Stroke 1.75, round caps and joins everywhere. No sharp corners: points (star, warning, pencil tip) are softened by the round join only.
- One tone. Small solid parts (eyes, info dot, door knob, wifi dot) are filled circles of r 0.9–1.2.
- Minimum clear gap between strokes: 1.5.
- Modifier badge: centered at 17,17 with outer radius 4 (a clock ring or a plus with arms of 3). The base icon is cut back by a circle of r 4 + 0.875 + 1.5.
- Slash ("-off" icons): from 4,4 to 20,20, with a 1.5 gap cut on both sides.
- Use the fewest parts that read, and borrow SF Symbol proportions for familiar objects. Add detail (extra teeth, shell plates, a tongue) only when asked. <!-- 2026-12-01: "you've overcooked the key" · "you're overcooking the turtle, simplify it" -->
- Solid twins (`-fill`): the body filled, with inner details cut out as 1.75 lines or shapes. They exist only where a selected state needs them (the tab bar).

## Pipeline

The source geometry lives in `design/icon-pipeline/icons.mjs`, written as stroke centerlines. `build.mjs` turns each icon into one outlined path with nonzero winding, using CanvasKit (Skia) for stroking and booleans and a custom pass that fixes contour direction. It then writes two things:

- `design/icons/<name>.svg`: a preview copy, `currentColor`, 24-unit viewBox.
- `Marlow/Assets.xcassets/Icons/<name>.symbolset`: an SF Symbols template (v3) with the same outline in Ultralight-S, Regular-S and Black-S. So the icons don't change with font weight.

Rebuild the shipped set with `cd design/icon-pipeline && npm install && npm run build:solid` (see Solid variant below). Each build deletes and rewrites the whole `Icons` folder.

Template mapping: K = 4.24 template units per canvas unit at the Small scale, and canvas y 12 sits at the cap-height middle (−35.23). The margins sit at the canvas edges, so every icon has the same advance width. With this mapping, `.font(.system(size: 17))` draws the 24-unit canvas at about 1.3 × 17 pt. This was checked against Allo text in the simulator.

### Solid variant (shipped)

The app ships the solid set. Rebuild with `npm run build:solid`, never with plain `npm run build`, which would put the line set back. Both use the same names, so the app code doesn't change. Previews go to `design/icons-solid`. The line drawings remain the source the solids are made from.

- Icons that read thin next to the solids are rebuilt in `solids` as masses: walk (head disc, limbs of 2.2–3.4, back arm held clear of the torso) and Wi-Fi (two arcs 2.8 wide at r 5.4 and 10.2, dot r 1.7). `sw(d, w)` sets a custom stroke width, for these solid masses and for the heavier line icons. Chevrons and the bare `check` are 2.25 (`CHEVRON_W`): at 1.75 they read thin beside text, and the checkbox check should match the chevrons. <!-- 2026-12-04: "make the checkmark icon as thick as the chevron" --> The plus (bare, in `plus-circle` and on `person-plus`) is 2.25 too. <!-- 2026-12-05: "make the plus icons lines thicker across the board" --> Other line-only icons (arrows, cross, quote, link, replay) keep 1.75.
- Must-not-eat tags use `cross-circle` (a disc with the cross cut out). Tag icons are 14 pt so the cut-outs stay open, and a tag with an icon has a 6.5 pt leading inset so the round icon sits as close to the capsule end as it does to the top and bottom.
- `map-pin` is the pin alone: the ground ellipse was dropped as too busy for an address row.

- Each icon's solid version is made automatically from its line drawing by `solid()` in `build.mjs`. Every closed shape that isn't inside another closed shape becomes a filled body (its outline included). Strokes and dots inside a body are cut out at their own width. Everything outside the bodies stays as drawn. A stroke whose centerline lies wholly on a body is a detail: wherever one of its open ends reaches the body's edge it runs on 2.5 past it, so the cut breaks through the outline (ball seams, the envelope's flap, the calendar's header line, ruler ticks) instead of leaving a thin rim. A stroke that is only the outline of a filled shape must be `k()`, or it would be cut as a detail (the key's rounded edge).
- Line-only icons (arrows, chevrons, cross, check, plus, quote, wifi, walk, link) stay lines, as with SF Symbols' `.fill` variants.
- Ops marked `k()` in `icons.mjs` are drawn last and never filled or cut. The off-slash and its gap use it, and so does the plus on person-plus.
- `solids` in `icons.mjs` holds hand-made exceptions: closed versions of open bodies (doors, share, trash, gift, paste), people drawn as two solid figures, the hole kept in weight, and the house with its door cut out as a full opening through the bottom edge. `circle: null` keeps the unselected radio hollow.
- The existing `-fill` twins (dog, cat, paw, clipboard, person-circle) are used as the solid versions of those icons. The solid build also ships every icon's line drawing as `<name>-line`. Every icon on Liquid Glass uses it: glass buttons, the header, toasts, toolbars and menus.

## Sizes

One drawing serves every size. Icons are sized by `.font(.system(size:))` the way SF Symbols were, from 11 pt (Tag) to 56 pt (the welcome hero bubble). The style has no ornaments to drop at small sizes, and the line scales with the icon. No display sizes were changed from what the SF Symbols used.

## Usage

- `Image("name")`, `Label(_, image: "name")`, `ContentUnavailableView(_, image:)`.
- `Button(_, icon: "name")`: a helper in `Shared/Components.swift`, standing in for `Button(_:systemImage:)`.
- Tab bar icons are always the `-fill` twin: black when selected, dimmed when not. Any icon used as a tab needs a `-fill` twin. <!-- 2026-12-04: "keep all the status bar icons filled" -->

## Decisions

- New objects for the pet app: food is a **bowl** (was a fork and knife), treats a **bone** (was a heart), brushing a **comb** (was scissors), and amount a **weight** (was a set of scales; a measuring scoop was tried and read as a saucepan). Regular sitter uses **heart**, and "No tasks yet" uses **clipboard**. "No pet info" uses **note**, not clipboard: it's about written info, not tasks. <!-- 2026-12-04: "the no pet info icon should be a note icon not a clipboard" -->
- `bowl` follows a pet-bowl reference, with the bone on its side left out: a wide bowl that flares toward its base, its bottom edge bowed (corners 18.8, middle 20.9), its top edge the front of the rim, sagging in the middle for a touch of depth, and a lumpy cloud of food sitting down inside the rim. The food is drawn on a 16-wide frame and set at 0.79 × 0.85 about the middle of its bottom (`bowlFood`), so it sits small in the bowl as in the reference. Three clump curves follow the reference's lengths and placements: a long one up the left lump, a short one high in the middle and a middling one low on the right, drawn 1.4 wide. Each end sits so a point 1.2 past it stays inside the food. Otherwise the solid's cut runs on through the outline, as it did when the left curve started lower. In the line version, the small food leaves the curves close to the outline. Kibble dots were tried first. The food's bottom follows the rim's front curve, GAP clear, and its narrower set keeps its sides clear of the rim's raised corners. The automatic solid fills both and cuts the arches out. Dropped versions: a shallow bowl with a flat rim band, and an elliptical rim seen from above (the line version kept only stubs of rim).
- `check-circle` is solid (a disc with the check cut out) because it marks a selected or completed state. Its unselected partner is the outline `circle`.
- `clock-alert` is an alarm clock (bell arcs and feet) with the "!" inside the face. Hands and "!" together don't fit; the bells keep it a clock. A badge at r 4 was too small to read at 15 pt.
- Vet is `cross-box` (a rounded square with a 4-wide cross cut out); the stethoscope read as thin and tangled.
- `key` is a filled key at 45° with two square teeth on the blade, drawn as fills with a 0.7 `k()` edge to soften the corners. `comb` is a spine with six 1.6-wide teeth at 45°. Both are fills in the line set too.
- `tortoise` is one low, splayed silhouette (domed shell, a head reaching forward on a neck, two stubby legs) with one curved band 1.4 wide cut under the shell and an eye cut in the head (r 0.75), from the user's sketch. More parts (separate rim, plates, round head) read as overcooked.
- `cat` and `dog` break two set rules to stay clean and cute: their outlines are `PET_LINE_W` 1.4 (not 1.75) and their mouths and whiskers `DETAIL_W` 1.2. At full weight they read heavy and busy.
  - Cat: a wide face (3.8–20.2) with tall pointed ears, eyes the same as the dog's (pills at r 0.9 × `DOG_SCALE`), a nose and a w-mouth hanging from it, both grown 1.2 about the nose top (12, 13.5) so they grow down, away from the eyes, and two whiskers a side reaching past the face. `cat-fill` cuts the eyes, nose and mouth out of the disc and keeps the whiskers as lines outside it.
  - Dog: traced from the user's front-view line reference, mapped from pixels to the canvas and smoothed with Catmull-Rom. A domed head, ears sweeping out and down from it. Each ear's inner edge is a free, gently curved line that ends at eye height, and a separate jaw line runs from ear tip to ear tip under a round, soft chin. Away from the reference: ears turned out 8° and scaled to 0.9 of it, face narrowed to 0.92, eyes (pills, see below), nose and smile at 0.86. No tongue. The whole drawing is then scaled by `DOG_SCALE` 1.22 about the canvas center (line and cut widths unchanged): as traced it was 18.8 wide and read much smaller than the cat in the pet picker. At 1.16 (outer edge 1.2–22.8, the cat's width) it still read small; at 1.22 it runs 0.7–23.3. In `dog-fill` the silhouette grows by 1.4 to match the line's outer edge, and each ear is split off by a 1.0 cut (`DOG_EAR_CUT`) centered on the line drawing's ear inner edge. It runs on past the ear tip, so the cut opens through the outline and never eats into the face.
  - Eyes on both are soft vertical pills (`pill()`), matching the welcome-screen mascot: 1.5 × r wide, 2.2 × r tall, fully rounded, where r was the old round eye's radius (0.9). They were round dots before.
  - Dropped versions:
    - one silhouette with the ears merged into the head (read as a sweater, however the sides were curved)
    - ears in front of a round face, or behind it (only thin crescents showed)
    - ears too big (they squeezed the face)
    - short seams (a tennis ball) and seams curling in (a cinnamon bun)
    - a narrow face (a hot dog) and straight cheeks
    - a side profile
    - whiskers, a tongue or more detail on the dog
- `paw` toes are r 2.45 (solid). The middle pair is pulled in to 5.5 apart (about 0.6 clear) and sits at y 7.2, 1.85 above the pad; at y 6 the toes floated away from the palm. The outer toes stay at 4.4/19.6, y 11.4.
- The app icon (`AppIcon.appiconset/AppIcon.png`) is drawn from `design/app-icon.svg`: the wordmark's M, ear included, on brand orange that deepens toward the bottom (#FF8C47 to #F56A28) with a very faint warm glow from above the top centre. The M is white fading to a faint warm tint (#FFE6D6) at its foot, with a soft shadow under it. It is the M group from `website/assets/wordmark.svg` at `translate(32.22 23.23) scale(0.6)` on a 100-unit canvas, about 56% of the icon wide. It sits halfway between centring the letter and centring the whole mark, so the ear's weight on the left is balanced: the M is a touch right of centre. 1024 px square, no alpha. `website/assets/apple-touch-icon.png` (180 px) and `app-icon.png` (the home demo's copy) are the same image. The favicon is just the mark in brand orange on nothing: `favicon.svg`, and `favicon.png` (64 px, transparent). No script makes them: re-render them by hand if the M changes.
- `copy` and `card-stack` draw the back page as a full shape with a GAP cut around the front one, so both pages share one corner radius.
- `info` has a 2.3-wide stem and a dot of r 1.4 so the cut-out reads. The `replay` arrowhead is turned 18° about its tip to follow the arc.
- Litter is `litter` (was `sparkles`, which didn't say litter): a shallow tray with a rim lip, cut across by the lip line in the solid, and a scoop above it tilted -20° with its handle to the upper right. The scoop head is a fill with two slots cut out, in the line set too, like `comb` and `key`. A first try (a deep tray with a heap and a capsule handle standing up out of it) read as a bowl with a pill. <!-- 2026-12-05: "why is litter sparkles?" -->
- `door-open` swings toward you on its left hinges, so in perspective the leaf's free edge runs down past the floor line and its bottom corner shows beneath it (to 22.4, past the live area). The floor stops behind the leaf. <!-- 2026-12-09: "the edge of the door should be revealed beneath the bottom to show that it's ajar" -->
- `card-stack` is two fanned cards. Flat lines above one card read as a jar.
- Outlines instead of strokes, because Xcode custom symbols need filled paths. As a result the SVGs can't take a CSS body fill; the `-fill` twins cover the selected state.

## Review

`design/icon-gallery.html` shows every solid icon by name at 64, 28 and 18 px. Regenerate it with `node gallery.mjs` after `build:solid`.

## Neighbors

Render new icons beside `bell`, `lock` and `dog`.

## Colored style (debug toggle)

A second style for task tiles, notification rows and the welcome orbit, switched by **Icons › Colored / Classic** in the debug panel (`ColorIcons.key`, Colored by default). It was a toggle first; a picker names both states so it can't be misread. Each icon is drawn in its real-life colors in two or three tones, like the sitting dog: a neon yellow tennis ball with white seams, a blue bowl of brown kibble with a bone decal, a gray walker, a bone-colored bone, a red and white capsule, a teal litter tray with a periwinkle scoop, an orange tabby, a goldfish, a wooden door in a cream frame (open, with warm light behind it and its thick edge showing, for arrivals; shut with two panels for departures), and so on. Shading is a crescent on the lower right (`edge(_:_:)`), and a small white glint where it helps.

- Drawn in code in `Shared/ColorIcons.swift` on the same 24-unit canvas, not in the symbol pipeline, because SF Symbols templates can't carry fixed colors.
- Containers: Activity tiles are white (`bubbleFill`) with a 0.5 pt light gray border; notification rows sit on a light gray circle (`fieldFill`); the welcome bubbles keep their disc. The icon fills 66% of a tile or bubble.
- A name without a drawing falls back to the one-color icon in its old color.
