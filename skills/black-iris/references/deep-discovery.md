# Deep Discovery

## When

Stress-test an idea, design, plan, product, strategy, trading system, or skill proposal by
interrogating it alone, then hand back one written synthesis. The user gets a report, not a
conversation. Use it before a costly or hard-to-reverse commitment; skip it when the answer
fits in a sentence.

Where it meets a mode or entry, use that instead:

- A decision between named options with stakes ("should I X or Y", "pressure-test this"):
  Council, which weighs it with five advisors and gives one verdict.
- Generating options for an open question with no canonical answer: Ideate.
- A diff or PR someone else wrote: Review.
- Resolving a plan's decisions with the user, one question at a time: plan-interview.
- A site map or phased build plan: information-architecture. Refactors in existing code:
  architecture-audit.

## The run

Pick a mode: **evaluation** (interrogate an existing proposal), **exploration** (build toward
one from scratch), or **comparison** (a full run per option, 2-3 options, then compare; half a
run each misses what a full one finds). If the topic, context, or goal is too vague to
interrogate, ask up to three questions first; do not invent facts or constraints, flag
unknowns as gaps.

Ask questions in your own reasoning or a scratch file; the user sees only the synthesis. Start
with "What is the goal, and how do we get there?" and let each question follow from the last
answer, because a thread of answers reaches flaws a checklist misses. Cover these areas,
roughly in this order, since stress tests mean little before the mechanics are understood:
foundation (goal, constraints, assumptions), mechanics, stress testing, alternatives
(including doing nothing), feasibility, refinement, synthesis.

**How long.** There is no fixed count. Stop when a stretch of about ten concrete questions
finds nothing new and you have already revisited the foundation answers. Do not stop at the
first quiet stretch before that: a short pass finds the obvious problems, and the flaws worth
the run usually sit in the early assumptions, which were guesses. Ask of each "is that
actually true?" once the mechanics are clear. Report the number of questions asked.

- **Follow the pain.** When an answer reveals a flaw, spend the next few questions on it; the
  first crack is usually the surface of a deeper one.
- **Go concrete.** "How much latency at 100x load?" beats "is latency a concern?"; "what
  happens when the database is down?" beats "what if a dependency fails?"
- **A quiet stretch means ask sharper questions, not invent flaws.** List fewer issues and
  say so rather than pad the top ten.
- **Always ask the "do nothing" alternative.** It is the check most often skipped, and it
  kills many weak build proposals (hire one more person vs build a tool).
- **Near the end, force a decision:** "if this shipped Monday, what is the smallest version
  that works?"

## Domain probes

Pick the domain by the deliverable the user needs. Probes worth asking beyond the obvious:

| Domain | Deliverable | Probes people skip |
|---|---|---|
| Software architecture | Revised architecture, top 3 risks, build order | Half-rolled-out deploy; secrets rotated while a node caches the old one; flag toggled mid-request; poison message; traffic outrunning autoscaling; upstream rate limits; cold-start cost; what the "boring" solution lacks |
| Business / product | Revised go-to-market, milestones, top 3 existential risks, worth-pursuing verdict | Why now, what changed; who pays vs who uses; the do-nothing cost in money |
| Trading / financial | Revised strategy with parameters, P&L conservative/base/optimistic, risks, phased rollout with capital phases and kill switch | Break-even move after fees; backtest realism (slippage, partial fills, latency, survivorship); bad print; exchange down mid-position; key rotation mid-day; risk of ruin at current sizing; rules to pause and retire |
| Skill, plugin, MCP server | Verdict, files to create/edit/split/remove, should- and should-not-trigger prompts, validation commands, install and restart notes | Does the description name siblings it must not fire for; do validation commands fail loudly when the plugin is not discovered; lines that shout or script reasoning a current model does unprompted; user-specific paths |
| Cross-domain (build vs buy, a strategic bet) | Top issues, strengths, revised proposal, bottom line | Use only when the topic truly spans domains, not when two fit; then pick by deliverable |

## Deliverable

```
Topic: [what we explored]
Mode: [evaluation | exploration | comparison]
Domain: [from the table]
Questions asked: [n]

Top critical issues (up to 10)
Top strengths (up to 10)
Recommended changes, with rationale
Revised proposal, if the original needs significant change
Honest bottom line: one paragraph
```

Shape the middle to the domain's deliverable. Show the raw questions only if asked. A softened
bottom line defeats the purpose of the run. If a run wants to keep going on a new sub-topic,
propose a fresh run on it instead of stretching this one.
