# Interactive Deck Builder

## When

A self-contained HTML deck: a 16:9 stage that scales to any window, nine layouts, three.js
scenes per concept, reveal steps, a presenter window, terminal playback, a speaker guide. Also
adding a slide, scene, or section to such a deck. Not for PowerPoint, Keynote, Google Slides,
or Markdown decks, and not for standalone three.js work. Ask for the narrative first if not
given: scene metaphors come from the story.

## Files

`bash interactive-deck-builder/new-deck.sh <topic>` creates `<topic>-presentation/` from
`assets/interactive-deck-builder/templates/`: `index.html` (one `section.slide` per slide,
never nested; pinned three.js import map), `styles.css`, `presentation.js` (no per-deck code),
`scenes.js` (edit per deck), `demo.js` (replace the placeholder runs for `D`). Serve the parent
with `python3 -m http.server 8765`. Lengths inside the stage are `cqw`/`cqh`.

## Slides

`<section class="slide" data-layout data-section data-color [data-scene]>` plus
`<aside class="notes">`. `data-color`: teal, red, amber, green, blue, rose; change it by
section mood, never twice in a row. Layouts: `title` (`p.kicker`, `h1`, `p.byline`),
`section` (`ul.agenda`), `statement` (`p.statement`, `p.attribution`), `split` (`div.copy` +
`figure.visual` or scene host), `code` (`pre.code[data-lines="1|2-3"]`, `ol.code-notes` one
`li` per group), `data` (`p.stat`, `dl.tiles`, `p.source`), `compare` (two `div.side`,
`data-pick` on the winner), `scene` (host + `div.panel`), `closing` (`ul.links`).
`[data-step]` children reveal one per press. At most five points per slide.

Keys: arrows, Space, PgUp/PgDn, Home, End; `O` overview, `S` notes, `P` presenter window,
`E` expand scene, `R` reset, `D` demo, `B` blank, `F` full screen, `?` help; `#7` opens slide 7.

## The work

- Data first: `references/interactive-deck-builder/data-sources.md`.
- Scenes: a concrete physical metaphor, one concept each:
  `references/interactive-deck-builder/scenes.md`.
- After any slide change: `python3 interactive-deck-builder/extract-speaker-notes.py
  <deck-dir>` regenerates `SPEAKER-GUIDE.md`.

## Done check

A passing build proves nothing about scenes. Open the deck at 1920x1080 and 1280x800: no
clipping; every `?` key works; steps reveal one per press and back lands fully built; `P`
windows stay synced; each scene takes the accent, responds to controls, resets with `R`,
ignores a fast double press, and `E` expands and collapses on Esc; reduced motion holds
backdrops still; above 30 fps; two scene slides survive switching back and forth; console
clean; with the network off only scenes blank. If one item still fails after three rounds of
fixes, stop and show the user what is broken.

## Gotchas

- The extractor matches `<section class="slide` literally, even in comments, and stops at the
  first `</section>`.
- Offline: point the import map at a local copy of three's `build/`.
- Discovery is read-only: no apply, delete, `DROP`, or push.
- Keep credentials, hostnames, and real names out of baked-in data.
