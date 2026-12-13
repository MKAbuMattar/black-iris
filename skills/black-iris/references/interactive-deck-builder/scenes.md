# Scenes

One canvas and one `WebGLRenderer` sit behind the slides. The current slide's scene is
drawn inside its `[data-scene-host]` box (scissored viewport, camera aspect matched each
frame), or across the whole stage when the slide has no host. A hosted scene gets the
`--surface` color as background. Scenes build on first use and keep their state.

## Contract

Add a factory to `library` in `scenes.js`; the key is the slide's `data-scene`.

```javascript
library.flow = ({ report, reduced }) => {
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(40, 1, 0.1, 100);
  return {
    scene, camera,
    tick(dt, t) {},              // every frame, seconds
    tint(color) {},              // slide accent as THREE.Color; drive every accent surface
    pick(ndc) {},                // optional: pointer down on the host, -1..1
    actions: { reset() {} },     // optional: [data-action] buttons; R calls reset
    inputs: { load(v) {} },      // optional: [data-input] fields, value as a number
    sync() {},                   // optional: report current state on slide entry
    ambient: true,               // optional: frozen under prefers-reduced-motion
  };
};
```

`report({ up: 24 })` writes `24` into `[data-stat="up"]` and sets `[data-input="up"]` on
the current slide, so a reset can move its slider back. No wiring code goes in
`presentation.js`.

## Slide markup

```html
<section class="slide" data-layout="split" data-section="Part two" data-color="green" data-scene="flow">
  <div class="copy">
    <h2>Claim</h2>
    <div class="controls">
      <button type="button" data-action="send">Send one</button>
      <label>Load <input type="range" min="0" max="100" data-input="load" /></label>
      <button type="button" data-expand aria-pressed="false">Expand</button>
    </div>
    <dl class="tiles"><div><dt>In flight</dt><dd data-stat="inflight">0</dd></div></dl>
  </div>
  <div class="scene-host" data-scene-host></div>
  <aside class="notes"><p>What to click, what to point at.</p></aside>
</section>
```

Expand (`E` or `[data-expand]`) gives the host the whole stage and folds `.controls` and
`.tiles` into a bottom bar; Esc or leaving the slide collapses it. A panel that needs a
different bar gets rules under `.slide.is-expanded[data-scene="<key>"]`.

Shipped: `terrain` and `rings` (backdrops; `rings` also takes a `speed` input) and
`knockout` (click to remove, timed respawn, `burst` and `reset`). Replace them per deck.

## Rules

- No allocation in `tick`: declare vectors and temporaries once. Pool particles.
- Call `report` when state changes, not every frame.
- A scene with a moving offset (`scene.position.y = 3`) converts targets with
  `worldToLocal` before scene-local objects aim at them.
- Guard sequenced actions against a second press.
- Under reduced motion, start interactive scenes still and move only on input.

## Recipes

| Question | Shape | Extra API | Tiles |
|---|---|---|---|
| How fast is X vs Y? | Lanes, one marker each, finish line | `actions.start` | progress, leader, time |
| What happens as X moves through Y? | Stations in a line; pooled particles step between them | `actions.send`, `burst` | per-stage count, in flight |
| What if X fails? | Grid of targets; `pick` removes one, a timer restores it | `pick` | standing, removed |
| How big can X get? | Container fills one item per press up to a cap | `actions.add` | count, fill % |
| How does X react to demand? | Slider sets load; a loop moves count toward `ceil(load / 25)` | `inputs.load` | load, units, target |
| What connects to what? | Force graph: repel, spring edges, damp 0.9 per frame | `pick` to drag | nodes, edges |
| How does X behave over time? | `base + amp * sin(t * freq)` against a capacity | `inputs.capacity` | load, served, dropped |
| Which items fall in which group? | Grouped nodes; a filter fades the rest to 0.1 | `actions.<group>` | total, per group |
| What if a host dies? | Its items arc to survivors on a raised quadratic Bezier | `pick` | alive, in flight |
| A vs B on the same data | Two groups at x = -4 and +4 | | metric per side, delta |

Force graphs are O(N^2): fine to about 100 nodes; clamp distance squared at 0.01. When
removing finished items mid-loop, iterate backwards. A scene that is striking but
unrelated to its slide's concept gets cut.
