# Ideate: isolated divergence, then a real opinion

## When

About 8 Agent calls (5 branches, 3 deepened) and 30 to 90 seconds. Typed
`/black-iris ideate`, "ideate", "brainstorm this", or the mode by name: run
it. Untyped, when the question is open-ended and high-stakes (architecture, a
public API, a real product name, a schema, a fuzzy bug) and not phrased
"quick", "standard", "textbook", "just", or "one-line": answer directly and
offer the mode in one line with its cost; run it on a yes.

## Phase 1: diverge, no critic

1. Strip anchors: a framing that assumes the answer ("how do we cache this")
   or an incidentally named tool. Keep what is truly fixed.
2. Pick 5 of the 15 frames, at least one `wild`; vary picks across runs.
3. Spawn 5 Agent calls in one message. Each gets only the problem, the
   user's context, its vantage prompt, and:

   > You are in DIVERGENT mode. You are a generator, not a critic. Generate
   > 6 short distinct ideas under this frame, one phrase or sentence each.
   > Do not evaluate, rank, or hedge. The first three obvious answers
   > everyone would give are banned. Push past them into the awkward middle.
   > Weird and absurd ideas are welcome; they seed better ones.
   > Output a JSON array only: `[{"text": "...", "rationale": "..."}]`.

Never serialize branches, pass one's output to another, or write the five
yourself: they anchor into one thought.

## Phase 2: focus, critic on

1. **Score** each idea 0 to 10 on novelty, viability, and fit. Flag traps
   (hidden cost, false economy, scaling cliff, premature abstraction) with a
   specific line. One concrete strength per idea.
2. **Cluster** into 3 to 6 groups labeled by angle ("remove the server").
3. **Deepen the top 3** by weighted score (novelty 0.35, viability 0.40, fit
   0.25), traps excluded, one Agent call each, given the other two as
   siblings:

   > You are in FOCUS mode. Take one promising idea and connect dots. Sketch
   > how it works in 4 to 8 sentences. Name the load-bearing risk. Name the
   > first concrete step a builder would take. Then give 3 to 5 sub-ideas:
   > variations, hybrids, things this unlocks. Include at least one hybrid
   > with a sibling from a different cluster. JSON only.

## Frames

| Frame | Vantage prompt | Tags |
|---|---|---|
| **3am on-call** | You are woken when this breaks. What design means you do not get paged? | code, design |
| **competitor breaking it** | How would you sabotage the obvious solution? Invert each. | code, design |
| **inversion** | If the goal is X, how would you guarantee not X? Negate each answer. | code, design, general |
| **remove the fixed thing** | What everyone treats as fixed (framework, database, network) is gone. | code, design, wild |
| **$0, one hour** | No money, no team, one hour. The crudest version that still works. | code, general |
| **infinite budget, ten years** | Infinite compute and engineers, a decade. The maximalist version. | design, wild |
| **logistics** | Queues, batching, just-in-time, hub-and-spoke. Apply literally. | code, design |
| **regulator** | What must be provable, traceable, or refusable here? | design, general |
| **biology** | Transplant immune systems, plasticity, cell signaling, evolution. | code, wild |
| **speedrunner** | Glitches, skips, out-of-bounds tricks. The abusive-but-legal path. | code, wild |
| **hardware engineer** | Re-ask as firmware: bus, cache, memory layout, timing budget. | code, wild |
| **10-year-old** | Never seen software. Naive approaches; ignore convention. | general, wild |
| **game designer** | Loops, rewards, friction, save states. The user is a player. | design, general |
| **markets** | What is the auction, the futures contract, the clearing house here? | design, wild |
| **ant colony** | No central planner. Many dumb agents, local rules, pheromone trails. | code, wild |

## Output shape

Line one: the recommended idea, then any reframe. Then the pool by cluster,
one phrase each with `[N7 V8 F9]`; a shortlist of 2 to 4 marking the
highest-novelty pick that clears viability, traps apart; the 3 deepened
branches; one wildcard question. Close on the recommendation and its first
step, never "you decide".

Default 5 frames by 6 ideas; "name this product" 3 by 4; "position this
product" 5 by 8; a single identifier is Name mode. Stop at repeats. In serious strategy work, label the wild cards.
