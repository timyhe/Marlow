import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import type { Act } from '../kit/act'
import { Glyph } from '../shared'
import './access.css'

// Trust, "Access that ends": a sitter's dates on a week strip. Once, on scroll-in, the range fills from
// the first day to the last, and the chip saying when access ends comes in under it.

type S = { filled: boolean }

async function script(a: Act<S>) {
  await a.wait(600)
  a.mark('fill')
  await a.set({ filled: true })
  await a.wait(1600)
}

const DAYS: [string, number][] = [['W', 10], ['T', 11], ['F', 12], ['S', 13], ['S', 14], ['M', 15], ['T', 16]]
const FIRST = 2, LAST = 5

export default function AccessDemo({ width = 340, height = 210 }: { width?: number; height?: number }) {
  return (
    <Stage<S> width={width} height={height} initial={{ filled: false }} poster={{ filled: true }} play="once" script={script} className="mw-access">
      {(s) => (
        <div className="ac-card">
          <div className="ac-who">
            <span className="ac-initial">A</span>
            <b>Alex</b>
            <span>Sitter</span>
          </div>
          <div className="ac-strip" style={{ ['--first' as string]: FIRST, ['--span' as string]: LAST - FIRST + 1 }}>
            <span className="ac-range" data-on={s.filled || undefined} />
            {DAYS.map(([d, n], i) => (
              <span key={n} className="ac-day" data-in={(i >= FIRST && i <= LAST) || undefined} data-on={s.filled || undefined}>
                <small>{d}</small>
                <b>{n}</b>
              </span>
            ))}
          </div>
          <span className="ac-chip" data-on={s.filled || undefined}>
            <Glyph name="calendar-clock" />
            Access ends Dec 15
          </span>
          <div className="ac-filler"><Bar w={140} h={8} r={4} /><Bar w={90} h={8} r={4} /></div>
        </div>
      )}
    </Stage>
  )
}
