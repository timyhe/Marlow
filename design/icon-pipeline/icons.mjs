// Source geometry for every Marlow icon, on the 24-unit canvas.
// Ops run in order: s() adds a 1.75 round stroke, f() adds a fill, x() subtracts a fill,
// xs() subtracts a stroke, shape() unites fills (minus subs) and adds the result's stroke.
import svgpath from "svgpath";

export const W = 1.75; // stroke
export const GAP = 1.5; // min clear gap
export const MARK_W = 2.25; // marks (check, cross, plus, arrows, "!") alone or inside a body, and bare line glyphs
export const DETAIL = 2; // cut-out details in a body (text lines, seams, slats): stays open at 14 pt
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
    pts.push([cx + r * Math.cos(a), cy + r * Math.sin(a), i % 2 ? 0.8 : 1.2]);
  }
  return pts;
};

const grown = (d, kx, ky = kx) => svgpath(d).translate(-12, -12).scale(kx, ky).translate(12, 12).round(3).toString();
// Closed polygon with a round corner at each point: [x, y, radius].
const poly = (pts) => {
  const n = pts.length, F = (v) => v.toFixed(3);
  const out = pts.map(([x1, y1, r], i) => {
    const [x0, y0] = pts[(i + n - 1) % n], [x2, y2] = pts[(i + 1) % n];
    const a = [x0 - x1, y0 - y1], b = [x2 - x1, y2 - y1], la = Math.hypot(...a), lb = Math.hypot(...b);
    const ang = Math.acos((a[0] * b[0] + a[1] * b[1]) / la / lb), t = r / Math.tan(ang / 2);
    const sweep = a[0] * b[1] - a[1] * b[0] < 0 ? 1 : 0;
    return `${F(x1 + a[0] / la * t)} ${F(y1 + a[1] / la * t)}A${r} ${r} 0 0 ${sweep} ${F(x1 + b[0] / lb * t)} ${F(y1 + b[1] / lb * t)}`;
  });
  return `M${out.join("L")}Z`;
};

// ---- shared parts --------------------------------------------------------
const RING = circle(12, 12, 9.25); // round containers
const BADGE = { cx: 17, cy: 17, r: 4 }; // modifier, bottom-right
const badgeCut = x(circle(BADGE.cx, BADGE.cy, BADGE.r + W / 2 + GAP));
// One four-point sparkle with curved sides, the big star of `sparkles` scaled to radius r.
const sparkle = (cx, cy, r) => {
  const q = (dx, dy) => `${(cx + dx * r / 7).toFixed(3)} ${(cy + dy * r / 7).toFixed(3)}`;
  return `M${q(0, -7)}C${q(1.1, -3.3)} ${q(3.3, -1.1)} ${q(7, 0)}C${q(3.3, 1.1)} ${q(1.1, 3.3)} ${q(0, 7)}` +
    `C${q(-1.1, 3.3)} ${q(-3.3, 1.1)} ${q(-7, 0)}C${q(-3.3, -1.1)} ${q(-1.1, -3.3)} ${q(0, -7)}Z`;
};
// A sparkle badge at the bottom right: the base is cut back along the sparkle's own outline rather
// than a circle, so the gap hugs its points.
const SPARKLE_BADGE = sparkle(17.4, 17.4, 4.1);
// The note keeps only the cut; the sparkle is its own icon on the same canvas, so the app can stack the
// two and tint the sparkle separately.
const sparkleBadgeCut = k(xs(SPARKLE_BADGE));
const SLASH = "M4 4L20 20";
const slashed = (ops, w = W) => [...ops, k(xs(SLASH, w + 2 * GAP)), k(sw(SLASH, w))];
const CLIPBOARD_BOARD = "M8.2 4.7C6.1 4.8 4.75 6.4 4.75 8.5V16.9C4.75 19.1 6.4 20.7 8.6 20.7H15.4C17.6 20.7 19.25 19.1 19.25 16.9V8.5C19.25 6.4 17.9 4.8 15.8 4.7";
const CLIPBOARD_LINES = "M9 11.8H15M9 15.8H12.4";
const CLIPBOARD_CLIP = rrect(8.2, 2.9, 7.6, 3.7, 1.85);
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
const BELL = grown("M12 3.6C8.8 3.6 6.5 6.1 6.5 9.3V12.5C6.5 13.5 6 14.4 5.2 15C4.4 15.6 4.8 16.8 5.8 16.8H18.2C19.2 16.8 19.6 15.6 18.8 15C18 14.4 17.5 13.5 17.5 12.5V9.3C17.5 6.1 15.2 3.6 12 3.6Z", 1.04);
const BELL_CLAPPER = grown("M9.8 19.7C10.3 20.4 11.1 20.8 12 20.8C12.9 20.8 13.7 20.4 14.2 19.7", 1.04);
const EYE = "M2.4 12C4.4 7.5 7.9 4.9 12 4.9C16.1 4.9 19.6 7.5 21.6 12C19.6 16.5 16.1 19.1 12 19.1C7.9 19.1 4.4 16.5 2.4 12Z";
const PHONE = grown("M7.5 3.5H8.6C9.2 3.5 9.7 3.9 9.9 4.5L10.9 7.7C11.1 8.3 10.9 8.9 10.4 9.3L9 10.4C10 12.6 11.4 14 13.6 15L14.7 13.6C15.1 13.1 15.7 12.9 16.3 13.1L19.5 14.1C20.1 14.3 20.5 14.8 20.5 15.4V16.5C20.5 18.7 18.7 20.5 16.5 20.5C9.3 20.5 3.5 14.7 3.5 7.5C3.5 5.3 5.3 3.5 7.5 3.5Z", 1.03);
// A door is about twice as tall as it is wide.
const DOOR_FRAME = "M7.2 20.6V5.2C7.2 3.9 8.2 2.9 9.5 2.9H14.5C15.8 2.9 16.8 3.9 16.8 5.2V20.6";
const FLOOR = "M4.4 20.6H19.6";
// The open door swings toward you on its left hinges. Its free edge is nearer, so it is taller than the hinge side
// at both ends and drops past the floor line. (2026-12-09: "the edge of the door should be revealed beneath the bottom")
// It stays joined to the frame at the lintel and floor, with a clear opening to its right.
const DOOR_LEAF = poly([[6.2, 4, 0.8], [12.6, 2.9, 0.8], [12.6, 22.2, 0.8], [6.2, 20.6, 0.8]]);
const FRAME_AJAR = "M9 3.5H15.5C16.8 3.5 17.8 4.5 17.8 5.8V20.6M3.4 20.6H20.6";
// bowl: a wide pet bowl that flares toward its base, its top edge the front of the rim (sagging in the middle,
// for a touch of depth), under a small lumpy cloud of food. The food's bottom follows the rim, GAP clear.
const BOWL = "M3.9 11.6C8.5 15.4 15.5 15.4 20.1 11.6L21.4 17.3C21.6 18 21.2 18.6 20.5 18.8C18 20.1 15.1 20.9 12 20.9C8.9 20.9 6 20.1 3.5 18.8C2.8 18.6 2.4 18 2.6 17.3Z"; // bottom bowed: corners 18.8, middle 20.9
// The food is drawn on a 16-wide frame, then set 0.79 wide and 0.85 tall about the middle of its bottom (12, 11.2),
// so it sits small in the bowl as in the reference and clears the rim's corners; its bottom follows the rim's front curve.
const bowlFood = (d) => svgpath(d).translate(-12, -11.2).scale(0.79, 0.85).translate(12, 11.2).round(2).toString();
const BOWL_FOOD = bowlFood("M6.4 10C5 10.2 3.9 9.3 4 8C4.1 6.9 5.1 6.1 6.2 6.2C6.6 4.6 8.1 3.6 9.8 3.9C10.7 3.1 12.2 2.9 13.4 3.5C14.7 3.2 16.1 3.9 16.6 5.2C18.3 5.1 19.9 6.3 20 7.8C20.1 9.1 19 10.1 17.6 10C14.4 11.6 9.6 11.6 6.4 10Z");
const PIN = "M13.2 20.7C12.5 21.3 11.5 21.3 10.8 20.7C8.4 18.6 4.4 14.6 4.4 10.2A7.6 7.6 0 0 1 19.6 10.2C19.6 14.6 15.6 18.6 13.2 20.7Z";
const ALARM_BELLS = [[-147, -117], [-63, -33]].map(([a, b]) => { const r = 11.25, p = (t) => `${(12 + r * Math.cos(t * Math.PI / 180)).toFixed(3)} ${(13.2 + r * Math.sin(t * Math.PI / 180)).toFixed(3)}`; return `M${p(a)}A${r} ${r} 0 0 1 ${p(b)}`; }).join("");
const KEY_BLADE = "M10 10.6H20.6L21.6 11.6V12.4L20.6 13.4H19.5V16.4H17.7V13.4H15.3V15.6H13.5V13.4H10Z";
const HOUSE = "M4 10.6C4 10 4.3 9.4 4.8 9L10.6 4.4C11.4 3.8 12.6 3.8 13.4 4.4L19.2 9C19.7 9.4 20 10 20 10.6V17.5C20 19.2 18.7 20.5 17 20.5H7C5.3 20.5 4 19.2 4 17.5Z";
const CHEVRON_RIGHT = "M9.5 6L15.5 12L9.5 18";
const CHEVRON_W = 2.25; // chevrons run heavier than the set's 1.75: at that weight they read thin beside text
// A question mark sized to sit in the circle like check-circle's check: a hook down to a short stem, and a dot.
const QUESTION_HOOK = "M9.74 9.34A2.26 2.26 0 1 1 13.6 10.94L12.14 12.17L12 13.18";
const QUESTION_DOT = circle(12, 15.92, 1.18);
const ARROW_UP = "M12 19.4V4.6M5.6 11L12 4.6L18.4 11";
// The note: a page with a folded corner.
const NOTE_PAGE = poly([[14, 3.3, 1], [19.25, 8.55, 1], [19.25, 20.7, 4], [4.75, 20.7, 4], [4.75, 3.3, 4]]);
const NOTE_FOLD = "M13.6 3.3V6.7C13.6 7.9 14.6 8.9 15.8 8.9H19.25";
const RIPPLES = [3.4, 7.2].map((r) => { const p = (t) => `${(13.2 + r * Math.cos(t * Math.PI / 180)).toFixed(3)} ${(10.8 + r * Math.sin(t * Math.PI / 180)).toFixed(3)}`; return `M${p(-72)}A${r} ${r} 0 0 1 ${p(-18)}`; }).join("");
// Tall shapes are drawn upright and turned 45°, so they fill the canvas along its diagonal.
const PENCIL = move(rot(poly([[8.6, 1.4, 2.2], [15.4, 1.4, 2.2], [15.4, 17.4, 1.2], [12, 22.6, 1], [8.6, 17.4, 1.2]]), 45), -0.9, 0.9);
const CARROT = move(rot(poly([[6.6, 6.2, 3.6], [17.4, 6.2, 3.6], [12, 25.5, 1.5]]), 45), -1, 1);
const CARROT_TOP = move(rot("M12 5.4V1.2M12 5.4L8.6 2.2M12 5.4L15.4 2.2", 45), -1, 1);

const SHARE_ARROW = "M12 14.2V3.4M8.2 7.2L12 3.4L15.8 7.2";
const PASTE_ARROW = "M12 10.6V16.8M9.2 14L12 16.8L14.8 14";
const FRONT_BODY = "M2.6 19.2C2.6 16.2 4.9 13.9 8 13.9C11.1 13.9 13.4 16.2 13.4 19.2C13.4 19.9 12.9 20.4 12.2 20.4H3.8C3.1 20.4 2.6 19.9 2.6 19.2Z";
const CAL = rrect(3.75, 4.6, 16.5, 16.1, 4);
const CAL_SMALL = rrect(3, 4.6, 15, 14.6, 3.6);
const BOW = "M12 7.6C10.6 3.6 6.4 3 6.4 5.6C6.4 7.1 8.4 7.6 12 7.6C15.6 7.6 17.6 7.1 17.6 5.6C17.6 3 13.4 3.6 12 7.6Z";
const SIREN_RAYS = "M12 2.9V4.1M5 5.8L5.85 6.65M19 5.8L18.15 6.65";
const arc45 = (cx, cy, r) => `M${cx - r * Math.SQRT1_2} ${cy - r * Math.SQRT1_2}A${r} ${r} 0 0 1 ${cx + r * Math.SQRT1_2} ${cy - r * Math.SQRT1_2}`;
// Two overlapping pages [x, y, w, h]: the back one is cut back by GAP around the front one.
const pages = (back, [x0, y0, w, h], r) => [
  ...(back ? [s(rrect(...back, r))] : []),
  x(rrect(x0 - W / 2 - GAP, y0 - W / 2 - GAP, w + W + 2 * GAP, h + W + 2 * GAP, r + W / 2 + GAP)),
  s(rrect(x0, y0, w, h, r)),
];

// The pet icons, plus the paw. They have their own rules (design/ICONS.md) and build at U = 1.
export const pets = new Set(["dog", "cat", "paw", "fish", "bird", "rabbit", "tortoise", "hamster", "lizard"]);

// ---- the set ----------------------------------------------------------------
export const icons = {
  // actions
  cross: [sw("M6.5 6.5L17.5 17.5M17.5 6.5L6.5 17.5", 2)], // 2.0, a touch lighter than MARK_W: at 2.25 the close X read heavy
  "cross-circle": [s(RING), sw("M8.8 8.8L15.2 15.2M15.2 8.8L8.8 15.2", MARK_W)],
  check: [sw("M5 12.5L9.6 17L19 7.5", CHEVRON_W)], // as heavy as the chevrons, so the checkbox check reads as firmly
  "check-circle": [f(circle(12, 12, 9.25 + W / 2)), xs("M7.8 12.4L10.7 15.2L16.2 9.4", MARK_W)],
  "question-circle": [f(circle(12, 12, 9.25 + W / 2)), xs(QUESTION_HOOK, MARK_W), x(QUESTION_DOT)],
  circle: [s(RING)],
  // Kept as strokes in the solid set too: a filled lens would read as a ball.
  search: [k(sw(circle(10.5, 10.5, 6.75), MARK_W)), k(sw("M15.5 15.5L20 20", MARK_W))],
  // The cross turned 45° (arms 5.5·√2 from center), so the add button's plus rotates exactly into it.
  plus: [sw("M12 4.2218V19.7782M4.2218 12H19.7782", CHEVRON_W)], // heavier, like the chevrons and check
  "plus-circle": [s(RING), sw("M12 8V16M8 12H16", CHEVRON_W)],
  upgrade: [s(RING), sw("M12 16.4V7.8M8.1 11.7L12 7.8L15.9 11.7", MARK_W)],
  minus: [sw("M4.2218 12H19.7782", MARK_W)],
  "chevron-right": [sw(CHEVRON_RIGHT, CHEVRON_W)],
  "chevron-left": [sw(mirror(CHEVRON_RIGHT), CHEVRON_W)],
  "chevron-up-down": [sw("M8 9.5L12 5.5L16 9.5M8 14.5L12 18.5L16 14.5", CHEVRON_W)],
  "arrow-up": [sw(ARROW_UP, MARK_W)],
  "arrow-down": [sw(flipV(ARROW_UP), MARK_W)],
  "arrow-return": [sw("M8.8 4.2L3.9 9.1L8.8 14M3.9 9.1H14.8C17.8 9.1 20.1 11.5 20.1 14.4C20.1 17.4 17.8 19.8 14.8 19.8H11.4", MARK_W)],
  replay: [sw("M5.16 8.45A7.9 7.9 0 1 0 12 4.5", MARK_W), sw(rot("M14.9 1.6L12 4.5L14.9 7.4", 18, 12, 4.5), MARK_W)],
  share: [s("M8 9.5C6.2 9.5 4.75 11 4.75 12.8V17C4.75 19.1 6.4 20.7 8.5 20.7H15.5C17.6 20.7 19.25 19.1 19.25 17V12.8C19.25 11 17.8 9.5 16 9.5"), s(SHARE_ARROW)],
  "sign-out": [s("M12.8 4H8.2C6 4 4.2 5.8 4.2 8V16C4.2 18.2 6 20 8.2 20H12.8"), s("M10.5 12H20.4M16.6 8.2L20.4 12L16.6 15.8")],
  pencil: [s(PENCIL), sw(move(rot("M8.6 6.4H15.4", 45), -0.9, 0.9), DETAIL)],
  trash: [s("M4.2 6.6H19.8"), s("M9 6.6V5.8C9 4.4 10.1 3.3 11.5 3.3H12.5C13.9 3.3 15 4.4 15 5.8V6.6"), s("M5.8 6.6L6.6 17.2C6.8 19.2 8.4 20.7 10.4 20.7H13.6C15.6 20.7 17.2 19.2 17.4 17.2L18.2 6.6"), sw("M10 11V16.3M14 11V16.3", DETAIL)],
  link: [sw(rot("M10 8.25H6.2A3.75 3.75 0 0 0 6.2 15.75H10M14 8.25H17.8A3.75 3.75 0 0 1 17.8 15.75H14M8.5 12H15.5", -45), MARK_W)],
  copy: pages([3.7, 3.4, 11.2, 12.8], [9, 7.8, 11.2, 12.8], 3.4),
  paste: [s(CLIPBOARD_BOARD), s(CLIPBOARD_CLIP), sw(PASTE_ARROW, DETAIL)],

  // status & communication
  bell: [s(BELL), s(BELL_CLAPPER)],
  "bell-off": slashed([s(BELL), s(BELL_CLAPPER)]),
  "paper-plane": [s(poly([[22.3, 1.7, 1.5], [0.8, 9.9, 1.5], [9.8, 14.2, 0.8], [14.1, 23.2, 1.5]])), sw("M9.8 14.2L14.6 9.4", DETAIL)],
  // A road sign: a soft diamond with a turn-right arrow, for "get directions".
  directions: [
    s(rot(rrect(3.6, 3.6, 16.8, 16.8, 3.8), 45)),
    sw("M9 16V12.9C9 11.8 9.8 11 10.9 11H15.4M12.7 8.1L15.6 11L12.7 13.9", MARK_W),
  ],
  "envelope-open": [s(poly([[12, 3, 2], [20.4, 9, 1.8], [20.4, 20.4, 4], [3.6, 20.4, 4], [3.6, 9, 1.8]])), sw("M3.6 10.2L10.7 15.1C11.5 15.6 12.5 15.6 13.3 15.1L20.4 10.2", DETAIL)],
  phone: [s(PHONE)],
  message: [s(poly([[3, 3.9, 4], [21, 3.9, 4], [21, 17.2, 4], [11.9, 17.2, 0.6], [7.2, 21.4, 1], [7.2, 17.2, 0.1], [3, 17.2, 4]])), f(circle(7.9, 10.55, 1.35)), f(circle(12, 10.55, 1.35)), f(circle(16.1, 10.55, 1.35))],
  "phone-ringing": [s(PHONE), sw(RIPPLES, MARK_W)],
  info: [s(RING), sw("M12 11.2V16.4", 2.3), f(circle(12, 7.8, 1.4))],
  warning: [s(poly([[12, -0.2, 2.8], [23.7, 20.1, 2.8], [0.3, 20.1, 2.8]])), sw("M12 8.6V12.5", MARK_W), f(circle(12, 16.4, 1.35))],
  "shield-check": [s(grown("M12 3.5L18.5 6C19.1 6.2 19.5 6.8 19.5 7.4V11.5C19.5 15.6 16.4 19.1 12.4 20.4C12.1 20.5 11.9 20.5 11.6 20.4C7.6 19.1 4.5 15.6 4.5 11.5V7.4C4.5 6.8 4.9 6.2 5.5 6Z", 1.06)), sw("M8.3 12L11 14.6L15.8 9.5", MARK_W)],
  siren: [s("M6.6 16.8V13.2A5.4 5.4 0 0 1 17.4 13.2V16.8"), s(rrect(3.9, 16.8, 16.2, 3.9, 1.95)), s(SIREN_RAYS)],
  clock: [s(RING), sw("M12 7.2V12L15.2 14.1", MARK_W)],
  "clock-alert": [s(circle(12, 13.2, 7.75)), sw(ALARM_BELLS, MARK_W), sw("M12 9.5V13.4", MARK_W), f(circle(12, 16.9, 1.35))],
  calendar: [s(CAL), s("M8 2.9V6.2M16 2.9V6.2"), sw("M3.75 10.4H20.25", DETAIL)],
  "calendar-clock": [s(CAL_SMALL), s("M7.2 2.9V5.8M13.8 2.9V5.8"), sw("M3 10H18", DETAIL), badgeCut, s(circle(BADGE.cx, BADGE.cy, BADGE.r)), s("M17 15.1V17.1H18.6")],
  eye: [s(EYE), s(circle(12, 12, 3.3))],
  "eye-off": slashed([s(EYE), s(circle(12, 12, 3.3))]),
  camera: [s("M2.9 9.2C2.9 7.1 4.6 5.4 6.7 5.4H7.7L8.9 4.1C9.4 3.6 10 3.3 10.7 3.3H13.3C14 3.3 14.6 3.6 15.1 4.1L16.3 5.4H17.3C19.4 5.4 21.1 7.1 21.1 9.2V16.3C21.1 18.4 19.4 20.1 17.3 20.1H6.7C4.6 20.1 2.9 18.4 2.9 16.3Z"), sw(circle(12, 12.6, 3.5), DETAIL)],
  photos: [...pages([2.9, 3.7, 14.4, 13], [6.7, 7.3, 14.4, 13], 3.6), sw("M6.7 17.4L9.9 14.2C10.8 13.3 12.2 13.3 13.1 14.2L16.6 17.7", DETAIL), f(circle(16.7, 11.7, 1.5))],
  "card-stack": [s(rot(rrect(4.9, 4.5, 11, 14.5, 3.2), -10, 10.4, 19)), ...pages(null, [9.7, 6.3, 11.2, 14.4], 3.2)],
  sparkles: [s(sparkle(9.6, 13.7, 7.1)), s(sparkle(18.6, 5.4, 2.7))],
  gift: [s(rrect(3.2, 7.6, 17.6, 4, 1.8)), s("M4.9 11.6V17C4.9 19.1 6.5 20.7 8.6 20.7H15.4C17.5 20.7 19.1 19.1 19.1 17V11.6"), s("M12 7.6V20.7"), s(BOW)],
  star: [s(poly(star(12, 12.9, 11, 5.2)))],

  // people
  "person-circle": [s(RING), s(PERSON_HEAD), s(PERSON_SHOULDERS)],
  people: [s(circle(8, 8.3, 3.2)), s(FRONT_BODY), s("M15 5.2A3.2 3.2 0 0 1 15 11.4"), s("M16.4 14C19.3 14.2 21.4 16.5 21.4 19.2C21.4 19.9 20.9 20.4 20.2 20.4H17")],
  // A raised open hand, palm out, thumb on the left: "I'll do it". Fingers share their sides.
  hand: [s("M6.2 13.2V6.4A1.625 1.625 0 0 1 9.45 6.4V4.8A1.625 1.625 0 0 1 12.7 4.8V5.4A1.625 1.625 0 0 1 15.95 5.4V7.6A1.625 1.625 0 0 1 19.2 7.6V14C19.2 18 16.5 20.8 12.9 20.8H11.4C9.7 20.8 8.4 20.1 7.3 19L3.6 15.3C3 14.7 3 13.8 3.6 13.2C4.2 12.6 5.1 12.6 5.7 13.2L6.2 13.7Z"), s("M9.45 6.4V11M12.7 4.8V11M15.95 5.4V11")],
  "person-plus": [s(circle(10, 7.6, 3.6)), s("M3.6 19.2C3.6 16.1 6.4 13.9 10 13.9C13.6 13.9 16.4 16.1 16.4 19.2C16.4 20 15.8 20.6 15 20.6H5C4.2 20.6 3.6 20 3.6 19.2Z"), x(circle(17.6, 17, 6.3)), k(sw("M17.6 13.4V20.6M14 17H21.2", MARK_W))],

  // home
  house: [s(HOUSE), s("M9.5 20.5V15.5C9.5 14.1 10.6 13 12 13C13.4 13 14.5 14.1 14.5 15.5V20.5")],
  "door-closed": [s(DOOR_FRAME), s(FLOOR), f(circle(13.7, 12.4, 1.25))],
  "door-open": [s(FRAME_AJAR), x(DOOR_LEAF), s(DOOR_LEAF), f(circle(10, 12.8, 1.25))],
  lock: [s("M7.8 10.4V8A4.2 4.2 0 0 1 16.2 8V10.4"), s(rrect(4.2, 10.4, 15.6, 10.4, 3.8)), sw("M12 14.6V16.6", MARK_W)],
  key: [f(rot(circle(6.3, 12, 5.5), 45)), f(rot(KEY_BLADE, 45)), k(sw(rot(KEY_BLADE, 45), 1.4)), x(rot(circle(5, 12, 2), 45))],
  wifi: [
    ...[5.6, 10.6].map((r) => sw(arc45(12, 18.2, r), MARK_W)),
    f(circle(12, 18.2, 1.6)),
  ],
  "map-pin": [s(PIN), s(circle(12, 10, 2.5))],

  // notes
  clipboard: [s(CLIPBOARD_BOARD), s(CLIPBOARD_CLIP), sw(CLIPBOARD_LINES, DETAIL)],
  note: [s(NOTE_PAGE), sw(NOTE_FOLD, DETAIL), sw("M8.8 12.7H15.2M8.8 16.5H12.6", DETAIL)],
  // "Already have care notes?": a note that gets read for you. No folded corner: with the
  // sparkle cut below it, the page was left with a thin horn. Its lines sit higher, clear of the sparkle.
  "note-sparkle": [s(rrect(4.75, 3.3, 14.5, 17.4, 4)), sw("M8.8 8.2H15.2M8.8 12.2H11.6", DETAIL), sparkleBadgeCut],
  // The sparkle that sits in note-sparkle's cut, drawn over it in purple.
  "note-sparkle-badge": [s(SPARKLE_BADGE)],
  quote: [sw("M4.6 5.6V18.4", MARK_W), sw("M9.6 6.7H19.6M9.6 12H19.6M9.6 17.3H15.6", MARK_W)],

  // care & health
  bowl: [s(BOWL_FOOD), s(BOWL)],
  drop: [s("M10.8 3.7C11.5 3 12.5 3 13.2 3.7C15.3 6 19.2 10.6 19.2 14.2C19.2 18.2 16 21.1 12 21.1C8 21.1 4.8 18.2 4.8 14.2C4.8 10.6 8.7 6 10.8 3.7Z"), sw("M8.7 14.6C8.8 16.1 9.8 17.2 11.3 17.5", DETAIL)],
  pill: [s(rot(rrect(1.6, 7.6, 20.8, 8.8, 4.4), -45)), sw(rot("M12 7.6V16.4", -45), DETAIL)],
  tree: [shape([circle(12, 7.2, 4.6), circle(7.6, 11.2, 4), circle(16.4, 11.2, 4), circle(12, 11.6, 3.6)]), s("M12 15.2V20.7")],
  walk: [s(circle(13.5, 4.6, 1.9)), s("M12.6 8.8L11 14L13.6 16.8L14 20.5M11 14L9.8 17.2L7 20.5M12.6 9.2L9.6 10.9L8.6 13.6M12.6 9.2L15 11.9L17.4 12.6")],
  ball: [s(RING), sw("M5.2 5.5C8.4 8.4 8.4 15.6 5.2 18.5M18.8 5.5C15.6 8.4 15.6 15.6 18.8 18.5", DETAIL)],
  bone: [shape([rot(rrect(7, 10.4, 10, 3.2, 1.2), -45), ...[[5.2, 9.9], [5.2, 14.1], [18.8, 9.9], [18.8, 14.1]].map(([cx, cy]) => rot(circle(cx, cy, 2.4), -45))])],
  comb: [f(rot(rrect(1.6, 5.2, 20.8, 6, 2.8), -45, 12, 11.5)), ...[0, 1, 2, 3].map((i) => f(rot(rrect(2.6 + i * 5.366, 8, 2.7, 10.4, 1.35), -45, 12, 11.5)))],
  // litter: a shallow tray with a rim lip, and a scoop above it, tilted, its handle to the upper right.
  // The scoop head is a fill with two slots cut out, in the line set too (like comb and key).
  litter: [s(poly([[2.2, 13.6, 1], [21.8, 13.6, 1], [20.2, 20.7, 3], [3.8, 20.7, 3]])), f(rot(rrect(3.6, 3.2, 8.6, 6.8, 2.2), -20, 10, 6.6)), xs(rot("M6.35 5.6V7.6M9.45 5.6V7.6", -20, 10, 6.6), W), k(sw(rot("M12.2 6.6H20", -20, 10, 6.6), 2.6))],
  heart: [s("M12 20C12 20 3.5 15 3.5 9.2C3.5 6.3 5.7 4.2 8.3 4.2C10 4.2 11.3 5.1 12 6.5C12.7 5.1 14 4.2 15.7 4.2C18.3 4.2 20.5 6.3 20.5 9.2C20.5 15 12 20 12 20Z")],
  "first-aid": [s(rrect(3.3, 6.7, 17.4, 13.9, 4)), s("M8.6 6.7V6C8.6 4.5 9.8 3.3 11.3 3.3H12.7C14.2 3.3 15.4 4.5 15.4 6V6.7"), sw("M12 10.4V16.9M8.75 13.65H15.25", MARK_W)],
  "cross-box": [s(rrect(3.75, 3.75, 16.5, 16.5, 4.5)), sw("M12 8V16M8 12H16", MARK_W)],
  thermometer: [s("M8.8 12.55V6.2A3.2 3.2 0 0 1 15.2 6.2V12.55A5 5 0 1 1 8.8 12.55Z"), f(circle(12, 16.4, 2)), sw("M12 7.4V16.4", DETAIL)],
  weight: [s("M6.8 9.2H17.2C18.4 9.2 19.4 10 19.6 11.2L20.6 16.6C21 18.8 19.4 20.7 17.2 20.7H6.8C4.6 20.7 3 18.8 3.4 16.6L4.4 11.2C4.6 10 5.6 9.2 6.8 9.2Z"), s(circle(12, 6, 2.9))],
  ruler: [s(rot(rrect(1.8, 7.7, 20.4, 8.6, 3), -45)), sw(rot("M7.2 7.7V11.4M12 7.7V11.4M16.8 7.7V11.4", -45), DETAIL)],
  cake: [s(poly([[3.6, 11.6, 3], [20.4, 11.6, 3], [20.4, 20.7, 2.6], [3.6, 20.7, 2.6]])), sw("M3.6 15.4C5.7 15.4 5.7 17.2 7.8 17.2C9.9 17.2 9.9 15.4 12 15.4C14.1 15.4 14.1 17.2 16.2 17.2C18.3 17.2 18.3 15.4 20.4 15.4", DETAIL), k(sw("M12 9.4V11.6", MARK_W)), f("M12.7 1.9C13.6 2.9 14.1 3.8 14.1 4.7C14.1 5.9 13.2 6.7 12 6.7C10.8 6.7 9.9 5.9 9.9 4.7C9.9 3.8 10.4 2.9 11.3 1.9C11.7 1.5 12.3 1.5 12.7 1.9Z")],
  moon: [shape([circle(11.5, 12.5, 8.5)], [circle(17.5, 7, 7)])],
  sun: [s(circle(12, 12, 3.75)), sw(Array.from({ length: 8 }, (_, i) => { const a = (i * Math.PI) / 4, p = (r) => `${(12 + r * Math.cos(a)).toFixed(3)} ${(12 + r * Math.sin(a)).toFixed(3)}`; return `M${p(7.4)}L${p(9.2)}`; }).join(""), MARK_W)],
  smartphone: [s(rrect(5.6, 2.75, 12.8, 18.5, 3.6)), sw("M10.6 17.6H13.4", DETAIL)],
  "moon-zz": [shape([circle(10, 13.5, 7.75)], [circle(15, 8.5, 6.2)]), sw("M16 3.4H20.4L16 8.6H20.4", MARK_W)],
  // A domed cranium over a narrower jaw, big round eye sockets and two tooth gaps cut up through the jaw. No nose: it closed up at tag size.
  skull: [
    s("M12 3C7.2 3 3.8 6.3 3.8 10.6C3.8 13 4.9 14.9 6.7 16V17.8C6.7 19.4 8 20.7 9.6 20.7H14.4C16 20.7 17.3 19.4 17.3 17.8V16C19.1 14.9 20.2 13 20.2 10.6C20.2 6.3 16.8 3 12 3Z"),
    f(circle(8.7, 11.3, 2.1) + circle(15.3, 11.3, 2.1)),
    s("M9.7 17.7V20.7M14.3 17.7V20.7"),
  ],
  smiley: [s(RING), f(pill(8.8, 9.8, 1.5) + pill(15.2, 9.8, 1.5)), sw("M8.2 14.3C9 15.7 10.4 16.5 12 16.5C13.6 16.5 15 15.7 15.8 14.3", DETAIL)],

  // animals
  dog: [sw(DOG_HEAD_LINE, PET_LINE_W), sw(DOG_JAW, PET_LINE_W), f(DOG_EYES), f(DOG_NOSE), sw(DOG_MOUTH, DETAIL_W)],
  cat: [sw(CAT_HEAD, PET_LINE_W), f(CAT_EYES), f(CAT_NOSE), sw(CAT_MOUTH, DETAIL_W), sw(CAT_WHISKERS, DETAIL_W)],
  // Drawn at the cat's and dog's lighter weight: at 1.75 the toes closed into rings with pinholes. The pad is grown a
  // touch and the toes set so both keep the solid's outer edge, as the tab bar swaps one for the other.
  paw: [sw(svgpath(PAW_PAD).translate(-12, -15.65).scale(1.035).translate(12, 15.65).round(3).toString(), PET_LINE_W), ...PAW_TOES.map(([cx, cy]) => sw(circle(cx, cy, 2.45 - PET_LINE_W / 2), PET_LINE_W))],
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
  carrot: [s(CARROT), sw(CARROT_TOP, MARK_W), sw(move(rot("M7.6 10.6H11M14.8 14.6H12.4", 45), -1, 1), DETAIL)],
  leaf: [s("M4.8 19.2C3.2 9.8 9 3.8 18.8 3.8C19.6 3.8 20.2 4.4 20.2 5.2C20.2 15 14.2 20.8 4.8 19.2Z"), sw("M3.2 20.8L13 11", DETAIL)],
};

// ---- solid twins for selected tabs ------------------------------------------
const fillOf = (d) => f(d); // body as solid
const grow = W / 2;
export const fills = {
  "clipboard-fill": [f(rrect(4.75 - grow, 4.7 - grow, 14.5 + W, 16 + W, 3.85 + grow)), x(rrect(8.2 - grow - GAP, 2.9 - grow - GAP, 7.6 + W + 2 * GAP, 3.7 + W + 2 * GAP, 1.85 + grow + GAP)), f(rrect(8.2 - grow, 2.9 - grow, 7.6 + W, 3.7 + W, 1.85 + grow)), xs(CLIPBOARD_LINES, DETAIL)],
  "dog-fill": [fillOf(DOG_SIL), sw(DOG_SIL, PET_LINE_W), xs(DOG_EAR_CUT, DOG_CUT_W), xs(mirror(DOG_EAR_CUT), DOG_CUT_W), x(DOG_EYES), x(DOG_NOSE), xs(DOG_MOUTH, DETAIL_W)],
  "cat-fill": [fillOf(CAT_HEAD), s(CAT_HEAD), x(CAT_EYES), x(CAT_NOSE), xs(CAT_MOUTH, DETAIL_W), sw(CAT_WHISKERS, DETAIL_W)],
  "paw-fill": [fillOf(PAW_PAD), s(PAW_PAD), ...PAW_TOES.map(([cx, cy]) => f(circle(cx, cy, 2.45)))],
  "person-circle-fill": [f(circle(12, 12, 9.25 + grow)), x(circle(12, 10, 3.25)), x("M6.3 18.1C7.7 16.4 9.7 15.3 12 15.3C14.3 15.3 16.3 16.4 17.7 18.1A8.375 8.375 0 0 1 6.3 18.1Z")],
};

// ---- hand-made solid versions where the automatic fill (build.mjs solid()) isn't enough --
export const solids = {
  circle: null, // null = keep the line drawing: the unselected radio stays hollow
  "door-closed": [s(DOOR_FRAME + "Z"), s(FLOOR), f(circle(13.7, 12.4, 1.25))],
  "door-open": [s(FRAME_AJAR), f(DOOR_LEAF), s(DOOR_LEAF), x(circle(10.2, 12.8, 1.35))].map(k),
  tree: [icons.tree[0], k(sw("M12 15V20.6", 3))],
  "cross-box": [s(rrect(3.75, 3.75, 16.5, 16.5, 4.5)), x(rrect(10, 6.75, 4, 10.5, 1.2)), x(rrect(6.75, 10, 10.5, 4, 1.2))],
  photos: [...pages([2.9, 3.7, 14.4, 13], [6.7, 7.3, 14.4, 13], 3.6), sw("M6.7 17.4L9.9 14.2C10.8 13.3 12.2 13.3 13.1 14.2L19.2 20.3", DETAIL), f(circle(16.7, 11.7, 1.5))],
  // The fold is its own soft triangle, sitting in a rounded notch: a cut line left sharp corners on both.
  note: [f(poly([[3.875, 2.425, 4.875], [12.4, 2.425, 1.2], [12.4, 10.1, 3], [20.125, 10.1, 1.2], [20.125, 21.575, 4.875], [3.875, 21.575, 4.875]])), f(poly([[14.2, 1.3, 1], [21.2, 8.3, 1], [14.2, 8.3, 1.3]])), k(xs("M8.4 13.2H15.6M8.4 17H12.6", DETAIL))],
  // The door leaf is a filled panel; the arrow leaves through a gap cut in its side.
  "sign-out": [s(rrect(3.4, 3.8, 10.6, 16.4, 4)), k(xs("M10 12H20.6", MARK_W + 2 * GAP)), k(sw("M10 12H20.6M16.8 8.2L20.6 12L16.8 15.8", MARK_W))],
  share: [s(rrect(4.75, 9.5, 14.5, 11.2, 3.8)), k(xs(SHARE_ARROW, MARK_W + 2 * GAP)), k(sw(SHARE_ARROW, MARK_W))],
  // The handle's hole closed up at small sizes, so the solid's handle is a mass.
  trash: [s("M5.8 6.6L6.6 17.2C6.8 19.2 8.4 20.7 10.4 20.7H13.6C15.6 20.7 17.2 19.2 17.4 17.2L18.2 6.6Z"), k(xs("M4 8.05H20", GAP)), k(sw("M4.4 6.2H19.6", MARK_W)), k(f(rrect(8.6, 2.6, 6.8, 5, 2))), sw("M10 11.8V16.3M14 11.8V16.3", DETAIL)],
  paste: [...fills["clipboard-fill"].slice(0, 3), xs(PASTE_ARROW, DETAIL)],
  bell: [s(BELL), sw(BELL_CLAPPER, MARK_W)],
  "bell-off": slashed([s(BELL), sw(BELL_CLAPPER, MARK_W)], MARK_W),
  "eye-off": slashed([s(EYE), x(circle(12, 12, 3.6))], MARK_W),
  siren: [f("M5.7 15.6V13.2A6.3 6.3 0 0 1 18.3 13.2V15.6Z"), f(rrect(3, 17.1, 18, 4.4, 2.2)), sw(SIREN_RAYS, MARK_W)],
  // The rings stand on the page as drawn; only the header line is cut.
  calendar: [s(CAL), k(sw("M8 2.9V5.5M16 2.9V5.5", MARK_W)), sw("M3.75 10.4H20.25", DETAIL)],
  "calendar-clock": [s(CAL_SMALL), k(sw("M7.2 2.9V5.5M13.8 2.9V5.5", MARK_W)), sw("M3 10H18", DETAIL), k(badgeCut), k(f(circle(BADGE.cx, BADGE.cy, BADGE.r + W / 2))), k(xs("M17 14.8V17.2H18.9", W))],
  lock: [s(rrect(4.2, 10.4, 15.6, 10.4, 3.8)), k(sw("M7.8 10.4V8A4.2 4.2 0 0 1 16.2 8V10.4", MARK_W)), sw("M12 14.6V16.6", MARK_W)],
  "first-aid": [s(rrect(3.3, 6.7, 17.4, 13.9, 4)), k(sw("M8.4 6.7V6C8.4 4.5 9.6 3.3 11.1 3.3H12.9C14.4 3.3 15.6 4.5 15.6 6V6.7", MARK_W)), sw("M12 10.4V16.9M8.75 13.65H15.25", MARK_W)],
  gift: [s(rrect(3.2, 7.6, 17.6, 4, 1.8)), s("M4.9 11.6V17C4.9 19.1 6.5 20.7 8.6 20.7H15.4C17.5 20.7 19.1 19.1 19.1 17V11.6Z"), s(BOW), k(xs("M2 12.9H22", GAP)), k(x(`M${12 - DETAIL / 2} 6.7H${12 + DETAIL / 2}V23H${12 - DETAIL / 2}Z`))],
  people: [s(circle(16.2, 8.3, 3.2)), s(move(FRONT_BODY, 7.8, 0)), x(circle(8, 8.3, 3.2 + W / 2 + GAP)), xs(FRONT_BODY, W + 2 * GAP), x(FRONT_BODY), s(circle(8, 8.3, 3.2)), s(FRONT_BODY)],
  // Solid set: the thin line icons are rebuilt as masses instead of 1.75 lines.
  walk: [f(circle(14, 4.3, 2.3)), sw("M13 8.6L11.3 14", 3.4), sw("M11.3 14L13.8 16.8L14.2 20.3M11.3 14L10 17.3L7.3 20.3", 2.6), sw("M12.8 9L9.2 10.6L7.3 12.9M12.8 9.2L15.2 11.8L17.5 12.5", 2.2)],
  wifi: [...[5.8, 11].map((r) => sw(arc45(12, 18.4, r), 2.8)), f(circle(12, 18.4, 1.9))],
  "map-pin": [s(PIN), x(circle(12, 10.2, 3))],
  house: [s(HOUSE), x("M9.25 23V15.25C9.25 13.73 10.48 12.5 12 12.5C13.52 12.5 14.75 13.73 14.75 15.25V23Z")],
  weight: [...icons.weight, f(circle(12, 6, 1.4))],
  // Four fingers as separate capsules, 1.4 apart so the gaps stay open at row size, over one palm and a thumb.
  hand: [...[[7.6, 4.6], [11.4, 2.6], [15.2, 3.2], [19, 5.6]].map(([cx, top]) => f(rrect(cx - 1.2, top, 2.4, 12.5 - top, 1.2))), f("M6.4 10.6H20.2V14.6C20.2 19 17.2 22 13 22H12.2C10.6 22 9.3 21.7 8.2 20.76L6.4 18.9Z"), f(rot(rrect(1.6, 15.2, 9.8, 3.2, 1.6), 45, 6.5, 16.8))],
};
