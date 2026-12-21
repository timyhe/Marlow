# Marlow website

Static marketing site: plain HTML, CSS and ES modules, with no build step and no dependencies.

```
index.html        The page
privacy.html      Privacy policy, written from what the app and backend actually store
css/site.css      Tokens mirror Marlow/App/Theme.swift; rules follow DESIGN.md (flat fills, layered card shadow, 0.5px hairlines, springs, press shrink)
js/art.js         The sitting dog (awake or asleep) and colored icons, ported from SittingDog.swift and ColorIcons.swift
js/site.js        Hero Activity screen (rebuilt from ActivityView.swift), stickers, the "Coming soon" QR panel (placeholder art until there's an App Store link), demos (claim, contacts stack, door code, feed, note scan), scroll reveals, and the Safari edge-strip colors (<html>/<body> and theme-color follow the page colors at the viewport's top and bottom edges)
assets/icons      Copied from design/icons-solid (tinted with CSS masks), plus siren-fill.svg and cross-bold.svg (the cross at the chevrons' 2.25 stroke, for close buttons) drawn for the site
assets/fonts      AlloVariable.ttf, set at ROND 75 like the app
```

Run it locally with `python3 -m http.server 4173 --directory website` and open http://localhost:4173.

When the app's drawings, icons or colors change, update `js/art.js`, `assets/icons` and the tokens at the top of `css/site.css` to match.

## Share preview

Links to the site unfurl with `assets/share/marlow.mp4` (`og:video`) and `assets/share/marlow.jpg` (`og:image`, for apps that don't play video). Both are recorded from `share.html` (the dog over a wall of task cards getting done) by `scripts/record-share-video.swift`; its header has the command. Open `share.html` in a browser to watch the scene play, and re-record after changing it, the dog or the task cards.

## Hosting

`.github/workflows/pages.yml` publishes this folder to GitHub Pages on every push to `main` that touches `website/`. Pages has to be switched on once: Settings › Pages › Build and deployment › Source: GitHub Actions.

The handwriting font on the fridge note (Caveat) loads from Google Fonts.
