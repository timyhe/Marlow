import { Stage } from '../kit/stage'
import type { Act } from '../kit/act'
import { Glyph } from '../shared'
import './device.css'

// Trust, "Notes stay on the phone": a handwritten care note, and the badge that says it was read on this
// phone. Once, on scroll-in, the badge comes in at the top of the note.

type S = { read: boolean }

async function script(a: Act<S>) {
  await a.wait(700)
  a.mark('read')
  await a.set({ read: true })
  await a.wait(1500)
}

export default function DeviceDemo({ width = 340, height = 210 }: { width?: number; height?: number }) {
  return (
    <Stage<S> width={width} height={height} initial={{ read: false }} poster={{ read: true }} play="once" script={script} className="mw-device">
      {(s) => (
        <div className="dv-note">
          <span className="dv-badge" data-on={s.read || undefined}>
            <Glyph name="shield-check" />
            Read on this phone
          </span>
          <p>Milo ~ 1 scoop am &amp; pm</p>
          <p>walk before 9, he whines!</p>
          <p>spare key w/ Jo next door</p>
        </div>
      )}
    </Stage>
  )
}
