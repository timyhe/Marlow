import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import { Roll } from '../kit/motion/Roll'
import type { Act } from '../kit/act'
import { Glyph, useOwn } from '../shared'
import './getting-in.css'

// "Getting in": the home access card (CareDetails.swift, KeyValueRow in Components.swift), at real
// size, pinned to the copy's gutters and running off the card's bottom edge.
// One thing happens, once, on scroll-in: a tap on the eye shows the lockbox code, the dots
// rolling into digits, the eye turning into the crossed-out eye that hides it again.
// Real strings: Address, Lockbox code, Wi-Fi and their values. The notes row is filler.

type S = { shown: boolean; done: boolean }

async function script(a: Act<S>) {
  await a.wait(800)
  a.mark('reveal')
  await a.click('eye')
  await a.set({ shown: true })
  await a.wait(1600)
  await a.set({ done: true })
}

function Row({ icon, label, children, action }: { icon: string; label: string; children: React.ReactNode; action?: React.ReactNode }) {
  return (
    <div className="gi-row">
      <Glyph name={icon} className="gi-icon" />
      <div className="gi-text">
        <div className="gi-label">{label}</div>
        <div className="gi-value">{children}</div>
      </div>
      {action}
    </div>
  )
}

export default function GettingInDemo({ width = 300, height = 342 }: { width?: number; height?: number }) {
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ shown: false, done: false }}
      poster={{ shown: true, done: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 40, y: height - 40 }, style: 'touch' }}
      className="mw-gettingin"
    >
      {(s) => <Card s={s} />}
    </Stage>
  )
}

/** The card. After the show, the eye is the visitor's: tap to hide the code, tap again to show it. */
function Card({ s }: { s: S }) {
  const [shown, setShown] = useOwn(s.shown)
  return (
      <div className="gi-card" data-live={s.done || undefined}>
        <Row icon="map-pin" label="Address" action={<span className="gi-act"><Glyph name="copy" /></span>}>
          418 Juniper St, Apt 3
        </Row>
        <Row
          icon="lock"
          label="Lockbox code"
          action={
            <span className="gi-act gi-eye" data-target="eye" data-shown={shown || undefined} onClick={s.done ? () => setShown((v) => !v) : undefined}>
              <Glyph name="eye" className="gi-eye__open" />
              <Glyph name="eye-off" className="gi-eye__off" />
            </span>
          }
        >
          <span className="gi-code">
            <Roll>{shown ? '1934' : '••••'}</Roll>
          </span>
        </Row>
        <Row icon="wifi" label="Wi‑Fi">
          Juniper Guest
        </Row>
        <div className="gi-row">
          <Glyph name="note" className="gi-icon" />
          <div className="gi-text gi-filler">
            <Bar w={46} h={10} r={5} tone={3} />
            <Bar w={150} h={10} r={5} tone={2} />
            <Bar w={110} h={10} r={5} tone={2} />
          </div>
        </div>
      </div>
  )
}
