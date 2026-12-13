import { useMemo } from 'react'
import { Stage } from '../kit/stage'
import type { Act } from '../kit/act'
import { ColorIcon, Glyph } from '../shared'
import './scan.css'

// "Scan the note on the fridge": a handwritten care note, and the routine Marlow makes of it.
// The note is the hero, tilted a little as paper is; the task cards it turns into land over its blank
// lower half, each as the scan line passes the line it came from. Plays once on
// scroll-in; the poster is the note with all four cards, which then stay.
// Real strings: the note, and each card's title and detail.

type S = { line: number; scanning: boolean }

// The whole note (wide cards); narrower cards show the last four lines, three on phones
// (last line and its card dropped), or two in a short two-to-row card.
const NOTE_ALL = ['breakfast 7:30 ~ 1 cup', 'walk before 9, he whines!', 'pill w/ dinner (6pm!)', 'potty before bed, ~10', '2 treats a day, max', 'NO grapes / choc!!']
const CARDS_ALL: { icon?: string; no?: boolean; title: string; detail: string }[] = [
  { icon: 'bowl', title: 'Breakfast', detail: '7:30 AM, 1 cup' },
  { icon: 'walk', title: 'Morning walk', detail: 'Before 9:00 AM' },
  { icon: 'pill', title: 'Medication', detail: '6:00 PM, with food' },
  { icon: 'tree', title: 'Bedtime potty', detail: '10:00 PM' },
  { icon: 'bone', title: 'Treats', detail: '2 a day' },
  { no: true, title: 'Must not eat', detail: 'Grapes, chocolate' },
]
const NOTE = NOTE_ALL.slice(2)
const SWEEP = 2400

// n: how many of the note's lines show (a short narrow stage, 256px in site.css, has room for
// two; the taller phone column shows three, dropping the last line and its card).
const makeScript = (n: number) => async (a: Act<S>) => {
  const sweep = n === 4 ? SWEEP : 520 + 440 * (n - 1) + 400
  await a.wait(600)
  a.mark('scan')
  a.put({ scanning: true })
  // The line reaches each handwritten line at an even pace down the note.
  for (let i = 1; i <= n; i++) {
    await a.wait(i === 1 ? 520 : 440)
    a.put({ line: i })
  }
  await a.wait(sweep - 520 - 440 * (n - 1))
  await a.set({ scanning: false })
  await a.wait(1600)
}

export default function ScanDemo({ width = 480, height = 342 }: { width?: number; height?: number }) {
  const narrow = width < 476
  // A short narrow card (two to a row) shows a shorter note: two lines and their two cards.
  // Wide cards: the whole note, its cards in two columns to its right.
  const wide = width >= 640
  const n = wide ? NOTE_ALL.length : narrow && height < 320 ? 2 : narrow ? 3 : NOTE.length
  const lines = wide ? NOTE_ALL : NOTE_ALL.slice(2, 2 + n)
  const cards = wide ? CARDS_ALL : CARDS_ALL.slice(2, 2 + n)
  const sweep = n === 4 ? SWEEP : 520 + 440 * (n - 1) + 400
  const script = useMemo(() => makeScript(n), [n])
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ line: 0, scanning: false }}
      poster={{ line: n, scanning: false }}
      play="once"
      script={script}
      className={`mw-scan${narrow ? ' is-narrow' : ''}${n === 2 ? ' is-short' : ''}${wide ? ' is-wide' : ''}`}
    >
      {(s) => (
        <>
          <div className="sc-note">
            <div className="sc-laser" data-on={s.scanning || undefined} style={{ animationDuration: `${sweep}ms`, ['--sweep' as string]: `${n * 30 + 30}px` }} />
            {lines.map((text, i) => (
              <p key={i} data-read={s.line > i || undefined}>
                {text}
              </p>
            ))}
          </div>
          <div className="sc-cards">
            {cards.map((c, i) => (
              <div key={c.title} className="sc-card" data-in={s.line > i || undefined}>
                <span className={`sc-tile${c.no ? ' sc-tile--no' : ''}`}>{c.no ? <Glyph name="cross-circle" /> : <ColorIcon name={c.icon!} />}</span>
                <div className="sc-text">
                  <b>{c.title}</b>
                  <small>{c.detail}</small>
                </div>
              </div>
            ))}
          </div>
        </>
      )}
    </Stage>
  )
}
