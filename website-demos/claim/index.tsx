import { useEffect, useRef, type CSSProperties } from 'react'
import { Glyph, useColorIcon, useOwn } from '../shared'
import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import { Phone } from '../kit/phone'
import type { Act } from '../kit/act'
import './claim.css'

// The "I'll do it" feature card, built with stageshow.
//
// A bento tile shows one component, not a phone (the page's hero already has
// the phone, and bento.md keeps device chrome to one tile). The component is
// the task sheet's claim control (TaskSheets.swift), at real size, pinned to
// the copy's gutters and running off the card's bottom edge. Its satellite is
// the same task's card on the Activity screen, straddling the sheet's top edge
// over its empty right margin: what everyone else sees.
//
// One small thing happens, once, as the card scrolls into view:
// 1. A tap on "I'll do it".
// 2. The button grows into the "You're on it" banner in the same frame, as the
//    app's matchedGeometryEffect does.
// 3. A beat later Sam's avatar lands on the task's tile in the Activity card.
// The payoff holds; it is also the poster.
//
// The day is tomorrow, so the sheet has no Mark complete (the app hides it for
// future days), which keeps orange off the frame and the eye on the claim.
//
// Real strings: 5:30 PM, Tomorrow, I'll do it, You're on it, I can't anymore ("Undo" on narrow cards),
// Evening walk, S, and the phone's date pill. The history under the control and the phone's other tasks are skeleton.

type S = { claimed: boolean; badge: boolean; done: boolean }

// The site's icons, beside the built file (website/js/demos → website/assets/icons). Vite must
// not treat this as an asset import, so the path is built outside new URL().
const ICONS = new URL(/* @vite-ignore */ ['..', '..', 'assets', 'icons', ''].join('/'), import.meta.url).href
const glyph = (name: string) => ({ ['--src' as string]: `url(${ICONS}${name}.svg)` }) as CSSProperties
// (The other demos use Glyph from ../shared.)

function Tile({ icon, size, badge, who = 'S', color, skel }: { icon: string; size: number; badge?: boolean; who?: string; color?: string; skel?: boolean }) {
  const art = useColorIcon(icon)
  return (
    <span className="cl-tile" data-skel={skel || undefined} style={{ width: size, height: size, borderRadius: size * 0.3 }}>
      {!skel && <span className="cl-art" style={{ width: size * 0.66, height: size * 0.66 }} dangerouslySetInnerHTML={{ __html: art }} />}
      {badge !== undefined && (
        <span className="cl-who" data-on={badge || undefined} style={color ? { background: color } : undefined}>
          {who}
        </span>
      )}
    </span>
  )
}

async function script(a: Act<S>) {
  await a.wait(700)
  a.mark('claim')
  await a.click({ at: 'claim', x: 0.64, y: 0.6 })
  a.put({ claimed: true })
  await a.wait(380)
  a.mark('badge')
  await a.set({ badge: true })
  await a.wait(1600)
  await a.set({ done: true })
}

const HISTORY = [
  [92, 58],
  [76, 64],
  [104, 52],
  [84, 60],
  [96, 48],
  [70, 56],
  [88, 62],
  [100, 50],
]

// Wide cards: the Activity screen on a phone beside the sheet, where everyone sees who's on what.
// Its header is the hero phone's (pet, date pill, bell), on the day after the hero's Fri Dec 11.
// Only the walk being claimed has words (stageshow's standard fidelity); the rest of the day is
// skeleton, its tiles keeping the avatars of who's already on them.
const DATE = 'Sat Dec 12'
const MINE = 'Evening walk'
const DAY: { icon: string; title: string; time: string; who?: [string, string] }[] = [
  { icon: 'bowl', title: 'Breakfast', time: '7:30 AM', who: ['A', 'var(--teal)'] },
  { icon: 'walk', title: 'Morning walk', time: '8:00 AM', who: ['A', 'var(--teal)'] },
  { icon: 'tree', title: 'Afternoon potty', time: '2:00 PM' },
  { icon: 'walk', title: MINE, time: '5:30 PM' },
  { icon: 'bowl', title: 'Dinner', time: '6:00 PM', who: ['J', 'var(--pink)'] },
  { icon: 'pill', title: 'Medication', time: '6:00 PM' },
]

function Activity({ badge }: { badge: boolean }) {
  return (
    <div className="cl-screen">
      <div className="cl-appbar">
        <span className="cl-glass cl-appbar__pet"><span><Glyph name="dog-fill" /></span></span>
        <span className="cl-glass cl-appbar__date"><Glyph name="calendar-line" />{DATE}</span>
        <span className="cl-glass cl-appbar__bell"><Glyph name="bell-line" /></span>
      </div>
      <div className="cl-grid">
        {DAY.map((t) => {
          const mine = t.title === MINE
          return (
            <div key={t.title} className="cl-task" data-skel={!mine || undefined}>
              <div className="cl-task__top">
                <Tile icon={t.icon} size={40} badge={mine ? badge : t.who ? true : undefined} who={t.who?.[0]} color={t.who?.[1]} skel={!mine} />
                <Glyph name="info" className="cl-info" />
              </div>
              {mine ? (
                <>
                  <div className="cl-card__title">{t.title}</div>
                  <div className="cl-card__sub">{t.time}</div>
                </>
              ) : (
                <div className="cl-task__bars" aria-hidden>
                  <Bar w={Math.round(t.title.length * 8)} h={10} r={5} />
                  <Bar w={Math.round(t.time.length * 7)} h={8} r={4} />
                </div>
              )}
            </div>
          )
        })}
      </div>
    </div>
  )
}

export default function ClaimDemo({ width = 412, height = 342 }: { width?: number; height?: number }) {
  const wide = width >= 640
  const pw = 260
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ claimed: false, badge: false, done: false }}
      poster={{ claimed: true, badge: true, done: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 80, y: height - 40 }, style: 'touch' }}
      className={`mw-claim${width < 446 ? ' is-narrow' : ''}${wide ? ' is-wide' : ''}`}
    >
      {(s) => <Scene s={s} width={width} wide={wide} pw={pw} />}
    </Stage>
  )
}

/**
 * The sheet and the Activity card. After the show the control is the visitor's: "I can't anymore"
 * ("Undo" on narrow cards) gives the walk back (the avatar leaves the card), "I'll do it" takes it
 * again (it lands a beat later).
 */
function Scene({ s, width, wide, pw }: { s: S; width: number; wide: boolean; pw: number }) {
  const [v, set] = useOwn({ claimed: s.claimed, badge: s.badge })
  const timer = useRef(0)
  useEffect(() => () => window.clearTimeout(timer.current), [])
  const tap = (e: React.MouseEvent) => {
    window.clearTimeout(timer.current)
    // Claimed, only the release ("I can't anymore", "Undo" when narrow) lets go; the rest is just the banner.
    if (v.claimed) return (e.target as HTMLElement).closest('.cl-release') ? set(() => ({ claimed: false, badge: false })) : undefined
    set(() => ({ claimed: true, badge: false }))
    timer.current = window.setTimeout(() => set(() => ({ claimed: true, badge: true })), 380)
  }
  return (
      <>
        {/* Narrow and wide alike the sheet starts at 36 (claim.css), as tall as the Meet stack in its row.
            Narrow: the satellite card's foot (122) still clears the button's top (124). Phones drop the card (claim.css). */}
        <div className="cl-sheet" style={wide ? { right: pw - 76 } : undefined}>
          <div className="cl-head">
            <Tile icon="walk" size={50} />
            <div>
              <b>5:30 PM</b>
              <small>Tomorrow</small>
            </div>
          </div>
          <div className="cl-morph" data-claimed={v.claimed || undefined} data-target="claim" data-live={s.done || undefined} onClick={s.done ? tap : undefined}>
            <span className="cl-morph__do">
              <i className="i" style={glyph('hand')} />
              I’ll do it
            </span>
            <span className="cl-morph__on">
              <span className="cl-avatar">S</span>
              <b>You’re on it</b>
              <span className="cl-release">{width < 446 ? 'Undo' : 'I can’t anymore'}</span>
            </span>
          </div>
          <div className="cl-history">
            {HISTORY.map(([a, b], i) => (
              <div key={i} className="cl-history__row">
                <span className="cl-history__dot" />
                <Bar w={a} h={10} r={5} tone={3} />
                <Bar w={b} h={10} r={5} tone={2} />
              </div>
            ))}
          </div>
        </div>

        {wide ? (
          <Phone width={pw} className="cl-phone" wallpaper="#fafafb" style={{ right: -36 }}>
            <Activity badge={v.badge} />
          </Phone>
        ) : (
          <div className="cl-card">
            <Tile icon="walk" size={40} badge={v.badge} />
            <div className="cl-card__title">Evening walk</div>
            <div className="cl-card__sub">5:30 PM</div>
          </div>
        )}
      </>
  )
}
