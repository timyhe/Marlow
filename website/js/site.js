import { SittingDog, colorIcon, paintColorIcons } from "./art.js";

const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const reduceMotion = matchMedia("(prefers-reduced-motion: reduce)");
// The trailing slash is forced: Vite's dev server rewrites this URL without it.
const ICONS = new URL("../assets/icons/", import.meta.url).href.replace(/\/?$/, "/");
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

// Pet names cycle in the headline, popping in (scale with opacity), never a plain fade.
// Each name has its own pet head sticker beside it, popping in with the name.
// pull: em to bring the name in when the head's drawing is narrower than the others (Luna and Sunny stop ~2.5 and ~1.5 units short).
const names = [["Max", "dog-orange", -8], ["Bella", "cat", 7], ["Felix", "dog-shiba", -6], ["Sunny", "rabbit", 8, 0.08],
  ["Luna", "dog-black", -7, 0.13], ["Juniper", "dog-chocolate", 6], ["Kiki", "cat-black", -8]];
const petName = $("#pet-name"), petSticker = $("#pet-sticker");
// Every head is built once and shown in turn: rebuilding the SVG and its die-cut filter on each name cost a fresh
// filter render mid-pop. A thinner edge than the stickers round the phone: at text size 6px swamped the heads.
let heads; // built below, once stickerSvg can run
let nameIndex = 0;
const showName = (pop) => {
  const [name, , tilt, pull = 0] = names[nameIndex];
  petName.textContent = name;
  heads.forEach((h, i) => { h.hidden = i !== nameIndex; });
  petSticker.style.setProperty("--r", `${tilt}deg`);
  petSticker.style.setProperty("--pull", `${pull}em`);
  if (!pop) return;
  petName.classList.remove("pop"); petSticker.classList.remove("pop");
  void petSticker.offsetWidth; // one reflow restarts both
  petName.classList.add("pop"); petSticker.classList.add("pop");
};
let heroOn = true;
whenVisible($(".hero h1"), (on) => { heroOn = on; });
setInterval(() => {
  if (document.hidden || !heroOn || reduceMotion.matches) return;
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
// The marquee only runs while on screen.
whenVisible($("#marquee"), (on) => $("#marquee").classList.toggle("off", !on));

// MARK: Stickers around the hero phone: the color icons with a 6px white die-cut edge.
// side: -1 left, 1 right. t: 0 hugs the phone, 1 is the far edge of the gutter. y: fraction of the phone's height.
// s: size in px, r: tilt in degrees. m: also shown on phones, where there's only room for six.

const stickers = [
  ["bowl", -1, 0.2, 0.03, 96, -12, 1], ["heart", -1, 0.9, 0.16, 64, 10], ["tortoise", -1, 0.45, 0.33, 80, 8, 1],
  ["walk", -1, 1, 0.49, 88, -6], ["carrot", -1, 0.25, 0.64, 64, 14], ["pill", -1, 0.8, 0.8, 76, -10, 1],
  ["bone", 1, 0.25, 0.05, 76, 12, 1], ["ball", 1, 0.95, 0.19, 92, -8], ["star", 1, 0.4, 0.37, 62, -14],
  ["fish", 1, 1, 0.5, 86, 6, 1], ["drop", 1, 0.3, 0.72, 68, 10, 1], ["comb", 1, 0.85, 0.84, 74, -12],
];
/** A color icon as a sticker: a white die-cut edge, `edgePx` wide at `size` px, around the drawing. */
let stickerId = 0;
function stickerSvg(name, size, edgePx = 6) {
  const id = `st${++stickerId}`, edge = (edgePx * 24) / size; // edgePx in the icon's 24-unit space
  return colorIcon(name)
    .replace("<defs>", `<defs><filter id="${id}" x="-50%" y="-50%" width="200%" height="200%"><feMorphology in="SourceAlpha" operator="dilate" radius="${edge}"/><feGaussianBlur stdDeviation="${edge * 0.6}"/><feComponentTransfer result="d"><feFuncA type="linear" slope="24" intercept="-7"/></feComponentTransfer><feFlood flood-color="#fff"/><feComposite in2="d" operator="in" result="edge"/><feMerge><feMergeNode in="edge"/><feMergeNode in="SourceGraphic"/></feMerge></filter>`)
    .replace("</defs>", `</defs><g filter="url(#${id})">`)
    .replace(/<\/svg>$/, "</g></svg>");
}

petSticker.innerHTML = names.map(([, head]) => `<span class="pet-head" hidden>${stickerSvg(head, 64, 3.5)}</span>`).join("");
heads = [...petSticker.children];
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

  // Task details (TaskDetailSheet) for Breakfast: amount and how-to, then "I'll do it" and Mark complete.
  const details = { amount: "1 cup kibble", how: "Mix in a spoonful of wet food. Fresh water in the blue bowl." };
  app.insertAdjacentHTML("beforeend", `
    <div class="app-dim"></div>
    <div class="app-sheet">
      <div class="app-grab"></div>
      <div class="app-sheet-bar"><span class="app-glass app-x">${icon("cross-bold")}</span><b>Breakfast</b><span class="app-glass app-edit">Edit</span></div>
      <div class="app-sheet-body">
        <div class="app-sheet-head"><span class="app-tile"><span data-color-icon="bowl"></span></span><div><b>8:15 AM</b><small>Today</small></div></div>
        <div class="app-kv-card">
          <div class="app-kv">${icon("bowl")}<div><b>Amount</b>${details.amount}</div></div>
          <div class="app-kv">${icon("quote")}<div><b>How to</b>${details.how}</div></div>
        </div>
        <div class="app-sheet-status">
          <div class="app-sheet-actions"><span class="app-big app-claim">${icon("hand")}I’ll do it</span><span class="app-big app-mark">${icon("check-circle")}Mark complete</span></div>
          <div class="app-done">${icon("check-circle")}Done by you at 9:41 AM</div>
        </div>
      </div>
    </div>`);
  paintColorIcons(app.querySelector(".app-sheet"));
  const sheet = app.querySelector(".app-sheet"), breakfast = cards[1];
  breakfast.classList.add("has-details");
  const syncSheet = () => sheet.classList.toggle("done", breakfast.classList.contains("done"));
  const openSheet = (open) => { syncSheet(); app.classList.toggle("sheet-open", open); };

  // A fingertip on `el`, in the app's own 402×874 space.
  const tap = (el) => {
    const a = app.getBoundingClientRect(), r = el.getBoundingClientRect(), k = a.width / 402;
    const dot = document.createElement("span");
    dot.className = "app-touch";
    dot.style.left = `${(r.left + r.width / 2 - a.left) / k}px`;
    dot.style.top = `${(r.top + r.height / 2 - a.top) / k}px`;
    app.append(dot);
    setTimeout(() => dot.remove(), 600);
  };

  // Someone's own taps: Complete on a card, Breakfast's body opens its details,
  // Mark complete in the sheet, Close or the dimmed screen to dismiss.
  let touched = false, timers = [];
  const stopDemo = () => { touched = true; timers.forEach(clearTimeout); timers = []; };
  app.addEventListener("click", (e) => {
    if (!e.isTrusted) return;
    const btn = e.target.closest(".app-btn"), card = e.target.closest(".app-card");
    stopDemo();
    if (btn) toggle(btn.closest(".app-card"));
    else if (card === breakfast) openSheet(true);
    else if (e.target.closest(".app-mark")) { toggle(breakfast, true); syncSheet(); }
    else if (e.target.closest(".app-x, .app-dim")) openSheet(false);
  });

  // On its own: Morning potty gets done; Breakfast is tapped and its details open; Mark complete there;
  // the sheet closes; Walk gets done; a pause; then the day resets.
  const script = [
    [1000, () => { tap(cards[0].querySelector(".app-btn")); toggle(cards[0], true); }],
    [1100, () => { tap(breakfast.querySelector(".app-title")); openSheet(true); }],
    [2800, () => { tap(sheet.querySelector(".app-mark")); toggle(breakfast, true); syncSheet(); }],
    [1400, () => { tap(sheet.querySelector(".app-x")); openSheet(false); }],
    [900, () => { tap(cards[2].querySelector(".app-btn")); toggle(cards[2], true); }],
    [2600, () => { cards.slice(0, 3).forEach((c) => toggle(c, false)); }],
  ];
  const play = () => {
    let at = 0;
    for (const [wait, act] of script) { at += wait; timers.push(setTimeout(act, at)); }
    timers.push(setTimeout(play, at + 1000));
  };
  whenVisible(app, (on) => {
    timers.forEach(clearTimeout); timers = [];
    if (!on || touched || reduceMotion.matches) return;
    openSheet(false);
    cards.slice(0, 3).forEach((c) => c.classList.contains("done") && toggle(c, false));
    play();
  });
}

// MARK: Final dog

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
