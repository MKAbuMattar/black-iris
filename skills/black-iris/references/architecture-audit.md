# Architecture audit

## When

Existing code with shallow modules: interfaces nearly as complex as their implementation, one
concept smeared across many thin files, pure functions extracted "for testability" while bugs
hide in how callers compose them, single-adapter ports. Output: a numbered list of deepening
candidates, then a resolved design for the one the user picks. Not for reviewing one diff
(Review mode), greenfield design or a build plan (information-architecture), stress-testing a
proposal (deep-discovery), or formatting and linting (pre-commit-setup).

Done means up to ten candidates (the top five in full, the rest named), each with a counted deletion test, and for a picked one,
decisions resolved with the user. No code during the audit.

## Vocabulary

Use these terms exactly; avoid "component", "service", "API", "boundary".

- Module: anything with an interface and an implementation.
- Interface: everything a caller must know, including invariants, ordering, error modes,
  config. A short signature hiding a 12-step ordering rule is not small.
- Depth: behavior per unit of interface learned, not a line ratio.
- Seam: where the interface lives; put it where the variation is.
- Adapter: what fills a seam. One adapter is a hypothetical seam; two make it real.
- Leverage (callers) and Locality (changes land in one place) are what depth buys.

Name modules with the project's own domain words (`CONTEXT.md`, `GLOSSARY.md`, type names).

## The work

Read ADR titles (`docs/adr/`, `architecture/decisions/`) first so you do not re-suggest a
rejected idea. On a wide codebase a read-only search subagent keeps the scan out of context.

Friction: pass-through functions and delegating "managers"; one concept split thin across
handler, validator, mapper, service; module B mutating what A returns; tested pure functions
called in the wrong order by an untested orchestrator; tests needing seven collaborators; an
`IFooService` with one implementation. Not friction: a long file with one tight interface, three similar lines, slow tests, a bad
name alone.

Deletion test: imagine deleting the module. If complexity vanishes it was a pass-through; if
it reappears across N callers, name N.

Candidates use `assets/architecture-audit/templates/deepening-candidate.md`, sorted by pain
now, then reversibility, then dependency category. No interfaces in the list: designing early
collapses the menu. One candidate that dwarfs the rest goes alone.

Dependency category sets the test across the seam: in-process, test the interface directly;
local-substitutable (embedded DB, fake clock), a stand-in inside the suite; remote but owned,
a port plus in-memory adapter; true external (payments, SMS), an injected port with a mock
plus sandbox contract tests. Prefer the port for a large stateful dependency. A cross-team
seam needs a contract test.

Walk the pick one decision at a time (plan-interview's loop fits). Tests are not callers;
a test that must reach past the interface means the wrong shape.

Replace, don't layer: delete old unit tests and the shallow modules in the same change that
adds tests at the new interface. Safe order: interface plus stub delegating to old modules,
tests against the stub, migrate callers one at a time, real implementation, delete old code.

Design it twice only when the space is open and costly: 3-4 designs drafted independently
(parallel subagents), under different constraints (minimal interface, maximum flexibility,
best common-case caller, ports-and-adapters). Compare on depth, locality, seam placement,
cost of the next requirement; recommend one or a hybrid.

When the user rejects a candidate for a reason the code does not show, offer an ADR (Status,
Date, Context, Decision, Consequences, Alternatives) so future audits skip it. Add new
concepts to the glossary as decisions land.
