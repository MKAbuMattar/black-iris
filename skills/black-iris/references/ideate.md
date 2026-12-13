# Ideate: isolated divergence, then a real opinion

A model's first three answers are what a senior engineer gives in thirty
seconds: correct and forgettable. This mode walks past them, in parallel,
without the branches seeing each other.

## When

About 10 Agent calls and 30 to 90 seconds, 5 to 10 times a single answer;
worth it because breadth is cheap and a missed idea is expensive.

Typed `/black-iris ideate`, "ideate", "brainstorm this", or the mode by name:
run it. Otherwise run it only when the question is open-ended (several viable
answers, not one canonical one), high-stakes (architecture, a public API, a
real product name, a schema, a fuzzy bug), and not phrased "quick",
"standard", "textbook", "just", or "one-line". Else answer directly, and at
most offer the mode in one sentence.

## Phase 1: diverge, no critic

The critic strangles the generator when they share a context, so the phases
stay apart.

1. Strip anchors from the problem first: a framing that assumes the answer
   ("how do we cache this" assumes a cache), or a stack or tool the sentence
   happens to name. Hand branches the job underneath; keep what is truly
   fixed (compliance, budget, protocol limits).
2. Pick 5 of the 15 frames, at least one `wild`: four `code` or `design` plus
   the wild one for a code problem, a mix for product or strategy. Vary picks
   across runs.
3. Spawn 5 Agent calls in one message, one per frame. Each gets only the
   problem, the user's context, its vantage prompt, and:

   > You are in DIVERGENT mode. You are a generator, not a critic. Generate
   > 6 short distinct ideas under this frame, one phrase or sentence each.
   > Do not evaluate, rank, or hedge. The first three obvious answers
   > everyone would give are banned. Push past them into the awkward middle.
   > Weird and absurd ideas are welcome; they seed better ones.
   > Output a JSON array only: `[{"text": "...", "rationale": "..."}]`.

Never serialize the branches or pass one's output to another: branches that
see each other anchor, and the method collapses into one wider thought.
Writing five branches yourself in one context is the same collapse.

## Phase 2: focus, critic on

1. **Score** each idea 0 to 10 on novelty, viability, and fit to the stated
   problem. Flag traps (hidden cost, false economy, scaling cliff, premature
   abstraction) with a specific line ("solid for a prototype, breaks past 10k
   concurrent users"). Note one concrete strength per idea, weak ones too.
2. **Cluster** into 3 to 6 groups by underlying angle, labeled by angle:
   "remove the server", "cache-shaped", "batched window".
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
| **competitor breaking it** | You are hostile. How would you exploit, fail, or sabotage the obvious solution? Invert each into an idea. | code, design |
| **inversion** | Ask the opposite. If the goal is X, how would you guarantee not X? Negate each answer back. | code, design, general |
| **remove the fixed thing** | Name what everyone treats as fixed (framework, database, request-response, network). It is gone. What is possible? | code, design, wild |
| **$0, one hour** | No money, no team, one hour. The crudest version that still does the load-bearing thing. | code, general |
| **infinite budget, ten years** | Infinite compute and engineers, a decade. The maximalist version. | design, wild |
| **logistics** | Queues, batching, just-in-time, hub-and-spoke, returns, last mile. Apply them literally. | code, design |
| **regulator** | You audit for compliance and failure. What must be provable, traceable, or refusable here? | design, general |
| **biology** | Transplant a mechanism: immune systems, plasticity, cell signaling, evolution. Force-fit it. | code, wild |
| **speedrunner** | Glitches, skips, out-of-bounds tricks. The abusive-but-legal path. | code, wild |
| **hardware engineer** | Latency, memory layout, physical limits. Re-ask this as a firmware problem: bus, cache, timing budget. | code, wild |
| **10-year-old** | Curious, never seen software. Naive, unencumbered approaches. Ignore convention. | general, wild |
| **game designer** | Loops, rewards, friction, save states, speedrun tricks. The user is a player. | design, general |
| **markets** | Buyers, sellers, market makers. What is the auction, the futures contract, the clearing house here? | design, wild |
| **ant colony** | No central planner. Many dumb agents, local rules, pheromone trails. How does it solve itself? | code, wild |

## Output shape

In this order, never one wall:

1. **Verdict, then brief.** Line one names the recommended idea; then the
   problem and any reframe, one or two lines.
2. **Wide set.** The pool by cluster, one phrase each with chips `[N7 V8 F9]`.
3. **Converge.** A shortlist of 2 to 4, one reason each. Mark the
   highest-novelty pick that still clears viability. Traps listed apart with
   their reason.
4. **Focus.** The 3 deepened branches: sketch, risk, first step, child ideas.
5. **Provocation.** One wildcard question in case nothing landed.

Close on the recommendation and its first step. "Here are 20 ideas, you
decide" is a cop-out, and ten variations of one assumption are decoration,
not divergence.

## Calibration

Default 5 frames by 6 ideas. "Name this product" is 3 by 4; "position this
product" 5 by 8; a single identifier is Name mode. Stop diverging when new
candidates repeat existing shapes; do not pad. In serious strategy work,
label the wild cards so they do not read as unserious.
