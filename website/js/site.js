import { SittingDog, colorIcon, paintColorIcons } from "./art.js";

const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const reduceMotion = matchMedia("(prefers-reduced-motion: reduce)");
const ICONS = new URL("../assets/icons/", import.meta.url).href;
const src = (name) => `url(${ICONS}${name}.svg)`;
const icon = (name) => `<i class="i" style="--src:${src(name)}"></i>`;

function paintIcons(root = document) {
  $$("[data-i]", root).forEach((el) => {
    el.style.setProperty("--src", src(el.dataset.i));
    el.removeAttribute("data-i");
  });
}

/** Runs `onChange(visible)` as an element enters and leaves the viewport. */
function whenVisible(el, onChange, margin = "0px") {
  new IntersectionObserver(([e]) => onChange(e.isIntersecting), { rootMargin: margin }).observe(el);
}

// MARK: Nav

const nav = $("#nav");
const onScroll = () => nav.classList.toggle("scrolled", scrollY > 8);
addEventListener("scroll", onScroll, { passive: true });
onScroll();

// MARK: Safari chrome colors: the fixed edge strips, <html>/<body> and theme-color, from one sampled palette.
//
// The palette is the page color visible at the middle of each strip (sampled at the corners and
// the center, majority wins, so a stray card or sticker never paints the chrome). It is calculated
// once per update and the same two values are applied to the variables behind the strips, the
// document backgrounds and the theme-color meta, in sync. Sampling composites the backgrounds
// (gradients evaluated at the sample point) over the page's static base color, never over the
// current body color, so re-sampling cannot drift. <html>/<body> inline styles and the meta are
// saved on entry and restored on pagehide (bfcache-safe: pageshow starts it again).
{
  const rootEl = document.documentElement;
  const meta = document.querySelector('meta[name="theme-color"]');
  // Only a top strip: a fixed element on the bottom edge makes Safari paint a solid band behind
  // its floating toolbar. Without one the page shows through the toolbar glass; the bottom color
  // still goes to <body> for the overscroll area.
  const edgeTopEl = $(".edge-top");
  if (edgeTopEl) {
    const saved = {
      topVar: rootEl.style.getPropertyValue("--edge-top-background"),
      bottomVar: rootEl.style.getPropertyValue("--edge-bottom-background"),
      htmlBackground: rootEl.style.background,
      bodyBackground: document.body.style.background,
      meta: meta?.getAttribute("content") ?? null,
    };
    const baseColor = getComputedStyle(rootEl).getPropertyValue("--edge-bottom-background").trim() || "#ffffff";
    let colorCtx = null;
    try { colorCtx = document.createElement("canvas").getContext("2d"); } catch { colorCtx = null; }

    const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));

    function parseColor(value) {
      if (!value) return null;
      const v = String(value).trim().toLowerCase();
      if (v === "transparent") return [0, 0, 0, 0];
      if (v.startsWith("#")) {
        let h = v.slice(1);
        if (h.length === 3 || h.length === 4) h = [...h].map((c) => c + c).join("");
        if (h.length === 6 || h.length === 8) {
          const n = parseInt(h, 16);
          return h.length === 6
            ? [(n >> 16) & 255, (n >> 8) & 255, n & 255, 1]
            : [(n >> 24) & 255, (n >> 16) & 255, (n >> 8) & 255, (n & 255) / 255];
        }
        return null;
      }
      const m = v.match(/^rgba?\(([^)]+)\)$/);
      if (m) {
        const parts = m[1].split(/[\s,/]+/).filter(Boolean).map((t) => t.endsWith("%") ? parseFloat(t) : Number(t));
        const pct = m[1].split(/[\s,/]+/).filter(Boolean).map((t) => t.endsWith("%"));
        if (parts.length >= 3) {
          const chan = (i) => clamp(Math.round(pct[i] ? (parts[i] / 100) * 255 : parts[i]), 0, 255);
          return [chan(0), chan(1), chan(2), parts.length > 3 ? clamp(pct[3] ? parts[3] / 100 : parts[3], 0, 1) : 1];
        }
        return null;
      }
      if (colorCtx) {
        const before = colorCtx.fillStyle;
        colorCtx.fillStyle = v;
        const normalized = colorCtx.fillStyle;
        colorCtx.fillStyle = before;
        if (normalized && normalized !== v && normalized !== before) return parseColor(normalized);
      }
      return null;
    }

    function formatColor([r, g, b, a]) {
      const chan = (v) => clamp(Math.round(v), 0, 255).toString(16).padStart(2, "0");
      const alpha = clamp(a, 0, 1);
      return alpha >= 0.999 ? `#${chan(r)}${chan(g)}${chan(b)}` : `rgba(${Math.round(r)}, ${Math.round(g)}, ${Math.round(b)}, ${Math.round(alpha * 1000) / 1000})`;
    }

    // `top` painted over `bottom`, both [r, g, b, a].
    function over(top, bottom) {
      const a = top[3] + bottom[3] * (1 - top[3]);
      if (a <= 0) return [0, 0, 0, 0];
      return [0, 1, 2].map((i) => (top[i] * top[3] + bottom[i] * bottom[3] * (1 - top[3])) / a).concat(a);
    }

    function splitTopLevel(value) {
      const parts = [];
      let depth = 0, start = 0;
      for (let i = 0; i < value.length; i++) {
        if (value[i] === "(") depth++;
        else if (value[i] === ")") depth--;
        else if (value[i] === "," && depth === 0) { parts.push(value.slice(start, i)); start = i + 1; }
      }
      parts.push(value.slice(start));
      return parts;
    }

    function gradientColorAt(layer, rect, x, y) {
      const m = layer.match(/^linear-gradient\((.*)\)$/s);
      if (!m) return null;
      const parts = splitTopLevel(m[1]).map((p) => p.trim()).filter(Boolean);
      const byWords = { "to top": 0, "to right": 90, "to bottom": 180, "to left": 270, "to top right": 45, "to bottom right": 135, "to bottom left": 225, "to top left": 315 };
      let angle = 180, stopsAt = 0;
      const first = parts[0]?.toLowerCase();
      if (first in byWords) { angle = byWords[first]; stopsAt = 1; }
      else if (/^-?[\d.]+deg$/.test(first)) { angle = parseFloat(first); stopsAt = 1; }
      const rad = (angle * Math.PI) / 180, dx = Math.sin(rad), dy = -Math.cos(rad);
      const length = Math.abs(rect.width * dx) + Math.abs(rect.height * dy);
      if (!length) return null;
      const t = clamp(0.5 + (((x - (rect.left + rect.width / 2)) * dx) + ((y - (rect.top + rect.height / 2)) * dy)) / length, 0, 1);
      const stops = [];
      for (const part of parts.slice(stopsAt)) {
        const sm = part.match(/^(rgba?\([^)]+\)|#[0-9a-f]+|[a-z]+)(.*)$/is);
        if (!sm) continue;
        const color = parseColor(sm[1]);
        if (!color) continue;
        const posToken = sm[2].trim().split(/\s+/)[0];
        let pos;
        if (posToken?.endsWith("%")) pos = parseFloat(posToken) / 100;
        else if (posToken?.endsWith("px")) pos = parseFloat(posToken) / length;
        else if (posToken && !Number.isNaN(Number(posToken))) pos = Number(posToken) / length;
        stops.push({ color, pos });
      }
      if (!stops.length) return null;
      if (stops[0].pos === undefined) stops[0].pos = 0;
      if (stops.at(-1).pos === undefined) stops.at(-1).pos = 1;
      for (let i = 1; i < stops.length - 1; i++) {
        if (stops[i].pos === undefined) {
          let j = i + 1;
          while (stops[j].pos === undefined) j++;
          for (let k = i; k < j; k++) stops[k].pos = stops[i - 1].pos + ((stops[j].pos - stops[i - 1].pos) * (k - i + 1)) / (j - i + 1);
          i = j - 1;
        }
      }
      for (let i = 1; i < stops.length; i++) stops[i].pos = Math.max(stops[i].pos, stops[i - 1].pos);
      if (t <= stops[0].pos) return stops[0].color;
      if (t >= stops.at(-1).pos) return stops.at(-1).color;
      for (let i = 1; i < stops.length; i++) {
        if (t <= stops[i].pos) {
          const a = stops[i - 1], b = stops[i], span = b.pos - a.pos, f = span ? (t - a.pos) / span : 0;
          return a.color.map((v, c) => v + (b.color[c] - v) * f);
        }
      }
      return stops.at(-1).color;
    }

    function effectiveColorAt(x, y) {
      const base = parseColor(baseColor) || [255, 255, 255, 1];
      if (typeof document.elementsFromPoint !== "function") return base;
      let stack;
      try { stack = document.elementsFromPoint(x, y); } catch { return base; }
      let acc = base;
      // Paint order is the reverse of the hit-test order; <html>/<body> are the static
      // canvas under everything, so they are skipped in favor of `base` above.
      for (const el of [...stack].reverse()) {
        if (!el || el === rootEl || el === document.body) continue;
        if (el.closest?.(".edge-top, .nav")) continue;
        const rect = el.getBoundingClientRect?.();
        if (!rect || !rect.width || !rect.height) continue;
        const style = getComputedStyle(el);
        if (style.visibility === "hidden") continue;
        const opacityValue = Number(style.opacity);
        const opacity = clamp(Number.isNaN(opacityValue) ? 1 : opacityValue, 0, 1);
        const paint = (color) => { if (color) acc = over([color[0], color[1], color[2], color[3] * opacity], acc); };
        paint(parseColor(style.backgroundColor));
        if (style.backgroundImage && style.backgroundImage !== "none") {
          // Declared layers paint first-on-top, so the last declared goes down first.
          for (const layer of splitTopLevel(style.backgroundImage).reverse()) {
            paint(gradientColorAt(layer.trim(), rect, x, y));
          }
        }
      }
      return acc;
    }

    function sampleEdge(y, width) {
      const xs = [...new Set([6, Math.floor(width / 2), Math.max(0, width - 7)])];
      const counts = new Map();
      for (const x of xs) {
        const color = formatColor(effectiveColorAt(clamp(x, 0, Math.max(0, width - 1)), y));
        counts.set(color, (counts.get(color) || 0) + 1);
      }
      let best = null, bestCount = 0;
      for (const [color, count] of counts) if (count > bestCount) { best = color; bestCount = count; }
      return best;
    }

    // One palette for every target, calculated once per update.
    function currentPalette() {
      // Sample through the middle of each strip itself, wherever the layout viewport puts it
      // (Safari's toolbar growing and shrinking moves the visual viewport, not the strips).
      const topRect = edgeTopEl.getBoundingClientRect();
      const width = topRect.width || innerWidth;
      const topY = clamp(topRect.top + (topRect.height || 12) / 2, 0, Math.max(0, innerHeight - 1));
      const bottomY = Math.max(0, innerHeight - 6);
      return { top: sampleEdge(topY, width), bottom: sampleEdge(bottomY, width) };
    }

    const plainTop = formatColor(parseColor(baseColor) || [255, 255, 255, 1]);
    let active = false, frame = 0, lastPalette = null;
    function applyPalette(palette) {
      if (!palette.top || !palette.bottom) return;
      if (lastPalette?.top === palette.top && lastPalette?.bottom === palette.bottom) return;
      lastPalette = palette;
      rootEl.style.setProperty("--edge-top-background", palette.top);
      rootEl.style.setProperty("--edge-bottom-background", palette.bottom);
      rootEl.style.background = palette.top;
      document.body.style.background = palette.bottom;
      meta?.setAttribute("content", palette.top);
      // Past the hero's wash the top edge is plain page white: drop the strip so Safari stops
      // painting a solid band behind the status bar and the page scrolls through under it.
      edgeTopEl.hidden = palette.top === plainTop;
    }
    function update() { applyPalette(currentPalette()); }
    function updateSoon() {
      if (!active || frame) return;
      update();
      const runFrame = globalThis.requestAnimationFrame?.bind(globalThis);
      frame = runFrame ? runFrame(() => { frame = 0; if (active) update(); }) : 0;
      if (!runFrame) update();
    }

    function addListeners() {
      addEventListener("scroll", updateSoon, { passive: true });
      addEventListener("resize", updateSoon, { passive: true });
      addEventListener("orientationchange", updateSoon, { passive: true });
      addEventListener("load", updateSoon);
      visualViewport?.addEventListener("resize", updateSoon);
      visualViewport?.addEventListener("scroll", updateSoon);
    }
    function removeListeners() {
      removeEventListener("scroll", updateSoon);
      removeEventListener("resize", updateSoon);
      removeEventListener("orientationchange", updateSoon);
      removeEventListener("load", updateSoon);
      visualViewport?.removeEventListener("resize", updateSoon);
      visualViewport?.removeEventListener("scroll", updateSoon);
    }

    function restoreVar(name, value) {
      if (value) rootEl.style.setProperty(name, value);
      else rootEl.style.removeProperty(name);
    }
    function start() {
      if (active) { updateSoon(); return; }
      active = true;
      addListeners();
      updateSoon();
      document.fonts?.ready?.then(() => updateSoon());
    }
    function stop() {
      active = false;
      edgeTopEl.hidden = false;
      removeListeners();
      if (frame) { cancelAnimationFrame(frame); frame = 0; }
      lastPalette = null;
      restoreVar("--edge-top-background", saved.topVar);
      restoreVar("--edge-bottom-background", saved.bottomVar);
      rootEl.style.background = saved.htmlBackground;
      document.body.style.background = saved.bodyBackground;
      if (meta) {
        if (saved.meta === null) meta.removeAttribute("content");
        else meta.setAttribute("content", saved.meta);
      }
    }

    // pageshow/pagehide stay registered across a bfcache cycle: pagehide tears the dynamic
    // listeners and shared document styles down, pageshow (a restored page) starts them again.
    addEventListener("pageshow", start);
    addEventListener("pagehide", stop);
    start();
  }
}

// Pet names cycle in the headline, popping in (scale with opacity), never a plain fade.
// Each name has its own pet head sticker beside it, popping in with the name.
const names = [["Max", "dog-orange", -8], ["Milo", "cat", 7], ["Felix", "dog-shiba", -6], ["Pepper", "rabbit", 8],
  ["Luna", "dog-black", -7], ["Juniper", "dog-chocolate", 6], ["Kiki", "cat-black", -8]];
const petName = $("#pet-name"), petSticker = $("#pet-sticker");
let nameIndex = 0;
const showName = (pop) => {
  const [name, head, tilt] = names[nameIndex];
  petName.textContent = name;
  petSticker.innerHTML = stickerSvg(head, 64);
  petSticker.style.setProperty("--r", `${tilt}deg`);
  if (!pop) return;
  for (const el of [petName, petSticker]) { el.classList.remove("pop"); void el.offsetWidth; el.classList.add("pop"); }
};
setInterval(() => {
  if (document.hidden || reduceMotion.matches) return;
  nameIndex = (nameIndex + 1) % names.length;
  showName(true);
}, 2600);

// MARK: Pet marquee

const pets = [["dog", "Dogs"], ["cat", "Cats"], ["rabbit", "Rabbits"], ["bird", "Birds"], ["fish", "Fish"], ["tortoise", "Tortoises"],
  ["bowl", "Meals"], ["walk", "Walks"], ["pill", "Medication"], ["litter", "Litter"], ["comb", "Grooming"], ["ball", "Play"], ["drop", "Water"], ["bone", "Treats"]];
const chip = ([name, label]) => name === "dog"
  ? `<span class="chip"><span class="bubble"><img class="dog-head" src="assets/dog-head.svg" alt=""></span>${label}</span>`
  : `<span class="chip"><span class="bubble"><span data-color-icon="${name}"></span></span>${label}</span>`;
$("#marquee").innerHTML = (pets.map(chip).join("")).repeat(2);
$$("#marquee .bubble .i").forEach((i) => { i.style.width = i.style.height = "24px"; });

// MARK: Stickers around the hero phone: the color icons with a 6px white die-cut edge.
// side: -1 left, 1 right. t: 0 hugs the phone, 1 is the far edge of the gutter. y: fraction of the phone's height.
// s: size in px, r: tilt in degrees. m: also shown on phones, where there's only room for six.

const stickers = [
  ["bowl", -1, 0.2, 0.03, 96, -12, 1], ["heart", -1, 0.9, 0.16, 64, 10], ["tortoise", -1, 0.45, 0.33, 80, 8, 1],
  ["walk", -1, 1, 0.49, 88, -6], ["carrot", -1, 0.25, 0.64, 64, 14], ["pill", -1, 0.8, 0.8, 76, -10, 1],
  ["bone", 1, 0.25, 0.05, 76, 12, 1], ["ball", 1, 0.95, 0.19, 92, -8], ["star", 1, 0.4, 0.37, 62, -14],
  ["fish", 1, 1, 0.5, 86, 6, 1], ["drop", 1, 0.3, 0.72, 68, 10, 1], ["comb", 1, 0.85, 0.84, 74, -12],
];
/** A color icon as a sticker: a 6px white die-cut edge (at `size` px) around the drawing. */
let stickerId = 0;
function stickerSvg(name, size) {
  const id = `st${++stickerId}`, edge = (6 * 24) / size; // 6px in the icon's 24-unit space
  return colorIcon(name)
    .replace("<defs>", `<defs><filter id="${id}" x="-50%" y="-50%" width="200%" height="200%"><feMorphology in="SourceAlpha" operator="dilate" radius="${edge}"/><feGaussianBlur stdDeviation="${edge * 0.6}"/><feComponentTransfer result="d"><feFuncA type="linear" slope="24" intercept="-7"/></feComponentTransfer><feFlood flood-color="#fff"/><feComposite in2="d" operator="in" result="edge"/><feMerge><feMergeNode in="edge"/><feMergeNode in="SourceGraphic"/></feMerge></filter>`)
    .replace("</defs>", `</defs><g filter="url(#${id})">`)
    .replace(/<\/svg>$/, "</g></svg>");
}

showName(false);

$("#stickers").innerHTML = stickers.map(([name, side, t, y, size, r, m]) =>
  `<span class="sticker${m ? " m" : ""}" style="--side:${side};--t:${t};--y:${y};--s:${size}px;--r:${r}deg">${stickerSvg(name, size)}</span>`).join("");

// Feature cards: one sticker stuck over each card's top right corner, tilted by `data-tilt`.
$$("[data-sticker]").forEach((el) => {
  el.innerHTML = stickerSvg(el.dataset.sticker, 72);
  el.style.setProperty("--r", `${el.dataset.tilt || 0}deg`);
});

// MARK: Hero: the Activity screen in code. Complete ticks a task off; it plays itself until someone taps.

{
  const app = $("#app"), screen = app.parentElement, grid = $("#app-grid");
  new ResizeObserver(() => app.style.setProperty("--k", screen.clientWidth / 402)).observe(screen);

  const tasks = [["tree", "Morning potty", "8:00 AM"], ["bowl", "Breakfast", "8:15 AM"], ["walk", "Walk", "12:00 PM"], ["ball", "Park & social time", "3:30 PM"],
    ["tree", "Afternoon potty", "5:00 PM"], ["bone", "Treats", "6:00 PM"], ["drop", "Last water", "7:45 PM"], ["tree", "Bedtime potty", "8:00 PM"]];
  grid.innerHTML = tasks.map(([ic, title, time]) => `
    <div class="app-card" data-time="${time}">
      <div class="app-card-top"><span class="app-tile"><span data-color-icon="${ic}"></span></span><i class="i app-info" style="--src:${src("info")}"></i></div>
      <div class="app-title">${title}</div><div class="app-sub">${time}</div>
      <button class="app-btn" tabindex="-1"><span class="lbl todo-lbl">Complete</span><span class="lbl done-lbl">${icon("check-circle")}Completed</span></button>
    </div>`).join("");
  paintColorIcons(grid);
  const cards = [...grid.children];

  const toggle = (card, done = !card.classList.contains("done")) => {
    card.classList.toggle("done", done);
    card.querySelector(".app-sub").textContent = done ? "Done at 9:41 AM" : card.dataset.time;
    card.classList.remove("pop"); void card.offsetWidth; card.classList.add("pop");
  };

  let auto = 0, step = 0, touched = false;
  grid.addEventListener("click", (e) => {
    const btn = e.target.closest(".app-btn");
    if (!btn) return;
    touched = true; clearInterval(auto);
    toggle(btn.closest(".app-card"));
  });
  // On its own: Morning potty, then Breakfast, then Walk get done; a pause; then the day resets.
  const tick = () => {
    if (step < 3) toggle(cards[step], true);
    else if (step === 5) cards.slice(0, 3).forEach((c) => toggle(c, false));
    step = (step + 1) % 7;
  };
  whenVisible(app, (on) => {
    clearInterval(auto);
    if (on && !touched && !reduceMotion.matches) auto = setInterval(tick, 1300);
  });
}

// MARK: Step 1: species picker. Selected shows instantly.

const avatarIcon = { dog: "dog-fill", cat: "cat-fill" };
$("#species").addEventListener("click", (e) => {
  const b = e.target.closest("button");
  if (!b) return;
  $$("#species button").forEach((x) => x.classList.toggle("on", x === b));
  const name = avatarIcon[b.dataset.pet] || b.dataset.pet;
  $(".avatar .i")?.style.setProperty("--src", src(name));
});

// MARK: Step 3: an update arrives at the top of the Updates sheet while it's on screen, then the sheet resets.

{
  const feed = $("#feed"), bar = feed.querySelector(".up-bar");
  const incoming = `<span class="up-icon"><span data-color-icon="drop"></span></span><div class="up-main"><span class="initial" style="background:var(--pink)">J</span><div class="up-line"><div><b>Jo did Fresh water</b> <span class="up-ago">now</span></div><span class="up-dot"></span></div></div>`;
  let timers = [];
  const reset = () => feed.querySelector(".up-row.incoming")?.remove();
  const arrive = () => {
    const row = document.createElement("div");
    row.className = "up-row incoming";
    row.innerHTML = incoming;
    paintColorIcons(row);
    bar.after(row);
  };
  whenVisible(feed, (on) => {
    timers.forEach(clearTimeout); timers.forEach(clearInterval); timers = [];
    reset();
    if (!on || reduceMotion.matches) return;
    const run = () => { reset(); timers.push(setTimeout(arrive, 1600)); };
    run(); timers.push(setInterval(run, 6000));
  });
}

// MARK: Claim

$("#claims").addEventListener("click", (e) => {
  const btn = e.target.closest(".claim-btn");
  if (!btn) return;
  const on = btn.classList.toggle("on");
  btn.textContent = on ? "You’re on it" : "I’ll do it";
  // The time stays as it is; Sam's avatar on the tile shows the claim instead. The badge is created
  // here rather than shipped in the HTML, so it can never appear unclaimed (a cached HTML/CSS pair
  // used to show it by default), and `data-time` stays put for older cached copies of this script.
  const tile = btn.closest(".claim-card").querySelector(".tile");
  tile.querySelector(".claim-who")?.remove();
  tile.classList.toggle("has-badge", on);
  if (on) {
    const who = document.createElement("span");
    who.className = "who claim-who";
    who.style.background = "var(--purple)";
    who.setAttribute("aria-hidden", "true");
    who.textContent = "S";
    tile.appendChild(who);
    void who.offsetWidth; // Commit the hidden start state, then pop in.
    who.classList.add("in");
  }
});

// MARK: Getting in

const code = $("#code");
$("#reveal-code").addEventListener("click", (e) => {
  const shown = code.classList.toggle("masked");
  code.textContent = shown ? "••••" : "4827";
  e.currentTarget.querySelector(".i").style.setProperty("--src", src(shown ? "eye" : "eye-off"));
});

// MARK: Home screen widget: the first task gets ticked off, as the widget's checkbox does, then resets.

{
  const row = $("#widget-first"), count = $("#widget-count"), time = row.querySelector("small");
  const set = (done) => {
    row.classList.toggle("done", done);
    time.textContent = done ? "Done at 8:15 AM" : "8:15 AM";
    count.textContent = done ? "3/6" : "2/6";
  };
  let timers = [];
  whenVisible($("#home"), (on) => {
    timers.forEach(clearTimeout); timers.forEach(clearInterval); timers = [];
    set(false);
    if (!on || reduceMotion.matches) return;
    const run = () => { set(false); timers.push(setTimeout(() => set(true), 1400)); };
    run(); timers.push(setInterval(run, 4200));
  });
}

// MARK: Note scan: one laser sweep, each card pops in as it passes its line, then the full grid holds before the next scan.

{
  const scan = $("#scan"), laser = scan.querySelector(".laser"), fields = $$("#scan .field");
  const HOLD = 6000, FIRST = 500, STEP = 520;
  let timers = [];
  const clear = () => { timers.forEach(clearTimeout); timers = []; };
  const run = () => {
    clear();
    fields.forEach((f) => { f.classList.remove("lit"); f.style.visibility = "hidden"; });
    // Restart the sweep: drop the class, force a style flush, add it back.
    scan.classList.remove("scanning"); void laser.offsetWidth; scan.classList.add("scanning");
    fields.forEach((f, i) => timers.push(setTimeout(() => { f.style.visibility = ""; f.classList.add("lit"); }, FIRST + i * STEP)));
    timers.push(setTimeout(() => scan.classList.remove("scanning"), 2700));
    timers.push(setTimeout(run, FIRST + (fields.length - 1) * STEP + HOLD));
  };
  whenVisible(scan, (on) => {
    clear();
    scan.classList.remove("scanning");
    if (on && !reduceMotion.matches) run();
    else fields.forEach((f) => { f.style.visibility = ""; f.classList.remove("lit"); });
  });
}

// MARK: Small dogs

const meetDog = SittingDog($("#meet-dog"));
whenVisible($("#meet-dog"), (on) => meetDog.setRunning(on));

// MARK: Meet Max: swipe left for the next card, right to go back (MeetThePetView's stack).
// It flips through on its own until someone drags, clicks or uses the arrow keys.

{
  const stack = $("#meet"), cards = [...stack.children], count = cards.length, threshold = 90;
  let page = 0, drag = 0, startX = 0, startY = 0, pointer = null, horizontal = false, lastX = 0, lastT = 0, velocity = 0, auto = 0, touched = false;

  const layout = () => {
    const progress = Math.min(Math.abs(drag) / threshold, 1);
    cards.forEach((card, i) => {
      const isTop = i === page, isGone = i < page;
      const depth = Math.max(i - page - (isTop || isGone ? 0 : progress), 0);
      let t, o = 1;
      if (isGone) { t = reduceMotion.matches ? "none" : "translateX(-600px) rotate(-18deg)"; o = 0; }
      else if (isTop) t = `translateX(${drag}px) rotate(${drag / 22}deg)`;
      else {
        // Cards hug their content, so line each one's bottom up with the top card's before it peeks out below.
        const lift = cards[page].offsetHeight - card.offsetHeight;
        t = `translateY(${lift + 14 * depth}px) scale(${1 - 0.05 * depth})`;
        if (depth > 2) o = 0;
      }
      card.style.transform = t;
      card.style.opacity = o;
      card.style.zIndex = count - i;
      card.setAttribute("aria-hidden", isTop ? "false" : "true");
    });
  };
  const go = (to) => { page = Math.max(0, Math.min(count - 1, to)); drag = 0; layout(); };
  const stop = () => { touched = true; clearInterval(auto); };

  stack.addEventListener("pointerdown", (e) => {
    if (e.button !== 0) return;
    pointer = e.pointerId; startX = lastX = e.clientX; startY = e.clientY; lastT = e.timeStamp; horizontal = false; velocity = 0;
  });
  stack.addEventListener("pointermove", (e) => {
    if (e.pointerId !== pointer) return;
    const dx = e.clientX - startX, dy = e.clientY - startY;
    if (!horizontal) {
      if (Math.abs(dx) < 12) return;
      if (Math.abs(dy) > Math.abs(dx)) { pointer = null; return; } // a scroll, not a swipe
      horizontal = true; stop(); stack.setPointerCapture(e.pointerId); stack.classList.add("dragging");
    }
    const canGo = dx < 0 ? page < count - 1 : page > 0;
    drag = canGo ? dx : dx * 0.25; // rubber-band when there's nothing to flip to
    velocity = (e.clientX - lastX) / Math.max(e.timeStamp - lastT, 1); lastX = e.clientX; lastT = e.timeStamp;
    layout();
  });
  const release = (e) => {
    if (e.pointerId !== pointer) return;
    pointer = null;
    if (!horizontal) return;
    stack.classList.remove("dragging");
    const flung = Math.abs(velocity) > 0.5 && Math.abs(drag) > threshold / 2;
    if (Math.abs(drag) > threshold || flung) go(drag < 0 ? page + 1 : page - 1);
    else go(page);
  };
  stack.addEventListener("pointerup", release);
  stack.addEventListener("pointercancel", release);
  // A click (no drag) on the stack moves on a card, back to the first after the last.
  stack.addEventListener("click", () => { if (horizontal) return; stop(); go(page === count - 1 ? 0 : page + 1); });
  stack.addEventListener("keydown", (e) => {
    if (e.key === "ArrowRight") { stop(); go(page + 1); e.preventDefault(); }
    if (e.key === "ArrowLeft") { stop(); go(page - 1); e.preventDefault(); }
  });

  layout();
  whenVisible(stack, (on) => {
    clearInterval(auto);
    if (on && !touched && !reduceMotion.matches) auto = setInterval(() => go(page === count - 1 ? 0 : page + 1), 2600);
  });
}
const finalDog = SittingDog($("#final-dog"));
whenVisible($("#final-dog"), (on) => finalDog.setRunning(on));

// MARK: Reveal on scroll

const io = new IntersectionObserver((entries) => {
  for (const e of entries) if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); }
}, { rootMargin: "0px 0px -8% 0px" });
$$(".reveal").forEach((el) => io.observe(el));

// MARK: FAQ: answers open on a soft spring (the height settles with a slight overshoot) and close on an ease-out.

const faqSpring = "linear(0, 0.3 8%, 0.75 22%, 1.03 40%, 1.02 55%, 1)";
$$(".faq details").forEach((d) => {
  const summary = d.querySelector("summary"), answer = d.querySelector("p");
  let anim = null;
  summary.addEventListener("click", (e) => {
    if (reduceMotion.matches) return;
    e.preventDefault();
    const from = d.offsetHeight;
    anim?.cancel();
    const opening = !d.open || d.classList.contains("closing");
    d.classList.remove("closing");
    d.open = true;
    const to = opening ? d.offsetHeight : summary.offsetHeight;
    d.classList.toggle("closing", !opening);
    d.style.overflow = "hidden";
    anim = d.animate({ height: [`${from}px`, `${to}px`] }, opening ? { duration: 460, easing: faqSpring } : { duration: 260, easing: "cubic-bezier(0.22, 1, 0.36, 1)" });
    if (opening) answer.animate({ opacity: [0, 1], transform: ["translateY(-6px)", "none"] }, { duration: 320, easing: "cubic-bezier(0.22, 1, 0.36, 1)" });
    anim.onfinish = () => {
      if (!opening) { d.open = false; d.classList.remove("closing"); }
      d.style.overflow = ""; anim = null;
    };
  });
});

paintIcons();
paintColorIcons();
