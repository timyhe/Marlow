import { Stage } from '../kit/stage'
import { Roll } from '../kit/motion/Roll'
import { Bar } from '../kit/window'
import type { Act } from '../kit/act'
import { Glyph } from '../shared'
import './invite.css'

// Step 2, "Invite the crew": the Care team list. One thing happens, once, on scroll-in: a tap on Invite
// adds Jo, the neighbor, as Invited; a moment later Jo opens the link and the badge turns to Joined.

type S = { jo: boolean; joined: boolean }

async function script(a: Act<S>) {
  await a.wait(700)
  a.mark('invite')
  await a.click('invite')
  await a.set({ jo: true })
  await a.wait(1100)
  await a.set({ joined: true })
  await a.wait(1600)
}

function Person({ initial, color, name, role, children, className, ...rest }: { initial: string; color: string; name: string; role: string; children?: React.ReactNode } & React.HTMLAttributes<HTMLDivElement>) {
  return (
    <div className={`iv-person${className ? ` ${className}` : ''}`} {...rest}>
      <span className="iv-initial" style={{ background: color }}>{initial}</span>
      <div className="iv-who">
        <div className="iv-name">{name}</div>
        <div className="iv-role">{role}</div>
      </div>
      {children}
    </div>
  )
}

export default function InviteDemo({ width = 340, height = 360 }: { width?: number; height?: number }) {
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ jo: false, joined: false }}
      poster={{ jo: true, joined: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 40, y: height - 30 }, style: 'touch' }}
      className="mw-invite"
    >
      {(s) => (
        <div className="iv-card">
          <div className="iv-head">
            <b>Care team</b>
            <span className="iv-invite" data-target="invite">
              <Glyph name="person-plus" className="iv-plus" />
              Invite
            </span>
          </div>
          <Person initial="S" color="var(--purple)" name="Sam" role="Owner" />
          <Person initial="A" color="var(--teal)" name="Alex" role="Sitter, Dec 12 to 15">
            <span className="iv-badge" data-green>Joined</span>
          </Person>
          <Person initial="J" color="var(--pink)" name="Jo" role="Neighbor" className="iv-person--new" data-in={s.jo || undefined}>
            <span className="iv-badge" data-green={s.joined || undefined}>
              <Roll>{s.joined ? 'Joined' : 'Invited'}</Roll>
            </span>
          </Person>
          {/* Filler under the list, so the card reads as one that goes on */}
          <div className="iv-person iv-filler">
            <span className="iv-initial" />
            <div className="iv-bars"><Bar w={72} h={8} r={4} /><Bar w={110} h={8} r={4} /></div>
          </div>
        </div>
      )}
    </Stage>
  )
}
