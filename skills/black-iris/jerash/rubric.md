# Jerash rubric

Every heat's judge scores both entries against this page, 0 to 10 per
criterion. `hippodrome.py` reads the weights from the table, totals them, and
advances the higher; change a weight here and the script follows.

## Criteria

| criterion | weight | the question |
|---|---|---|
| sound | 35 | Is it right? Claims, logic, code, and numbers you checked yourself hold up. |
| complete | 25 | Does it do everything the task text asks, and nothing the task forbids? |
| usable | 20 | Could the person who asked act on it now, without guessing at a step? |
| holds | 20 | After the critiques in this heat, is every point fixed or correctly answered? |

Total: sum of score times weight, divided by 10, so 0 to 100.

## What the numbers mean

- **10**: you looked for a problem on this criterion and found none.
- **7**: small slips that would not change what the person does.
- **4**: one real problem the person would trip over.
- **1**: wrong at the root on this criterion.

Score each criterion on its own. For `holds`, a right critique left
unanswered, a wrong rebuttal, and a fix that broke something new cost the
same. With no critique in the heat, score `holds` on problems you found.

## Broken

`broken` is only for a confirmed flaw that makes the entry unusable: code
that cannot run, a false central claim, a broken hard limit, or an answer to
a different question. A broken entry loses to any unbroken one whatever the
totals; two broken entries go by totals.

## Ties

No heat is drawn. Equal totals go to fewer critiques still standing, then
higher `sound`, then the run's seeded coin, which the script records.

## Not rewarded

- Length: of two entries that meet the task, the shorter wins.
- Claims about quality: "this robust solution" is not evidence.
- The method: the judge never sees the lane cards and does not guess them.
