import { useEffect, useRef, useState } from 'react'
import { SittingDog } from 'marlow-art'
import { Stage } from '../kit/stage'
import type { Act } from '../kit/act'
import { ColorIcon, Glyph } from '../shared'
import './meet.css'

// "Meet your pet": the Meet Max stack (MeetThePetView), cards bottom-aligned with the next two
// peeking below. Once, on scroll-in, a finger throws the top card off three times, through all four
// cards: Max, the routine, the most important stuff, and what to do if something's wrong. Then the
// deck is the visitor's: drag a card left for the next, right for the one before (or tap for the
// next); past the last it deals the deck again. The poster is the last card on top.
// Real strings throughout (JoinAndMeet.swift's four pages).

type S = { page: number; dx: number; done: boolean }
const PAGES = 4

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
    scratch.style.cssText = 'position:fixed;left:-9999px;top:0;width:84px;visibility:hidden;pointer-events:none'
    document.body.appendChild(scratch)
    const dog = SittingDog(scratch)
    let live = true
    requestAnimationFrame(() => requestAnimationFrame(() => {
      dog.setRunning(false)
      const svg = scratch.querySelector('svg')
      if (live && svg) {
        for (const part of svg.querySelectorAll<SVGElement>('*')) {
          const cs = getComputedStyle(part)
          for (const prop of ['fill', 'stroke', 'stroke-width', 'opacity', 'display'] as const) part.style.setProperty(prop, cs.getPropertyValue(prop))
        }
        svg.removeAttribute('class')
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

const ROUTINE: [string, string, string][] = [
  ['bowl', 'Breakfast', '7:30 AM'],
  ['walk', 'Walk', '8:00 AM'],
  ['tree', 'Midday potty', '2:00 PM'],
  ['bowl', 'Dinner', '6:00 PM'],
  ['tree', 'Bedtime potty', '10:00 PM'],
]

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

function Row({ icon, label, value }: { icon: string; label: string; value: string }) {
  return (
    <div className="mt-kv">
      <Glyph name={icon} />
      <div><small>{label}</small><span>{value}</span></div>
    </div>
  )
}

/** The four cards. While the script plays they follow its state; once it is done, a drag or a tap moves them. */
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
  const card = (i: number, band: string) => ({
    className: 'mt-card',
    style: { ...style(i), ['--band' as string]: band },
    'data-throw': i < v.page || undefined,
    'data-held': (i === v.page && v.held) || undefined,
    'data-target': i === v.page ? 'top' : undefined,
  })

  return (
    <div className="mt-stack" data-live={live || undefined} onPointerDown={down} onPointerMove={move} onPointerUp={up} onPointerCancel={up}>
      <div {...card(0, 'var(--orange-shade)')}>
        <div className="mt-band"><span className="mt-title">This is Max!</span><Glyph name="paw" className="mt-mark" /></div>
        <div className="mt-body">
          <div className="mt-photo"><Park /><Dog /></div>
          <div className="mt-about">A 3-year-old cocker spaniel and a gentle soul who greets everyone.</div>
        </div>
        <div className="mt-pill">1 of 4</div>
      </div>
      <div {...card(1, 'var(--blue)')}>
        <div className="mt-band"><span className="mt-title">Here’s the routine</span><Glyph name="clock" className="mt-mark" /></div>
        <div className="mt-body">
          {ROUTINE.map(([icon, title, time]) => (
            <div key={title} className="mt-row">
              <span className="mt-tile"><ColorIcon name={icon} /></span>
              <b>{title}</b>
              <span>{time}</span>
            </div>
          ))}
        </div>
        <div className="mt-pill">2 of 4</div>
      </div>
      <div {...card(2, 'var(--purple)')}>
        <div className="mt-band"><span className="mt-title">The most important stuff</span><Glyph name="star" className="mt-mark" /></div>
        <div className="mt-body mt-list">
          <Row icon="skull" label="Never feed me" value="Grapes, raisins, chocolate" />
          <Row icon="first-aid" label="Medical notes" value="Allergy pill with breakfast" />
          <Row icon="paw" label="Watch out for" value="Bolts after squirrels" />
          <Row icon="heart" label="Loves" value="Belly rubs and tennis balls" />
        </div>
        <div className="mt-pill">3 of 4</div>
      </div>
      <div {...card(3, 'var(--red)')}>
        <div className="mt-band"><span className="mt-title">If something’s wrong</span><Glyph name="siren-fill" className="mt-mark" /></div>
        <div className="mt-body mt-list">
          <Row icon="cross-box" label="Vet" value="Elm Street Vets" />
          <Row icon="phone" label="Vet phone" value="(555) 201-3344" />
          <Row icon="shield-check" label="Vet visits" value="Okay to treat Max" />
          <Row icon="siren-fill" label="After hours" value="City Animal ER, open 24/7" />
        </div>
        <div className="mt-pill">4 of 4</div>
      </div>
    </div>
  )
}
