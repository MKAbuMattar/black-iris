# Scene recipes

Each recipe is a shape, not an implementation: pick the closest, fill in the deck's
metaphor, write the Three.js against the contract in
`references/interactive-deck-builder/threejs-scenes.md`. Every recipe exposes `setColor`,
`setOnChange`, and `reset`; the methods listed are the extra ones its controls call.

| Concept | Recipe | Shape | Extra methods | Stat tiles |
|---|---|---|---|---|
| How fast is X vs Y? | Race | N lanes, one marker each at its own speed, stop at a finish line | `start` | progress per lane, leader, elapsed |
| What happens as X moves through Y? | Particle flow | N stations in a line or arc; pooled particles step station to station, optional return path | `sendOne`, `sendBurst(n)` | per-stage throughput, in flight, done |
| What if X fails? | Click-to-destroy | Grid of targets; a raycast click hides one, a timer (~1200 ms) respawns it | `onPointerDown` | alive, kills, respawns |
| How big can X get? | Density / fill-up | Container; each increment spawns one item until `CAPACITY` | `add` | count / capacity, fill % |
| How does X react to demand? | Slider scaling | Slider sets load; a reconcile loop moves the object count toward target, e.g. `ceil(load / 25)` clamped | `setLoad(v)` | load, replicas, target, state |
| What connects to what? | Force graph | Nodes repel (Coulomb), edges pull (Hooke), damp velocity by 0.9 per frame, integrate | drag optional | nodes, edges, kinetic energy |
| How does X behave over time? | Wave | `load = base + amp * sin(time * freq + phase)` against a capacity; excess is dropped | `start`, `stop`, `setCapacity` | load, capacity, served, dropped |
| Show me the categories | Topology | Nodes grouped by category; a filter fades non-matches to ~0.1 opacity | `highlight(cat)`, `showAll` | total, per category, filter |
| X ranges from A to B | Color-shift | Field of items with a 0-1 position; slider sets a cutoff, `smoothstep(p, cut - 0.05, cut + 0.05)` lerps color A to B | `setPct(p)` | split %, count per side |
| Where does it get distributed? | Hub-and-spoke | Hub emits particles to a random live spoke; spokes can be added or killed | `addSpoke`, `removeSpoke`, `spawn` | live spokes, throughput, per-spoke load |
| What if a host dies? | Migration | Killing a host arcs its items to random survivors on a quadratic Bezier (midpoint control raised ~2) | `killHost(i)`, restore | alive hosts, in flight, max per host |
| Method A vs B on the same data | Split-screen | Two groups at x = -4 and +4, or two cameras rendered to two viewports | | metric per side plus delta |

Notes that are easy to miss:

- **Pool particles and items**; never allocate per spawn.
- **Force graph repulsion is O(N^2)**: fine to ~100 nodes; beyond that use Barnes-Hut or a
  neighborhood cutoff. Clamp distance squared (`Math.max(0.01, d2)`) so overlapping nodes
  don't explode.
- **Migration**: iterate in-flight items so that removing a finished one doesn't skip the
  next (iterate backwards, or filter after the pass).
- **Sequenced "Run" actions** guard against a second press double-triggering.
- **A lane or stage scene pushed up with `scene.position.y`** needs `worldToLocal` on
  targets; see the gotcha in `threejs-scenes.md`.

A concept that fits no row is genuinely new: start from the contract and compose from
Three.js primitives. If the scene is "cool but unrelated" to its concept, cut it.
