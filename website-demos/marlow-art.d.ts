// website/js/art.js, loaded by the page; the build leaves it external.
declare module 'marlow-art' {
  export function colorIcon(name: string): string
  export function SittingDog(el: HTMLElement, opts?: { asleep?: boolean }): { setRunning(on: boolean): void }
}
