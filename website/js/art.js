// Marlow's illustrations for the web, ported from the app's Swift drawings:
// - SittingDog: Marlow/Onboarding/SittingDog.swift (120-unit canvas, same paths, same motion)
// - colorIcon:  Marlow/Shared/ColorIcons.swift (24-unit canvas, real-life colors)
// Keep the numbers in step with those files when the app's drawings change.

// One counter for the whole page, even if this module is loaded twice (the site and the demos bundle
// both import it): two drawings sharing a gradient or clip id paint with each other's.
const nextId = (p) => `${p}${(globalThis.__marlowUid = (globalThis.__marlowUid || 0) + 1)}`;

// MARK: - Colored icons

const circle = (x, y, r) => `<circle cx="${x}" cy="${y}" r="${r}"/>`;
const ellipse = (x, y, rx, ry, rot = 0) =>
  `<ellipse cx="${x}" cy="${y}" rx="${rx}" ry="${ry}"${rot ? ` transform="rotate(${rot} ${x} ${y})"` : ""}/>`;
const rrect = (x, y, w, h, r) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}"/>`;
const rect = (x, y, w, h) => `<rect x="${x}" y="${y}" width="${w}" height="${h}"/>`;
const P = (d) => `<path d="${d}"/>`;

/** Fills shape markup (one element or several, read as a union). */
const fill = (shape, color) => `<g fill="${color}">${shape}</g>`;
const line = (d, color, w) =>
  `<path d="${d}" fill="none" stroke="${color}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;

/** Draws `inner` clipped to `shape`. */
function inside(shape, inner, defs) {
  const id = nextId("c");
  defs.push(`<clipPath id="${id}">${shape}</clipPath>`);
  return `<g clip-path="url(#${id})">${inner}</g>`;
}

/** The shape in `base`, shaded on the side away from (dx, dy): the app's `edge(-dx, -dy)`, a crescent on the lower right. */
function shaded(shape, base, shade, dx, dy, defs) {
  return inside(shape, fill(shape, shade) + `<g transform="translate(${-dx} ${-dy})">${fill(shape, base)}</g>`, defs);
}

/** The tint `crescent` lays over a drawing that mixes colors (fur and white), where one shade color won't do. Matches SittingDog.swift. */
const EDGE_TINT = "rgba(70,35,20,0.16)";
/** The same shading over white: a warm cream, as the brown tint turns white gray. */
const CREAM_TINT = "rgba(200,130,90,0.3)";
/** A tint that fades in down the cheek, so the jaw's shading starts from nothing under the ear instead of ending
 * there in a flat-topped wedge. Head coordinates: clear at y 13.3 (the ear tips), full by 15.6. Matches SittingDog.swift. */
const jawFade = (rgb, a, defs) => {
  const id = nextId("f");
  defs.push(`<linearGradient id="${id}" gradientUnits="userSpaceOnUse" x1="0" y1="13.3" x2="0" y2="15.6"><stop offset="0" stop-color="rgb(${rgb})" stop-opacity="0"/><stop offset="1" stop-color="rgb(${rgb})" stop-opacity="${a}"/></linearGradient>`);
  return `url(#${id})`;
};

/** The app's `edge(-dx, -dy)` laid over a drawing: `shape`'s lower-right crescent, tinted, whatever is already painted under it. */
function crescent(shape, dx, dy, color, defs) {
  const id = nextId("m");
  defs.push(`<mask id="${id}" maskUnits="userSpaceOnUse" x="0" y="0" width="24" height="24"><g fill="#fff">${shape}</g><g fill="#000" transform="translate(${-dx} ${-dy})">${shape}</g></mask>`);
  // One rect through the mask, not the shape itself: where a shape's parts overlap (ears over a head) the tint would paint twice.
  return `<g mask="url(#${id})" fill="${color}">${rect(0, 0, 24, 24)}</g>`;
}

const rot = (deg, inner, cx = 12, cy = 12) => `<g transform="rotate(${deg} ${cx} ${cy})">${inner}</g>`;

const dogEye = (cx, cy) => {
  const r = 0.8, w = r * 1.5, h = r * 2.2;
  return `<rect x="${cx - w / 2}" y="${cy - h / 2}" width="${w}" height="${h}" rx="${w / 2}"/>`;
};
const EYE = "#603422";
const W = (o) => `rgba(255,255,255,${o})`;

/** A four-pointed sparkle with round points, centred on (cx, cy): the app's `sparkle(_:_:_:)`. */
const sparkleD = (cx, cy, r) => {
  const t = r * 0.12, k = r * 0.2, m = r * 0.38;
  const turns = [(x, y) => [x, y], (x, y) => [-y, x], (x, y) => [-x, -y], (x, y) => [y, -x]];
  const at = (turn, x, y) => { const [a, b] = turn(x, y); return `${+(cx + a).toFixed(2)} ${+(cy + b).toFixed(2)}`; };
  return `M${at(turns[0], -t, t - r)}` + turns.map((q) =>
    `C${at(q, -t * 0.6, -r)} ${at(q, t * 0.6, -r)} ${at(q, t, t - r)}C${at(q, k, -m)} ${at(q, m, -k)} ${at(q, r - t, -t)}`).join("") + "Z";
};

const art = {
  ball(d) {
    const b = circle(12, 12, 9.2);
    return shaded(b, "#D8EE2E", "#B4CF14", 2, 2, d) +
      inside(b, line("M4.2 6.2C8.4 9.2 8.4 14.8 4.2 17.8", "#fff", 1.7) + line("M19.8 6.2C15.6 9.2 15.6 14.8 19.8 17.8", "#fff", 1.7), d) +
      fill(ellipse(10, 6.4, 1.6, 0.9, -30), W(0.6));
  },
  bowl(d) {
    const food = P("M4.9 12C4.4 8.3 7 5.7 9.7 6.4C10.7 4.3 13.6 4.1 14.9 6C17.5 5.4 19.7 8.2 19.1 12Z");
    let s = shaded(food, "#B57A43", "#96602F", 1.2, 1.2, d);
    for (const [x, y] of [[7.9, 9.3], [11.7, 7.4], [15.7, 8.7], [10.2, 10.6], [13.8, 10.6], [17.1, 11]]) {
      s += fill(rrect(x - 1.1, y - 0.9, 2.2, 1.8, 0.85), "#7E4E25") + fill(circle(x - 0.35, y - 0.3, 0.5), "#D39A62");
    }
    s += shaded(P("M3.6 12.4H20.4L21.6 18.4C21.8 19.6 21 20.6 19.8 20.6H4.2C3 20.6 2.2 19.6 2.4 18.4Z"), "#3B8EF0", "#2B72D2", 1.6, 1.6, d);
    s += fill(rrect(2.6, 11, 18.8, 2.8, 1.4), "#70B2FF") + fill(rrect(4, 11.5, 6, 1, 0.5), W(0.6));
    s += fill(rrect(9.9, 15.8, 4.2, 1.6, 0.6) + circle(9.8, 15.8, 0.95) + circle(9.8, 17.4, 0.95) +
      circle(14.2, 15.8, 0.95) + circle(14.2, 17.4, 0.95), W(0.9));
    return s;
  },
  drop(d) {
    const p = P("M10.7 3C11.4 2.2 12.6 2.2 13.3 3C15.6 5.7 19.8 10.8 19.8 14.4C19.8 18.7 16.3 21.8 12 21.8C7.7 21.8 4.2 18.7 4.2 14.4C4.2 10.8 8.4 5.7 10.7 3Z");
    return shaded(p, "#4BB0FF", "#2A8DE6", 2, 2, d) +
      line("M7.6 14.2C7.6 16.3 8.9 18 10.8 18.4", W(0.85), 1.6) + fill(circle(8.1, 11.2, 0.9), W(0.85));
  },
  pill(d) {
    const cap = rrect(1.6, 7, 20.8, 10, 5);
    const halves = (l, r) => fill(rect(1.6, 3, 10.4, 16), l) + fill(rect(12, 3, 10.4, 16), r); // just past the capsule, which clips them
    const shifted = inside(rrect(1.6, 5, 20.8, 10, 5), halves("#EF4E5A", "#F6F3EF"), d);
    return rot(-45, inside(cap, halves("#C93444", "#D5CFC6") + shifted, d) +
      line("M12 7.4V16.6", "rgba(0,0,0,0.12)", 0.8) + line("M5.8 9.7H9.4", W(0.7), 1.4));
  },
  tree(d) {
    const crown = circle(12, 7.4, 5.4) + circle(6.8, 11.4, 4.4) + circle(17.2, 11.4, 4.4) + circle(12, 12.6, 4.4);
    return shaded(rrect(10.2, 13, 3.6, 8.8, 1.6), "#9B6A40", "#7C522F", 1.3, 0, d) +
      shaded(crown, "#4DB860", "#349647", 1.8, 1.8, d) +
      line("M9.2 11.6C10 12.8 11.2 13.3 12.6 13.2", "#349647", 1.1) + line("M14 7.8C15 8.5 15.5 9.4 15.6 10.4", "#349647", 1.1) +
      fill(circle(9.6, 6.2, 1.5), "#7DD489") + fill(circle(6, 10.2, 1.1), "#7DD489");
  },
  walk(d) {
    const back = "#707075", front = "#9A9AA0";
    return line("M12.2 9.6L8.8 11.4L7.2 14.4", back, 3) + line("M11 14L9.2 17.4L6.4 20.2", back, 3.6) +
      line("M12.4 9.3L11 14", front, 4.4) + line("M11 14L14.6 16.8L15.8 20.4", front, 3.6) +
      line("M12.4 9.5L15.4 12L18 12.4", front, 3) + fill(circle(14.2, 4, 2.6), front) +
      fill(ellipse(16.8, 21, 2.1, 1.2), "#4E4E53") + fill(ellipse(5.8, 20.8, 2.1, 1.2, 30), "#4E4E53");
  },
  bone(d) {
    const b = rrect(5.4, 9.7, 13.2, 4.6, 1) + circle(5, 9.1, 3) + circle(5, 14.9, 3) + circle(19, 9.1, 3) + circle(19, 14.9, 3);
    return rot(-40, shaded(b, "#F3E5C6", "#D2B98A", 0, 1.9, d) + line("M8.4 11H15.2", W(0.85), 1.1) + fill(circle(4.3, 8.1, 0.95), W(0.75)));
  },
  comb(d) {
    let teeth = "";
    for (let i = 0; i < 5; i++) teeth += rrect(3.4 + i * 3.75, 9, 2.2, 10.6, 1.1);
    const spine = rrect(2.4, 4.8, 19.2, 6.2, 2.8);
    let s = fill(teeth, "#B4712F") + shaded(spine, "#D18C45", "#B4712F", 0, 1.4, d);
    for (const [x, y, rx, ry] of [[6.6, 8, 1.4, 0.9], [11.2, 7.2, 1.1, 0.8], [15.4, 8, 1.4, 0.9], [18.9, 7, 0.9, 0.7]]) s += fill(ellipse(x, y, rx, ry, 15), "#8A5022");
    return rot(-12, s + line("M5.2 6.2H9.4", "#F0B576", 1));
  },
  star(d) {
    const star = P("M10.47 4.24C11.09 2.97 12.91 2.97 13.53 4.24L15.23 7.75C15.38 8.05 15.67 8.25 16 8.3L19.86 8.84C21.26 9.04 21.82 10.76 20.8 11.75L17.99 14.45C17.76 14.68 17.65 15.02 17.7 15.35L18.38 19.19C18.63 20.58 17.16 21.65 15.91 20.98L12.47 19.15C12.18 18.99 11.82 18.99 11.53 19.15L8.09 20.98C6.84 21.65 5.37 20.58 5.62 19.19L6.3 15.35C6.35 15.02 6.24 14.68 6.01 14.45L3.2 11.75C2.18 10.76 2.74 9.04 4.14 8.84L8 8.3C8.33 8.25 8.62 8.05 8.77 7.75Z");
    return shaded(star, "#FFC83D", "#F5A623", 1.6, 1.6, d) + fill(ellipse(9.6, 10.4, 1.5, 0.9, -40), W(0.6));
  },
  cat(d) {
    // Ears and head are shaded separately: clipped as one shape, the browser cuts their overlap out as a pale band.
    const ears = P("M4.4 12L5 3.6C5.1 2.9 5.8 2.6 6.3 3.1L11.4 9.2ZM19.6 12L19 3.6C18.9 2.9 18.2 2.6 17.7 3.1L12.6 9.2Z"), head = ellipse(12, 14, 8.4, 6.9);
    const st = "#D47A28";
    return shaded(ears, "#F5A04A", "#DE8634", 1.4, 1.6, d) + shaded(head, "#F5A04A", "#DE8634", 1.4, 1.6, d) +
      fill(P("M6.3 6.4L6.6 4.6L8.6 6.8Z") + P("M17.7 6.4L17.4 4.6L15.4 6.8Z"), "#F6A9A6") +
      line("M12 7.4V9.4", st, 1.1) + line("M9.9 7.8L10.4 9.3", st, 1.1) + line("M14.1 7.8L13.6 9.3", st, 1.1) +
      line("M3.9 13.6H5.4", st, 1) + line("M20.1 13.6H18.6", st, 1) +
      fill(circle(10.4, 16.5, 2.5) + circle(13.6, 16.5, 2.5), "#FFE8D2") +
      fill(dogEye(8.85, 12.75) + dogEye(15.15, 12.75), EYE) +
      fill(P("M10.9 14.6H13.1C13.5 14.6 13.7 15 13.4 15.3L12.4 16.1C12.2 16.3 11.8 16.3 11.6 16.1L10.6 15.3C10.3 15 10.5 14.6 10.9 14.6Z"), "#EF7A88");
  },
  fish(d) {
    const fin = "#F26A1F", body = ellipse(10.6, 12, 7.4, 5.4);
    return fill(P("M16 12L21.4 7.2C21.9 6.8 22.6 7.2 22.5 7.8L21.6 12L22.5 16.2C22.6 16.8 21.9 17.2 21.4 16.8Z") +
      P("M8.2 7.6C9.4 4.8 13 4.6 14.6 7.6Z") + P("M9.6 16.4C10.4 18.6 12.4 19.2 13.6 17.2Z"), fin) +
      fill(body, "#FF8A3A") +
      inside(body, fill(ellipse(10.6, 16.4, 7.4, 3.2), "#FFB36A") + line("M12.2 11.4C13 12 13 12.8 12.2 13.4M14.6 10.6C15.4 11.4 15.4 12.6 14.6 13.4", "#E8661C", 0.8), d) +
      line("M8.8 8.4C10.2 10.6 10.2 13.4 8.8 15.6", "#E8661C", 0.9) + fill(circle(6.4, 10.8, 1.5), "#fff") + fill(circle(6.1, 10.8, 0.8), "#2A1F1A");
  },
  heart(d) {
    const h = P("M10.6 20.4C7.9 18.6 2.6 14.4 2.6 9.2C2.6 6 5 3.7 7.8 3.7C9.5 3.7 11 4.5 12 5.9C13 4.5 14.5 3.7 16.2 3.7C19 3.7 21.4 6 21.4 9.2C21.4 14.4 16.1 18.6 13.4 20.4C12.5 21 11.5 21 10.6 20.4Z");
    return shaded(h, "#F2445A", "#CF2C44", 2, 2, d) + fill(ellipse(7, 8, 1.8, 1.1, -40), W(0.6));
  },
  bird(d) {
    const body = P("M4.8 12.2C4.8 8 7.8 5 11.4 5C15 5 17.4 7.8 17.4 11.6C17.4 16.2 14.4 19.4 10.6 19.4C7.2 19.4 4.8 16.4 4.8 12.2Z");
    return line("M9.8 18.8L9.4 21.2M12.2 18.8L12.4 21.2", "#F08A24", 1) +
      fill(P("M16.6 12.2L21.4 13.6C21.9 13.8 21.9 14.5 21.4 14.6L16.2 15.4Z"), "#E9A812") +
      fill(body, "#FFD43B") + inside(body, fill(ellipse(8.6, 16.6, 4.6, 3.6), "#FFE88E"), d) +
      fill(P("M9.6 12.4C11.6 10.4 15.6 10.8 16.6 13.4C14.6 16.2 11 16 9.6 12.4Z"), "#F0B21A") +
      line("M11.6 13.2C12.8 13.4 13.8 13.8 14.6 14.4", "#D99A0E", 0.7) +
      fill(P("M5.2 9.2L2.4 10.4C2 10.6 2 11.1 2.4 11.3L5 12.2Z"), "#FF9A2E") +
      fill(circle(8.2, 9.2, 1), "#2A1F1A") + fill(circle(8.5, 8.9, 0.32), "#fff");
  },
  paw(d) {
    const palm = P("M12 11.6C15.6 11.6 18.4 15.2 18.4 17.6C18.4 19.6 16.8 20.6 15 20.6C13.8 20.6 13 20 12 20C11 20 10.2 20.6 9 20.6C7.2 20.6 5.6 19.6 5.6 17.6C5.6 15.2 8.4 11.6 12 11.6Z");
    const parts = [ellipse(4.5, 11.4, 2.3, 2.7, -20), ellipse(9.2, 6.9, 2.3, 2.8, -8), ellipse(14.8, 6.9, 2.3, 2.8, 8), ellipse(19.5, 11.4, 2.3, 2.7, 20), palm];
    let s = parts.map((p) => shaded(p, "#F59BB0", "#DE7893", 1.2, 1.2, d)).join("");
    for (const [x, y] of [[3.8, 10.4], [8.6, 5.7], [14.2, 5.7], [18.8, 10.4], [9.6, 14]]) s += fill(circle(x, y, 0.55), W(0.6));
    return s;
  },
  rabbit(d) {
    // A flat taupe bunny: long ears splayed outward, a domed head with full cheeks and a white muzzle.
    // Ears and head are shaded separately, as on the cat.
    const fur = "#A89787", shade = "#8F7F70";
    const ears = ellipse(7.4, 6.6, 2.2, 5.6, -20) + ellipse(16.6, 6.6, 2.2, 5.6, 20);
    const head = ellipse(12, 13.8, 5.6, 5.4) + ellipse(12, 17.3, 6.5, 3.9);
    const muzzle = ellipse(12, 19.3, 3.5, 3.3);
    return shaded(ears, fur, shade, 1.2, 1.2, d) +
      fill(ellipse(7.1, 6.9, 1.1, 4.2, -20) + ellipse(16.9, 6.9, 1.1, 4.2, 20), "#F4A3A8") +
      shaded(head, fur, shade, 1.4, 1.4, d) +
      inside(head, shaded(muzzle, "#F4EFEA", "#DDD5CC", 1.4, 1.4, d), d) +
      fill(dogEye(9.2, 14) + dogEye(14.8, 14), "#2A1F1A") +
      fill(P("M11.1 15.6H12.9C13.3 15.6 13.5 16 13.2 16.3L12.4 16.9C12.2 17.1 11.8 17.1 11.6 16.9L10.8 16.3C10.5 16 10.7 15.6 11.1 15.6Z"), "#EF7A88") +
      line("M12 17V18.2M10.5 18.7C11.3 19.1 11.8 18.9 12 18.2C12.2 18.9 12.7 19.1 13.5 18.7", "#6B5E54", 0.55);
  },
  tortoise(d) {
    const skin = "#B3BF63", sk = "#96A24A", plate = "#4A7D24";
    const shell = P("M5 15.4C5 9.8 8.4 6.4 12.4 6.4C16.4 6.4 19.8 9.8 19.8 15.4Z");
    return fill(rrect(6.2, 14.4, 2.8, 5.4, 1.4) + rrect(15.6, 14.4, 2.8, 5.4, 1.4) + P("M19.6 14.2L22 15.6L19.4 16.2Z"), sk) +
      line("M4.6 13.6L6.8 15.2", skin, 2.8) + fill(circle(3.6, 12.8, 2.4), skin) + fill(circle(2.9, 12.2, 0.55), "#2A1F1A") +
      shaded(shell, "#6FA83A", "#58902C", 1.4, 1.2, d) +
      inside(shell, line("M9.8 11.8L12.4 9.6L15 11.8L14.2 14.8H10.6Z", plate, 0.9) +
        line("M12.4 9.6V6M9.8 11.8L6.4 10.2M15 11.8L18.4 10.2M10.6 14.8L9.4 15.6M14.2 14.8L15.4 15.6", plate, 0.9), d) +
      fill(ellipse(9.4, 8.8, 1.2, 0.6, -30), W(0.4)) + fill(rrect(4.2, 14.6, 16.4, 1.8, 0.9), "#A9893C");
  },
  carrot(d) {
    const body = P("M6.2 9.4C6.2 6.9 8.2 5.8 12 5.8C15.8 5.8 17.8 6.9 17.8 9.4C17.8 13.2 14.9 18.8 13.5 21.8C12.9 23.2 11.1 23.2 10.5 21.8C9.1 18.8 6.2 13.2 6.2 9.4Z");
    return `<g transform="translate(-1.4 1)">` + rot(40, fill(ellipse(9.3, 3.9, 1.6, 3.4, -38) + ellipse(14.7, 3.9, 1.6, 3.4, 38), "#369A49") + fill(ellipse(12, 3.4, 1.7, 3.6), "#4CB860") +
      shaded(body, "#FF8A2A", "#E56E14", 1.8, 0, d) +
      line("M6.9 11H9.6M16.6 13.4H14M9.2 16.2H11.2", "#D96410", 1.1) + line("M8.8 8.2C10 7.7 11.2 7.6 12.4 7.6", W(0.55), 1.1)) + "</g>";
  },
  leaf(d) {
    const leaf = P("M5 19C3.4 9.8 9 3.4 18.8 3.4C19.9 3.4 20.6 4.1 20.6 5.2C20.6 15 14.2 20.6 5 19Z"), v = "#9BE08E";
    return line("M5.4 18.6L3.2 20.8", "#6E8F3A", 2) + shaded(leaf, "#5CBF4E", "#45A23C", 1.8, 1.8, d) +
      line("M5.4 18.6L16.6 7.4", v, 1.2) + line("M9 15L8.8 11M9 15L13 15.2M12.8 11.2L12.7 7.4M12.8 11.2L16.6 11.3", v, 1);
  },
  house(d) {
    const walls = rrect(4.8, 10.4, 14.4, 10.4, 1.6);
    const roof = P("M2.8 11.4L11 4.1C11.6 3.6 12.4 3.6 13 4.1L21.2 11.4C21.8 12 21.4 12.8 20.6 12.8H3.4C2.6 12.8 2.2 12 2.8 11.4Z");
    let s = fill(rrect(15.2, 4, 3, 5.4, 0.9), "#B4453A") + shaded(walls, "#F7E6C8", "#E6CFA6", 1.6, 1.6, d) +
      fill(roof, "#E5564A") + inside(roof, fill(rect(0, 11.2, 24, 2), "#C4433A"), d) +
      fill(rrect(10, 14.6, 4, 6.2, 1.2), "#A0683E") + fill(circle(12.9, 17.9, 0.6), "#F5C64E");
    for (const x of [6.1, 14.9]) s += fill(rrect(x, 14.2, 3, 3, 0.8), "#8CCBFF") + line(`M${x + 1.5} 14.5V16.9M${x + 0.3} 15.7H${x + 2.7}`, "#fff", 0.7);
    return s;
  },
  "paper-plane"(d) {
    const plane = P("M21.64 3.97C21.95 3.02 21.01 2.13 20.07 2.49L3.47 8.82C2.49 9.19 2.43 10.55 3.37 11.02L8.35 13.48C8.51 13.55 8.61 13.7 8.63 13.88L9.16 19.16C9.24 19.99 10.32 20.27 10.79 19.58L12.22 17.51C12.35 17.32 12.63 17.34 12.73 17.53L14.26 20.4C14.76 21.33 16.14 21.21 16.46 20.2Z");
    return fill(plane, "#A6CBFA") + inside(plane, fill(P("M22.4 1.6L8.6 13.6L8 24L12.5 17.1Z"), "#3A6FC4") + fill(P("M22.4 1.6L11.2 14.7L15.6 24H24V1.6Z"), "#5E95E8"), d);
  },
  litter(d) {
    const sand = P("M4.4 13.6C5 11.8 7.4 11 9.6 11.4C11.2 10.6 14 10.6 15.6 11.6C17.4 11.2 19.2 12 19.8 13.6Z");
    let s = shaded(sand, "#E9D4A4", "#D4BB85", 1, 1, d);
    for (const [x, y] of [[7.2, 12.4], [10.4, 11.8], [13.4, 12.6], [16.6, 12.4], [12, 13.2]]) s += fill(circle(x, y, 0.6), "#B8975C");
    s += shaded(P("M2.8 14H21.2L20.4 18.8C20.2 19.8 19.4 20.5 18.4 20.5H5.6C4.6 20.5 3.8 19.8 3.6 18.8Z"), "#2BB0A3", "#1E9488", 1.6, 1.2, d);
    s += shaded(rrect(2, 12.8, 20, 2.8, 1.4), "#4FCBBF", "#33B3A6", 0, 1, d) + fill(rrect(3.6, 13.3, 5, 0.9, 0.45), W(0.6));
    const m = nextId("m");
    d.push(`<mask id="${m}"><g fill="#fff">${rrect(12.4, 5.3, 8.2, 2.6, 1.3)}${rrect(5, 3.5, 8.6, 6.2, 2)}</g><g fill="#000">${rrect(7, 4.9, 1.5, 3.4, 0.75)}${rrect(10, 4.9, 1.5, 3.4, 0.75)}</g></mask>`);
    s += rot(-20, `<g mask="url(#${m})"><rect width="24" height="24" fill="#5B6CE0"/><g transform="translate(0 -1)">${fill(rrect(12.4, 5.3, 8.2, 2.6, 1.3) + rrect(5, 3.5, 8.6, 6.2, 2), "#7C8CF8")}</g></g>` +
      fill(rrect(14.6, 5.8, 4.2, 0.8, 0.4), W(0.5)), 10, 6.6);
    return s;
  },
  // Drawn for the website's feature-card stickers; not in the app yet.
  pencil(d) {
    const body = rect(6.2, 9.6, 10.8, 4.8);
    return rot(-45,
      fill(rrect(2.2, 9.6, 3.4, 4.8, 1.4), "#F48A9A") + fill(rect(4.4, 9.6, 1.2, 4.8), "#F48A9A") +
      fill(rect(4.6, 9.4, 2.2, 5.2), "#C3C8D0") + fill(rect(4.6, 13, 2.2, 1.6), "#A3A9B3") + line("M5.7 9.6V14.4", "#A3A9B3", 0.5) +
      fill(body, "#FFC83D") + inside(body, fill(rect(0, 12.8, 24, 2), "#F2A51F") + fill(rect(0, 11.15, 24, 0.5), "#F7B92E"), d) +
      fill(P("M17 9.6L21.4 12L17 14.4Z"), "#F6D7A7") + inside(P("M17 9.6L21.4 12L17 14.4Z"), fill(rect(0, 12.8, 24, 2), "#E6BF86"), d) +
      fill(P("M19.9 11.2L21.6 12L19.9 12.8Z"), "#46464C") + fill(rrect(7.4, 10.2, 5, 0.7, 0.35), W(0.6)));
  },
  envelope(d) {
    const env = rrect(2.4, 5.4, 19.2, 13.4, 2.4);
    return shaded(env, "#FBF7F0", "#E4DBCB", 1.2, 1.4, d) +
      inside(env, fill(P("M2.4 18.8L10.6 12.2H13.4L21.6 18.8Z"), "#F1E9DB"), d) +
      inside(env, fill(P("M1.6 5.4L12 13.6L22.4 5.4V4H1.6Z"), "#EEE5D5") + line("M2.6 6.2L12 13.4L21.4 6.2", "#D8CCB7", 0.9), d) +
      shaded(circle(12, 13, 2.2), "#EF4E5A", "#C93444", 0.6, 0.6, d) + fill(circle(11.3, 12.3, 0.5), W(0.6));
  },
  bell(d) {
    const b = P("M12 3.6C8.4 3.6 6.2 6.3 6.2 9.8V13.4L4.6 16.2C4.2 16.9 4.7 17.6 5.4 17.6H18.6C19.3 17.6 19.8 16.9 19.4 16.2L17.8 13.4V9.8C17.8 6.3 15.6 3.6 12 3.6Z");
    return fill(circle(12, 3.4, 1.4), "#E59A12") +
      shaded(circle(12, 19, 2.1), "#F0A21E", "#D08310", 0.6, 0.6, d) +
      shaded(b, "#FFC83D", "#F0A21E", 2, 1.4, d) +
      fill(rrect(4.8, 15.6, 14.4, 2, 1), "#F5B22C") + inside(b, fill(rect(0, 15.8, 24, 2), "#E9A01C"), d) +
      line("M8.6 7.4C8.1 8.2 7.9 9.2 7.9 10.4V11.6", W(0.75), 1.3);
  },
  hand(d) {
    // A raised hand in emoji yellow: four upright fingers, orange showing between them, the thumb sweeping out of the palm.
    // The palm crease is drawn thinner (0.6) than the finger edges (0.8) so the two read the same.
    const skin = "#FFD54A", shade = "#F29B3F";
    const fingers = [[3, 5.2, 9.8], [6, 2.6, 11.4], [9, 1.6, 12.4], [12, 2.8, 11.2]];
    let s = "";
    for (const [x, y, h] of fingers.slice(1)) s += fill(rrect(x - 0.8, y + 0.6, 2.6, h, 1.3), shade);
    s += fill(fingers.map(([x, y, h]) => rrect(x, y, 2.6, h, 1.3)).join(""), skin);
    s += fill(P("M3 10H14.6V13C15.2 13 15.6 12.6 15.9 12C16.4 11 17 10 17.8 9.4C18.6 8.8 19.6 9 20.1 9.6C20.5 10.1 20.4 10.8 20 11.3L17.6 14.2C17.1 14.8 16.8 15.6 16.6 16.6C16 19.8 13.4 22 9.8 22C6 22 3 19.4 3 15.6Z"), skin);
    return s + line("M14.8 13.4C11.8 13.6 9.6 15.8 9.4 19.6", shade, 0.6);
  },
  calendar(d) {
    const page = rrect(3, 4.8, 18, 16.4, 3.2);
    let s = shaded(page, "#FFFFFF", "#E3E3EA", 1, 1.2, d) +
      inside(page, fill(rect(0, 0, 24, 9.6), "#F2545B") + fill(rect(0, 8.6, 24, 1), "#D93E47"), d);
    for (const y of [12.6, 15.6, 18.4]) for (const x of [7.2, 10.4, 13.6, 16.8]) {
      if (x === 13.6 && y === 15.6) continue;
      s += fill(rrect(x - 0.9, y - 0.7, 1.8, 1.4, 0.5), "#CFCFD8");
    }
    s += fill(circle(13.6, 15.6, 1.7), "#FF7F3A");
    s += fill(rrect(6.8, 2.6, 1.8, 4.4, 0.9) + rrect(15.4, 2.6, 1.8, 4.4, 0.9), "#7E7E88");
    return s + fill(rrect(5, 6.4, 4, 0.8, 0.4), W(0.55));
  },
  siren(d) {
    const dome = P("M6.6 17V12.2C6.6 9.1 9 6.6 12 6.6C15 6.6 17.4 9.1 17.4 12.2V17Z");
    return line("M12 2.2V3.9M5.3 4.9L6.4 6M18.7 4.9L17.6 6M2.8 11.6H4.4M21.2 11.6H19.6", "#FFC83D", 1.5) +
      shaded(dome, "#F2445A", "#CF2C44", 1.8, 0, d) + fill(rrect(8.8, 9.6, 1.6, 5.6, 0.8), W(0.6)) +
      shaded(rrect(4.6, 16.4, 14.8, 4, 1.4), "#5E5E66", "#46464D", 0, 1.2, d) + fill(rrect(6, 17.2, 4, 0.7, 0.35), W(0.3));
  },
  // One purple sparkle (the site's --purple), shaded on the lower right like the app's sparkles.
  sparkle(d) {
    const s = P(sparkleD(12, 12, 10));
    return shaded(s, "#8F66F2", "#7A4FE0", 1.3, 1.3, d);
  },
  "door-open"(d) {
    const step = rrect(3.8, 19.8, 16.4, 1.8, 0.9), frame = rrect(6, 1.9, 12, 18.4, 1.9), doorway = rrect(7.4, 3.4, 9.2, 16.9, 0.9);
    const leaf = P("M7.4 4.5C7.4 4.15 7.65 3.86 7.99 3.81L12.39 3.13C12.82 3.06 13.2 3.39 13.2 3.82L13.2 21.33C13.2 21.81 12.73 22.15 12.28 22L7.88 20.56C7.59 20.46 7.4 20.2 7.4 19.89Z");
    return shaded(step, "#CFC8BF", "#B5ADA2", 0, 0.8, d) + shaded(frame, "#F2EBE0", "#DDD3C4", 0.8, 0.6, d) +
      fill(doorway, "#FFE09A") + inside(doorway, fill(rect(6, 3, 9.6, 18), "#F5C463"), d) +
      fill(P("M12 3.21C12 3.15 12.05 3.11 12.11 3.11L13.98 3.33C14.33 3.37 14.6 3.67 14.6 4.02L14.6 21.2C14.6 21.54 14.35 21.84 14.01 21.89L12.12 22.18C12.05 22.19 12 22.14 12 22.08Z"), "#8A4E2C") + shaded(leaf, "#C97C45", "#AE6535", 0.8, 0.8, d) +
      fill(P("M8.7 6.33C8.7 6.03 8.93 5.77 9.23 5.73L11.23 5.48C11.58 5.44 11.9 5.72 11.9 6.08L11.9 10.54C11.9 10.89 11.6 11.17 11.24 11.14L9.24 10.95C8.94 10.92 8.7 10.66 8.7 10.35Z") + P("M8.7 14C8.7 13.63 9.03 13.35 9.39 13.41L11.39 13.72C11.68 13.77 11.9 14.02 11.9 14.31L11.9 18.78C11.9 19.19 11.51 19.48 11.12 19.36L9.12 18.73C8.87 18.65 8.7 18.42 8.7 18.16Z"), "#B36A39") +
      fill(circle(12, 12.6, 0.8), "#F5C64E") + fill(circle(11.8, 12.4, 0.35), W(0.6));
  },
  // For the closing section's stickers: getting in, photo updates, messages, a task done.
  key(d) {
    // A gold house key at 45°: a round bow with a hole, a blade with two teeth.
    const bow = circle(7.4, 12, 4.6), blade = P("M11 10.8H20.4C21 10.8 21.4 11.2 21.4 11.8V12.2C21.4 12.8 21 13.2 20.4 13.2H19.2V15.4C19.2 15.8 18.9 16.1 18.5 16.1H17.6C17.2 16.1 16.9 15.8 16.9 15.4V13.2H15.8V14.6C15.8 15 15.5 15.3 15.1 15.3H14.4C14 15.3 13.7 15 13.7 14.6V13.2H11Z");
    return rot(-45,
      shaded(blade, "#F5C44A", "#DDA22A", 0, 1, d) + shaded(bow, "#FFD35C", "#E5A92E", 1.2, 1.2, d) +
      fill(circle(6.4, 12, 1.5), "#fff") + fill(rrect(11.6, 11.2, 6, 0.7, 0.35), W(0.55)) + line("M5 9.2C5.6 8.6 6.4 8.2 7.4 8.2", W(0.7), 0.9), 12, 12);
  },
  camera(d) {
    const body = rrect(2.4, 7, 19.2, 13, 3.2);
    return fill(rrect(8.2, 4.4, 7.6, 4.4, 1.6), "#4A4A52") +
      shaded(body, "#6B6B75", "#55555E", 1.2, 1.2, d) + inside(body, fill(rect(0, 11.6, 24, 3.6), "#4A4A52"), d) +
      shaded(circle(12, 13.4, 4.6), "#EDEDF2", "#C9C9D2", 0.8, 0.8, d) + shaded(circle(12, 13.4, 3.2), "#3D7BE0", "#2A5DB5", 0.8, 0.8, d) +
      fill(circle(11, 12.4, 0.9), W(0.75)) + fill(rrect(16.6, 8.6, 2.6, 1.6, 0.8), "#FFC83D");
  },
  "chat-heart"(d) {
    const bubble = P("M12 3.6C17 3.6 21 6.9 21 11C21 15.1 17 18.4 12 18.4C10.9 18.4 9.9 18.2 8.9 17.9L5 20.2C4.5 20.5 3.9 20 4.1 19.4L5.1 16.2C3.8 14.8 3 13 3 11C3 6.9 7 3.6 12 3.6Z");
    const heart = P("M12 14.6C11.8 14.6 11.6 14.5 11.4 14.4C9.6 13.1 8.2 11.8 8.2 10.2C8.2 9 9.1 8.1 10.2 8.1C11 8.1 11.6 8.5 12 9.1C12.4 8.5 13 8.1 13.8 8.1C14.9 8.1 15.8 9 15.8 10.2C15.8 11.8 14.4 13.1 12.6 14.4C12.4 14.5 12.2 14.6 12 14.6Z");
    return shaded(bubble, "#4FA3FF", "#2F84E6", 1.2, 1.2, d) + shaded(heart, "#FFFFFF", "#E7EEF8", 0.6, 0.6, d) +
      line("M6.6 8.2C7.4 7 8.6 6.2 10 5.8", W(0.5), 1);
  },
  "check-badge"(d) {
    const disc = circle(12, 12, 9.2);
    return shaded(disc, "#43C768", "#2EA954", 1.4, 1.4, d) + line("M7.6 12.4L10.6 15.4L16.6 9", "#fff", 2.4) +
      line("M6.2 8.6C7 7.2 8.3 6.1 9.8 5.5", W(0.45), 1.1);
  },
};

// MARK: Pet heads for the headline: each pet name gets its own head sticker.

const PUPIL = "#1A1416";
/** Upright ears for `dogHead`: [outer, inner], both sides. */
const SHIBA_EARS = ["M6.6 10.4L6.2 5.6C6.15 4.7 6.9 4.3 7.6 4.8L10.6 7.2ZM17.4 10.4L17.8 5.6C17.85 4.7 17.1 4.3 16.4 4.8L13.4 7.2Z",
  "M7 8.9L6.85 6C6.85 5.65 7.15 5.5 7.45 5.7L9.5 7.3ZM17 8.9L17.15 6C17.15 5.65 16.85 5.5 16.55 5.7L14.5 7.3Z"];
/** A Formosan mountain dog's head and ears in one outline, so the ears grow out of it with no join to show. A softened
 * hexagon, snout included: a flat forehead between the ears, each ear's outer edge one straight line from its tip down to
 * the rounded cheek, then straight sides tapering in to a narrower, rounded snout end. (A round dome read as a skull, a
 * V down to a narrow chin as a fox; ears drawn apart and set on the head looked tacked on.)
 * Made from the corners [x, y, corner radius], mirrored: inner ear base (14.4, 7.2, 0.9), ear tip (17.3, 3.6, 1.1),
 * cheek (18, 11.6, 3.6), snout end (14.2, 19.4, 2), all well rounded. Its ears are only the inner patches, drawn over it. */
const FORMOSAN_HEAD = "M10.5 7.2L13.5 7.2Q14.4 7.2 14.96 6.5L16.61 4.46Q17.3 3.6 17.4 4.7L17.69 8.01Q18 11.6 16.42 14.84L15.08 17.6Q14.2 19.4 12.2 19.4L11.8 19.4Q9.8 19.4 8.92 17.6L7.58 14.84Q6 11.6 6.31 8.01L6.6 4.7Q6.7 3.6 7.39 4.46L9.04 6.5Q9.6 7.2 10.5 7.2Z";
const FORMOSAN_EARS = ["", "M7.05 9.4L6.75 5.4C6.7 4.9 7.1 4.7 7.4 5L9.1 7.4C8.4 7.8 7.6 8.5 7.05 9.4ZM16.95 9.4L17.25 5.4C17.3 4.9 16.9 4.7 16.6 5L14.9 7.4C15.6 7.8 16.4 8.5 16.95 9.4Z"];
/** Its lighter snout, which defines it: a bridge narrowing up between the eyes, widening below them to the head's
 * outline (the head clips it), so the snout's lower sides are the hexagon's. */
const FORMOSAN_MUZZLE = "M12 10.4C12.9 10.4 13.4 11.6 13.8 12.8C14.1 13.7 14.9 14.3 15.8 14.9L17 20H7L8.2 14.9C9.1 14.3 9.9 13.7 10.2 12.8C10.6 11.6 11.1 10.4 12 10.4Z";
/** A shiba's head: a rounded diamond, widest at the cheeks. */
const SHIBA_HEAD = "M12 6.4C14.6 6.4 16.6 7.6 17.4 9.6C18.1 11.2 19.3 12.6 19.3 14.2C19.3 16.9 15.9 19.1 12 19.1C8.1 19.1 4.7 16.9 4.7 14.2C4.7 12.6 5.9 11.2 6.6 9.6C7.4 7.6 9.4 6.4 12 6.4Z";

/** The hero dog's head (the same paths as SittingDog), recolored. `upright` swaps the floppy ears for pricked ones (SHIBA_EARS; FORMOSAN_EARS, whose outer part is drawn in `head`) `head` gives it its own head shape, `muzzle` a lighter muzzle, `snoutDrop` moves the nose and mouth down a long snout (the nose a touch smaller, the smile reaching just inside the snout's edges), `squash` shortens a tall head to sit with the rest; `shiba` adds white cheeks and eyebrow spots. Drawn a touch smaller than the hero, with the icons' lower-right shading and a lighter mouth. */
function dogHead(d, p) {
  const head = P(DOG.head);
  // A shiba has no blaze up the forehead: its lower face is white, dipping to the nose so the bridge above it stays fur.
  const white = p.shiba ? P("M3 14C5 12.6 7.4 12.5 9.2 13.2C10.3 13.6 11.2 13.9 12 14.2C12.8 13.9 13.7 13.6 14.8 13.2C16.6 12.5 19 12.6 21 14V21H3Z") : P(DOG.blaze);
  const whiteColor = p.shiba ? "#FFF8F0" : p.blaze ?? "#fff";
  // The lower-right shading every other icon has. Floppy-eared heads shade only the jaw (the whole outline would catch
  // the notches where ears meet cheeks), fading in under the ears; heads of their own are drawn without their ears.
  const edge = (color) => {
    if (!p.head) color = color === EDGE_TINT ? jawFade("70,35,20", 0.16, d) : jawFade("200,130,90", 0.3, d);
    return crescent(p.head ? P(p.head) : P(DOG.jaw), 1.2, 1.3, color, d);
  };
  // A lighter snout, running up between the eyes, gives a dark face some depth.
  const muzzle = p.muzzle ? fill(P(FORMOSAN_MUZZLE), p.muzzle) : "";
  const face = fill(P(DOG.face), p.fur) + (p.blaze
    // A blaze in the fur color: one tint over everything.
    ? fill(white, whiteColor) + muzzle + edge(EDGE_TINT)
    // White is shaded cream, not with the brown tint, which turns it gray.
    : edge(EDGE_TINT) + fill(white, whiteColor) + inside(white, edge(CREAM_TINT), d) + muzzle);
  const eye = (cx) => `<rect x="${cx - 0.6}" y="${11.85 - 0.88}" width="1.2" height="1.76" rx="0.6"/>`;
  // At 1.12 the head is about as wide as the cat's (1.28 read a size up in a row of pets).
  return `<g transform="translate(12 12.6) scale(1.12 ${1.12 * (p.squash ?? 1)}) translate(-12 -12.1)">` +
    (p.upright
      // Pricked ears: the floppy ears are clipped off the head and pointed ones stand up behind it.
      ? (p.upright[0] ? fill(P(p.upright[0]), p.shade) + fill(P(p.upright[1]), p.ear) : "") +
        (p.head ? inside(P(p.head), fill(rect(0, 0, 24, 24), p.fur) + face, d) : inside(head, inside(P(DOG.face), face, d), d)) +
        // Ears drawn in the head's outline get their inner patches on top.
        (p.upright[0] ? "" : fill(P(p.upright[1]), p.ear))
      : fill(head, p.shade) + inside(head, face, d)) +
    `<g transform="translate(0 ${0.4 + (p.snoutDrop ?? 0)})${p.snoutDrop ? " translate(12 14) scale(0.88) translate(-12 -14)" : ""}">${p.snoutDrop ? `<g transform="translate(12 14.9) scale(1) translate(-12 -14.9)">${line(DOG.mouth, p.eye, 0.32)}</g>` : line(DOG.mouth, p.eye, 0.34)}${fill(P(DOG.nose), p.eye)}` +
    (p.blaze ? fill(ellipse(11.6, 13.15, 0.55, 0.2, -8), W(0.45)) : "") + `</g>` + // a glint on the nose when there's no white blaze behind it
    (p.shiba ? fill(ellipse(9.1, 9.85, 0.85, 0.5, -10) + ellipse(14.9, 9.85, 0.85, 0.5, 10), "#FFF8F0") : "") + // and pale eyebrow spots
    fill(eye(9.3) + eye(14.7), p.eye) +
    `</g>`;
}

/** The cat icon, recolored. `iris` colors the pill eyes; `stripe: null` drops the tabby marks. */
function catHead(d, p) {
  // Ears and head are shaded separately: clipped as one shape, the browser cuts their overlap out as a pale band.
  const ears = P("M4.4 12L5 3.6C5.1 2.9 5.8 2.6 6.3 3.1L11.4 9.2ZM19.6 12L19 3.6C18.9 2.9 18.2 2.6 17.7 3.1L12.6 9.2Z"), head = ellipse(12, 14, 8.4, 6.9);
  const st = p.stripe;
  const eyes = fill(dogEye(8.85, 12.75) + dogEye(15.15, 12.75), p.iris ?? EYE);
  return shaded(ears, p.fur, p.shade, 1.4, 1.6, d) + shaded(head, p.fur, p.shade, 1.4, 1.6, d) +
    (p.ear ? fill(P("M6.3 6.4L6.6 4.6L8.6 6.8Z") + P("M17.7 6.4L17.4 4.6L15.4 6.8Z"), p.ear) : "") +
    (st ? line("M12 7.4V9.4", st, 1.1) + line("M9.9 7.8L10.4 9.3", st, 1.1) + line("M14.1 7.8L13.6 9.3", st, 1.1) +
      line("M3.9 13.6H5.4", st, 1) + line("M20.1 13.6H18.6", st, 1) : "") +
    fill(circle(10.4, 16.5, 2.5) + circle(13.6, 16.5, 2.5), p.muzzle) +
    eyes +
    fill(P("M10.9 14.6H13.1C13.5 14.6 13.7 15 13.4 15.3L12.4 16.1C12.2 16.3 11.8 16.3 11.6 16.1L10.6 15.3C10.3 15 10.5 14.6 10.9 14.6Z"), p.nose ?? "#EF7A88");
}

Object.assign(art, {
  "dog-orange": (d) => dogHead(d, { fur: DOG.fur, shade: DOG.furShade, eye: DOG.eyeBrown }),
  "dog-black": (d) => dogHead(d, { fur: "#3E373B", shade: "#292427", blaze: "#3E373B", eye: "#0E0B0C", upright: FORMOSAN_EARS, head: FORMOSAN_HEAD, ear: "#5A3F40", muzzle: "#5A5358", snoutDrop: 1.7, squash: 0.93 }),
  "dog-shiba": (d) => dogHead(d, { fur: "#EDB070", shade: "#D99857", eye: PUPIL, upright: SHIBA_EARS, head: SHIBA_HEAD, ear: "#F8E1D0", shiba: true }),
  "dog-chocolate": (d) => dogHead(d, { fur: "#8A5534", shade: "#6E4027", eye: PUPIL }),
  "cat-black": (d) => catHead(d, { fur: "#3D373B", shade: "#2A2528", stripe: null, ear: null, muzzle: "#4A4347", iris: "#6CC56A", nose: "#141012" }),
});

/** One colored icon as an SVG string, on the app's 24-unit canvas. */
export function colorIcon(name) {
  const draw = art[name];
  if (!draw) return "";
  const defs = [];
  const body = draw(defs);
  return `<svg viewBox="0 0 24 24" aria-hidden="true"><defs>${defs.join("")}</defs>${body}</svg>`;
}

/** Fills every `[data-color-icon]` element with its drawing. */
export function paintColorIcons(root = document) {
  root.querySelectorAll("[data-color-icon]").forEach((el) => {
    if (!el.firstElementChild) el.innerHTML = colorIcon(el.dataset.colorIcon);
  });
}

// MARK: - The sitting dog

const DOG = {
  fur: "#FF7F3A", furShade: "#E8642A", cream: "#FFE4D2", creamShade: "#F0C4AC", eyeBrown: "#603422",
  collar: "#E23A40", buckle: "#FFC436", tongueColor: "#FF707D", tongueShade: "#DE5264",
  head: "M12 18.31C11.52 18.31 11 18.24 10.55 18.13C10.1 18.02 9.67 17.86 9.29 17.65C8.91 17.44 8.55 17.17 8.25 16.88C7.95 16.59 7.67 16.25 7.48 15.93C7.29 15.61 7.3 15.42 7.1 14.97C6.9 14.52 6.49 13.44 6.26 13.24C6.03 13.04 5.97 13.68 5.7 13.76C5.43 13.84 4.97 13.88 4.63 13.71C4.29 13.55 3.9 13.18 3.68 12.77C3.46 12.36 3.31 11.82 3.3 11.26C3.29 10.7 3.4 9.970 3.61 9.41C3.81 8.85 4.16 8.29 4.53 7.91C4.9 7.53 5.35 7.23 5.83 7.12C6.31 7.01 6.98 7.3 7.43 7.24C7.88 7.18 8.11 6.95 8.52 6.76C8.93 6.57 9.31 6.26 9.89 6.11C10.47 5.96 11.3 5.87 12 5.87C12.7 5.87 13.53 5.96 14.11 6.11C14.69 6.26 15.07 6.57 15.48 6.76C15.89 6.95 16.12 7.18 16.57 7.24C17.02 7.3 17.69 7.01 18.17 7.12C18.65 7.23 19.1 7.53 19.47 7.91C19.84 8.29 20.19 8.85 20.39 9.41C20.59 9.97 20.71 10.7 20.7 11.26C20.69 11.82 20.54 12.36 20.32 12.77C20.1 13.18 19.71 13.55 19.37 13.71C19.03 13.88 18.57 13.84 18.3 13.76C18.03 13.68 17.97 13.04 17.74 13.24C17.51 13.44 17.1 14.52 16.9 14.97C16.7 15.42 16.71 15.61 16.52 15.93C16.33 16.25 16.05 16.59 15.75 16.88C15.45 17.17 15.09 17.44 14.71 17.65C14.33 17.86 13.9 18.02 13.45 18.13C13 18.24 12.48 18.31 12 18.31Z",
  face: "M7.14 3V8.93C7.14 9.29 7.31 10.38 7.16 11.1C7.01 11.82 6.5 12.6 6.26 13.24C6.02 13.88 5.8 14.66 5.71 14.94V21H18.29V14.94C18.2 14.66 17.98 13.88 17.74 13.24C17.5 12.6 16.99 11.82 16.84 11.1C16.69 10.38 16.86 9.29 16.86 8.93V3Z",
  blaze: "M12 8.2C11.45 8.2 11.1 9.2 11 10.3C10.9 11.6 10.85 12.4 10.6 12.85C9.6 13.3 8 14.1 7.85 15.6C7.75 16.7 8.2 17.2 8.9 17.6C9.9 18.3 11 18.6 12 18.6C13 18.6 14.1 18.3 15.1 17.6C15.8 17.2 16.25 16.7 16.15 15.6C16 14.1 14.4 13.3 13.4 12.85C13.15 12.4 13.1 11.6 13 10.3C12.9 9.2 12.550 8.2 12 8.2Z",
  tongue: "M10.95 15.3V16.55C10.95 17.25 11.42 17.7 12 17.7C12.58 17.7 13.05 17.25 13.05 16.55V15.3Z",
  belowSmile: "M8.9 14.87C9.59 16.16 11.23 16.46 12 15.39C12.77 16.46 14.41 16.16 15.1 14.87V21H8.9Z",
  nose: "M10.84 12.95H13.16C13.68 12.95 13.93 13.51 13.59 13.86L12.56 14.63C12.26 14.85 11.74 14.85 11.44 14.63L10.41 13.86C10.06 13.51 10.32 12.95 10.84 12.95Z",
  mouth: "M12 14.96V15.6M8.9 14.87C9.59 16.16 11.23 16.460 12 15.39 12.77 16.46 14.41 16.16 15.1 14.87",
  // The cheeks and chin, from under one ear to under the other, closed straight across: the part of the head the shading follows.
  jaw: "M6.26 13.24C6.4 13.53 6.9 14.52 7.1 14.97C7.3 15.42 7.29 15.61 7.48 15.93C7.67 16.25 7.95 16.59 8.25 16.88C8.55 17.17 8.91 17.44 9.29 17.65C9.67 17.86 10.1 18.02 10.55 18.13C11 18.24 11.52 18.31 12 18.31C12.48 18.31 13 18.24 13.45 18.13C13.9 18.02 14.33 17.86 14.71 17.65C15.09 17.44 15.45 17.17 15.75 16.88C16.05 16.59 16.33 16.25 16.52 15.93C16.71 15.61 16.7 15.42 16.9 14.97C17.1 14.52 17.51 13.44 17.74 13.24Z",
  body: "M51.5 45C48.2 52 44.6 60 44.3 69C44.1 75 45.6 81 46 86.5C46.2 88.5 44.9 90.5 44.9 92.8C44.9 95.3 47.2 96.8 50.3 96.8C53 96.8 54.8 95.6 55.4 94.2H64.6C65.2 95.6 67 96.8 69.7 96.8C72.8 96.8 75.1 95.3 75.1 92.8C75.1 90.5 73.8 88.5 74 86.5C74.4 81 75.9 75 75.7 69C75.4 60 71.8 52 68.5 45Z",
  bib: "M52 46C54 58 54.8 66 55 74V86.5C55 89.4 57.2 90.8 60 90.8C62.8 90.8 65 89.4 65 86.5V74C65.2 66 66 58 68 46Z",
  collarPath: "M49.7 47.5C54 50.4 66 50.4 70.3 47.5C71.3 47.7 71.7 50.6 70.8 51.6C66.2 56.4 53.8 56.4 49.2 51.6C48.3 50.6 48.7 47.7 49.7 47.5Z",
  haunches: "M48.5 67C43 67.5 37.5 72.5 36.3 79C35.5 83 37.3 86.3 40.5 88.6L44 91.5V96.5H49ZM71.5 67C77 67.5 82.5 72.5 83.7 79C84.5 83 82.7 86.3 79.5 88.6L76 91.5V96.5H71Z",
  frontToes: "M48.7 95.4V93.6M52 95.4V93.6M68 95.4V93.6M71.3 95.4V93.6",
  backToes: "M38.6 95.5V93.4M41.9 95.5V93.2M81.4 95.5V93.4M78.1 95.5V93.2",
  backPaws: "M36.6 96.8C35 96.8 34.1 95.6 34.3 94C34.7 91.2 37.5 89.4 41 89.4C44.6 89.4 47.6 91.5 47.6 94.6C47.6 96 46.8 96.8 45.4 96.8ZM83.4 96.8C85 96.8 85.9 95.6 85.7 94C85.3 91.2 82.5 89.4 79 89.4C75.4 89.4 72.4 91.5 72.4 94.6C72.4 96 73.2 96.8 74.6 96.8Z",
};

const TAIL_REST = [[78.5, 84], [87.5, 83.5], [93.5, 77], [94, 67.5]];
const TAIL_STEPS = 28;
const GLANCE_LOOP = 22, GLANCE_HOLD = 1.6, GLANCE_TURN = 0.35;
const GLANCES = [
  { start: 3.0, gaze: [-0.45, -0.4], tilt: -6 },
  { start: 7.8, gaze: [0.5, 0.05], tilt: 3 },
  { start: 13.0, gaze: [0.45, -0.4], tilt: 6 },
  { start: 18.2, gaze: [-0.3, 0.35], tilt: -3 },
];
const HAPPY_LENGTH = 1.6, HAPPY_TURN = 0.16;
const TONGUE_OUT = 0.34, TONGUE_IN = 0.2;
const smooth = (k) => k * k * (3 - 2 * k);

function glance(t) {
  const u = t % GLANCE_LOOP;
  for (const g of GLANCES) {
    const x = u - g.start;
    if (x <= 0 || x >= GLANCE_HOLD + 2 * GLANCE_TURN) continue;
    const k = Math.min(1, x / GLANCE_TURN, (GLANCE_HOLD + 2 * GLANCE_TURN - x) / GLANCE_TURN);
    return { look: smooth(k), gaze: g.gaze, tilt: g.tilt };
  }
  return { look: 0, gaze: [0, 0], tilt: 0 };
}

function lick(x, hold) {
  if (x <= 0) return 0;
  if (x < TONGUE_OUT) {
    const p = x / TONGUE_OUT - 1, c = 1.70158;
    return 1 + (c + 1) * p * p * p + c * p * p;
  }
  const back = x - TONGUE_OUT - hold;
  if (back <= 0) return 1;
  if (back >= TONGUE_IN) return 0;
  const p = back / TONGUE_IN;
  return 1 - p * p * p;
}

function happiness(x) {
  if (x <= 0 || x >= HAPPY_LENGTH) return 0;
  return smooth(Math.min(1, x / HAPPY_TURN, (HAPPY_LENGTH - x) / HAPPY_TURN));
}

/**
 * The mascot, sitting, wagging, blinking and glancing about; tap him and he's happy.
 * Pass { asleep: true } for a napping dog: eyes shut, slow breaths, a lazy tail; a tap half-wakes him.
 * `el` gets an inline SVG. Returns { setRunning(bool) } so callers can stop him offscreen.
 */
/** A mask that shows `d`'s lower-right crescent: the shape less itself moved up and left by (dx, dy). `box` is the mask's region. */
const edgeMask = (id, d, dx, dy, box) => {
  const [x, y, w, h] = box.split(" ");
  return `<mask id="${id}" maskUnits="userSpaceOnUse" x="${x}" y="${y}" width="${w}" height="${h}"><path d="${d}" fill="#fff"/><path d="${d}" fill="#000" transform="translate(${-dx} ${-dy})"/></mask>`;
};

export function SittingDog(el, { asleep = false } = {}) {
  const ns = "http://www.w3.org/2000/svg";
  const id = nextId("dog");
  const headT = "translate(60 37) scale(2.35) translate(-12 -12.1)";
  // Three stacked layers, each its own compositor layer: the tail (redrawn every frame), the body (drawn once, never
  // repainted) and the head, which turns by a CSS transform and repaints only when an eye, the tongue or a smile changes.
  // One SVG used to repaint all of him, masks and clips included, on every frame.
  const box = `viewBox="13 16 94 83" aria-hidden="true" style="grid-area: 1 / 1; will-change: transform"`;
  el.style.display = "grid";
  el.innerHTML = `
  <svg ${box} class="dog-svg dog-tail"><g class="tail" stroke="${DOG.furShade}" stroke-linecap="round"></g></svg>
  <svg ${box} class="dog-svg dog-body">
    <defs>
      <clipPath id="${id}bp"><path d="${DOG.backPaws}"/></clipPath>
      <clipPath id="${id}b"><path d="${DOG.body}"/></clipPath>
      ${edgeMask(`${id}bm`, DOG.body, 2.8, 3, "13 16 94 83")}
      ${edgeMask(`${id}km`, DOG.haunches, 2.8, 3, "13 16 94 83")}
    </defs>
    <path d="${DOG.haunches}" fill="${DOG.furShade}"/>
    <path d="${DOG.haunches}" fill="${EDGE_TINT}" mask="url(#${id}km)"/>
    <path d="${DOG.backPaws}" fill="${DOG.cream}"/>
    <g clip-path="url(#${id}bp)"><path d="${DOG.backToes}" stroke="${DOG.creamShade}" stroke-width="0.75" stroke-linecap="round" fill="none"/></g>
    <path d="${DOG.body}" fill="${DOG.fur}"/>
    <g clip-path="url(#${id}b)">
      <path d="${DOG.bib}" fill="#fff"/>
      <path d="${DOG.frontToes}" stroke="${DOG.furShade}" stroke-width="0.75" stroke-linecap="round" fill="none"/>
    </g>
    <path d="${DOG.body}" fill="${EDGE_TINT}" mask="url(#${id}bm)"/>
    <path d="${DOG.collarPath}" fill="${DOG.collar}"/>
    <rect x="57.7" y="51.8" width="4.6" height="3.7" rx="1.3" fill="none" stroke="${DOG.buckle}" stroke-width="1.1"/>
    <path d="M60 52.7V54.6" stroke="${DOG.buckle}" stroke-width="0.8" stroke-linecap="round"/>
  </svg>
  <svg ${box} class="dog-svg dog-head">
    <defs>
      <clipPath id="${id}h"><path d="${DOG.head}"/></clipPath>
      <clipPath id="${id}s"><path d="${DOG.belowSmile}"/></clipPath>
      <clipPath id="${id}z"><path d="${DOG.blaze}"/></clipPath>
      <linearGradient id="${id}je" gradientUnits="userSpaceOnUse" x1="0" y1="13.3" x2="0" y2="15.6"><stop offset="0" stop-color="rgb(70,35,20)" stop-opacity="0"/><stop offset="1" stop-color="rgb(70,35,20)" stop-opacity="0.16"/></linearGradient>
      <linearGradient id="${id}jc" gradientUnits="userSpaceOnUse" x1="0" y1="13.3" x2="0" y2="15.6"><stop offset="0" stop-color="rgb(200,130,90)" stop-opacity="0"/><stop offset="1" stop-color="rgb(200,130,90)" stop-opacity="0.3"/></linearGradient>
      ${edgeMask(`${id}hm`, DOG.jaw, 1.2, 1.3, "0 0 24 24")}
    </defs>
    <g transform="${headT}">
      <path d="${DOG.head}" fill="${DOG.furShade}"/>
      <g clip-path="url(#${id}h)">
        <path d="${DOG.face}" fill="${DOG.fur}"/>
        <path d="${DOG.jaw}" fill="url(#${id}je)" mask="url(#${id}hm)"/>
        <path d="${DOG.blaze}" fill="#fff"/>
        <g clip-path="url(#${id}z)"><path d="${DOG.jaw}" fill="url(#${id}jc)" mask="url(#${id}hm)"/></g>
      </g>
      <g transform="translate(0 0.4)">
        <g clip-path="url(#${id}s)">
          <g class="tongue" visibility="hidden">
            <path d="${DOG.tongue}" fill="${DOG.tongueColor}"/>
            <path d="M12 15.6V16.6" stroke="${DOG.tongueShade}" stroke-width="0.22" stroke-linecap="round"/>
          </g>
        </g>
        <path d="${DOG.mouth}" fill="none" stroke="${DOG.eyeBrown}" stroke-width="0.42" stroke-linecap="round" stroke-linejoin="round"/>
        <path d="${DOG.nose}" fill="${DOG.eyeBrown}"/>
      </g>
      <g class="eyes" fill="${DOG.eyeBrown}"><rect/><rect/></g>
      <g class="happy" fill="none" stroke="${DOG.eyeBrown}" stroke-width="0.48" stroke-linecap="round"><path/><path/></g>
    </g>
  </svg>`;

  const svg = el.querySelector(".dog-head");
  const tail = el.querySelector(".tail");
  const segs = [];
  for (let i = 0; i < TAIL_STEPS; i++) {
    const l = document.createElementNS(ns, "line");
    tail.appendChild(l);
    segs.push(l);
  }
  // The head turns about (60, 52) in the viewBox: 50% across, 43.4% down its box.
  svg.style.transformOrigin = `${((60 - 13) / 94) * 100}% ${((52 - 16) / 83) * 100}%`;
  let headTurn = "";
  const turnHead = (dy, deg) => {
    const t = `translate(0, ${(dy / 83) * 100}%) rotate(${deg}deg)`;
    if (t !== headTurn) svg.style.transform = headTurn = t;
  };
  // Only real changes reach the head's SVG: an unchanged attribute written again can still repaint it.
  const attr = (node, k, v) => { if (node.getAttribute(k) !== String(v)) node.setAttribute(k, v); };
  const tongue = svg.querySelector(".tongue");
  const eyes = [...svg.querySelectorAll(".eyes rect")];
  const arcs = [...svg.querySelectorAll(".happy path")];
  const centers = [[9.3, 11.85], [14.7, 11.85]];
  const reduce = matchMedia("(prefers-reduced-motion: reduce)");

  let running = true, raf = 0, tappedAt = null;
  const start = performance.now();

  function drawTail(t) {
    const phase = asleep ? t * 2 * Math.PI * 0.25 : t * 2 * Math.PI * 2.4 + 0.6 * Math.sin((t * 2 * Math.PI) / 3.1);
    const strength = asleep ? 0.12 : 0.85 + 0.25 * Math.sin((t * 2 * Math.PI) / 4.7);
    const reach = [[1.0, 0], [1.4, 0.6], [1.8, 1.15]];
    const [bx, by] = TAIL_REST[0];
    const c = [TAIL_REST[0]];
    for (let i = 0; i < 3; i++) {
      const a = (-Math.sin(phase - reach[i][1]) * 14 * reach[i][0] * strength * Math.PI) / 180;
      const dx = TAIL_REST[i + 1][0] - bx, dy = TAIL_REST[i + 1][1] - by;
      c.push([bx + dx * Math.cos(a) - dy * Math.sin(a), by + dx * Math.sin(a) + dy * Math.cos(a)]);
    }
    const pt = (s) => {
      const u = 1 - s, w = [u * u * u, 3 * u * u * s, 3 * u * s * s, s * s * s];
      return [w[0] * c[0][0] + w[1] * c[1][0] + w[2] * c[2][0] + w[3] * c[3][0], w[0] * c[0][1] + w[1] * c[1][1] + w[2] * c[2][1] + w[3] * c[3][1]];
    };
    let last = pt(0);
    for (let i = 1; i <= TAIL_STEPS; i++) {
      const s = i / TAIL_STEPS, next = pt(s), mid = s - 0.5 / TAIL_STEPS;
      const l = segs[i - 1];
      l.setAttribute("x1", last[0]); l.setAttribute("y1", last[1]);
      l.setAttribute("x2", next[0]); l.setAttribute("y2", next[1]);
      l.setAttribute("stroke-width", 7.2 * Math.pow(1 - mid, 0.8) + 0.7);
      last = next;
    }
  }

  function frame(now) {
    const still = reduce.matches;
    const t = still ? 0 : (now - start) / 1000;
    const sinceTap = tappedAt == null ? null : still ? HAPPY_LENGTH / 2 : (now - tappedAt) / 1000;
    if (sinceTap != null && sinceTap > HAPPY_LENGTH) tappedAt = null;
    const happy = sinceTap == null ? 0 : happiness(sinceTap);
    const tapLick = sinceTap == null ? 0 : lick(sinceTap, HAPPY_LENGTH - TONGUE_OUT - TONGUE_IN);

    drawTail(t);
    const g = asleep ? { look: 0, gaze: [0, 0], tilt: 0 } : glance(t);
    // Asleep: the head droops a little and rises and falls with each breath.
    const breath = asleep ? Math.sin((t * 2 * Math.PI) / 3.6) : 0;
    if (asleep) turnHead(1.2 + 0.6 * breath * (1 - happy), -4 * (1 - happy));
    else turnHead(0, g.tilt * g.look);

    const lk = asleep ? 0 : Math.max(lick((t % GLANCE_LOOP) - 10.6, 1.5), tapLick);
    if (lk > 0.01) {
      attr(tongue, "visibility", "visible");
      attr(tongue, "transform", `translate(12 15.3) scale(${0.7 + 0.3 * lk} ${lk}) translate(-12 -15.3)`);
    } else attr(tongue, "visibility", "hidden");

    const phase = (t % 3.6) - (3.6 - 0.14);
    const lid = phase > 0 ? Math.max(0.1, Math.abs(phase - 0.07) / 0.07) : 1;
    const open = Math.max(0, 1 - 2 * happy), arch = Math.max(0, 2 * happy - 1);
    centers.forEach(([cx, cy], i) => {
      const ex = cx + g.gaze[0] * g.look, ey = cy + g.gaze[1] * g.look, r = 0.8;
      const eye = eyes[i], arc = arcs[i];
      if (asleep && happy < 0.5) {
        // Shut eyes: a soft downward curve.
        const a = 0.85 * r, top = ey - 0.1 * r, sag = 0.9 * r;
        attr(arc, "d", `M${ex - a} ${top}C${ex - a} ${top + sag} ${ex + a} ${top + sag} ${ex + a} ${top}`);
        attr(eye, "visibility", "hidden"); attr(arc, "visibility", "visible");
      } else if (open > 0) {
        const w = r * 1.5, h = Math.max(r * 0.25, r * 2.2 * lid * open);
        attr(eye, "x", ex - w / 2); attr(eye, "y", ey - h / 2);
        attr(eye, "width", w); attr(eye, "height", h); attr(eye, "rx", Math.min(w, h) / 2);
        attr(eye, "visibility", "visible"); attr(arc, "visibility", "hidden");
      } else {
        const a = 0.8 * r, foot = ey + 0.6 * r, lift = 1.6 * r * arch;
        attr(arc, "d", `M${ex - a} ${foot}C${ex - a} ${foot - lift} ${ex + a} ${foot - lift} ${ex + a} ${foot}`);
        attr(eye, "visibility", "hidden"); attr(arc, "visibility", "visible");
      }
    });
    if (running) raf = requestAnimationFrame(frame);
  }

  el.addEventListener("click", () => {
    tappedAt = performance.now();
    el.classList.remove("petted");
    void el.offsetWidth;
    el.classList.add("petted");
  });

  raf = requestAnimationFrame(frame);
  return {
    setRunning(on) {
      if (on === running) return;
      running = on;
      if (on) raf = requestAnimationFrame(frame);
      else cancelAnimationFrame(raf);
    },
  };
}
