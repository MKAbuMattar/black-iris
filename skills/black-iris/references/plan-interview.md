# Plan Interview

## When

Interview the user one question at a time until every open decision in their plan, design
doc, RFC, or spec is resolved ("grill me on this", "walk me through the decisions"). Each
question carries a recommended answer; anything the codebase can answer is read, not asked.
Done means no open decisions remain, or the user calls stop, and they have confirmed the
summary. Skip it when the answers are obvious.

Where it meets a mode or entry, use that instead:

- A written stress-test report with no back-and-forth: deep-discovery.
- A decision between named options the user wants weighed, not walked: Council.
- Generating options for an open question: Ideate.
- A diff or PR to review: Review. A site map or phased plan: information-architecture.

Write no code while the interview is open; the deliverable is a resolved plan.

## The loop

Order matters here: reading before asking saves turns, and dependency order keeps an early
answer from invalidating a later one.

1. **Read everything given** and list each decision it settles (premises, never re-asked) and
   each it leaves open, including ones it never mentions: error semantics, rollout,
   rollback, observability, auth boundaries.
2. **Resolve what the code can answer.** Current behavior, schemas, versions, flags, error
   formats, and local conventions are read. What the new behavior should be, priorities,
   risk appetite, deadlines, and anything outside the workspace are asked. When code answers
   part of it, carry the reading in the premise: "v2 routes use `{error: {code, message}}`;
   match it?" not "what's the error format?" If the code is inconsistent, say so and
   recommend the unification. If a system is not in the workspace, say what you could not
   find rather than guess.
3. **Ask the unblocked question that unblocks the most,** preferring the costliest to
   reverse, not the document's order.
4. **After each answer,** resolve it, unblock dependents, mark questions it made moot as
   killed, and add branches it revealed. Keep the tree as a flat list:

```
RESOLVED:  D1: auth model -> bearer token (user, Q2)
OPEN:      D5: rate limit policy
BLOCKED:   D6: rate limit storage [by D5]
KILLED:    D7: rate limit error shape (moot: no rate limit in v1)
PREMISES:  relational DB is the primary store (from plan)
```

## Question shape

```
**Q[n]: <one decision, framed as a choice or a concrete value>**

**My recommendation:** <one answer>

**Why:** <one or two sentences: what it gives, what it gives up, what it unblocks>
```

- **One question per turn, even when three are related.** The first answer usually reshapes
  the others, and a multi-question turn gets partial answers.
- **Always recommend.** The user reacting is cheaper than the user generating. "It depends"
  is not a recommendation; if you cannot recommend, the question is too abstract, so drill
  down. Drop the recommendation only for a pure values call or context you lack
  (regulatory, organizational), and still offer structured options.
- **Vague answers are not resolved.** "Handle errors gracefully" gets "retry once and
  surface, or fail closed and alert?" "Both, depending" gets "what rule picks which?" "You
  decide" gets your call, stated for confirmation.
- **More than about 15 open decisions** means the plan is too vague for one session; offer to
  resolve one branch first or split the interview.

## Ending

When the tree is empty, print the summary and ask the user to confirm it:

```
**Plan resolved.** Open decisions: 0.
- <decision> -> <chosen answer>
Premises taken as given: <list>
```

"That's enough, let's build" is a stop: summarize what is resolved, flag what is still open,
and exit without a "one more thing".
