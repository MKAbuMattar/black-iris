# Interactive Deck Builder

## When

A self-contained HTML deck on any topic: a 16:9 stage that scales to any window, nine
slide layouts, three.js scenes per concept, reveal steps, a presenter window, a terminal
playback demo, and a generated speaker guide. Also adding a slide, scene, or section to a
deck built this way. Not for PowerPoint, Keynote, Google Slides, or Markdown decks, and
not for standalone three.js work. Ask for the narrative before scaffolding if the user
hasn't given one: scene metaphors come from the story.

## Files

`bash interactive-deck-builder/new-deck.sh <topic>` creates `<topic>-presentation/` with
the five templates from `assets/interactive-deck-builder/templates/`, plus `README.md`,
`OUTLINE.md`, `assets/`, and `code-examples/`. Serve the parent directory with
`python3 -m http.server 8765` and open `http://localhost:8765/<topic>-presentation/`.

| File | Holds |
|---|---|
| `index.html` | One `section.slide` per slide (never nested), dialogs, the pinned three.js import map |
| `styles.css` | Tokens, the stage, one block per layout, the `paper` light theme |
| `presentation.js` | Keys, steps, overview, notes, presenter window, expand. No per-deck code |
| `scenes.js` | Renderer and the scene `library`; edit this per deck |
| `demo.js` | Terminal playback runs for `D`; replace the placeholder runs |

The stage is a size container and every length inside it is in `cqw`/`cqh`, so slides
scale without reflow from a laptop to a projector. The deck runs without three.js;
scenes load on demand.

## Slides

Each slide: `<section class="slide" data-layout data-section data-color [data-scene]>`
plus `<aside class="notes">`. `data-color` is one of teal, red, amber, green, blue, rose;
it sets `--accent` for the slide, the chrome, and the scene. Change color by section mood,
not on every slide, and not the same color twice in a row.

| Layout | Children |
|---|---|
| `title` | `p.kicker`, `h1`, `p.byline` |
| `section` | `h2`, `ul.agenda` |
| `statement` | `p.statement` (an `em` takes the accent), `p.attribution` |
| `split` | `div.copy` (h2, `p.lede`, `ul.points`, controls, tiles) and `figure.visual` or a scene host |
| `code` | `h2`, `pre.code[data-lines="1\|2-3\|5"]`, `ol.code-notes` with one `li` per group |
| `data` | `h2`, `p.stat` (`data` plus `span`), `dl.tiles`, `p.source` |
| `compare` | `h2`, two `div.side`; `data-pick` marks the recommended one |
| `scene` | a scene host filling the stage, `div.panel` with copy, controls, tiles |
| `closing` | `h2`, `p.lede`, `ul.links` |

`[data-step]` children reveal one per press; code groups light after them, each with its
note. Back from the next slide lands fully built. At most five points per slide; still
slides stay still.

## Keys

Right, Space, PgDn next; Left, PgUp back; Home, End; `O` overview of live thumbnails; `S`
notes drawer; `P` presenter window (notes, next slide, timer, synced both ways); `E`
expand the scene; `R` reset it; `D` demo; `B` blank; `F` full screen; `?` help. `#7` in
the URL opens slide 7.

## The work

- **Data before slides**, if the deck has any: `references/interactive-deck-builder/data-sources.md`.
- **Scenes**: pick a concrete physical metaphor first; "a 3D view of X" is not one yet.
  One concept per scene. Contract, HTML binding, recipes:
  `references/interactive-deck-builder/scenes.md`.
- **Speaker guide**: `python3 interactive-deck-builder/extract-speaker-notes.py <deck-dir>`
  after any slide change. It reads each slide's first `h1` or `h2` (else `.statement`),
  `p.kicker`, `p.lede`, `data-section`, `data-scene`, and the notes.

## Done check

A passing build proves nothing about scenes: open the deck and walk
`references/interactive-deck-builder/qa-checklist.md`. If one item still fails after three
rounds of fixes, stop and show the user what is broken.

## Gotchas

- **The extractor's slide regex** matches `<section class="slide` literally, including
  inside comments, and stops at the first `</section>`.
- **Offline**: the import map URL can point at a local copy of three's `build/` folder.
- **Discovery is read-only**: no apply, delete, `DROP`, or push while authoring.
- **Baked-in data leaks**: keep credentials, internal hostnames, and real customer or
  employee names out; round fingerprint-specific numbers for a reusable deck.
