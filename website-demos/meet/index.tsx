import { useEffect, useRef, useState } from 'react'
import { SittingDog } from 'marlow-art'
import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import type { Act } from '../kit/act'
import { ColorIcon, Glyph } from '../shared'
import './meet.css'

// "Meet your pet": the Meet Max stack (MeetThePetView), cards bottom-aligned with the next two
// peeking below. Once, on scroll-in, a finger throws the top card off three times, through all four
// cards (CARDS): Max, the routine, the important stuff, and what to do if something's wrong. Then the
// deck is the visitor's: drag a card left for the next, right for the one before (or tap for the
// next); past the last it deals the deck again. The poster is the last card on top.
// Real strings throughout (JoinAndMeet.swift's four pages).

type S = { page: number; dx: number; done: boolean }

// MARK: Content. Every word on the cards lives here; the components below only lay it out.

const PET = { name: 'Max', about: 'A 3-year-old cocker spaniel and a gentle soul who greets everyone.' }

type Task = { icon: string; title: string; time: string }
type Fact = { icon: string; label: string; value: string }
/** A card: its banner (title, color, the big faded glyph) and one of three kinds of body. */
type Card = { title: string; band: string; mark: string } & (
  | { kind: 'photo'; about: string }
  | { kind: 'routine'; tasks: Task[] }
  | { kind: 'facts'; facts: Fact[] }
)

const CARDS: Card[] = [
  { kind: 'photo', title: `This is ${PET.name}!`, band: 'var(--orange-shade)', mark: 'paw', about: PET.about },
  {
    kind: 'routine', title: 'Here’s the routine', band: 'var(--blue)', mark: 'clock',
    tasks: [
      { icon: 'bowl', title: 'Breakfast', time: '7:30 AM' },
      { icon: 'walk', title: 'Walk', time: '8:00 AM' },
      { icon: 'tree', title: 'Midday potty', time: '2:00 PM' },
      { icon: 'bowl', title: 'Dinner', time: '6:00 PM' },
      { icon: 'tree', title: 'Bedtime potty', time: '10:00 PM' },
    ],
  },
  {
    kind: 'facts', title: 'The important stuff', band: 'var(--purple)', mark: 'star',
    facts: [
      { icon: 'skull', label: 'Never feed me', value: 'Grapes, raisins, chocolate' },
      { icon: 'first-aid', label: 'Medical notes', value: 'Allergy pill with breakfast' },
      { icon: 'paw', label: 'Watch out for', value: 'Bolts after squirrels' },
      { icon: 'heart', label: 'Loves', value: 'Belly rubs and tennis balls' },
    ],
  },
  {
    kind: 'facts', title: 'If something’s wrong', band: 'var(--red)', mark: 'siren-fill',
    facts: [
      { icon: 'cross-box', label: 'Vet', value: 'Elm Street Vets' },
      { icon: 'phone', label: 'Vet phone', value: '(555) 201-3344' },
      { icon: 'shield-check', label: 'Vet visits', value: `Okay to treat ${PET.name}` },
      { icon: 'siren-fill', label: 'After hours', value: 'City Animal ER, open 24/7' },
    ],
  },
]
const PAGES = CARDS.length
/** Rows past this many are drawn as skeleton (stageshow's standard fidelity): the first ones say what the
 *  card is for; the rest keep its size and rhythm without more words to read. */
const REAL_ROWS = 2
/** A bar about as wide as the words it stands in for. */
const barW = (text: string, px: number) => Math.round(text.length * px)

async function script(a: Act<S>) {
  await a.wait(900)
  a.mark('swipe')
  for (let page = 0; page < PAGES - 1; page++) {
    const card = a.rect('top')
    const y = card.y + card.height * 0.55
    const from = card.x + card.width * 0.78
    await a.move({ x: from, y })
    await a.wait(160)
    // A short drag, then the throw: the card leaves at the finger's speed rather than being walked off.
    await a.drag({ x: from - 6, y }, (at) => a.put({ dx: at.x - from }), { duration: 160 })
    await a.set({ page: page + 1, dx: 0 })
    await a.wait(page < PAGES - 2 ? 900 : 300)
  }
  await a.set({ done: true })
  await a.wait(1200)
}

function Park() {
  return (
    <svg className="mt-park" viewBox="0 0 340 180" preserveAspectRatio="xMidYMax slice" aria-hidden>
      <rect width="340" height="180" fill="#DDF0FF" />
      <circle cx="292" cy="34" r="16" fill="#FFE07A" />
      <ellipse cx="60" cy="44" rx="26" ry="9" fill="#fff" />
      <ellipse cx="78" cy="38" rx="16" ry="9" fill="#fff" />
      <ellipse cx="214" cy="28" rx="20" ry="7" fill="#fff" />
      <path d="M0 118C60 92 120 96 180 112S290 100 340 92V180H0Z" fill="#A9DB7A" />
      <path d="M0 146C80 128 150 130 210 140S300 134 340 128V180H0Z" fill="#7CC75C" />
      <g stroke="#5DAA45" strokeWidth="2" strokeLinecap="round" fill="none">
        <path d="M28 160l-3-7M31 160l1-8M34 160l4-6" />
        <path d="M118 168l-3-7M121 168l1-8M124 168l4-6" />
        <path d="M248 162l-3-7M251 162l1-8M254 162l4-6" />
        <path d="M312 170l-3-7M315 170l1-8M318 170l4-6" />
      </g>
    </svg>
  )
}

function Dog() {
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    const el = ref.current
    if (!el) return
    el.innerHTML = ''
    // Held still: its idle tail and blink would move inside a card being thrown.
    // Drawn off screen (it draws its eyes and tail on its first animation frame, and needs the page's CSS
    // for its paint), held still, and placed in the card as a picture of that frame.
    const scratch = document.createElement('div')
    scratch.style.cssText = 'position:fixed;left:-9999px;top:0;width:92px;visibility:hidden;pointer-events:none'
    document.body.appendChild(scratch)
    const dog = SittingDog(scratch)
    let live = true
    requestAnimationFrame(() => requestAnimationFrame(() => {
      dog.setRunning(false)
      // He's drawn as stacked layers (tail, body, head), one SVG each: merge them, back to front, into one picture.
      const layers = [...scratch.querySelectorAll('svg')]
      if (live && layers.length) {
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg')
        svg.setAttribute('xmlns', 'http://www.w3.org/2000/svg')
        svg.setAttribute('viewBox', layers[0].getAttribute('viewBox') ?? '13 16 94 83')
        for (const layer of layers) {
          for (const part of layer.querySelectorAll<SVGElement>('*')) {
            const cs = getComputedStyle(part)
            for (const prop of ['fill', 'stroke', 'stroke-width', 'opacity', 'display'] as const) part.style.setProperty(prop, cs.getPropertyValue(prop))
          }
          const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
          g.append(...layer.childNodes)
          svg.appendChild(g)
        }
        const img = new Image()
        img.alt = ''
        img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(new XMLSerializer().serializeToString(svg))
        el.appendChild(img)
      }
      scratch.remove()
    }))
    return () => {
      live = false
      dog.setRunning(false)
      scratch.remove()
    }
  }, [])
  return <div className="mt-dog" ref={ref} />
}

export default function MeetDemo({ width = 480, height = 342 }: { width?: number; height?: number }) {
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ page: 0, dx: 0, done: false }}
      poster={{ page: PAGES - 1, dx: 0, done: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 40, y: height - 30 }, style: 'touch' }}
      className="mw-meet"
    >
      {(s) => <Deck s={s} width={width} />}
    </Stage>
  )
}

/** A card's body, by kind. */
function Body({ card }: { card: Card }) {
  switch (card.kind) {
    case 'photo':
      return (
        <div className="mt-body">
          <div className="mt-photo"><Park /><Dog /></div>
          <div className="mt-about">{card.about}</div>
        </div>
      )
    case 'routine':
      return (
        <div className="mt-body">
          {card.tasks.map((t, i) => i >= REAL_ROWS ? (
            <div key={t.title} className="mt-row mt-skel" aria-hidden>
              <span className="mt-tile" />
              <Bar w={barW(t.title, 8)} h={8} r={4} />
              <Bar w={barW(t.time, 7)} h={8} r={4} style={{ marginLeft: 'auto' }} />
            </div>
          ) : (
            <div key={t.title} className="mt-row">
              <span className="mt-tile"><ColorIcon name={t.icon} /></span>
              <b>{t.title}</b>
              <span>{t.time}</span>
            </div>
          ))}
        </div>
      )
    case 'facts':
      return (
        <div className="mt-body mt-list">
          {card.facts.map((f, i) => i >= REAL_ROWS ? (
            <div key={f.label} className="mt-kv mt-skel" aria-hidden>
              <span className="mt-blot" />
              <div><Bar w={barW(f.label, 6)} h={7} r={3.5} /><Bar w={barW(f.value, 7.5)} h={9} r={4.5} /></div>
            </div>
          ) : (
            <div key={f.label} className="mt-kv">
              <Glyph name={f.icon} />
              <div><small>{f.label}</small><span>{f.value}</span></div>
            </div>
          ))}
        </div>
      )
  }
}

/** The cards. While the script plays they follow its state; once it is done, a drag or a tap moves them. */
function Deck({ s, width }: { s: S; width: number }) {
  const [own, setOwn] = useState<{ page: number; dx: number; held: boolean } | null>(null)
  const drag = useRef<{ x: number; id: number; moved: boolean; dx: number } | null>(null)
  const v = own ?? { page: s.page, dx: s.dx, held: s.dx !== 0 }
  const live = s.done

  const go = (page: number) => setOwn({ page: (page + PAGES) % PAGES, dx: 0, held: false })
  const down = (e: React.PointerEvent) => {
    if (!live) return
    drag.current = { x: e.clientX, id: e.pointerId, moved: false, dx: 0 }
    try {
      ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
    } catch {}
  }
  const move = (e: React.PointerEvent) => {
    const d = drag.current
    if (!d || d.id !== e.pointerId) return
    // The page is scaled to fit: drag in design pixels so the card stays under the finger.
    const box = (e.currentTarget as HTMLElement).getBoundingClientRect()
    const dx = ((e.clientX - d.x) * width) / box.width
    if (Math.abs(dx) > 4) d.moved = true
    d.dx = dx
    setOwn({ page: v.page, dx, held: true })
  }
  const up = (e: React.PointerEvent) => {
    const d = drag.current
    if (!d || d.id !== e.pointerId) return
    drag.current = null
    if (!d.moved) return go(v.page + 1)
    // Read from the drag itself: a quick flick can lift before React has rendered its last move.
    if (d.dx < -60) go(v.page + 1)
    else if (d.dx > 60 && v.page > 0) go(v.page - 1)
    else setOwn({ page: v.page, dx: 0, held: false })
  }

  const style = (i: number) => {
    const z = { zIndex: PAGES - i }
    // Thrown off at the angle the finger left it; cards behind sit a gutter or more in from each side.
    if (i < v.page) return { ...z, transform: `translateX(${-width - 120}px) rotate(-6deg)` }
    if (i === v.page) return { ...z, transform: `translateX(${v.dx}px) rotate(${v.dx / 40}deg)` }
    // Two peek out (inset 24 and 36 a side); any further one waits hidden behind the second.
    const depth = Math.min(i - v.page, 2)
    return { ...z, transform: `translateY(${8 * depth}px) scale(${1 - (2 * (12 + 12 * depth)) / (width - 68)})` }
  }
  return (
    <div className="mt-stack" data-live={live || undefined} onPointerDown={down} onPointerMove={move} onPointerUp={up} onPointerCancel={up}>
      {CARDS.map((card, i) => (
        <div
          key={card.title}
          className="mt-card"
          style={{ ...style(i), ['--band' as string]: card.band }}
          data-throw={i < v.page || undefined}
          data-held={(i === v.page && v.held) || undefined}
          data-target={i === v.page ? 'top' : undefined}
        >
          <div className="mt-band"><span className="mt-title">{card.title}</span><Glyph name={card.mark} className="mt-mark" /></div>
          <Body card={card} />
          <div className="mt-pill">{i + 1} of {PAGES}</div>
        </div>
      ))}
    </div>
  )
}
