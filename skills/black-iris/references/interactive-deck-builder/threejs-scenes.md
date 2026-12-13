# Three.js scenes

How a scene plugs into the deck. Three.js fundamentals are outside this file.

## Factory contract

```javascript
function createMyScene() {
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(35, 1, 0.1, 100);
  let onChange = null;
  return {
    scene, camera,
    update(dt, time) {},        // every frame, seconds
    setColor(c) {},             // section accent, on every slide change
    setOnChange(cb) { onChange = cb; },  // optional: push state to the slide's tiles
    onPointerDown(ev) {},       // optional: its presence enables canvas clicks
    reset() {},                 // optional: the slide's Reset button
    teardown() {},              // optional: dispose on unload
  };
}
const scenes = { "my-scene": createMyScene() };   // built once, at load
```

The map holds instances, built once at load and kept. On slide change `activateScene` makes
the slide's scene active, calls `setColor(ACCENT[data-color])`, and the loop ticks `update`
on it only. One canvas and one `WebGLRenderer` for the whole deck; a canvas per scene
multiplies GPU memory.

- **`setColor` drives every accent surface** (particles, glows, emissive, lines). Skip it
  and every scene and aurora divider renders in the same color. Don't hardcode accents.
- **Call `onChange(state)` when state changes** so tiles update without polling.
- **No allocation inside `update`.** Declare `Vector3` and other temporaries once at
  creation; per-frame allocation stutters from GC.
- **The template never calls `teardown`.** A deck that rebuilds scenes on switch must call
  it and dispose every geometry, material, and texture (traverse, dispose any material value
  with `isTexture`) and remove window listeners; the shared renderer holds GPU buffers, so a
  missed dispose leaks across switches.
- **Scene-local vs world coordinates.** When a scene is offset (`scene.position.y = 3.5`),
  a target from `obj.getWorldPosition(wp)` needs `scene.worldToLocal(wp)` before a
  scene-local particle aims at it, or particles miss by the offset and never arrive.
- **Raycasting** maps the pointer from `canvas.getBoundingClientRect()` to NDC, then
  `raycaster.setFromCamera(mouse, camera)`.
