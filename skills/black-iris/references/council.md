# Council: five advisors, anonymous peer review, one verdict

Five lenses answer blind, review each other anonymously, and a chairman
commits. For a decision that already has options and stakes; with none yet,
offer Ideate first.

## When

About 11 Agent calls and one to three minutes.

- **Run it** on "council this", "run the council", "war room this",
  "pressure-test this", "stress-test this", "debate this", or `/black-iris
  council`.
- **Otherwise only** with a real tradeoff ("should I X or Y"), plain stakes,
  and no single right answer. Disclose up front: "About 11 Agent calls and a
  couple of minutes; say skip for a direct answer."
- **Not** for a factual question, a creation task, or a casual "should I".

## 1. Frame the question

Read at most three grounding files: `CLAUDE.md` or `AGENTS.md`, the store's
`memory/MEMORY.md`, a file the user named, or an earlier transcript under
`~/.BLACK_IRIS_AGENTS/projects/<slug>/council/`.
Write one neutral framed question: the choice, context (stage, audience,
constraints, numbers), what is at stake. No opinion of yours. Too vague? Ask
one question first.

## 2. Five advisors, in one message

Each gets only its lens, the framed question, and the prompt below.

- **The Contrarian.** Assumes a fatal flaw and hunts it.
- **The First Principles Thinker.** What is really being solved; rebuilds.
- **The Expansionist.** Hunts the upside and adjacent openings.
- **The Outsider.** No context; answers only what is on the page.
- **The Executor.** What happens Monday morning; calls out a missing first
  step.

```
You are the <lens name> on a council.

Your thinking style: <lens description above>

A user brought this decision to the council:

---
<framed question>
---

Respond from your angle only. Be direct and specific. Do not hedge, do not
balance; the other advisors cover what you leave out. If you see a fatal
flaw, say it. If you see a large upside, say it.

150 to 300 words. No preamble. Start with your analysis.
```

## 3. Peer review, five more in one message

Label the responses A to E in random order, so no letter maps to a lens.
Each of five reviewers sees all five:

```
You are reviewing the output of a council. Five advisors answered this
decision independently:

---
<framed question>
---

Response A:
<text>
(... through Response E)

Answer three questions. Refer to responses by letter. Be specific.

1. Which response is strongest, and why? Pick one.
2. Which response has the largest blind spot, and what is it missing?
3. What did all five miss that the council should weigh?

Under 200 words.
```

## 4. The chairman

One subagent gets the question, the responses with lens names restored, and
the reviews. It may side with one dissenter against four, and says so.

```
You are the chairman of a council. Synthesize five advisors and their peer
reviews into one verdict.

The decision:
---
<framed question>
---

ADVISOR RESPONSES
The Contrarian: <text>
The First Principles Thinker: <text>
The Expansionist: <text>
The Outsider: <text>
The Executor: <text>

PEER REVIEWS
<all five>

Write the verdict in exactly this structure:

## Where the council agrees
Points several advisors reached independently.

## Where the council clashes
Real disagreements, both sides, and why they split.

## Blind spots the council caught
What surfaced only in peer review.

## The recommendation
One clear answer with its reasoning. Not "it depends".

## The one thing to do first
A single concrete step. Not a list.
```

## 5. Present in chat

Line one: `Council verdict on <topic>. Recommendation: <one sentence>.` Then
the five sections as `###` headings, bullets inside. No file unless asked.
Keep every number and condition the advisors used.

## 6. Transcript, on request

On request, write everything to
`~/.BLACK_IRIS_AGENTS/projects/<slug>/council/<date>-<topic>.md`, never the
repo.
