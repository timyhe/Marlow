import { useLayoutEffect, useRef, useState } from 'react'
import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import type { Act } from '../kit/act'
import { ColorIcon, Glyph } from '../shared'
import './updates.css'

// Step 3, "Everyone's in the loop": the Updates sheet (Marlow/Activity/Updates.swift › NotificationsSheet),
// running off the card's bottom edge. One thing happens, once, on scroll-in: Jo's update arrives at the
// top, the rows below gliding down to make room (they move by a transform, never by layout).
// The rows past the third are filler, cut by the card's edge.

type S = { arrived: boolean }

async function script(a: Act<S>) {
  await a.wait(1000)
  a.mark('arrive')
  await a.set({ arrived: true })
  await a.wait(1800)
}

function Row({ icon, initial, color, title, ago, body, dot, rowRef, fresh }: { icon: string; initial: string; color: string; title: string; ago: string; body?: string; dot?: boolean; rowRef?: React.Ref<HTMLDivElement>; fresh?: boolean }) {
  return (
    <div ref={rowRef} className={`up-row${fresh !== undefined ? ' up-new' : ''}`} data-in={fresh || undefined}>
      <span className="up-icon"><ColorIcon name={icon} /></span>
      <div className="up-main">
        <span className="up-initial" style={{ background: color }}>{initial}</span>
        <div className="up-line">
          <div>
            <b>{title}</b> <span className="up-ago">{ago}</span>
            {body && <span className="up-body">{body}</span>}
          </div>
          {dot && <span className="up-dot" />}
        </div>
      </div>
    </div>
  )
}

export default function UpdatesDemo({ width = 340, height = 360 }: { width?: number; height?: number }) {
  // How far the list sits up before Jo's row arrives: that row's own height.
  const first = useRef<HTMLDivElement>(null)
  const [lift, setLift] = useState(0)
  // Measured live: the row's height can change after it first draws (fonts arriving, the card resizing).
  useLayoutEffect(() => {
    const row = first.current
    if (!row) return
    setLift(row.offsetHeight)
    const ro = new ResizeObserver(() => setLift(row.offsetHeight))
    ro.observe(row)
    return () => ro.disconnect()
  }, [])
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ arrived: false }}
      poster={{ arrived: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 40, y: height - 30 }, style: 'touch' }}
      className="mw-updates"
    >
      {(s) => (
        <div className="up-sheet">
          <div className="up-bar">
            <b>Updates</b>
            <span className="up-close"><Glyph name="cross-bold" /></span>
          </div>
          <div className="up-list">
            {/* Jo's row lands at the top on its own; the rows below glide down by its height. */}
            <Row rowRef={first} fresh={s.arrived} icon="comb" initial="J" color="var(--pink)" title="Jo did Brushing" ago="now" dot />
            <div className="up-track" style={{ transform: s.arrived ? `translateY(${lift}px)` : 'none' }}>
              <Row icon="paper-plane" initial="A" color="var(--teal)" title="Alex posted an update" ago="2m" body="Napping in the sun after the park." dot />
              {[0, 1, 2].map((i) => (
                <div key={i} className="up-row up-row--filler">
                  <span className="up-icon" />
                  <div className="up-main">
                    <span className="up-initial" />
                    <div className="up-bars"><Bar w={120} h={8} r={4} /><Bar w={84} h={8} r={4} /></div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      )}
    </Stage>
  )
}
