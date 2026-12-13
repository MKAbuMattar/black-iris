# Interactive Deck Builder

## When

A self-contained interactive HTML deck on any topic: Three.js scenes per concept, dark
theme with section accent colors, keyboard navigation and build steps, an optional CLI /
REPL playback modal, live-data tiles, and a generated speaker guide. Also adding a scene or
section to a deck built this way. Not for PowerPoint, Keynote, Google Slides, or Markdown
decks, and not for standalone Three.js work without a deck.

This entry teaches the integration pattern (scene registry, slide-driven scene switch,
accent sync). Three.js fundamentals and slide-writing craft are outside it. Ask for the
narrative before scaffolding if the user hasn't given one: metaphors come from the story.

## Structure

```
<deck-name>/
+-- index.html        # <section class="slide" data-section data-color [data-scene]> per slide
+-- styles.css        # design system: --accent-*, .slide, .scene-slide, .fullscreen-scene
+-- presentation.js   # slide controller, keyboard nav, build steps, PER-DECK WIRING
+-- scenes.js         # shared renderer, `scenes` map, one factory per data-scene name
+-- demo.js           # CLI / REPL playback simulator (optional)
+-- data/  code-examples/   # optional
+-- README.md  OUTLINE.md  SPEAKER-GUIDE.md
```

Scaffold with `bash interactive-deck-builder/new-deck.sh <topic>` (or copy
`assets/interactive-deck-builder/templates/`). The templates are the source of truth: every
slide type has a skeleton in `index.html` and the fullscreen CSS is in `styles.css`. Extend
them; don't refactor them speculatively. Serve
with `python3 -m http.server 8765` from the parent directory and open
`http://localhost:8765/<deck-name>/`.

## The work

- **Sections.** Map the story to ~6-9 sections, one accent each. Colors mark mood, not
  topic (red for problem, green for fundamentals, blue for scale); no color twice in a row.
  Role table: `references/interactive-deck-builder/design-system.md`.
- **Data, if any, before slides**: `references/interactive-deck-builder/data-sources.md`.
- **Slides**: `references/interactive-deck-builder/slide-types.md`. Speaker notes go inline
  in `<aside class="notes">` on every slide; the `S` panel and the guide both read them.
- **Scenes.** The templates ship only `particles` (title) and `aurora` / `aurora-soft`
  (dividers); every interactive scene is built per deck. Pick a concrete physical metaphor
  first (boxes filling a server, particles through gates); "a 3D representation of X" is
  not a scene yet. One concept per scene, roughly 150-300 lines. Recipes:
  `references/interactive-deck-builder/scene-recipes.md`. Factory contract:
  `references/interactive-deck-builder/threejs-scenes.md`. Slide wiring and build steps:
  `references/interactive-deck-builder/scene-wiring.md`.
- **Fullscreen toggle** on every scene slide:
  `references/interactive-deck-builder/fullscreen-scene-pattern.md`. The template's toggle
  JS and CSS disagree on class names; that file has the fix.
- **Demo entries** in `demo.js` (optional): arrays of `{ say }` and `{ run, out, status }`,
  opened with `D`. `demo.js` ships one placeholder walkthrough; replace it.
- **Speaker guide**: `python3 interactive-deck-builder/extract-speaker-notes.py <deck-dir>`
  after any slide-content change.

Style: at most five bullets per slide; visuals are Three.js, accents, and type, no stock
images or emoji; dividers and big statements stay still.

## Done check

A passing build proves nothing about the scenes, so open the deck in a browser and walk
`references/interactive-deck-builder/qa-checklist.md`. If the same item still fails after
three rounds of fixes, stop and show the user what is broken.

## Gotchas

- **The canvas has `pointer-events: none`** so clicks reach the slides; the framework turns
  it on only when the active scene exposes `onPointerDown`.
- **Data discovery is read-only.** Whatever the source, run only reads while authoring; no
  apply, delete, `DROP`, or push.
- **Baked-in data leaks.** Keep credentials, internal hostnames, and real customer or
  employee names out unless already public. For a deck meant to be reused, round
  fingerprint-specific numbers ("92 pods" becomes "~100 pods").
