# Slide types

Copy each skeleton from `assets/interactive-deck-builder/templates/index.html`, which has one
of every type: title, divider, big-statement, framework, scene, code, recap, q-and-a. A deck
runs roughly 50 slides across 8-9 sections. Every slide is
`<section class="slide <type>" data-section="..." data-color="...">` plus an
`<aside class="notes">`, and optionally `data-scene="<name>"`.

- **Title** uses `data-scene="particles"`; **dividers** use `aurora`, **q-and-a**
  `aurora-soft`. These are the only shipped scenes.
- **Big statement**: at most 1-2 per section; they are the beats to land slowly.
- **Framework lists** take `.bullets.stagger` plus one of `.check`, `.cross`, `.numbered`,
  `.split-list` (items marked `.do` / `.dont`), or `.recap` (one line per section with
  `<span class="recap-dot <accent>">`, colored by its originating section).
- **Code**: add `highlight-lines` to the `pre.code-block` and each `->` lights the next line
  before the slide advances.
- **Scene**: `class="slide scene-slide has-fullscreen"`, the
  `<button class="fs-toggle" data-fs-toggle>` in the corner, and `data-scene` matching a key
  in the `scenes` map. Notes say what to click and what to point at.
