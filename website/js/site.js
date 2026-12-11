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

// Pet names cycle in the headline, popping in (scale with opacity), never a plain fade.
const names = ["Felix", "Mochi", "Biscuit", "Pepper", "Nugget", "Juniper"];
const petName = $("#pet-name");
let nameIndex = 0;
setInterval(() => {
  if (document.hidden || reduceMotion.matches) return;
  nameIndex = (nameIndex + 1) % names.length;
  petName.textContent = names[nameIndex];
  petName.classList.remove("pop");
  void petName.offsetWidth;
  petName.classList.add("pop");
}, 2600);

// MARK: Pet marquee

const pets = [["dog", "Dogs"], ["cat", "Cats"], ["rabbit", "Rabbits"], ["bird", "Birds"], ["fish", "Fish"], ["tortoise", "Tortoises"],
  ["bowl", "Meals"], ["walk", "Walks"], ["pill", "Medication"], ["litter", "Litter"], ["comb", "Grooming"], ["ball", "Play"], ["drop", "Water"], ["bone", "Treats"]];
const chip = ([name, label]) => name === "dog"
  ? `<span class="chip"><span class="bubble" style="color:var(--orange)">${icon("dog-fill")}</span>${label}</span>`
  : `<span class="chip"><span class="bubble"><span data-color-icon="${name}"></span></span>${label}</span>`;
$("#marquee").innerHTML = (pets.map(chip).join("")).repeat(2);
$$("#marquee .bubble .i").forEach((i) => { i.style.width = i.style.height = "24px"; });

// MARK: Stickers around the hero phone: the color icons with a 6px white die-cut edge.
// x: px from the phone's center line, y: fraction of the phone's height, s: size in px, r: tilt in degrees.

const stickers = [
  ["bowl", -330, 0.06, 96, -12], ["heart", -235, 0.25, 64, 10], ["cat", -400, 0.36, 80, 8], ["walk", -285, 0.54, 88, -6],
  ["carrot", -415, 0.70, 64, 14], ["pill", -255, 0.86, 76, -10],
  ["bone", 300, 0.05, 76, 12], ["ball", 410, 0.21, 92, -8], ["star", 255, 0.38, 62, -14], ["fish", 385, 0.54, 86, 6],
  ["drop", 270, 0.71, 68, 10], ["rabbit", 415, 0.86, 72, -12],
];
$("#stickers").innerHTML = stickers.map(([name, x, y, size, r], i) => {
  const edge = (6 * 24) / size; // 6px in the icon's 24-unit space
  const svg = colorIcon(name)
    .replace("<defs>", `<defs><filter id="st${i}" x="-50%" y="-50%" width="200%" height="200%"><feMorphology in="SourceAlpha" operator="dilate" radius="${edge}"/><feGaussianBlur stdDeviation="${edge * 0.6}"/><feComponentTransfer result="d"><feFuncA type="linear" slope="24" intercept="-7"/></feComponentTransfer><feFlood flood-color="#fff"/><feComposite in2="d" operator="in" result="edge"/><feMerge><feMergeNode in="edge"/><feMergeNode in="SourceGraphic"/></feMerge></filter>`)
    .replace("</defs>", `</defs><g filter="url(#st${i})">`)
    .replace(/<\/svg>$/, "</g></svg>");
  return `<span class="sticker" style="--x:${x};--y:${y};--s:${size}px;--r:${r}deg">${svg}</span>`;
}).join("");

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

// MARK: Step 3: the feed picks up new activity while it's on screen.

const feedItems = [
  ["drop", "<b>Jo</b> refilled her water"], ["paper-plane", "<b>Alex</b> posted an update"], ["ball", "<b>Alex</b> played fetch"],
  ["bone", "<b>Jo</b> gave a treat"], ["door-open", "<b>Alex</b> checked in"],
];
let feedIndex = 0, feedTimer = 0;
const feed = $("#feed");
const clock = (() => { let m = 12 * 60 + 2; return () => { m += 7 + Math.floor(Math.random() * 30); const h = Math.floor(m / 60), mm = String(m % 60).padStart(2, "0"); return `${((h + 11) % 12) + 1}:${mm} ${h < 12 ? "AM" : "PM"}`; }; })();
function pushFeed() {
  const [name, text] = feedItems[feedIndex++ % feedItems.length];
  const row = document.createElement("div");
  row.className = "feed-row new";
  row.innerHTML = `<span class="bubble"><span data-color-icon="${name}"></span></span><span>${text}</span><span class="when">${clock()}</span>`;
  paintColorIcons(row);
  feed.prepend(row);
  feed.lastElementChild.remove();
}
whenVisible(feed, (on) => {
  clearInterval(feedTimer);
  if (on && !reduceMotion.matches) feedTimer = setInterval(pushFeed, 2800);
});

// MARK: Claim

$("#claims").addEventListener("click", (e) => {
  const btn = e.target.closest(".claim-btn");
  if (!btn) return;
  const row = btn.closest(".claim-card"), time = row.dataset.time;
  const on = btn.classList.toggle("on");
  btn.textContent = on ? "You’re on it" : "I’ll do it";
  const status = row.querySelector(".task-status");
  status.textContent = on ? `You’re on it · ${time}` : time;
  status.style.color = on ? "var(--orange-text)" : "";
});

// MARK: Emergency contacts: a stack where the cards are the control (after rauno.me/notes/5).

{
  const stack = $("#contacts");
  let cards = [...stack.children];
  let engaged = false, busy = false;
  const place = () => cards.forEach((c, i) => { c.classList.remove("pos-0", "pos-1", "pos-2"); c.classList.add(`pos-${Math.min(i, 2)}`); });
  place();

  // The button's padded area covers the peeking strip too, so the next card answers without precise aim.
  const canHover = matchMedia("(hover: hover)");
  stack.addEventListener("mousemove", (e) => {
    if (!canHover.matches || busy) return;
    const top = cards[0].getBoundingClientRect();
    const onPeek = e.clientY < top.top;
    stack.classList.toggle("peek", onPeek);
    stack.classList.toggle("hint", !onPeek && !engaged);
  });
  stack.addEventListener("mouseleave", () => stack.classList.remove("peek", "hint"));

  stack.addEventListener("click", () => {
    if (busy) return;
    busy = true; engaged = true;
    stack.classList.remove("hint");
    const leaving = cards[0];
    leaving.classList.add("leaving");
    cards = [...cards.slice(1), leaving];
    // Everyone else moves up a place now; the leaving card fades where it is.
    cards.slice(0, -1).forEach((c, i) => { c.classList.remove("pos-0", "pos-1", "pos-2"); c.classList.add(`pos-${Math.min(i, 2)}`); });
    stack.classList.remove("peek");
    setTimeout(() => {
      // Then it teleports to the back, unseen, and settles in.
      leaving.classList.add("teleport");
      leaving.classList.remove("leaving", "pos-0", "pos-1", "pos-2");
      leaving.classList.add(`pos-${Math.min(cards.length - 1, 2)}`);
      void leaving.offsetWidth;
      leaving.classList.remove("teleport");
      busy = false;
    }, 200);
  });
}

// MARK: Getting in

const code = $("#code");
$("#reveal-code").addEventListener("click", (e) => {
  const shown = code.classList.toggle("masked");
  code.textContent = shown ? "••••" : "4827";
  e.currentTarget.querySelector(".i").style.setProperty("--src", src(shown ? "eye" : "eye-off"));
});

// MARK: Calendar: December 2026 starts on a Tuesday.

{
  const dows = ["S", "M", "T", "W", "T", "F", "S"].map((d) => `<span class="dow">${d}</span>`).join("");
  let cells = "";
  for (let i = 0; i < 2; i++) cells += `<span class="muted">${29 + i}</span>`;
  for (let d = 1; d <= 26; d++) {
    const cls = d === 12 ? "in first" : d === 15 ? "in last" : d > 12 && d < 15 ? "in" : d < 10 ? "muted" : "";
    cells += `<span class="${cls}">${d}</span>`;
  }
  $("#cal").innerHTML = dows + cells;
}

// MARK: Note scan: fields pop in as the laser passes.

{
  const fields = $$("#scan .field");
  let timers = [];
  const run = () => {
    fields.forEach((f) => { f.classList.remove("lit"); f.style.visibility = "hidden"; });
    timers = fields.map((f, i) => setTimeout(() => { f.style.visibility = ""; f.classList.add("lit"); }, 700 + i * 600));
  };
  let loop = 0;
  whenVisible($("#scan"), (on) => {
    timers.forEach(clearTimeout);
    clearInterval(loop);
    if (on && !reduceMotion.matches) { run(); loop = setInterval(run, 3200 * 2); }
    else fields.forEach((f) => (f.style.visibility = ""));
  });
}

// MARK: Small dogs

const postDog = SittingDog($("#post-dog"), { asleep: true });
whenVisible($("#post-dog"), (on) => postDog.setRunning(on));
const finalDog = SittingDog($("#final-dog"));
whenVisible($("#final-dog"), (on) => finalDog.setRunning(on));

// MARK: Reveal on scroll

const io = new IntersectionObserver((entries) => {
  for (const e of entries) if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); }
}, { rootMargin: "0px 0px -8% 0px" });
$$(".reveal").forEach((el) => io.observe(el));

paintIcons();
paintColorIcons();
