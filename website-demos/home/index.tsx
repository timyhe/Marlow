import type React from 'react'
import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import { Phone } from '../kit/phone'
import { Roll } from '../kit/motion/Roll'
import { Count } from '../kit/motion/Count'
import type { Act } from '../kit/act'
import { ColorIcon, Glyph } from '../shared'
import './home.css'

// "On your home screen": Marlow's medium Upcoming tasks widget (MarlowWidget/UpcomingTasksWidget.swift)
// at the top of a phone's home screen. The phone (the kit's, at true points) stands a gutter below the
// copy and runs off the card's bottom edge; the apps under the widget are cut by it.
// One thing happens, once, on scroll-in: a tap on Fresh water's box fills it and draws the check, the
// detail becomes "Done at 8:15 AM" and the count in the header rolls from 2/6 to 3/6.
// App icons are iOS's own (website/assets/ios), labels are blank pills so the eye stays on the widget.
// Likewise the second task is skeleton: the words are Marlow, the count and the row being ticked.

type S = { done: boolean }

async function script(a: Act<S>) {
  await a.wait(800)
  a.mark('tick')
  await a.click('box')
  await a.set({ done: true })
  await a.wait(1800)
}

const ASSETS = new URL(/* @vite-ignore */ ['..', '..', 'assets', ''].join('/'), import.meta.url).href
const APPS = ['app-icon.png', 'cal', 'ios/photos.png', 'ios/maps.png', 'ios/messages.png', 'ios/health.png', 'ios/reminders.png', 'ios/safari.png']

// The widget is 338 x 158 pt; the grid below it shares its width.
const W = 338

export default function HomeDemo({ width = 350, height = 342 }: { width?: number; height?: number }) {
  // The phone keeps the card's gutter at the sides of a narrow card, and stops growing at 300.
  const pw = Math.min(300, width - 56)
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ done: false }}
      poster={{ done: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 40, y: height - 30 }, style: 'touch' }}
      className="mw-home"
    >
      {(s) => (
        <Phone width={pw} className="hm-phone" wallpaper="linear-gradient(170deg, #fdf3e7 0%, #fbe3d1 55%, #f5d3c2 100%)" style={{ left: (width - pw) / 2 }}>
        <div className="hm-screen" style={{ width: W }}>
          <div className="hm-widget">
            <div className="hm-head">
              <i className="hm-wordmark" role="img" aria-label="Marlow" style={{ '--src': `url(${ASSETS}wordmark.svg)` } as React.CSSProperties} />
              <span className="hm-count">
                <Count value={s.done ? 3 : 2} />/6
              </span>
            </div>
            <div className="hm-rows">
              <div className="hm-row" data-done={s.done || undefined}>
                <span className="hm-tile"><ColorIcon name="drop" /></span>
                <div className="hm-text">
                  <b>Fresh water</b>
                  <small>
                    <span className="hm-check"><Glyph name="check-circle" /></span>
                    <Roll>{s.done ? 'Done at 8:15 AM' : '8:15 AM'}</Roll>
                  </small>
                </div>
                <span className="hm-box" data-target="box">
                  <svg viewBox="0 0 24 24" aria-hidden><path pathLength="1" d="M5 12.5L9.6 17L19 7.5" /></svg>
                </span>
              </div>
              {/* The next task as skeleton (stageshow's standard fidelity): only the row being ticked carries words. */}
              <div className="hm-row hm-skel" aria-hidden>
                <span className="hm-tile" />
                <div className="hm-text">
                  <Bar w={84} h={10} r={5} />
                  <Bar w={60} h={8} r={4} />
                </div>
                <span className="hm-box" />
              </div>
            </div>
          </div>
          <div className="hm-grid">
            {APPS.map((app) =>
              app === 'cal' ? (
                <span key={app} className="hm-app" data-dim>
                  <span className="hm-icon hm-cal"><small>Fri</small><b>11</b></span>
                  <i />
                </span>
              ) : (
                <span key={app} className="hm-app" data-dim={app !== 'app-icon.png' || undefined}>
                  <img className="hm-icon" src={ASSETS + app} alt="" />
                  <i />
                </span>
              ),
            )}
          </div>
        </div>
        </Phone>
      )}
    </Stage>
  )
}
