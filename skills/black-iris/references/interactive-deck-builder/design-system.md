# Design system

Tokens, typography, and components live in `assets/interactive-deck-builder/templates/styles.css`;
read it for values. What it doesn't say:

- **Dark-first; emphasis by scale, not weight.** Lead-in words in bullets are the one 600
  weight; everything else stays 400 or lighter. Fonts: Geist and Geist Mono.
- **One accent per section**, set by `data-color` on the slide, exposed as `--accent`.
  It drives the kicker, the 3 px progress fill, highlighted code-line borders, the section
  label, and the aurora shader.

| Section role | Accent |
|---|---|
| Opening / closing | teal |
| Problem / pain | red |
| Decisions, when to use | purple |
| Why we need it | amber |
| Fundamentals / mechanics | green |
| Security / scale | blue |
| Cloud / infra | cyan |
| Live / real data | rose |
| Registry / artifacts | deep-purple |

- **Layout.** Slides are absolutely positioned inside the deck; only `.active` shows. One
  fixed `<canvas id="bg-canvas">` renders behind them (canvas z-index 0, deck 10). Scene
  slides use `.content-wrap.split.scene-wrap`: `.left` holds kicker, headline, subtitle,
  and `.scene-controls`; `.right` holds `.stats-panel` of `.stat` tiles and a `.scene-toast`.
  Fullscreen hides the narrative copy and collapses both into a bottom bar.
- **Components worth knowing**: `.bullets.stagger`, `.bullets.check` / `.cross` /
  `.numbered`, `.tier-grid.build` with `data-build="N"`, `.code-block.highlight-lines`,
  `.two-col-list` (lose / gain), `.evolution` (4-tile timeline), `.dashboard` / `.dash-tile`.
