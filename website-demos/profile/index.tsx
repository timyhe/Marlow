import { Stage } from '../kit/stage'
import { Roll } from '../kit/motion/Roll'
import type { Act } from '../kit/act'
import { useRef, useState } from 'react'
import { ColorIcon, Glyph, useOwn } from '../shared'
import './profile.css'

// Step 1, "Make a profile": the species picker from the add-pet flow, then the starter routine Marlow
// suggests for that species. Once, on scroll-in, three taps: Cat, then Rabbit, then Dog. The first rises
// the routine in under the picker; each next one rolls its words to that species' routine. It ends on
// Dog (the poster). The second task peeks from under the card's edge.

type S = { pet: string | null; routine: boolean; done: boolean }

type Task = { icon: string; task: string; time: string }
// Each species' first two starter tasks; the second peeks from under the card's bottom edge.
const ROUTINES: Record<string, [Task, Task]> = {
  cat: [{ icon: 'bowl', task: 'Breakfast', time: '7:30 AM' }, { icon: 'litter', task: 'Scoop litter', time: '9:00 AM' }],
  rabbit: [{ icon: 'leaf', task: 'Fresh greens', time: '8:30 AM' }, { icon: 'drop', task: 'Fresh water', time: '9:00 AM' }],
  dog: [{ icon: 'walk', task: 'Morning walk', time: '7:00 AM' }, { icon: 'bowl', task: 'Breakfast', time: '7:30 AM' }],
  // Only tapped by visitors, after the show.
  bird: [{ icon: 'drop', task: 'Fresh water', time: '8:00 AM' }, { icon: 'bowl', task: 'Top up seed', time: '8:30 AM' }],
  fish: [{ icon: 'bowl', task: 'Feed flakes', time: '8:00 AM' }, { icon: 'drop', task: 'Check the water', time: '6:00 PM' }],
  tortoise: [{ icon: 'carrot', task: 'Veggies', time: '9:00 AM' }, { icon: 'drop', task: 'Warm soak', time: '10:00 AM' }],
  hamster: [{ icon: 'bowl', task: 'Top up food', time: '7:00 PM' }, { icon: 'drop', task: 'Fresh water', time: '7:30 PM' }],
  lizard: [{ icon: 'drop', task: 'Mist the tank', time: '8:00 AM' }, { icon: 'bowl', task: 'Feed crickets', time: '9:00 AM' }],
}
const ICONS = [...new Set(Object.values(ROUTINES).flatMap((r) => r.map((t) => t.icon)))]

/** One task row: its icon swaps inside the tile, its words roll to the new species'. */
function TaskRow({ t }: { t: Task }) {
  return (
    <div className="pf-row">
      <span className="pf-tile pf-tile--swap">
        {ICONS.map((icon) => (
          <span key={icon} className="pf-swap" data-on={icon === t.icon || undefined}><ColorIcon name={icon} /></span>
        ))}
      </span>
      <b><Roll>{t.task}</Roll></b>
      <span><Roll>{t.time}</Roll></span>
    </div>
  )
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
        <TaskRow t={r[0]} />
        <TaskRow t={r[1]} />
      </div>
    </>
  )
}
