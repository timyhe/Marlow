import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import { Toggle } from '../kit/controls/Toggle'
import type { Act } from '../kit/act'
import { useEffect } from 'react'
import { Glyph, useOwn } from '../shared'
import { codesLink } from '../codes-link'
import './codes.css'

// Trust, "Codes for chosen people": the door code, hidden, and who may see it. Once, on scroll-in, a tap
// turns Alex on; Jo stays off. The owner is always on. Alex's switch also puts the code on Alex's
// Getting in card beside this one (codes-link.ts).

type S = { alex: boolean; done: boolean }

async function script(a: Act<S>) {
  await a.wait(700)
  a.mark('allow')
  await a.click('alex')
  await a.set({ alex: true })
  await a.wait(1500)
  await a.set({ done: true })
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
    <Stage<S> width={width} height={height} initial={{ alex: false, done: false }} poster={{ alex: true, done: true }} play="once" script={script} cursor={{ at: { x: width - 40, y: height - 20 }, style: 'touch' }} className="mw-codes">
      {(s) => <Card s={s} />}
    </Stage>
  )
}

/** The card. After the show every switch is the visitor's, and the eye shows or hides the code. */
function Card({ s }: { s: S }) {
  const [v, set] = useOwn({ sam: true, alex: s.alex, jo: false, shown: false })
  const flip = (k: keyof typeof v) => (s.done ? () => set((o) => ({ ...o, [k]: !o[k] })) : undefined)
  useEffect(() => codesLink.set(v.alex), [v.alex])
  return (
    <div className="co-card" data-live={s.done || undefined}>
      <div className="co-code">
        <Glyph name="lock" className="co-lock" />
        <b>Lockbox code</b>
        <span className="co-dots" onClick={flip('shown')}>{v.shown ? '1934' : '••••'}</span>
      </div>
      <Person initial="S" color="var(--purple)" name="Sam"><Toggle on={v.sam} className="co-toggle" onClick={flip('sam')} /></Person>
      <Person initial="A" color="var(--teal)" name="Alex"><Toggle on={v.alex} className="co-toggle" data-target="alex" onClick={flip('alex')} /></Person>
      <Person initial="J" color="var(--pink)" name="Jo"><Toggle on={v.jo} className="co-toggle" onClick={flip('jo')} /></Person>
      <div className="co-person co-filler"><span className="co-initial" /><Bar w={80} h={8} r={4} /></div>
    </div>
  )
}
