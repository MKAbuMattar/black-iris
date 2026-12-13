# Examples

No example decks ship here on purpose: an earlier version bundled cloud-themed decks, and
people copied them whole instead of building scenes from their own metaphors. Start from
`assets/interactive-deck-builder/templates/` via `interactive-deck-builder/new-deck.sh`.

The recipes in
[`references/interactive-deck-builder/scene-recipes.md`](../../../references/interactive-deck-builder/scene-recipes.md)
are metaphor-shaped, not domain-shaped, so one shape serves many topics:

| Recipe            | Sales deck            | Lecture                   | Product demo                | System talk             |
| ----------------- | --------------------- | ------------------------- | --------------------------- | ----------------------- |
| Race              | revenue vs target     | reaction-rate comparison  | feature speed vs competitor | request latency by tier |
| Particle flow     | leads through funnel  | electrons through circuit | data through pipeline       | packets through routers |
| Click-to-destroy  | churn events          | predator/prey             | error injection             | failure-domain testing  |
| Density / fill-up | accounts per CSM      | molecules in container    | seats sold                  | capacity utilization    |
| Slider scaling    | price/volume tradeoff | dose response             | quantity discounts          | autoscale curve         |
| Force-graph       | account relationships | concept map               | feature dependencies        | service mesh            |
| Wave generator    | seasonality           | wave physics              | usage patterns              | traffic shaping         |
| Topology          | territory map         | system diagram            | architecture                | cluster layout          |
| Hub-and-spoke     | regions / accounts    | central idea + branches   | platform + integrations     | control plane + workers |

The framework ships no topic-specific scenes, no topic-specific CSS classes, and no real
data; [`data-sources.md`](../../../references/interactive-deck-builder/data-sources.md)
covers baking numbers in.
