# Council: five advisors, anonymous peer review, one verdict

One model gives one answer with no way to tell a good one from a mid one.
Council runs a decision through five advisors who think from different angles
and never see each other, has them review each other without names, and ends
with a chairman who commits. It follows Andrej Karpathy's LLM Council, with
five lenses in one model standing in for five models.

Ideate makes options for an open question; Council judges a decision that
already has options and stakes. With no options yet, offer Ideate, or run it
first and Council on its shortlist.

## When

About 11 Agent calls and one to three minutes, so it is for decisions where
being wrong is expensive.

- **Run it** on "council this", "run the council", "war room this",
  "pressure-test this", "stress-test this", "debate this", or `/black-iris
  council`. The user opted in.
- **Otherwise run it only** when the ask has a real tradeoff ("should I X or
  Y", "I am torn between"), stakes that are named or plain, and no single
  right answer. Disclose the cost once, up front: "About 11 Agent calls and a
  couple of minutes; say skip for a direct answer."
- **Not** for a factual question, a creation or processing task, or a casual
  "should I" with no tradeoff ("should I use markdown for this"). Answer it.

A user who wants a blessing will hear what they do not want to. That is the
point.

## 1. Frame the question

Read at most three files that ground the advice: the project's `CLAUDE.md`
or `AGENTS.md`, the store's `memory/MEMORY.md` and an entry touching the
decision, a file the user named, or an earlier transcript under
`~/.BLACK_IRIS_AGENTS/projects/<slug>/council/` so settled ground is not
re-run.

Then write one neutral framed question: the decision as the choice it is,
context from the message and files (stage, audience, constraints, numbers),
and what is at stake now. No opinion or steering of yours. Too vague to frame
("council this: my business")? Ask one question, then proceed.

## 2. Five advisors, in one message

Each gets only its lens, the framed question, and the prompt below; none
sees another's output, because sequential answers bleed into each other.

- **The Contrarian.** Assumes a fatal flaw and hunts it: what fails first,
  what is missing. The friend who asks the question you avoid.
- **The First Principles Thinker.** Asks what is really being solved and
  rebuilds from the ground; sometimes "you are asking the wrong question."
- **The Expansionist.** Hunts the upside and adjacent openings others miss.
  Risk is the Contrarian's job.
- **The Outsider.** No context on the user, field, or history; answers only
  what is on the page, catching what experts are blind to.
- **The Executor.** Can this be done, and what happens Monday morning. An
  idea with no first step gets called out.

Contrarian against Expansionist is downside against upside; First Principles
against Executor is rethink against just do it; the Outsider keeps both
honest.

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

This is what makes it more than asking five times. Label the responses A to E
in random order, so no letter maps to a lens or gains first position. Each of
five reviewers sees all five:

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

One subagent gets the framed question, the five responses with lens names
restored, and the five reviews. It may side with one dissenter against four
when that reasoning is stronger, and says so.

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
Points several advisors reached independently. High-confidence signals.

## Where the council clashes
Real disagreements, both sides stated, and why reasonable advisors split.

## Blind spots the council caught
What surfaced only in peer review.

## The recommendation
One clear answer with its reasoning. Not "it depends". Not "consider both".

## The one thing to do first
A single concrete step. Not a list.
```

## 5. Present in chat

Line one is the recommendation, since Shape rule 1 outranks section order:
`Council verdict on <topic>. Recommendation: <one sentence>.` Then the five
sections as `###` headings, bullets inside. No file or HTML unless asked.
Keep every number and condition the advisors used; a rounded verdict is a
wrong verdict.

## 6. Transcript, on request

When asked, or when the user will revisit the decision, write the framed
question, responses with lens names, reviews, and verdict to
`~/.BLACK_IRIS_AGENTS/projects/<slug>/council/<date>-<topic>.md`, never the
repo.
