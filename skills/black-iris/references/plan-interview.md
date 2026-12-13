# Plan Interview

## When

Interview the user one question at a time until every open decision in their plan, design
doc, RFC, or spec is resolved ("grill me on this"). Done means no open decisions remain, or
the user calls stop, and they have confirmed the summary. Skip it when the answers are obvious.

Use instead:

- A written stress-test report with no back-and-forth: deep-discovery.
- Named options to weigh, not walk: Council. Generating options: Ideate.
- A diff or PR: Review. A site map or phased plan: information-architecture.

No code while the interview is open.

## The loop

1. List each decision the document settles (premises, never re-asked) and each it leaves
   open, including unmentioned ones: error semantics, rollout, rollback, observability, auth.
2. Read what the code can answer (current behavior, schemas, versions, conventions) and carry
   it in the premise: "v2 routes use `{error: {code, message}}`; match it?" Ask only intent,
   priorities, risk appetite, deadlines. Say what you could not find outside the workspace.
3. Ask the unblocked question that unblocks the most, costliest to reverse first.
4. After each answer update a flat list:

```
RESOLVED:  D1: auth model -> bearer token (user, Q2)
OPEN:      D5: rate limit policy
BLOCKED:   D6: rate limit storage [by D5]
KILLED:    D7: rate limit error shape (moot: no rate limit in v1)
PREMISES:  relational DB is the primary store (from plan)
```

## Question shape

```
**Q[n]: <one decision, as a choice or concrete value>**
**My recommendation:** <one answer>
**Why:** <what it gives, gives up, unblocks>
```

One question per turn. Always recommend; "it depends" means drill down. Vague answers are not
resolved: "handle errors gracefully" gets "retry once and surface, or fail closed and alert?";
"you decide" gets your call stated for confirmation. More than about 15 open decisions: offer
to resolve one branch first.

## Ending

```
**Plan resolved.** Open decisions: 0.
- <decision> -> <chosen answer>
Premises taken as given: <list>
```

Ask the user to confirm it. "Let's build" is a stop: summarize, flag what is open, exit.
