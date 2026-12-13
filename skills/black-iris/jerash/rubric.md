# Jerash rubric

Score both entries 0 to 10 per criterion. `hippodrome.py` reads the weights
from the table, totals them, and advances the higher.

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

Score each criterion on its own. For `holds`, an unanswered right critique,
a wrong rebuttal, and a fix that broke something cost the same; with no
critique, score it on problems you found.

## Broken

`broken` is only for a confirmed flaw that makes the entry unusable: code
that cannot run, a false central claim, a broken hard limit, or an answer to
a different question. A broken entry loses to any unbroken one; two broken
entries go by totals.

## Ties

Equal totals go to fewer critiques still standing, then higher `sound`, then
the run's seeded coin.

## Not rewarded

- Length: of two entries that meet the task, the shorter wins.
- Claims about quality.
- The method: never guess the lane cards.
