import { useEffect, useState, type ComponentType } from 'react'
import { createRoot } from 'react-dom/client'
import ClaimDemo from './claim'
import GettingInDemo from './getting-in'
import HomeDemo from './home'
import MeetDemo from './meet'
import ScanDemo from './scan'
import ProfileDemo from './profile'
import InviteDemo from './invite'
import UpdatesDemo from './updates'
import AccessDemo from './access'
import CodesDemo from './codes'
import SosDemo from './sos'
import DeviceDemo from './device'

// Mounts each feature-card demo into its slot on website/index.html. A stage is drawn at its slot's
// own size (bento.md, rule 12: shown 1:1, never scaled), so it follows the card as the grid reflows.
// The slot's size comes from site.css; the stage sits inside it absolutely, so it never sizes it.
type Demo = ComponentType<{ width?: number; height?: number }>
const DEMOS: Record<string, Demo> = {
  'claim-demo': ClaimDemo,
  'gettingin-demo': GettingInDemo,
  'home-demo': HomeDemo,
  'meet-demo': MeetDemo,
  'scan-demo': ScanDemo,
  'profile-demo': ProfileDemo,
  'invite-demo': InviteDemo,
  'updates-demo': UpdatesDemo,
  'access-demo': AccessDemo,
  'codes-demo': CodesDemo,
  'sos-demo': SosDemo,
  'device-demo': DeviceDemo,
}

const size = (el: HTMLElement) => ({ width: Math.round(el.clientWidth) || 360, height: Math.round(el.clientHeight) || 342 })

function Host({ el, Demo }: { el: HTMLElement; Demo: Demo }) {
  const [box, setBox] = useState(() => size(el))
  useEffect(() => {
    const ro = new ResizeObserver(() => setBox(size(el)))
    ro.observe(el)
    return () => ro.disconnect()
  }, [el])
  return <Demo width={box.width} height={box.height} />
}

const fonts = Promise.all(['450 16px Allo', '600 24px Caveat'].map((f) => document.fonts.load(f))).catch(() => {})
// Never wait long: without the fonts the demos still draw, in the fallbacks.
Promise.race([fonts, new Promise((r) => setTimeout(r, 1500))]).then(() => {
  for (const [id, Demo] of Object.entries(DEMOS)) {
    const el = document.getElementById(id)
    if (el) createRoot(el).render(<Host el={el} Demo={Demo} />)
  }
})
