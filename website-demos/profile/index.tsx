import { Stage } from '../kit/stage'
import { Bar } from '../kit/window'
import { Roll } from '../kit/motion/Roll'
import type { Act } from '../kit/act'
import { useRef, useState } from 'react'
import { ColorIcon, Glyph, useOwn } from '../shared'
import './profile.css'

// Step 1, "Make a profile": the species picker from the add-pet flow, then the starter routine Marlow
// suggests for that species. Once, on scroll-in, three taps: Cat, then Rabbit, then Dog. The first rises
// the routine in under the picker; each next one rolls its words to that species' routine. It ends on
// Dog (the poster). The routine's rows after the first are filler, cut by the card's edge.

type S = { pet: string | null; routine: boolean; done: boolean }

const ROUTINES: Record<string, { plural: string; icon: string; task: string; time: string }> = {
  cat: { plural: 'cats', icon: 'bowl', task: 'Breakfast', time: '7:30 AM' },
  rabbit: { plural: 'rabbits', icon: 'leaf', task: 'Fresh greens', time: '8:30 AM' },
  dog: { plural: 'dogs', icon: 'walk', task: 'Morning walk', time: '7:00 AM' },
  // Only tapped by visitors, after the show.
  bird: { plural: 'birds', icon: 'drop', task: 'Fresh water', time: '8:00 AM' },
  fish: { plural: 'fish', icon: 'bowl', task: 'Feed flakes', time: '8:00 AM' },
  tortoise: { plural: 'tortoises', icon: 'carrot', task: 'Veggies', time: '9:00 AM' },
  hamster: { plural: 'hamsters', icon: 'bowl', task: 'Top up food', time: '7:00 PM' },
  lizard: { plural: 'lizards', icon: 'drop', task: 'Mist the tank', time: '8:00 AM' },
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
  await a.set({ done: true })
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
      initial={{ pet: null, routine: false, done: false }}
      poster={{ pet: 'dog', routine: true, done: true }}
      play="once"
      script={script}
      cursor={{ at: { x: width - 40, y: height - 30 }, style: 'touch' }}
      className="mw-profile"
    >
      {(s) => <Picker s={s} />}
    </Stage>
  )
}

/** The picker and its routine. After the show, any pet can be tapped and the routine follows it. */
function Picker({ s }: { s: S }) {
  const [v, set] = useOwn({ pet: s.pet, routine: s.routine })
  const r = ROUTINES[v.pet ?? 'cat']
  // The press shrink, held at least 120ms so a quick tap still shows it (the app's HeldPress).
  const [down, setDown] = useState<string | null>(null)
  const at = useRef(0)
  const press = (id: string) => { at.current = performance.now(); setDown(id) }
  const lift = () => { setTimeout(() => setDown(null), Math.max(0, 120 - (performance.now() - at.current))) }
  return (
    <>
      <div className="pf-grid" data-live={s.done || undefined}>
        {PETS.map(([id, label]) => (
          <span
            key={id}
            className="pf-pet"
            data-on={v.pet === id || undefined}
            data-down={down === id || undefined}
            onPointerDown={s.done ? () => press(id) : undefined}
            onPointerUp={s.done ? lift : undefined}
            onPointerLeave={s.done && down === id ? lift : undefined}
            data-target={['cat', 'rabbit', 'dog'].includes(id) ? id : undefined}
            onClick={s.done ? () => set(() => ({ pet: id, routine: true })) : undefined}
          >
            <span className="pf-tile-pet"><Glyph name={id} className="pf-glyph" /></span>
            <span className="pf-name">{label}</span>
          </span>
        ))}
      </div>
      <div className="pf-routine" data-in={v.routine || undefined}>
        <div className="pf-head">
          <Glyph name="clipboard" className="pf-spark" />
          <Roll>{`Starter routine for ${r.plural}`}</Roll>
        </div>
        <div className="pf-row">
          <span className="pf-tile pf-tile--swap">
            {[...new Set(Object.values(ROUTINES).map((x) => x.icon))].map((icon) => (
              <span key={icon} className="pf-swap" data-on={icon === r.icon || undefined}><ColorIcon name={icon} /></span>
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
}
