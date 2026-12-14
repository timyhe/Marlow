import { useSyncExternalStore } from 'react'

// Getting in and Codes sit side by side in one card (site.css .stage-pair). Getting in is Alex's view of the
// home card, and Alex's switch on Codes decides whether the Lockbox code row is on it, as in the app, where
// someone without the codes permission never gets the code at all. Two React roots, so the switch is shared here.

let alex = false
const subs = new Set<() => void>()

export const codesLink = {
  get: () => alex,
  set(on: boolean) {
    if (on === alex) return
    alex = on
    subs.forEach((f) => f())
  },
  subscribe(f: () => void) {
    subs.add(f)
    return () => void subs.delete(f)
  },
}

/** Codes is only beside Getting in on wide cards: under 1001px site.css hides it, and Getting in stands alone. */
const PAIRED = '(min-width: 1001px)'
export const isPaired = () => matchMedia(PAIRED).matches
const onPaired = (f: () => void) => {
  const mq = matchMedia(PAIRED)
  mq.addEventListener('change', f)
  return () => mq.removeEventListener('change', f)
}

export const useAlexAllowed = () => useSyncExternalStore(codesLink.subscribe, codesLink.get)
export const usePaired = () => useSyncExternalStore(onPaired, isPaired)
