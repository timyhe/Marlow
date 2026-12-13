import { Stage } from '../kit/stage'
import type { Act } from '../kit/act'
import { Roll } from '../kit/motion/Roll'
import { Glyph } from '../shared'
import { Bar } from '../kit/window'
import './sos.css'

// "In an emergency": the vet, the owner and the nearest ER, each a tap from a call. Once, on
// scroll-in, a tap on the ER's phone button starts a call: the button turns green and rings, and the
// number rolls to "Calling…". Real strings throughout.

type S = { calling: boolean }

async function script(a: Act<S>) {
  await a.wait(700)
  a.mark('call')
  await a.click('call')
  await a.set({ calling: true })
  await a.wait(1600)
}

function Contact({ tile, name, sub, call, calling }: { tile: React.ReactNode; name: string; sub: React.ReactNode; call?: boolean; calling?: boolean }) {
  return (
    <div className="so-row">
      {tile}
      <div className="so-text">
        <b>{name}</b>
        <span>{sub}</span>
      </div>
      <span className="so-call" data-target={call ? 'call' : undefined} data-on={calling || undefined}>
        <Glyph name={calling ? 'phone-ringing' : 'phone'} />
      </span>
    </div>
  )
}

export default function SosDemo({ width = 370, height = 256 }: { width?: number; height?: number }) {
  return (
    <Stage<S> width={width} height={height} initial={{ calling: false }} poster={{ calling: true }} play="once" script={script} cursor={{ at: { x: width - 60, y: height - 20 }, style: 'touch' }} className="mw-sos">
      {(s) => (
        <div className="so-list">
          <Contact tile={<span className="so-tile so-tile--red"><Glyph name="cross-box" /></span>} name="Elm Street Vets" sub="Okay to treat Milo" />
          <Contact tile={<span className="so-tile so-initial" style={{ background: 'var(--purple)' }}>S</span>} name="Sam Rivera" sub="(555) 010-4821" />
          <Contact
            tile={<span className="so-tile so-tile--red"><Glyph name="siren-fill" /></span>}
            name="City Animal ER"
            sub={<Roll>{s.calling ? 'Calling…' : '24/7 · (555) 010-9900'}</Roll>}
            call
            calling={s.calling}
          />
          <div className="so-row so-filler">
            <span className="so-tile" />
            <div className="so-bars"><Bar w={110} h={8} r={4} /><Bar w={72} h={8} r={4} /></div>
          </div>
          <div className="so-row so-filler">
            <span className="so-tile" />
            <div className="so-bars"><Bar w={92} h={8} r={4} /><Bar w={124} h={8} r={4} /></div>
          </div>
        </div>
      )}
    </Stage>
  )
}
