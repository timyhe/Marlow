import { useEffect, useRef } from 'react'
import { SittingDog } from 'marlow-art'
import { Stage } from '../kit/stage'
import type { Act } from '../kit/act'
import { ColorIcon, Glyph } from '../shared'
import './meet.css'

// "Meet your pet": the Meet Max stack (MeetThePetView), cards bottom-aligned with the next two
// peeking below. One thing happens, once, on scroll-in: a finger drags the top card left and throws
// it off at the finger's speed; the routine card comes forward. The poster is the routine on top.
// Real strings: the two front cards. The cards behind are only their edges.

type S = { dx: number; gone: boolean }

async function script(a: Act<S>) {
  await a.wait(1000)
  a.mark('swipe')
  const card = a.rect('top')
  const y = card.y + card.height * 0.55
  const from = card.x + card.width * 0.78
  await a.move({ x: from, y })
  await a.wait(180)
  // A short drag, then the throw: the card leaves at the finger's speed rather than being walked off.
  await a.drag({ x: from - 6, y }, (at) => a.put({ dx: at.x - from }), { duration: 160 })
  await a.set({ gone: true })
  await a.wait(1600)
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
  ['tree', 'Afternoon potty', '2:00 PM'],
  ['bowl', 'Dinner', '6:00 PM'],
]

export default function MeetDemo({ width = 480, height = 342 }: { width?: number; height?: number }) {
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ dx: 0, gone: false }}
      poster={{ dx: 0, gone: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 40, y: height - 30 }, style: 'touch' }}
      className="mw-meet"
    >
      {(s) => {
        const page = s.gone ? 1 : 0
        const style = (i: number) => {
          // Thrown on at the angle the finger left it; cards behind sit a gutter or more in from each side.
          if (i < page) return { transform: `translateX(${-width - 120}px) rotate(-6deg)` }
          if (i === page) return { transform: `translateX(${i === 0 ? s.dx : 0}px) rotate(${(i === 0 ? s.dx : 0) / 40}deg)` }
          // Two peek out (inset 24 and 36 a side); any further one waits hidden behind the second.
          const depth = Math.min(i - page, 2)
          return { transform: `translateY(${14 * depth}px) scale(${1 - (2 * (12 + 12 * depth)) / (width - 68)})` }
        }
        return (
          <div className="mt-stack">
            <div className="mt-card" data-throw={s.gone || undefined} data-held={!s.gone && s.dx !== 0 ? true : undefined} style={{ ...style(0), zIndex: 4, ['--band' as string]: 'var(--orange-shade)' }} data-target="top">
              <div className="mt-band"><span className="mt-title">This is Max!</span><Glyph name="paw" className="mt-mark" /></div>
              <div className="mt-body">
                <div className="mt-photo"><Park /><Dog /></div>
                <div className="mt-about">A 3-year-old cocker spaniel and a gentle soul who greets everyone at the door.</div>
              </div>
              <div className="mt-pill">1 of 4</div>
            </div>
            <div className="mt-card" style={{ ...style(1), zIndex: 3, ['--band' as string]: 'var(--blue)' }}>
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
            <div className="mt-card mt-card--back" style={{ ...style(2), zIndex: 2, ['--band' as string]: 'var(--purple)' }} />
            <div className="mt-card mt-card--back" style={{ ...style(3), zIndex: 1, ['--band' as string]: 'var(--red)' }} />
          </div>
        )
      }}
    </Stage>
  )
}
