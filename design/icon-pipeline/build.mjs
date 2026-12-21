// Marlow icon pipeline: source ops -> one outlined path -> SVG + SF Symbols template.
import CanvasKitInit from "canvaskit-wasm";
import svgpath from "svgpath";
import { mkdirSync, writeFileSync, rmSync } from "node:fs";
import { icons, fills, solids, pets, W } from "./icons.mjs";

const CK = await CanvasKitInit();
// Skia turns arcs into quads with a fixed error of about 0.25, which at 24 units made small circles (heads,
// pupils, lenses) come out as rounded squares. So the geometry is worked on U times larger and scaled back
// at the end. The pet icons were tuned at U = 1 and stay there.
let U = 1;
const raw = (d) => { const p = CK.Path.MakeFromSVGString(d); if (!p) throw new Error("bad path " + d); return p; };
const P = (d) => raw(U === 1 ? d : svgpath(d).scale(U).toString());
const stroke = (d, w) => strokePath(P(d), w);
const strokePath = (p, w) => p.makeStroked({ width: w * U, cap: CK.StrokeCap.Round, join: CK.StrokeJoin.Round })._makeSimplified();
const fill = (d) => { const p = P(d); p.setFillType(CK.FillType.Winding); return p._makeSimplified(); };
const EMPTY = () => P("M0 0Z");
const op = (a, b, o) => a._makeCombined(b, o) ?? (() => { throw new Error("op failed"); })();

const opPath = (o) => {
  if (o.mode === "stroke") return stroke(o.d, o.w ?? W);
  if (o.mode === "fill") return fill(o.d);
  return strokePath(raw(shapeRegion(o).toSVGString()), W);
};
const shapeRegion = (o) => {
  let u = EMPTY();
  for (const d of o.union) u = op(u, fill(d), CK.PathOp.Union);
  for (const d of o.sub) u = op(u, fill(d), CK.PathOp.Difference);
  return u;
};
const isEmpty = (p) => { const b = p.computeTightBounds(); return b[2] - b[0] < 0.01 * U || b[3] - b[1] < 0.01 * U; };

// Walks every contour of d, calling fn(pos, tan, contour, dist) at `step` spacing.
const contours = (d) => { const it = new CK.ContourMeasureIter(P(d), false, 1); const out = []; let c; while ((c = it.next())) out.push(c); return out; };
const onBody = (d, body) => contours(d).every((c) => {
  for (let t = 0; t <= c.length(); t += 0.25 * U) { const [x, y] = c.getPosTan(t); if (!body.contains(x, y)) return false; }
  return true;
});
// Extensions past each open end that sits on a body's edge (not in its interior).
const RUN = 2.5;
function runOut(o, inner) {
  let ext = EMPTY();
  for (const c of contours(o.d)) {
    if (c.isClosed()) continue;
    for (const [t, sgn] of [[0, -1], [c.length(), 1]]) {
      const [x, y, tx, ty] = c.getPosTan(t);
      if (inner.contains(x + sgn * tx * 1.2 * U, y + sgn * ty * 1.2 * U)) continue;
      ext = op(ext, strokePath(raw(`M${x} ${y}L${x + sgn * tx * RUN * U} ${y + sgn * ty * RUN * U}`), o.w ?? W), CK.PathOp.Union);
    }
  }
  return ext;
}

// Solid variant, made from the line drawing: every closed shape that isn't inside another
// closed shape is a body and gets filled; strokes and dots inside a body are cut out of it
// at their own width; everything outside the bodies stays as drawn.
export function solid(allOps) {
  const ops = allOps.filter((o) => !o.keep), kept = allOps.filter((o) => o.keep);
  const region = (o) => o.mode === "shape" ? shapeRegion(o) : fill(o.d);
  const closed = ops.map((o) => o.op === "add" && (o.mode === "shape" || /z\s*$/i.test(o.d.trim())));
  const regions = ops.map((o, i) => (closed[i] ? region(o) : null));
  const isBody = ops.map((o, i) => closed[i] && !regions.some((r, j) => j !== i && r && isEmpty(op(regions[i], r, CK.PathOp.Difference))));
  let filled = EMPTY(), inner = EMPTY();
  ops.forEach((o, i) => {
    if (!isBody[i]) return;
    const solidBody = o.mode === "fill" ? regions[i] : op(regions[i], opPath(o), CK.PathOp.Union);
    filled = op(filled, solidBody, CK.PathOp.Union);
    inner = op(inner, o.mode === "fill" ? regions[i] : op(regions[i], opPath(o), CK.PathOp.Difference), CK.PathOp.Union);
  });
  let acc = EMPTY(), cuts = EMPTY();
  ops.forEach((o, i) => {
    if (isBody[i]) { acc = op(acc, o.mode === "fill" ? regions[i] : op(regions[i], opPath(o), CK.PathOp.Union), CK.PathOp.Union); return; }
    const p = opPath(o);
    if (o.op === "sub") { acc = op(acc, p, CK.PathOp.Difference); return; }
    // A stroke lying wholly on a body is a detail: its open ends that reach the body's edge
    // run on through it, so the cut breaks the outline instead of stopping short of it.
    if (o.mode === "stroke" && onBody(o.d, filled)) {
      cuts = op(cuts, op(op(p, runOut(o, inner), CK.PathOp.Union), filled, CK.PathOp.Intersect), CK.PathOp.Union);
      return;
    }
    acc = op(acc, op(p, filled, CK.PathOp.Difference), CK.PathOp.Union);
    cuts = op(cuts, op(p, inner, CK.PathOp.Intersect), CK.PathOp.Union);
  });
  acc = op(acc, cuts, CK.PathOp.Difference);
  for (const o of kept) acc = op(acc, opPath(o), o.op === "sub" ? CK.PathOp.Difference : CK.PathOp.Union);
  acc = acc._makeSimplified();
  return orient(normalize(acc.toSVGString(), 1 / U));
}

export function outline(ops) {
  let acc = EMPTY();
  for (const o of ops) {
    let p;
    if (o.mode === "stroke") p = stroke(o.d, o.w ?? W);
    else if (o.mode === "fill") p = fill(o.d);
    else { // shape: unite fills, subtract, stroke the outline
      let u = EMPTY();
      for (const d of o.union) u = op(u, fill(d), CK.PathOp.Union);
      for (const d of o.sub) u = op(u, fill(d), CK.PathOp.Difference);
      p = strokePath(raw(u.toSVGString()), W);
    }
    acc = op(acc, p, o.op === "sub" ? CK.PathOp.Difference : CK.PathOp.Union);
  }
  acc = acc._makeSimplified();
  return orient(normalize(acc.toSVGString(), 1 / U));
}

// Re-orient non-overlapping contours so nonzero fill matches even-odd: depth even -> clockwise.
function orient(d) {
  const contours = [];
  for (const seg of svgpath(d).segments) {
    if (seg[0] === "M") contours.push({ start: [seg[1], seg[2]], segs: [] });
    else if (seg[0] !== "Z") contours.at(-1).segs.push(seg);
  }
  const pts = (c) => [c.start, ...c.segs.flatMap((g) => { const a = g.slice(1); const r = []; for (let i = 0; i < a.length; i += 2) r.push([a[i], a[i + 1]]); return r; })];
  const toD = (c) => `M${c.start[0]} ${c.start[1]}` + c.segs.map((g) => g.join(" ")).join("") + "Z";
  const area = (c) => { const p = pts(c); let a = 0; for (let i = 0; i < p.length; i++) { const [x1, y1] = p[i], [x2, y2] = p[(i + 1) % p.length]; a += x1 * y2 - x2 * y1; } return a; };
  const paths = contours.map((c) => { const p = raw(toD(c)); p.setFillType(CK.FillType.EvenOdd); return p; });
  const out = contours.map((c, i) => {
    const depth = paths.filter((p, j) => j !== i && p.contains(c.start[0], c.start[1])).length;
    const cw = area(c) > 0; // y down: positive shoelace = clockwise on screen
    if (cw === (depth % 2 === 0)) return toD(c);
    // reverse
    let cur = c.start; const ends = [c.start];
    for (const g of c.segs) { cur = [g.at(-2), g.at(-1)]; ends.push(cur); }
    const last = ends.at(-1);
    const segs = [];
    if (last[0] !== c.start[0] || last[1] !== c.start[1]) segs.push(["L", c.start[0], c.start[1]]);
    for (let k = c.segs.length - 1; k >= 0; k--) {
      const g = c.segs[k], to = ends[k];
      if (g[0] === "C") segs.push(["C", g[3], g[4], g[1], g[2], to[0], to[1]]);
      else segs.push(["L", to[0], to[1]]);
    }
    return toD({ start: last, segs });
  });
  return out.join("");
}

// absolute cubic-only path, transformed and rounded
export function normalize(d, sx = 1, tx = 0, ty = 0, digits = 3) {
  const out = svgpath(d).abs().unshort().iterate((seg, i, x, y) => {
    if (seg[0] === "H") return [["L", seg[1], y]];
    if (seg[0] === "V") return [["L", x, seg[1]]];
    if (seg[0] === "Q") {
      const [, x1, y1, x2, y2] = seg;
      return [["C", x + (2 / 3) * (x1 - x), y + (2 / 3) * (y1 - y), x2 + (2 / 3) * (x1 - x2), y2 + (2 / 3) * (y1 - y2), x2, y2]];
    }
  }).scale(sx).translate(tx, ty).round(digits).toString();
  return out;
}

// SF Symbols template (v3: Ultralight/Regular/Black small, same outline in each).
// K: template units per canvas unit at the Small scale; CAP_MID: centre of the cap height.
const K = 4.24, CAP_MID = -35.23, COLS = { Ultralight: 500, Regular: 1400, Black: 2300 };
function template(d) {
  const local = normalize(d, K, 0, CAP_MID - 12 * K);
  const guide = (id, x1, x2, y) => `  <line id="${id}" style="fill:none;stroke:#27AAE1;opacity:1;stroke-width:0.5;" x1="${x1}" x2="${x2}" y1="${y}" y2="${y}"/>`;
  const margin = (id, x) => `  <line id="${id}" style="fill:none;stroke:#00AEEF;stroke-width:0.5;opacity:1.0;" x1="${x}" x2="${x}" y1="600.785" y2="720.121"/>`;
  const width = +(24 * K).toFixed(3);
  return `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">
<svg version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="3300" height="2200">
 <!--glyph: "", point size: 100.0, template writer version: "Marlow icon pipeline"-->
 <g id="Notes">
  <rect height="2200" id="artboard" style="fill:white;opacity:1" width="3300" x="0" y="0"/>
  <text id="template-version" style="stroke:none;fill:black;font-family:sans-serif;font-size:13;" transform="matrix(1 0 0 1 3036 1933)">Template v.3.0</text>
 </g>
 <g id="Guides">
${guide("Baseline-S", 263, 3036, 696)}
${guide("Capline-S", 263, 3036, 625.541)}
${guide("Baseline-M", 263, 3036, 1126)}
${guide("Capline-M", 263, 3036, 1055.54)}
${guide("Baseline-L", 263, 3036, 1556)}
${guide("Capline-L", 263, 3036, 1485.54)}
${Object.entries(COLS).map(([w, x]) => margin(`left-margin-${w}-S`, x) + "\n" + margin(`right-margin-${w}-S`, +(x + width).toFixed(3))).join("\n")}
 </g>
 <g id="Symbols">
${Object.entries(COLS).map(([w, x]) => `  <g id="${w}-S" transform="matrix(1 0 0 1 ${x} 696)">\n   <path d="${local}"/>\n  </g>`).join("\n")}
 </g>
</svg>
`;
}

// `node build.mjs <svgDir> [assetDir] [--solid]`: --solid ships the filled set under the same names.
const args = process.argv.slice(2);
const SOLID = args.includes("--solid");
const [svgDir, assetDir] = args.filter((a) => !a.startsWith("--"));
// Every icon keeps its line drawing as "<name>-line" in the solid build: unselected tabs use it, and so
// does anything on Liquid Glass (glass buttons, toolbars, menus), which reads better with outlines.
const all = { ...icons, ...fills };
if (SOLID) for (const n of Object.keys(icons)) all[`${n}-line`] = icons[n];
mkdirSync(svgDir, { recursive: true });
if (assetDir) {
  rmSync(assetDir, { recursive: true, force: true });
  mkdirSync(assetDir, { recursive: true });
  writeFileSync(`${assetDir}/Contents.json`, JSON.stringify({ info: { author: "xcode", version: 1 } }, null, 2) + "\n");
}
for (const [name, ops] of Object.entries(all)) {
  const base = name.endsWith("-fill") ? name.slice(0, -5) : name;
  U = pets.has(base.replace(/-line$/, "")) && name !== "paw-line" ? 1 : 16; // the paw's line toes are small rings, squarish at 1
  const d = !SOLID || name.endsWith("-line") ? outline(ops)
    : base in solids ? (solids[base] ? solid(solids[base]) : outline(icons[base]))
    : fills[`${base}-fill`] ? outline(fills[`${base}-fill`])
    : solid(icons[base]);
  writeFileSync(`${svgDir}/${name}.svg`, `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="currentColor" d="${d}"/></svg>\n`);
  if (assetDir) {
    const dir = `${assetDir}/${name}.symbolset`;
    mkdirSync(dir);
    writeFileSync(`${dir}/${name}.svg`, template(d));
    writeFileSync(`${dir}/Contents.json`, JSON.stringify({ info: { author: "xcode", version: 1 }, symbols: [{ filename: `${name}.svg`, idiom: "universal" }] }, null, 2) + "\n");
  }
}
console.log(Object.keys(all).length, "icons");
