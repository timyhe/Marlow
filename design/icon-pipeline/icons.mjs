// Source geometry for every Marlow icon, on the 24-unit canvas.
// Ops run in order: s() adds a 1.75 round stroke, f() adds a fill, x() subtracts a fill,
// xs() subtracts a stroke, shape() unites fills (minus subs) and adds the result's stroke.
import svgpath from "svgpath";

export const W = 1.75; // stroke
export const GAP = 1.5; // min clear gap
const s = (d) => ({ op: "add", mode: "stroke", d });
const f = (d) => ({ op: "add", mode: "fill", d });
const x = (d) => ({ op: "sub", mode: "fill", d });
const xs = (d, w = W + 2 * GAP) => ({ op: "sub", mode: "stroke", d, w });
const sw = (d, w) => ({ op: "add", mode: "stroke", d, w }); // stroke at a custom width (solid set only)
const k = (o) => ({ ...o, keep: true }); // solid mode: drawn on top, never cut or filled
const shape = (union, sub = []) => ({ op: "add", mode: "shape", union, sub });

export const circle = (cx, cy, r) =>
  `M${cx - r} ${cy}A${r} ${r} 0 1 0 ${cx + r} ${cy}A${r} ${r} 0 1 0 ${cx - r} ${cy}Z`;
export const rrect = (x0, y0, w, h, r) =>
  `M${x0 + r} ${y0}H${x0 + w - r}A${r} ${r} 0 0 1 ${x0 + w} ${y0 + r}V${y0 + h - r}A${r} ${r} 0 0 1 ${x0 + w - r} ${y0 + h}H${x0 + r}A${r} ${r} 0 0 1 ${x0} ${y0 + h - r}V${y0 + r}A${r} ${r} 0 0 1 ${x0 + r} ${y0}Z`;
const rot = (d, deg, cx = 12, cy = 12) => svgpath(d).rotate(deg, cx, cy).toString();
const mirror = (d) => svgpath(d).scale(-1, 1).translate(24, 0).toString();
const flipV = (d) => svgpath(d).scale(1, -1).translate(0, 24).toString();
const move = (d, dx, dy) => svgpath(d).translate(dx, dy).toString();
const star = (cx, cy, ro, ri, n = 5) => {
  const pts = [];
  for (let i = 0; i < n * 2; i++) {
    const r = i % 2 ? ri : ro;
    const a = (Math.PI / n) * i - Math.PI / 2;
    pts.push(`${(cx + r * Math.cos(a)).toFixed(3)} ${(cy + r * Math.sin(a)).toFixed(3)}`);
  }
  return `M${pts.join("L")}Z`;
};

// ---- shared parts --------------------------------------------------------
const RING = circle(12, 12, 9.25); // round containers
const BADGE = { cx: 17, cy: 17, r: 4 }; // modifier, bottom-right
const badgeCut = x(circle(BADGE.cx, BADGE.cy, BADGE.r + W / 2 + GAP));
// One four-point sparkle with curved sides, the big star of `sparkles` scaled to radius r.
const sparkle = (cx, cy, r) => {
  const q = (dx, dy) => `${(cx + dx * r / 7).toFixed(3)} ${(cy + dy * r / 7).toFixed(3)}`;
  return `M${q(0, -7)}C${q(0.5, -2.8)} ${q(2.8, -0.5)} ${q(7, 0)}C${q(2.8, 0.5)} ${q(0.5, 2.8)} ${q(0, 7)}` +
    `C${q(-0.5, 2.8)} ${q(-2.8, 0.5)} ${q(-7, 0)}C${q(-2.8, -0.5)} ${q(-0.5, -2.8)} ${q(0, -7)}Z`;
};
// A sparkle badge at the bottom right: the base is cut back along the sparkle's own outline rather
// than a circle, so the gap hugs its points.
const SPARKLE_BADGE = sparkle(17.4, 17.4, 4.1);
// The note keeps only the cut; the sparkle is its own icon on the same canvas, so the app can stack the
// two and tint the sparkle separately.
const sparkleBadgeCut = k(xs(SPARKLE_BADGE));
const SLASH = "M4 4L20 20";
const slashed = (ops) => [...ops, k(xs(SLASH)), k(s(SLASH))];
const CLIPBOARD_BOARD = "M8.6 4.6H8.2C6.4 4.6 5 6 5 7.8V17.4C5 19.2 6.4 20.6 8.2 20.6H15.8C17.6 20.6 19 19.2 19 17.4V7.8C19 6 17.6 4.6 15.8 4.6H15.4";
const CLIPBOARD_CLIP = rrect(8.6, 3, 6.8, 3.4, 1.7);
const ellipse = (cx, cy, rx, ry) => `M${cx - rx} ${cy}A${rx} ${ry} 0 1 0 ${cx + rx} ${cy}A${rx} ${ry} 0 1 0 ${cx - rx} ${cy}Z`;
const DETAIL_W = 1.2; // whiskers, mouths, tongue, ear gap: lighter than the outline
// dog: traced from a line reference; the ear's inner edge is a free line ending at eye height
// dog: traced from a line reference; the ear's inner edge is a free line ending at eye height
// dog: traced from a line reference; the ear's inner edge is a free line ending at eye height
// dog: traced from a line reference; the ear's inner edge is a free line ending at eye height
// dog: traced from a line reference; the ear's inner edge is a free line ending at eye height
// The dog was traced small (18.8 × 13.8 solid) and read much smaller than the cat (21.4 × 17.7) side by side.
// DOG_SCALE grows its geometry about the canvas center; line and cut widths stay as they are.
const DOG_SCALE = 1.22; // outer edge 0.7–23.3, a touch wider than the cat (1.2–22.8) so it holds its own beside it; 1.16 still read small
const dogS = (d) => svgpath(d).translate(-12, -12).scale(DOG_SCALE).translate(12, 12).round(2).toString();
const DOG_HEAD_LINE = dogS("M7.14 8.93C7.14 9.29 7.31 10.38 7.16 11.1C7.01 11.82 6.5 12.8 6.26 13.24C6.02 13.68 5.97 13.68 5.7 13.76C5.43 13.84 4.97 13.88 4.63 13.71C4.29 13.55 3.9 13.18 3.68 12.77C3.46 12.36 3.31 11.82 3.3 11.26C3.29 10.7 3.4 9.97 3.61 9.41C3.81 8.85 4.16 8.29 4.53 7.91C4.9 7.53 5.35 7.23 5.83 7.12C6.31 7.01 6.98 7.3 7.43 7.24C7.88 7.18 8.11 6.95 8.52 6.76C8.93 6.57 9.31 6.26 9.89 6.11C10.47 5.96 11.3 5.87 12 5.87C12.7 5.87 13.53 5.96 14.11 6.11C14.69 6.26 15.07 6.57 15.48 6.76C15.89 6.95 16.12 7.18 16.57 7.24C17.02 7.3 17.69 7.01 18.17 7.12C18.65 7.23 19.1 7.53 19.47 7.91C19.84 8.29 20.19 8.85 20.39 9.41C20.59 9.97 20.71 10.7 20.7 11.26C20.69 11.82 20.54 12.36 20.32 12.77C20.1 13.18 19.71 13.55 19.37 13.71C19.03 13.88 18.57 13.84 18.3 13.76C18.03 13.68 17.98 13.68 17.74 13.24C17.5 12.8 16.99 11.82 16.84 11.1C16.69 10.38 16.86 9.29 16.86 8.93"); // line: both ears and the dome, open at the ears' inner tops
const DOG_JAW = dogS("M6.26 13.24C6.4 13.53 6.9 14.52 7.1 14.97C7.3 15.42 7.29 15.61 7.48 15.93C7.67 16.25 7.95 16.59 8.25 16.88C8.55 17.17 8.91 17.44 9.29 17.65C9.67 17.86 10.1 18.02 10.55 18.13C11 18.24 11.52 18.31 12 18.31C12.48 18.31 13 18.24 13.45 18.13C13.9 18.02 14.33 17.86 14.71 17.65C15.09 17.44 15.45 17.17 15.75 16.88C16.05 16.59 16.33 16.25 16.52 15.93C16.71 15.61 16.7 15.42 16.9 14.97C17.1 14.52 17.6 13.53 17.74 13.24"); // line: cheeks and chin, from ear tip to ear tip
const DOG_SIL = dogS("M12 18.31C11.52 18.31 11 18.24 10.55 18.13C10.1 18.02 9.67 17.86 9.29 17.65C8.91 17.44 8.55 17.17 8.25 16.88C7.95 16.59 7.67 16.25 7.48 15.93C7.29 15.61 7.3 15.42 7.1 14.97C6.9 14.52 6.49 13.44 6.26 13.24C6.03 13.04 5.97 13.68 5.7 13.76C5.43 13.84 4.97 13.88 4.63 13.71C4.29 13.55 3.9 13.18 3.68 12.77C3.46 12.36 3.31 11.82 3.3 11.26C3.29 10.7 3.4 9.97 3.61 9.41C3.81 8.85 4.16 8.29 4.53 7.91C4.9 7.53 5.35 7.23 5.83 7.12C6.31 7.01 6.98 7.3 7.43 7.24C7.88 7.18 8.11 6.95 8.52 6.76C8.93 6.57 9.31 6.26 9.89 6.11C10.47 5.96 11.3 5.87 12 5.87C12.7 5.87 13.53 5.96 14.11 6.11C14.69 6.26 15.07 6.57 15.48 6.76C15.89 6.95 16.12 7.18 16.57 7.24C17.02 7.3 17.69 7.01 18.17 7.12C18.65 7.23 19.1 7.53 19.47 7.91C19.84 8.29 20.19 8.85 20.39 9.41C20.59 9.97 20.71 10.7 20.7 11.26C20.69 11.82 20.54 12.36 20.32 12.77C20.1 13.18 19.71 13.55 19.37 13.71C19.03 13.88 18.57 13.84 18.3 13.76C18.03 13.68 17.97 13.04 17.74 13.24C17.51 13.44 17.1 14.52 16.9 14.97C16.7 15.42 16.71 15.61 16.52 15.93C16.33 16.25 16.05 16.59 15.75 16.88C15.45 17.17 15.09 17.44 14.71 17.65C14.33 17.86 13.9 18.02 13.45 18.13C13 18.24 12.48 18.31 12 18.31Z"); // solid: the whole head
const DOG_EAR_CUT = dogS("M7.14 8.93C7.14 9.29 7.31 10.38 7.16 11.1C7.01 11.82 6.5 12.6 6.26 13.24C6.02 13.88 5.8 14.66 5.71 14.94"); // solid: on the line drawing's ear edge, out through the corner under the ear tip
const DOG_CUT_W = 1.0;
// Pill eyes, like the welcome-screen mascot's: 1.5 × r wide and 2.2 × r tall, fully rounded, where r is the old round eye's radius.
const pill = (cx, cy, r) => rrect(cx - 0.75 * r, cy - 1.1 * r, 1.5 * r, 2.2 * r, 0.75 * r);
const DOG_EYES = dogS(pill(9.3, 11.85, 0.9) + pill(14.7, 11.85, 0.9));
const DOG_NOSE = dogS("M10.84 12.95H13.16C13.68 12.95 13.93 13.51 13.59 13.86L12.56 14.63C12.26 14.85 11.74 14.85 11.44 14.63L10.41 13.86C10.06 13.51 10.32 12.95 10.84 12.95Z");
const DOG_MOUTH = dogS("M12 14.96V15.6M8.9 14.87C9.59 16.16 11.23 16.46 12 15.39 12.77 16.46 14.41 16.16 15.1 14.87"); // the stem runs on to 15.6, past the smile's cusp (15.39), so its cap fills the notch under the cusp
const PET_LINE_W = 1.4; // cat and dog line drawings: outlines lighter than the set's 1.75
// Cat eyes match the dog's rendered eyes (pills at r 0.9 × DOG_SCALE).
const CAT_EYES = pill(8.9, 11.9, 0.9 * DOG_SCALE) + pill(15.1, 11.9, 0.9 * DOG_SCALE);
// Nose and mouth grown 1.2 about the nose top (12, 13.5), so they grow down, away from the eyes.
const catF = (d) => svgpath(d).translate(-12, -13.5).scale(1.2).translate(12, 13.5).round(2).toString();
const CAT_NOSE = catF("M11 13.5H13C13.45 13.5 13.65 14 13.35 14.3L12.45 15.05C12.2 15.25 11.8 15.25 11.55 15.05L10.65 14.3C10.35 14 10.55 13.5 11 13.5Z");
const CAT_MOUTH = catF("M10.2 15.6C10.6 16.5 11.7 16.5 12 15.1C12.3 16.5 13.4 16.5 13.8 15.6");
const CAT_WHISKERS = "M1.9 12.9L6 13.5M2.2 15.7L6.1 14.7M22.1 12.9L18 13.5M21.8 15.7L17.9 14.7";
const CAT_HEAD = "M3.8 13.4C3.8 11.2 4.3 9.3 5 7.8L5.2 4.8C5.25 3.9 6.2 3.5 6.9 4L10 6.2C10.65 6.1 11.3 6.05 12 6.05C12.7 6.05 13.35 6.1 14 6.2L17.1 4C17.8 3.5 18.75 3.9 18.8 4.8L19 7.8C19.7 9.3 20.2 11.2 20.2 13.4C20.2 17.2 16.6 19.6 12 19.6C7.4 19.6 3.8 17.2 3.8 13.4Z";
const PAW_PAD = "M12 11.5C14.6 11.5 17.5 14.6 17.5 17C17.5 18.8 16.2 19.8 14.6 19.8C13.6 19.8 12.9 19.4 12 19.4C11.1 19.4 10.4 19.8 9.4 19.8C7.8 19.8 6.5 18.8 6.5 17C6.5 14.6 9.4 11.5 12 11.5Z";
const PAW_TOES = [[4.4, 11.4], [9.25, 7.2], [14.75, 7.2], [19.6, 11.4]]; // toes r 2.45 solid; middle pair 5.5 apart (about 0.6 clear) and dropped to 1.85 above the pad, on request
const PERSON_HEAD = circle(12, 10, 3);
const PERSON_SHOULDERS = "M6.7 18.4C8 16.6 9.9 15.6 12 15.6C14.1 15.6 16 16.6 17.3 18.4";
const TRAY = "M8.5 9.5H8C6.3 9.5 5 10.8 5 12.5V17.5C5 19.2 6.3 20.5 8 20.5H16C17.7 20.5 19 19.2 19 17.5V12.5C19 10.8 17.7 9.5 16 9.5H15.5";
const BELL = "M12 3.6C8.8 3.6 6.5 6.1 6.5 9.3V12.5C6.5 13.5 6 14.4 5.2 15C4.4 15.6 4.8 16.8 5.8 16.8H18.2C19.2 16.8 19.6 15.6 18.8 15C18 14.4 17.5 13.5 17.5 12.5V9.3C17.5 6.1 15.2 3.6 12 3.6Z";
const BELL_CLAPPER = "M9.8 19.7C10.3 20.4 11.1 20.8 12 20.8C12.9 20.8 13.7 20.4 14.2 19.7";
const EYE = "M2.5 12C4.5 7.9 8 5.5 12 5.5C16 5.5 19.5 7.9 21.5 12C19.5 16.1 16 18.5 12 18.5C8 18.5 4.5 16.1 2.5 12Z";
const PHONE = "M7.5 3.5H8.6C9.2 3.5 9.7 3.9 9.9 4.5L10.9 7.7C11.1 8.3 10.9 8.9 10.4 9.3L9 10.4C10 12.6 11.4 14 13.6 15L14.7 13.6C15.1 13.1 15.7 12.9 16.3 13.1L19.5 14.1C20.1 14.3 20.5 14.8 20.5 15.4V16.5C20.5 18.7 18.7 20.5 16.5 20.5C9.3 20.5 3.5 14.7 3.5 7.5C3.5 5.3 5.3 3.5 7.5 3.5Z";
const DOOR_FRAME = "M6.5 20.5V6C6.5 4.6 7.6 3.5 9 3.5H15C16.4 3.5 17.5 4.6 17.5 6V20.5";
const FLOOR = "M4 20.5H20";
// The open door swings toward you, so in perspective its free edge runs down past the floor line and its bottom
// corner shows beneath it. The floor stops behind the leaf. (2026-12-09: "the edge of the door should be revealed beneath the bottom")
const DOOR_LEAF = "M6.5 4.3L12.6 6C13.2 6.2 13.6 6.7 13.6 7.3V20.9C13.6 21.6 13.1 22.1 12.4 22L6.5 20.5";
const FLOOR_AJAR = "M4 20.5H6.5M13.6 20.5H20";
// bowl: a wide pet bowl that flares toward its base, its top edge the front of the rim (sagging in the middle,
// for a touch of depth), under a small lumpy cloud of food with three clump curves. The food's bottom follows the rim, GAP clear.
const BOWL = "M3.9 11.6C8.5 15.4 15.5 15.4 20.1 11.6L21.4 17.3C21.6 18 21.2 18.6 20.5 18.8C18 20.1 15.1 20.9 12 20.9C8.9 20.9 6 20.1 3.5 18.8C2.8 18.6 2.4 18 2.6 17.3Z"; // bottom bowed: corners 18.8, middle 20.9
// The food is drawn on a 16-wide frame, then set 0.79 wide and 0.85 tall about the middle of its bottom (12, 11.2),
// so it sits small in the bowl as in the reference and clears the rim's corners; its bottom follows the rim's front curve.
const bowlFood = (d) => svgpath(d).translate(-12, -11.2).scale(0.79, 0.85).translate(12, 11.2).round(2).toString();
const BOWL_FOOD = bowlFood("M6.4 10C5 10.2 3.9 9.3 4 8C4.1 6.9 5.1 6.1 6.2 6.2C6.6 4.6 8.1 3.6 9.8 3.9C10.7 3.1 12.2 2.9 13.4 3.5C14.7 3.2 16.1 3.9 16.6 5.2C18.3 5.1 19.9 6.3 20 7.8C20.1 9.1 19 10.1 17.6 10C14.4 11.6 9.6 11.6 6.4 10Z");
// Clumps, after the reference: a long curve up the left lump, a short one high in the middle, a middling one low on the right.
// Drawn 1.4 wide; each end sits so a point 1.2 past it stays inside the food, or the solid's cut runs on through the outline.
const BOWL_CLUMPS = bowlFood("M7.5 7.5C7.7 6.6 8.4 6 9.4 6M12 5.7C12.5 5.3 13.1 5.2 13.7 5.4M15 8.6C15.5 8 16.3 7.7 17.1 7.8");
const PIN = "M12 21C12 21 19 15.2 19 10C19 6.1 15.9 3 12 3C8.1 3 5 6.1 5 10C5 15.2 12 21 12 21Z";
const ALARM_BELLS = [[-150, -112], [-68, -30]].map(([a, b]) => { const r = 10.6, p = (t) => `${(12 + r * Math.cos(t * Math.PI / 180)).toFixed(3)} ${(13 + r * Math.sin(t * Math.PI / 180)).toFixed(3)}`; return `M${p(a)}A${r} ${r} 0 0 1 ${p(b)}`; }).join("");
const KEY_BLADE = "M10.5 10.4H20.8L22.4 12L20.8 13.6H20.4V16.6H18V13.6H16.8V15.6H14.6V13.6H10.5Z";
const HOUSE = "M4 10.6C4 10 4.3 9.4 4.8 9L10.6 4.4C11.4 3.8 12.6 3.8 13.4 4.4L19.2 9C19.7 9.4 20 10 20 10.6V17.5C20 19.2 18.7 20.5 17 20.5H7C5.3 20.5 4 19.2 4 17.5Z";
const CHEVRON_RIGHT = "M9.5 6L15.5 12L9.5 18";
const CHEVRON_W = 2.25; // chevrons run heavier than the set's 1.75: at that weight they read thin beside text
// A question mark sized to sit in the circle like check-circle's check: a hook down to a short stem, and a dot.
const QUESTION_HOOK = "M9.74 9.34A2.26 2.26 0 1 1 13.6 10.94L12.14 12.17L12 13.18";
const QUESTION_DOT = circle(12, 15.92, 1.18);
const ARROW_UP = "M12 19.5V5M5.5 11.5L12 5L18.5 11.5";

// ---- the set ----------------------------------------------------------------
export const icons = {
  // actions
  cross: [s("M6.5 6.5L17.5 17.5M17.5 6.5L6.5 17.5")],
  "cross-circle": [s(RING), s("M9 9L15 15M15 9L9 15")],
  check: [sw("M5 12.5L9.6 17L19 7.5", CHEVRON_W)], // as heavy as the chevrons, so the checkbox check reads as firmly
  "check-circle": [f(circle(12, 12, 9.25 + W / 2)), xs("M8 12.3L10.8 15L16 9.5", W)],
  "question-circle": [f(circle(12, 12, 9.25 + W / 2)), xs(QUESTION_HOOK, 1.95), x(QUESTION_DOT)],
  circle: [s(RING)],
  // Kept as strokes in the solid set too: a filled lens would read as a ball.
  search: [k(s(circle(10.75, 10.75, 6.5))), k(s("M15.6 15.6L19.75 19.75"))],
  // The cross turned 45° (arms 5.5·√2 from center), so the add button's plus rotates exactly into it.
  plus: [sw("M12 4.2218V19.7782M4.2218 12H19.7782", CHEVRON_W)], // heavier, like the chevrons and check
  "plus-circle": [s(RING), sw("M12 8V16M8 12H16", CHEVRON_W)],
  upgrade: [s(RING), s("M12 16.5V7.5M8 11.5L12 7.5L16 11.5")],
  minus: [s("M5.5 12H18.5")],
  "chevron-right": [sw(CHEVRON_RIGHT, CHEVRON_W)],
  "chevron-left": [sw(mirror(CHEVRON_RIGHT), CHEVRON_W)],
  "chevron-up-down": [sw("M8 9.5L12 5.5L16 9.5M8 14.5L12 18.5L16 14.5", CHEVRON_W)],
  "arrow-up": [s(ARROW_UP)],
  "arrow-down": [s(flipV(ARROW_UP))],
  "arrow-return": [s("M9 4.8L4.5 9.3L9 13.8M4.5 9.3H14.5C17.3 9.3 19.5 11.5 19.5 14.3C19.5 17.1 17.3 19.3 14.5 19.3H11.5")],
  replay: [s("M5.5 8.75A7.5 7.5 0 1 0 12 5"), s(rot("M14.6 2.5L12 5L14.6 7.5", 18, 12, 5))],
  share: [s(TRAY), s("M12 14V3.5M8.5 7L12 3.5L15.5 7")],
  "sign-out": [s("M13.5 4.5H8C6.3 4.5 5 5.8 5 7.5V16.5C5 18.2 6.3 19.5 8 19.5H13.5"), s("M10.5 12H20M16.5 8.5L20 12L16.5 15.5")],
  pencil: [s("M15.6 4.6C16.4 3.8 17.7 3.8 18.5 4.6L19.4 5.5C20.2 6.3 20.2 7.6 19.4 8.4L9 18.8L4.5 19.5L5.2 15Z"), s("M13.8 6.4L17.6 10.2")],
  trash: [s("M4.5 6.5H19.5"), s("M9.5 6.5V5.5C9.5 4.4 10.4 3.5 11.5 3.5H12.5C13.6 3.5 14.5 4.4 14.5 5.5V6.5"), s("M6.2 6.5L7 18C7.1 19.4 8.2 20.5 9.6 20.5H14.4C15.8 20.5 16.9 19.4 17 18L17.8 6.5"), s("M10.2 10.5V16.5M13.8 10.5V16.5")],
  link: [s(rot("M10.5 8.5H7.5C5.6 8.5 4 10.1 4 12C4 13.9 5.6 15.5 7.5 15.5H10.5M13.5 8.5H16.5C18.4 8.5 20 10.1 20 12C20 13.9 18.4 15.5 16.5 15.5H13.5M8.5 12H15.5", -45))],
  copy: [s(rrect(4.5, 3.5, 10.5, 12, 2.8)), x(rrect(9 - W / 2 - GAP, 8.5 - W / 2 - GAP, 10.5 + W + 2 * GAP, 12 + W + 2 * GAP, 2.8 + W / 2 + GAP)), s(rrect(9, 8.5, 10.5, 12, 2.8))],
  paste: [s(CLIPBOARD_BOARD), s(CLIPBOARD_CLIP), s("M12 10V16M9.5 13.5L12 16L14.5 13.5")],

  // status & communication
  bell: [s(BELL), s(BELL_CLAPPER)],
  "bell-off": slashed([s(BELL), s(BELL_CLAPPER)]),
  "paper-plane": [s("M20.5 3.5L3.8 10.2C3 10.5 3 11.6 3.8 11.9L10 14L12.1 20.2C12.4 21 13.5 21 13.8 20.2Z"), s("M10 14L14.5 9.5")],
  // A road sign: a soft diamond with a turn-right arrow, for "get directions".
  directions: [
    s("M10.6 3.4C11.4 2.6 12.6 2.6 13.4 3.4L20.6 10.6C21.4 11.4 21.4 12.6 20.6 13.4L13.4 20.6C12.6 21.4 11.4 21.4 10.6 20.6L3.4 13.4C2.6 12.6 2.6 11.4 3.4 10.6Z"),
    s("M9.5 15.5V12.5C9.5 11.7 10.2 11 11 11H15"),
    s("M13 9L15 11L13 13"),
  ],
  "envelope-open": [s("M4 10L12 4.8L20 10V17.5C20 19.2 18.7 20.5 17 20.5H7C5.3 20.5 4 19.2 4 17.5Z"), s("M4.5 10.5L12 15.5L19.5 10.5")],
  phone: [s(PHONE)],
  message: [s("M7.5 4.5H16.5C18.7 4.5 20.5 6.3 20.5 8.5V13C20.5 15.2 18.7 17 16.5 17H11.5L7.5 20V17C5.3 17 3.5 15.2 3.5 13V8.5C3.5 6.3 5.3 4.5 7.5 4.5Z"), f(circle(8.4, 10.75, 1.1)), f(circle(12, 10.75, 1.1)), f(circle(15.6, 10.75, 1.1))],
  "phone-ringing": [s(PHONE), s("M14.5 3.6C17.4 4 19.9 6.5 20.4 9.5M14.2 7C15.6 7.3 16.7 8.4 17 9.8")],
  info: [s(RING), sw("M12 11.2V16.4", 2.3), f(circle(12, 7.8, 1.4))],
  warning: [s("M10.3 4.6C11.1 3.2 12.9 3.2 13.7 4.6L20.6 16.6C21.4 18 20.4 19.7 18.8 19.7H5.2C3.6 19.7 2.6 18 3.4 16.6Z"), s("M12 8.8V12.6"), f(circle(12, 16.1, 1.1))],
  "shield-check": [s("M12 3.5L18.5 6C19.1 6.2 19.5 6.8 19.5 7.4V11.5C19.5 15.6 16.4 19.1 12.4 20.4C12.1 20.5 11.9 20.5 11.6 20.4C7.6 19.1 4.5 15.6 4.5 11.5V7.4C4.5 6.8 4.9 6.2 5.5 6Z"), s("M8.8 12L11 14.2L15.4 9.8")],
  siren: [s("M7 17V13C7 10.2 9.2 8 12 8C14.8 8 17 10.2 17 13V17"), s(rrect(4.5, 17, 15, 3.5, 1.75)), s("M10 13C10 11.9 10.9 11 12 11"), s("M12 3V4.5M5.6 5.6L6.6 6.6M18.4 5.6L17.4 6.6")],
  clock: [s(RING), s("M12 7.5V12L15 14")],
  "clock-alert": [s(circle(12, 13, 7.5)), s(ALARM_BELLS), s("M6.9 18.6L5.3 20.4M17.1 18.6L18.7 20.4"), sw("M12 9.3V13.6", 2.1), f(circle(12, 16.6, 1.25))],
  calendar: [s(rrect(3.5, 4.5, 17, 15.5, 3.25)), s("M8 3V6.5M16 3V6.5M3.5 10H20.5")],
  "calendar-clock": [s(rrect(3, 4.5, 15, 14.5, 3)), s("M7 3V6M14 3V6M3 9.5H18"), badgeCut, s(circle(BADGE.cx, BADGE.cy, BADGE.r)), s("M17 15V17L18.3 18")],
  eye: [s(EYE), s(circle(12, 12, 3))],
  "eye-off": slashed([s(EYE), s(circle(12, 12, 3))]),
  camera: [s("M3.5 9C3.5 7.1 5.1 5.5 7 5.5H8.2L9.2 4.2C9.6 3.8 10.1 3.5 10.7 3.5H13.3C13.9 3.5 14.4 3.8 14.8 4.2L15.8 5.5H17C18.9 5.5 20.5 7.1 20.5 9V16.5C20.5 18.4 18.9 20 17 20H7C5.1 20 3.5 18.4 3.5 16.5Z"), s(circle(12, 12.5, 3.5))],
  photos: [s("M3.5 15.5V7C3.5 5.3 4.8 4 6.5 4H15"), s(rrect(7, 7.5, 13.5, 12.5, 3)), s("M7.4 18.2L10.7 14.6C11.3 14 12.2 14 12.8 14.6L15 16.9L16.1 15.8C16.7 15.2 17.6 15.2 18.2 15.8L20.1 17.7"), f(circle(16.3, 11.2, 1.25))],
  "card-stack": [s(rot(rrect(4, 4.5, 11, 14.5, 2.8), -10, 9.5, 19)), x(rrect(9 - W / 2 - GAP, 6.5 - W / 2 - GAP, 11 + W + 2 * GAP, 14.5 + W + 2 * GAP, 2.8 + W / 2 + GAP)), s(rrect(9, 6.5, 11, 14.5, 2.8))],
  sparkles: [s("M10 6C10.5 10.2 12.8 12.5 17 13C12.8 13.5 10.5 15.8 10 20C9.5 15.8 7.2 13.5 3 13C7.2 12.5 9.5 10.2 10 6Z"), s("M17.5 3C17.7 4.8 18.7 5.8 20.5 6C18.7 6.2 17.7 7.2 17.5 9C17.3 7.2 16.3 6.2 14.5 6C16.3 5.8 17.3 4.8 17.5 3Z")],
  gift: [s(rrect(3.5, 7.5, 17, 4, 1.8)), s("M5 11.5V17.5C5 19.2 6.3 20.5 8 20.5H16C17.7 20.5 19 19.2 19 17.5V11.5"), s("M12 7.5V20.5"), s("M12 7.5C10.5 4 7 3.8 7 6C7 7.2 8.8 7.5 12 7.5C15.2 7.5 17 7.2 17 6C17 3.8 13.5 4 12 7.5Z")],
  star: [s(star(12, 12.6, 9.3, 4.4))],

  // people
  "person-circle": [s(RING), s(PERSON_HEAD), s(PERSON_SHOULDERS)],
  people: [s(circle(8, 8.5, 3)), s("M2.8 19C2.8 16 5.1 13.6 8 13.6C10.9 13.6 13.2 16 13.2 19C13.2 19.6 12.8 20 12.2 20H3.8C3.2 20 2.8 19.6 2.8 19Z"), s("M14.5 5.6C16.2 5.6 17.6 7 17.6 8.7C17.6 10.4 16.2 11.8 14.5 11.8"), s("M15.8 13.8C18.8 13.9 21 16.2 21 19C21 19.6 20.6 20 20 20H16.5")],
  // A raised open hand, palm out, thumb on the left: "I'll do it". Fingers share their sides.
  hand: [s("M6.2 13.2V6.4A1.625 1.625 0 0 1 9.45 6.4V4.8A1.625 1.625 0 0 1 12.7 4.8V5.4A1.625 1.625 0 0 1 15.95 5.4V7.6A1.625 1.625 0 0 1 19.2 7.6V14C19.2 18 16.5 20.8 12.9 20.8H11.4C9.7 20.8 8.4 20.1 7.3 19L3.6 15.3C3 14.7 3 13.8 3.6 13.2C4.2 12.6 5.1 12.6 5.7 13.2L6.2 13.7Z"), s("M9.45 6.4V11M12.7 4.8V11M15.95 5.4V11")],
  "person-plus": [s(circle(10, 8, 3.25)), s("M4 19C4 15.9 6.7 13.5 10 13.5C13.3 13.5 16 15.9 16 19C16 19.6 15.6 20 15 20H5C4.4 20 4 19.6 4 19Z"), badgeCut, k(sw("M17 14V20M14 17H20", CHEVRON_W))],

  // home
  house: [s(HOUSE), s("M9.5 20.5V15.5C9.5 14.1 10.6 13 12 13C13.4 13 14.5 14.1 14.5 15.5V20.5")],
  "door-closed": [s(DOOR_FRAME), s(FLOOR), f(circle(14.5, 12.5, 1.1))],
  "door-open": [s(DOOR_FRAME), s(FLOOR_AJAR), s(DOOR_LEAF), f(circle(11.6, 13.9, 1))],
  lock: [s("M8 10.6V8.2C8 5.9 9.8 4 12 4C14.2 4 16 5.9 16 8.2V10.6"), s(rrect(4.8, 10.6, 14.4, 9.8, 3.2)), s("M12 14.6V16.4")],
  key: [f(rot(circle(6.3, 12, 5.3), 45)), f(rot(KEY_BLADE, 45)), k(sw(rot(KEY_BLADE, 45), 0.7)), x(rot(circle(4.9, 12, 1.8), 45))],
  wifi: [
    s("M9.32 14.92A3.6 3.6 0 0 1 14.68 14.92"),
    s("M6.41 12.01A7.6 7.6 0 0 1 17.59 12.01"),
    s("M3.51 9.12A11.6 11.6 0 0 1 20.49 9.12"),
    f(circle(12, 17.6, 1.2)),
  ],
  "map-pin": [s(PIN), s(circle(12, 10, 2.5))],

  // notes
  clipboard: [s(CLIPBOARD_BOARD), s(CLIPBOARD_CLIP), s("M9 11.2H15M9 15.2H12.6")],
  note: [s("M14 3.5H8C6.3 3.5 5 4.8 5 6.5V17.5C5 19.2 6.3 20.5 8 20.5H16C17.7 20.5 19 19.2 19 17.5V8.5Z"), s("M14 3.5V7C14 7.8 14.7 8.5 15.5 8.5H19"), s("M8.5 12.5H15.5M8.5 16H13")],
  // "Already have care notes?": a note that gets read for you. Its lines sit higher and shorter, clear of the sparkle.
  "note-sparkle": [s("M14 3.5H8C6.3 3.5 5 4.8 5 6.5V17.5C5 19.2 6.3 20.5 8 20.5H16C17.7 20.5 19 19.2 19 17.5V8.5Z"), s("M14 3.5V7C14 7.8 14.7 8.5 15.5 8.5H19"), s("M8.5 11.5H14M8.5 15H11"), sparkleBadgeCut],
  // The sparkle that sits in note-sparkle's cut, drawn over it in purple.
  "note-sparkle-badge": [s(SPARKLE_BADGE)],
  quote: [s("M5 6V18"), s("M9.5 7H19M9.5 12H19M9.5 17H15.5")],

  // care & health
  bowl: [s(BOWL_FOOD), sw(BOWL_CLUMPS, 1.4), s(BOWL)],
  drop: [s("M12 3.5C12 3.5 18.5 10 18.5 14.5C18.5 18.1 15.6 20.8 12 20.8C8.4 20.8 5.5 18.1 5.5 14.5C5.5 10 12 3.5 12 3.5Z"), s("M8.8 14.8C8.9 16.3 9.9 17.4 11.4 17.7")],
  pill: [s(rot(rrect(3, 8.5, 18, 7, 3.5), -45)), s(rot("M12 8.5V15.5", -45))],
  tree: [shape([circle(12, 7.5, 4.25), circle(8.2, 11, 3.6), circle(15.8, 11, 3.6), circle(12, 11.5, 3.5)]), s("M12 15V20.5"), s("M8 20.5H16")],
  walk: [s(circle(13.5, 4.6, 1.9)), s("M12.6 8.8L11 14L13.6 16.8L14 20.5M11 14L9.8 17.2L7 20.5M12.6 9.2L9.6 10.9L8.6 13.6M12.6 9.2L15 11.9L17.4 12.6")],
  ball: [s(circle(12, 12, 8.75)), s("M5.6 5.9C8.6 8.6 8.6 15.4 5.6 18.1M18.4 5.9C15.4 8.6 15.4 15.4 18.4 18.1")],
  bone: [shape([rot(rrect(7, 10.4, 10, 3.2, 1.2), -45), ...[[5.2, 9.9], [5.2, 14.1], [18.8, 9.9], [18.8, 14.1]].map(([cx, cy]) => rot(circle(cx, cy, 2.4), -45))])],
  comb: [f(rot(rrect(3, 6.5, 18, 4.5, 2), -45, 12, 11.5)), ...[0, 1, 2, 3, 4, 5].map((i) => f(rot(rrect(3.9 + i * 3, 9, 1.6, 8, 0.8), -45, 12, 11.5)))],
  // litter: a shallow tray with a rim lip, and a scoop above it, tilted, its handle to the upper right.
  // The scoop head is a fill with two slots cut out, in the line set too (like comb and key).
  litter: [s("M2.5 13.5H21.5L20.4 18.8C20.2 19.8 19.4 20.5 18.4 20.5H5.6C4.6 20.5 3.8 19.8 3.6 18.8Z"), s("M2.95 15.6H21.05"), f(rot(rrect(6.5, 4.1, 7, 5, 1.6), -20, 10, 6.6)), xs(rot("M8.8 5.4V7.8M11.2 5.4V7.8", -20, 10, 6.6), 1.2), sw(rot("M13 6.6H19.4", -20, 10, 6.6), 2.2)],
  heart: [s("M12 20C12 20 3.5 15 3.5 9.2C3.5 6.3 5.7 4.2 8.3 4.2C10 4.2 11.3 5.1 12 6.5C12.7 5.1 14 4.2 15.7 4.2C18.3 4.2 20.5 6.3 20.5 9.2C20.5 15 12 20 12 20Z")],
  "first-aid": [s(rrect(3.5, 6.5, 17, 13.5, 3.5)), s("M9 6.5V5.5C9 4.4 9.9 3.5 11 3.5H13C14.1 3.5 15 4.4 15 5.5V6.5"), s("M12 10V16.5M8.75 13.25H15.25")],
  "cross-box": [s(rrect(3.5, 3.5, 17, 17, 4.5)), x(rrect(10, 6.75, 4, 10.5, 1.2)), x(rrect(6.75, 10, 10.5, 4, 1.2))],
  thermometer: [s("M9.25 13.36V6C9.25 4.48 10.48 3.25 12 3.25C13.52 3.25 14.75 4.48 14.75 6V13.36A4.25 4.25 0 1 1 9.25 13.36Z"), f(circle(12, 16.6, 1.6))],
  weight: [s("M6.4 9H17.6C18.5 9 19.2 9.6 19.4 10.5L20.7 17.5C21 19.1 19.8 20.5 18.2 20.5H5.8C4.2 20.5 3 19.1 3.3 17.5L4.6 10.5C4.8 9.6 5.5 9 6.4 9Z"), s(circle(12, 6, 2.6))],
  ruler: [s(rot(rrect(3, 8.25, 18, 7.5, 2.2), -45)), s(rot("M7 8.25V11.5M10 8.25V10.5M13 8.25V11.5M16 8.25V10.5", -45))],
  cake: [s("M4 20.5V14C4 12.6 5.1 11.5 6.5 11.5H17.5C18.9 11.5 20 12.6 20 14V20.5Z"), s("M4 15C6 15 6 16.6 8 16.6C10 16.6 10 15 12 15C14 15 14 16.6 16 16.6C18 16.6 18 15 20 15"), s("M12 9V11.5"), f("M12 2.8C12.9 4 13.3 4.8 13.3 5.4C13.3 6.1 12.7 6.6 12 6.6C11.3 6.6 10.7 6.1 10.7 5.4C10.7 4.8 11.1 4 12 2.8Z")],
  moon: [shape([circle(11.5, 12.5, 8.5)], [circle(17.5, 7, 7)])],
  sun: [s(circle(12, 12, 3.75)), s(Array.from({ length: 8 }, (_, i) => { const a = (i * Math.PI) / 4, p = (r) => `${(12 + r * Math.cos(a)).toFixed(3)} ${(12 + r * Math.sin(a)).toFixed(3)}`; return `M${p(7)}L${p(9.1)}`; }).join(""))],
  smartphone: [s(rrect(6.5, 2.75, 11, 18.5, 3)), s("M10.5 17.75H13.5")],
  "moon-zz": [shape([circle(10, 13.5, 7.5)], [circle(15, 8.5, 6)]), s("M15.5 3.5H19.5L15.5 8H19.5")],
  // A domed cranium over a narrower jaw, round eye sockets, a soft nose, and two tooth gaps that cut up through the jaw.
  skull: [
    s("M12 3.2C7.4 3.2 4.2 6.4 4.2 10.6C4.2 12.9 5.2 14.7 6.9 15.8V18C6.9 19.4 8 20.5 9.4 20.5H14.6C16 20.5 17.1 19.4 17.1 18V15.8C18.8 14.7 19.8 12.9 19.8 10.6C19.8 6.4 16.6 3.2 12 3.2Z"),
    f(circle(8.9, 11.1, 1.9) + circle(15.1, 11.1, 1.9)),
    f("M12 13.5C12.35 13.5 13.3 15 13.3 15.35C13.3 15.65 12.45 15.75 12 15.75C11.55 15.75 10.7 15.65 10.7 15.35C10.7 15 11.65 13.5 12 13.5Z"),
    s("M9.72 17.6V20.5M14.28 17.6V20.5"), // jaw solid 6.03–17.97 less two 1.75 cuts: three 2.82 prongs
  ],
  smiley: [s(RING), f(circle(9, 10, 1.15) + circle(15, 10, 1.15)), s("M8.5 14.2C9.3 15.5 10.6 16.2 12 16.2C13.4 16.2 14.7 15.5 15.5 14.2")],

  // animals
  dog: [sw(DOG_HEAD_LINE, PET_LINE_W), sw(DOG_JAW, PET_LINE_W), f(DOG_EYES), f(DOG_NOSE), sw(DOG_MOUTH, DETAIL_W)],
  cat: [sw(CAT_HEAD, PET_LINE_W), f(CAT_EYES), f(CAT_NOSE), sw(CAT_MOUTH, DETAIL_W), sw(CAT_WHISKERS, DETAIL_W)],
  paw: [s(PAW_PAD), ...PAW_TOES.map(([cx, cy]) => s(circle(cx, cy, 2.45 - W / 2)))],
  fish: [s("M20.8 12C18.9 15.6 15.8 17.5 12.5 17.5C9.6 17.5 7.4 16 6.2 13.6L3.6 15.6C3.2 15.9 2.6 15.6 2.7 15.1L3.3 12L2.7 8.9C2.6 8.4 3.2 8.1 3.6 8.4L6.2 10.4C7.4 8 9.6 6.5 12.5 6.5C15.8 6.5 18.9 8.4 20.8 12Z"), f(circle(16.3, 11, 1.05))],
  bird: [shape([circle(14.5, 8.5, 3.75), "M4 14A7 5.5 0 1 0 18 14A7 5.5 0 1 0 4 14Z", "M6 12L2.5 10L4.5 15Z"]), s("M18 7.4L20.6 8.5L18.1 9.7"), f(circle(15.4, 7.9, 1.05))],
  rabbit: [shape([circle(12, 15, 6), rot(rrect(7.6, 2.5, 3.4, 9, 1.7), -12, 9.3, 7), rot(rrect(13, 2.5, 3.4, 9, 1.7), 12, 14.7, 7)]), f(pill(9.8, 14.5, 0.9 * DOG_SCALE) + pill(14.2, 14.5, 0.9 * DOG_SCALE)), f(circle(12, 17, 0.9))],
  tortoise: [
    // one low, splayed silhouette (shell, head, two legs) with one curved band cut under the shell and an eye
    s("M3.4 13.2C4 9.2 7.2 6.5 10.8 6.5C13.3 6.5 15.6 7.7 17.2 9.6L18.6 11.4C19 11.1 19.4 11 19.9 11H20.8C21.2 11 21.6 11.4 21.6 11.8V12.1C21.6 12.7 21.1 13.1 20.6 13.1L19.8 13.2L18.2 14.4L18.4 17.9C18.4 18.1 18.3 18.2 18.1 18.2H16.6L15.8 16.9C12.6 17.6 8.8 17.6 5.6 16.8L4.8 18.2H3.2C3.1 18.2 3 18.1 3.1 17.9C3.3 16.4 3.6 15.2 4 14.2C3.7 14 3.4 13.7 3.4 13.2Z"),
    xs("M1.5 13.8C5 15 7 15.4 9 15.4C12.6 15.4 15.6 13.6 18.8 9.9", 1.4),
    x(circle(20.6, 11.9, 0.75)), // eye
  ].map((o) => ({ ...o, d: move(o.d, -0.4, -0.35) })),
  // a hamster from the front: small ears set high, and full cheeks that make the face widest at the bottom
  hamster: [shape([ellipse(12, 12.6, 7.2, 6.2), circle(6.1, 15.6, 3.4), circle(17.9, 15.6, 3.4), ellipse(12, 16.6, 6.2, 3.6), circle(7.4, 7.4, 2), circle(16.6, 7.4, 2)]), f(circle(9.4, 12.4, 1) + circle(14.6, 12.4, 1)), f(circle(12, 15, 0.9))],
  // a lizard from the side, to match the tortoise and the bird: raised head, two legs, the tail curling under the body; an eye
  lizard: [
    s("M21.9 10.9C21.9 9.9 20.5 9 18.9 9C18 9 17.3 9.2 16.6 9.5C13.5 9.8 10.5 10.4 8 12C5.4 13.6 3.2 15.6 3.2 17.8C3.2 19.8 5.2 20.8 8 20.8H13.2C13.8 20.8 13.8 19.9 13.2 19.9H8.2C6.2 19.9 5 19.1 5 17.8C5 16.4 6.4 15 8.2 14.4C8.6 15.2 8.6 16 8.4 16.6L8.3 16.9C8.2 17.2 8.5 17.4 8.8 17.4H11C11.5 17.4 11.5 16.8 11.1 16.7L10.2 16.5L10.4 15.4C12 15.6 13.6 15.4 14.8 15L15.2 16.9C15.3 17.2 15.6 17.4 15.9 17.4H17.9C18.4 17.4 18.4 16.8 18 16.7L16.8 16.5L16.9 14.4C17.6 13.6 18.3 13 19.2 12.6C20.6 12.2 21.9 11.7 21.9 10.9Z"),
    f(circle(19.4, 10.4, 0.8)),
  ],
  carrot: [shape([circle(15, 9, 3.5), "M12.5 6.5L17.5 11.5L4.6 19.4Z"]), s("M17.4 6.6L20.5 3.5M17.4 6.6C16.9 5.2 17 3.9 17.8 2.9M17.4 6.6C18.8 7.1 20.1 7 21.1 6.2"), s("M9.6 10.9L11.4 12.7M7.2 14.9L8.4 16.1")],
  leaf: [s("M5 19C5 11 10 5 19.5 4.5C19 14 13 19 5 19Z"), s("M4 20L13 11")],
};

// ---- solid twins for selected tabs ------------------------------------------
const fillOf = (d) => f(d); // body as solid
const grow = W / 2;
export const fills = {
  "clipboard-fill": [f(rrect(5 - grow, 4.6 - grow, 14 + W, 16 + W, 3.2 + grow)), x(rrect(8.6 - grow - GAP, 3 - grow - GAP, 6.8 + W + 2 * GAP, 3.4 + W + 2 * GAP, 1.7 + grow + GAP)), f(rrect(8.6 - grow, 3 - grow, 6.8 + W, 3.4 + W, 1.7 + grow)), xs("M9 11.2H15M9 15.2H12.6", W)],
  "dog-fill": [fillOf(DOG_SIL), sw(DOG_SIL, PET_LINE_W), xs(DOG_EAR_CUT, DOG_CUT_W), xs(mirror(DOG_EAR_CUT), DOG_CUT_W), x(DOG_EYES), x(DOG_NOSE), xs(DOG_MOUTH, DETAIL_W)],
  "cat-fill": [fillOf(CAT_HEAD), s(CAT_HEAD), x(CAT_EYES), x(CAT_NOSE), xs(CAT_MOUTH, DETAIL_W), sw(CAT_WHISKERS, DETAIL_W)],
  "paw-fill": [fillOf(PAW_PAD), s(PAW_PAD), ...PAW_TOES.map(([cx, cy]) => f(circle(cx, cy, 2.45)))],
  "person-circle-fill": [f(circle(12, 12, 9.25 + grow)), x(circle(12, 10, 3.25)), x("M6.3 18.1C7.7 16.4 9.7 15.3 12 15.3C14.3 15.3 16.3 16.4 17.7 18.1A8.375 8.375 0 0 1 6.3 18.1Z")],
};

// ---- hand-made solid versions where the automatic fill (build.mjs solid()) isn't enough --
const FRONT_BODY = "M2.8 19C2.8 16 5.1 13.6 8 13.6C10.9 13.6 13.2 16 13.2 19C13.2 19.6 12.8 20 12.2 20H3.8C3.2 20 2.8 19.6 2.8 19Z";
const SHARE_ARROW = "M12 14V3.5M8.5 7L12 3.5L15.5 7";
const PASTE_ARROW = "M12 10V16M9.5 13.5L12 16L14.5 13.5";
const TRASH_CAN = "M6.2 6.5L7 18C7.1 19.4 8.2 20.5 9.6 20.5H14.4C15.8 20.5 16.9 19.4 17 18L17.8 6.5Z";
export const solids = {
  circle: null, // null = keep the line drawing: the unselected radio stays hollow
  "door-closed": [s(DOOR_FRAME + "Z"), s(FLOOR), f(circle(14.5, 12.5, 1.1))],
  "door-open": [s(DOOR_FRAME), s(FLOOR_AJAR), s(DOOR_LEAF + "Z"), f(circle(11.6, 13.9, 1))],
  share: [s(rrect(5, 9.5, 14, 11, 3)), k(xs(SHARE_ARROW)), k(s(SHARE_ARROW))],
  trash: [s(TRASH_CAN), s("M4.5 6.5H19.5"), s("M9.5 6.5V5.5C9.5 4.4 10.4 3.5 11.5 3.5H12.5C13.6 3.5 14.5 4.4 14.5 5.5V6.5"), s("M10.2 10.5V16.5M13.8 10.5V16.5")],
  paste: [...fills["clipboard-fill"].slice(0, 3), xs(PASTE_ARROW, W)],
  gift: [s(rrect(3.5, 7.5, 17, 4, 1.8)), s("M5 11.5V17.5C5 19.2 6.3 20.5 8 20.5H16C17.7 20.5 19 19.2 19 17.5V11.5Z"), s("M12 7.5C10.5 4 7 3.8 7 6C7 7.2 8.8 7.5 12 7.5C15.2 7.5 17 7.2 17 6C17 3.8 13.5 4 12 7.5Z"), k(xs("M3 12.4H21", 1.5)), k(x(`M${12 - W / 2} ${7.5 - W / 2}H${12 + W / 2}V22H${12 - W / 2}Z`))],
  people: [s(circle(15.5, 8.5, 3)), s(move(FRONT_BODY, 6.5, 0)), x(circle(8, 8.5, 3 + W / 2 + GAP)), xs(FRONT_BODY, W + 2 * GAP), x(FRONT_BODY), s(circle(8, 8.5, 3)), s(FRONT_BODY)],
  // Solid set: the thin line icons are rebuilt as masses instead of 1.75 lines.
  walk: [f(circle(14, 4.3, 2.3)), sw("M13 8.6L11.3 14", 3.4), sw("M11.3 14L13.8 16.8L14.2 20.3M11.3 14L10 17.3L7.3 20.3", 2.6), sw("M12.8 9L9.2 10.6L7.3 12.9M12.8 9.2L15.2 11.8L17.5 12.5", 2.2)],
  wifi: [...[5.4, 10.2].map((r) => sw(`M${12 - r * Math.SQRT1_2} ${17.6 - r * Math.SQRT1_2}A${r} ${r} 0 0 1 ${12 + r * Math.SQRT1_2} ${17.6 - r * Math.SQRT1_2}`, 2.8)), f(circle(12, 17.6, 1.7))],
  "map-pin": [s(PIN), x(circle(12, 10, 2.75))],
  house: [s(HOUSE), x("M9.25 23V15.25C9.25 13.73 10.48 12.5 12 12.5C13.52 12.5 14.75 13.73 14.75 15.25V23Z")],
  weight: [...icons.weight, f(circle(12, 6, 1.3))],
  // Fingers as separate filled capsules with a clear gap, over one palm and a thumb capsule.
  hand: [...[[7.7, 4.6], [11.15, 2.9], [14.6, 3.6], [18.05, 5.8]].map(([cx, top]) => f(rrect(cx - 1.3, top, 2.6, 12 - top, 1.3))), f("M6.4 10H19.35V14.2C19.35 18.4 16.6 21.3 12.9 21.3H11.8C10 21.3 8.7 20.6 7.6 19.5L6.4 18.3Z"), f(rot(rrect(6.7 - 3.25 - 1.45, 16.7 - 1.45, 6.5 + 2.9, 2.9, 1.45), 45, 6.7, 16.7))],
};
