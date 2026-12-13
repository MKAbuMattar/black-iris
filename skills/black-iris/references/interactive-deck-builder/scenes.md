# Scenes

One `WebGLRenderer` sits behind the slides; the current scene draws inside its
`[data-scene-host]` (scissored, aspect matched) or across the stage. Scenes build on first use
and keep state. Add a factory to `library` in `scenes.js`, keyed by `data-scene`:

```javascript
library.flow = ({ report, reduced }) => {
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(40, 1, 0.1, 100);
  return {
    scene, camera,
    tick(dt, t) {},              // every frame, seconds
    tint(color) {},              // slide accent as THREE.Color
    pick(ndc) {},                // optional: pointer down on the host, -1..1
    actions: { reset() {} },     // optional: [data-action] buttons; R calls reset
    inputs: { load(v) {} },      // optional: [data-input] fields, as a number
    sync() {},                   // optional: report state on slide entry
    ambient: true,               // optional: frozen under reduced motion
  };
};
```

`report({ up: 24 })` writes `[data-stat="up"]` and sets `[data-input="up"]`. Controls go in a
`.controls` div (`data-action`, `data-input`, `data-expand`) with `dl.tiles` of `dd[data-stat]`;
no wiring in `presentation.js`. Expanded overrides go under
`.slide.is-expanded[data-scene="<key>"]`. Shipped: `terrain`, `rings` (`speed` input),
`knockout` (`burst`, `reset`); replace per deck.

Rules: no allocation in `tick`; pool particles; `report` on change, not per frame; a scene with
a moved origin converts targets with `worldToLocal`; guard sequenced actions against a second
press; under reduced motion start still. Force graphs are O(N^2): fine to ~100 nodes, clamp
distance squared at 0.01. Remove items mid-loop iterating backwards. Cut a striking scene that
does not match its slide's concept.
