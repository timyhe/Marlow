import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import { Toggle } from '../kit/controls/Toggle'
import type { Act } from '../kit/act'
import { Glyph } from '../shared'
import './codes.css'

// Trust, "Codes for chosen people": the door code, hidden, and who may see it. Once, on scroll-in, a tap
// turns Alex on; Jo stays off. The owner is always on.

type S = { alex: boolean }

async function script(a: Act<S>) {
  await a.wait(700)
  a.mark('allow')
  await a.click('alex')
  await a.set({ alex: true })
  await a.wait(1500)
}

function Person({ initial, color, name, children }: { initial: string; color: string; name: string; children: React.ReactNode }) {
  return (
    <div className="co-person">
      <span className="co-initial" style={{ background: color }}>{initial}</span>
      <b>{name}</b>
      {children}
    </div>
  )
}

export default function CodesDemo({ width = 340, height = 210 }: { width?: number; height?: number }) {
  return (
    <Stage<S> width={width} height={height} initial={{ alex: false }} poster={{ alex: true }} play="once" script={script} cursor={{ at: { x: width - 40, y: height - 20 }, style: 'touch' }} className="mw-codes">
      {(s) => (
        <div className="co-card">
          <div className="co-code">
            <Glyph name="lock" className="co-lock" />
            <b>Door code</b>
            <span className="co-dots">••••</span>
          </div>
          <Person initial="S" color="var(--purple)" name="Sam"><Toggle on className="co-toggle" /></Person>
          <Person initial="A" color="var(--teal)" name="Alex"><Toggle on={s.alex} className="co-toggle" data-target="alex" /></Person>
          <Person initial="J" color="var(--pink)" name="Jo"><Toggle on={false} className="co-toggle" /></Person>
          <div className="co-person co-filler"><span className="co-initial" /><Bar w={80} h={8} r={4} /></div>
        </div>
      )}
    </Stage>
  )
}
