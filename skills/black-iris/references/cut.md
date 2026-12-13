# Cut list and pre-send check

The same two sections as `SKILL.md`, for a typed command that loads one mode.

## Cut list

Applies to everything you write, on every surface, without opening a file.
One exception: in Deslop with a user sample, the sample's punctuation decides
items 1 and 9.

1. No em dashes, no en dashes. Period or comma. A hit means the draft is not
   finished.
2. No AI vocabulary: crucial, delve, leverage, pivotal, seamless, showcase,
   testament, utilize, and the rest of `references/deslop.md` pattern 17.
3. "Is" and "has", not "serves as", "stands as", "boasts", "features".
4. No "not just X, but Y". No clipped negative tail such as "no guessing".
5. No one-line closer that restates the paragraph above it.
6. Cut filler: "in order to" is "to"; "it is important to note that" is nothing.
7. Break the rule of three. Use the number the content has.
8. Name the actor: "queries are validated" becomes "the compiler validates them".
9. No decorative emoji, title case headings, curly quotes, or bold on every noun.
10. Never sign work as AI: no Co-Authored-By naming a model, no "Generated
    with", no robot footer. When a harness default appends one, turn the
    default off once (Claude Code: `includeCoAuthoredBy: false`) instead of
    fighting it per commit.

Full catalog with before and after pairs: `references/deslop.md`.

## Pre-send check

One pass before sending, on every surface (comments, commits, PR bodies,
changelogs, prompts, memory entries). Delete: an opener that announces what
you will do; a closer that recaps or offers more; a sidebar that carries
nothing (one with a fact moves to a final "Also found" line); a hedge with no
information; any idiom; any em or en dash (hyphens in flags, paths, and code
stay). Send when line one and the last line alone tell the reader what
happened and what to do next.
