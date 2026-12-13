import { useMemo, useState } from 'react'
import type { CSSProperties } from 'react'
import { colorIcon } from 'marlow-art'

// The site's icons sit beside the built file (website/js/demos → website/assets/icons). The path is
// built outside new URL() so Vite leaves it alone instead of treating it as an asset import.
const ICONS = new URL(/* @vite-ignore */ ['..', '..', 'assets', 'icons', ''].join('/'), import.meta.url).href

/** A one-color glyph from assets/icons, as the site's `.i` mask class draws it. */
export function Glyph({ name, className = '', style }: { name: string; className?: string; style?: CSSProperties }) {
  return <i className={`i ${className}`} style={{ ['--src' as string]: `url(${ICONS}${name}.svg)`, ...style } as CSSProperties} />
}

// colorIcon() gives each drawing fresh gradient and clip ids. Each icon on the page draws once and keeps
// its markup (a re-render then keeps the same svg node, no pop); two icons never share ids, or the
// second would paint with the first one's gradients.
export const useColorIcon = (name: string) => useMemo(() => colorIcon(name), [name])

/** One of the app's colored task icons (website/js/art.js). */
export function ColorIcon({ name, className }: { name: string; className?: string }) {
  return <span className={className} dangerouslySetInnerHTML={{ __html: useColorIcon(name) }} />
}

/**
 * After a stage's one-time show, the visitor's own state: it follows the script's state until the
 * first tap or drag, then keeps what they did. `set` takes the current value and returns the next.
 */
export function useOwn<T>(from: T): [T, (next: (v: T) => T) => void] {
  const [own, setOwn] = useState<T | null>(null)
  const v = own ?? from
  return [v, (next) => setOwn((o) => next(o ?? from))]
}
