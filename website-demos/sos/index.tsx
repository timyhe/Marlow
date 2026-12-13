import { Stage } from '../kit/stage'
import type { Act } from '../kit/act'
import { Roll } from '../kit/motion/Roll'
import { Glyph, useOwn } from '../shared'
import { Bar } from '../kit/window'
import './sos.css'

// "In an emergency": the vet, the owner and the nearest ER, each a tap from a call. Once, on
// scroll-in, a tap on the ER's phone button starts a call: the button turns green and rings, and the
// number rolls to "Calling…". Real strings throughout.

type S = { calling: boolean; done: boolean }

async function script(a: Act<S>) {
  await a.wait(700)
  a.mark('call')
  await a.click('call')
  await a.set({ calling: true })
  await a.wait(1600)
  await a.set({ done: true })
}

const HANDSET = 'M8.6 2.625C9.665 2.625 10.375 3.158 10.73 4.223L11.735 7.439C12.071 8.446 11.808 9.294 10.947 9.983L10.101 10.648C10.868 12.049 11.951 13.132 13.352 13.899L14.012 13.059C14.704 12.194 15.559 11.931 16.577 12.27L19.761 13.265C20.837 13.623 21.375 14.335 21.375 15.4L21.375 16.5C21.375 17.842 20.898 18.99 19.944 19.944C18.99 20.898 17.842 21.375 16.5 21.375C12.658 21.375 9.385 20.023 6.681 17.319C3.977 14.615 2.625 11.342 2.625 7.5C2.625 6.158 3.102 5.01 4.056 4.056C5.01 3.102 6.158 2.625 7.5 2.625Z'

/** The handset with three waves that light one after another and go out together, like a phone ringing. */
function Ringing() {
  const arc = (r: number) => `M14.4 ${9.6 - r}A${r} ${r} 0 0 1 ${14.4 + r} 9.6`
  return (
    <svg className="so-ring" viewBox="0 0 24 24" aria-hidden>
      <path d={HANDSET} fill="currentColor" transform="translate(-1.6 1.6) scale(0.92)" />
      {[2.6, 5, 7.4].map((r, i) => (
        <path key={r} className="so-wave" d={arc(r)} style={{ animationDelay: `${i * 180}ms` }} />
      ))}
    </svg>
  )
}

function Contact({ tile, name, sub, call, calling, onCall }: { tile: React.ReactNode; name: string; sub: React.ReactNode; call?: boolean; calling?: boolean; onCall?: () => void }) {
  return (
    <div className="so-row">
      {tile}
      <div className="so-text">
        <b>{name}</b>
        <span>{sub}</span>
      </div>
      <span className="so-call" data-target={call ? 'call' : undefined} data-on={calling || undefined} onClick={onCall}>
        {calling ? <Ringing /> : <Glyph name="phone" />}
      </span>
    </div>
  )
}

export default function SosDemo({ width = 370, height = 256 }: { width?: number; height?: number }) {
  return (
    <Stage<S> width={width} height={height} initial={{ calling: false, done: false }} poster={{ calling: true, done: true }} play="once" script={script} cursor={{ at: { x: width - 60, y: height - 20 }, style: 'touch' }} className="mw-sos">
      {(s) => <List s={s} />}
    </Stage>
  )
}

/** The list. After the show, the ER's button is the visitor's: tap to hang up, tap again to call. */
function List({ s }: { s: S }) {
  const [calling, setCalling] = useOwn(s.calling)
  return (
      <div className="so-list" data-live={s.done || undefined}>
        <Contact tile={<span className="so-tile so-tile--red"><Glyph name="cross-box" /></span>} name="Elm Street Vets" sub="Okay to treat Milo" />
        <Contact tile={<span className="so-tile so-initial" style={{ background: 'var(--purple)' }}>S</span>} name="Sam Rivera" sub="(555) 010-4821" />
        <Contact
          tile={<span className="so-tile so-tile--red"><Glyph name="siren-fill" /></span>}
          name="City Animal ER"
          sub={<Roll>{calling ? 'Calling…' : '24/7 · (555) 010-9900'}</Roll>}
          call
          calling={calling}
          onCall={s.done ? () => setCalling((v) => !v) : undefined}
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
  )
}
