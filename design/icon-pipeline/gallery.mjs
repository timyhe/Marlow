// Writes ../icon-gallery.html: every icon in ../icons-solid, by name, at 64, 18 and 28 px.
import { readdirSync, readFileSync, writeFileSync } from "node:fs";
const dir = new URL("../icons-solid/", import.meta.url);
const names = readdirSync(dir).filter((f) => f.endsWith(".svg")).map((f) => f.slice(0, -4)).sort();
const svg = (n) => `<svg viewBox="0 0 24 24"><path d="${readFileSync(new URL(`${n}.svg`, dir), "utf8").match(/ d="([^"]+)"/)[1]}"/></svg>`;
const tile = (n) => `<figure><div class="big">${svg(n)}</div><div class="small">${svg(n)}${svg(n)}</div><figcaption>${n}</figcaption></figure>`;
writeFileSync(new URL("../icon-gallery.html", import.meta.url), `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Marlow Icons</title>
<style>:root{--bg:#f7f7f7;--card:#fff;--ink:#1c1c1e;--mute:#8e8e93;--line:#e5e5ea}
@media (prefers-color-scheme:dark){:root{--bg:#000;--card:#1c1c1e;--ink:#f2f2f7;--mute:#8e8e93;--line:#2c2c2e}}
body{margin:0;padding:24px 16px;background:var(--bg);color:var(--ink);font:14px -apple-system,system-ui,sans-serif}
h1{font-size:22px;margin:0 0 4px}p{color:var(--mute);margin:0 0 20px}
main{display:grid;grid-template-columns:repeat(auto-fill,minmax(132px,1fr));gap:10px}
figure{margin:0;background:var(--card);border:1px solid var(--line);border-radius:16px;padding:14px 8px 10px;display:flex;flex-direction:column;align-items:center;gap:8px}
svg{fill:currentColor;display:block}.big svg{width:64px;height:64px}.small{display:flex;gap:12px;align-items:center}.small svg:first-child{width:18px;height:18px}.small svg:last-child{width:28px;height:28px}
figcaption{font:12px ui-monospace,Menlo,monospace;color:var(--mute);text-align:center;word-break:break-all}</style>
<h1>Marlow icons · solid set</h1><p>${names.length} icons. Each one is shown at 64, 18 and 28 px. Ask for changes by name.</p><main>${names.map(tile).join("")}</main>`);
console.log(names.length, "icons in gallery");
