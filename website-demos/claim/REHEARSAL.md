# Rehearsal: claim tile

- **Gold copied:** `phone-touch` for the touch cursor and app-quick timing, `static-card` for the hero-plus-satellite crop. The first draft (a whole phone running off the top) was dropped for bento.md rule 3: a feature tile shows one component, and the page hero already has the phone.
- **Story:** a tap on "I'll do it" grows it into the "You're on it" banner in the same frame. Then Sam's avatar lands on the task's Activity card. It plays once on scroll-in, and the poster is the payoff.
- **Product truth:** the copy, sizes and springs come from `TaskSheets.swift` (claim morph), `Components.swift` › `IconTile` (18pt badge, 4pt overhang, 2pt ring) and `ActivityView.swift`. The day is tomorrow, so there's no Mark complete (the app hides it for future days).
- **Film:** `film.mjs --gate` on `http://localhost:4173/#features --select '#claim-demo'` at 1280 and 390. Both print `rehearsal passed` with no fault lines. Coverage is marked inconclusive only because of one ~28ms sampling gap.
- **Not checked:** reduced motion (the poster should show the payoff), dark mode (the site has none), Safari rendering of `text-box: trim-both`, and widths between 680 and 1000 (two-column bento).
