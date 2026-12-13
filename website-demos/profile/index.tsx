import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import { Roll } from '../kit/motion/Roll'
import type { Act } from '../kit/act'
import { ColorIcon, Glyph } from '../shared'
import './profile.css'

// Step 1, "Make a profile": the species picker from the add-pet flow, then the starter routine Marlow
// suggests for that species. Once, on scroll-in, three taps: Cat, then Rabbit, then Dog. The first rises
// the routine in under the picker; each next one rolls its words to that species' routine. It ends on
// Dog (the poster). The routine's rows after the first are filler, cut by the card's edge.

type S = { pet: string | null; routine: boolean }

const ROUTINES: Record<string, { plural: string; icon: string; task: string; time: string }> = {
  cat: { plural: 'cats', icon: 'bowl', task: 'Breakfast', time: '7:30 AM' },
  rabbit: { plural: 'rabbits', icon: 'leaf', task: 'Fresh greens', time: '8:30 AM' },
  dog: { plural: 'dogs', icon: 'walk', task: 'Morning walk', time: '7:00 AM' },
}

async function script(a: Act<S>) {
  await a.wait(700)
  a.mark('pick')
  await a.click('cat')
  await a.set({ pet: 'cat' })
  await a.wait(320)
  await a.set({ routine: true })
  await a.wait(1100)
  await a.click('rabbit')
  await a.set({ pet: 'rabbit' })
  await a.wait(1100)
  await a.click('dog')
  await a.set({ pet: 'dog' })
  await a.wait(1600)
}

const PETS = [
  ['dog', 'Dog'],
  ['cat', 'Cat'],
  ['rabbit', 'Rabbit'],
  ['bird', 'Bird'],
  ['fish', 'Fish'],
  ['tortoise', 'Tortoise'],
  ['hamster', 'Hamster'],
  ['lizard', 'Lizard'],
] as const

export default function ProfileDemo({ width = 340, height = 360 }: { width?: number; height?: number }) {
  return (
    <Stage<S>
      width={width}
      height={height}
      initial={{ pet: null, routine: false }}
      poster={{ pet: 'dog', routine: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 40, y: height - 30 }, style: 'touch' }}
      className="mw-profile"
    >
      {(s) => {
        const r = ROUTINES[s.pet ?? 'cat']
        return (
        <>
          <div className="pf-grid">
            {PETS.map(([id, label]) => (
              <span key={id} className="pf-pet" data-on={s.pet === id || undefined} data-target={id in ROUTINES ? id : undefined}>
                <span className="pf-tile-pet"><Glyph name={id} className="pf-glyph" /></span>
                <span className="pf-name">{label}</span>
              </span>
            ))}
          </div>
          <div className="pf-routine" data-in={s.routine || undefined}>
            <div className="pf-head">
              <Glyph name="clipboard" className="pf-spark" />
              <Roll>{`Starter routine for ${r.plural}`}</Roll>
            </div>
            <div className="pf-row">
              <span className="pf-tile pf-tile--swap">
                {Object.values(ROUTINES).map((x) => (
                  <span key={x.icon} className="pf-swap" data-on={x.icon === r.icon || undefined}><ColorIcon name={x.icon} /></span>
                ))}
              </span>
              <b><Roll>{r.task}</Roll></b>
              <span><Roll>{r.time}</Roll></span>
            </div>
            <div className="pf-row pf-row--filler">
              <span className="pf-tile" />
              <Bar w={96} h={8} r={4} />
              <Bar w={52} h={8} r={4} style={{ marginLeft: 'auto' }} />
            </div>
          </div>
        </>
        )
      }}
    </Stage>
  )
}
