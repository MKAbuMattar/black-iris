# Deep Discovery

## When

Stress-test an idea, design, plan, product, strategy, trading system, or skill proposal by
interrogating it alone, then hand back one written synthesis, not a conversation. Use it
before a costly or hard-to-reverse commitment; skip it when the answer fits in a sentence.

Use instead:

- A decision between named options with stakes: Council.
- Generating options for an open question: Ideate.
- A diff or PR someone else wrote: Review.
- Resolving a plan's decisions with the user, one question at a time: plan-interview.
- A site map or phased build plan: information-architecture. Refactors in existing code:
  architecture-audit.

## The run

Mode: evaluation (existing proposal), exploration (build one from scratch), or comparison (a
full run per option, 2-3 options; half a run each misses what a full one finds). If the topic
is too vague, ask up to three questions first; flag unknowns as gaps, never invent facts.

Ask in your own reasoning or a scratch file. Start with "What is the goal, and how do we get
there?" and let each question follow the last answer. Cover, roughly in order: foundation,
mechanics, stress testing, alternatives, feasibility, refinement.

Stop when about ten concrete questions find nothing new and you have revisited the foundation
answers with "is that actually true?"; the flaws worth the run usually sit in early
assumptions. Report the count.

- Follow the pain: spend the next few questions on any crack.
- Go concrete: "what happens when the database is down?", not "what if a dependency fails?"
- A quiet stretch means sharper questions, not invented flaws; list fewer issues.
- Always ask the "do nothing" alternative; it kills many weak build proposals.
- Near the end: "if this shipped Monday, what is the smallest version that works?"

## Probes people skip

- Software: half-rolled-out deploy; secret rotated while a node caches the old one; flag
  toggled mid-request; poison message; traffic outrunning autoscaling; upstream rate limits;
  what the boring solution lacks. Deliver revised architecture, top 3 risks, build order.
- Business: why now; who pays vs who uses; do-nothing cost in money. Deliver go-to-market,
  milestones, top 3 existential risks, worth-pursuing verdict.
- Trading: break-even after fees; backtest slippage, partial fills, survivorship; exchange
  down mid-position; risk of ruin at current sizing; pause and retire rules. Deliver
  parameters, conservative/base/optimistic P&L, phased capital rollout with a kill switch.
- Skill or plugin: does the description name siblings it must not fire for; do validation
  commands fail loudly when undiscovered; shouting or scripted reasoning; user-specific
  paths. Deliver files to change, trigger and non-trigger prompts, validation commands.

## Deliverable

```
Topic / Mode / Domain / Questions asked: [n]
Top critical issues (up to 10)
Top strengths (up to 10)
Recommended changes, with rationale
Revised proposal, if needed
Honest bottom line: one paragraph
```

Show raw questions only if asked. Do not soften the bottom line. A new sub-topic gets a fresh
run, not a stretched one.
