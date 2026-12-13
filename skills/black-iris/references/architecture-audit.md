# Architecture audit

## When

Existing code with shallow modules: interfaces nearly as complex as their implementation, one
concept smeared across many thin files, pure functions extracted "for testability" while bugs
hide in how callers compose them, single-adapter ports. Output: a numbered list of deepening
candidates, then a resolved design for the one the user picks. Not for reviewing one diff
(Review mode), greenfield design or a build plan (information-architecture), stress-testing a
proposal (deep-discovery), or formatting and linting (pre-commit-setup).

Done means about 5-10 candidates, each with a counted deletion test, and for a picked one,
decisions resolved with the user. No code during the audit: the deliverable is a proposal.

## Vocabulary

Use these terms exactly, so audits stay comparable across modules and sessions. Avoid
"component", "service", "API", and "boundary": each means different things to different
readers ("boundary" collides with DDD's bounded context).

- **Module**: anything with an interface and an implementation, at any scale.
- **Interface**: everything a caller must know: signature plus invariants, ordering, error
  modes, configuration, performance. A short signature hiding a 12-step ordering rule is not
  small.
- **Depth**: behavior a caller gets per unit of interface learned. Not a line-count ratio,
  which rewards padding.
- **Seam**: where the interface lives; placing it is its own decision. Put it where the
  variation is.
- **Adapter**: what fills a seam (production, test, contract fake). One adapter is a
  hypothetical seam, just indirection; two make it real.
- **Leverage** (callers) and **Locality** (maintainers: change and bugs land in one place)
  are what depth buys.

Name modules with the project's domain words (from `CONTEXT.md`, `GLOSSARY.md`, or the code's
own type names) and their shape with the words above. Do not invent domain terms.

## The work

Read ADR titles (`docs/adr/`, `architecture/decisions/`) before exploring, so you do not
re-suggest what a past session rejected. Glossary and ADRs are optional; audit without them.

**Friction signals.** Pass-through functions and delegating "managers"; one concept such as
Order split across handler, validator, mapper, service, each thin, so a small change touches
five files; module B mutating what module A returns; unit-tested pure functions while the
untested orchestrator calls them in the wrong order; tests that need seven collaborators or a
private dependency; an `IFooService` with one implementation "in case we swap". On a wide
codebase a read-only search subagent keeps the scan out of your context.

**Not friction.** A long file with one tight interface. Three similar lines (they may belong
to different concepts). Slow tests (a tooling problem). A bad name alone.

**Deletion test.** "Looks shallow" is a hunch until you imagine deleting the module: if
complexity vanishes it was a pass-through; if it reappears across N callers, name N.

**Candidates.** Use `assets/architecture-audit/templates/deepening-candidate.md`. Sort by
pain now, then reversibility, then dependency category (in-process easiest). No interfaces in
the list: it is a menu, and designing early collapses it before the user picks. One candidate
that dwarfs the rest goes alone, with a follow-up audit offered.

**Dependency category** decides how the deepened module is tested across its seam:

| Category | Example | Test with |
|---|---|---|
| In-process | pure logic, memory state | the interface directly, no adapter |
| Local-substitutable | embedded DB, fake clock | the stand-in inside the suite; seam stays internal |
| Remote but owned | your own service | a port plus in-memory adapter; HTTP adapter in production |
| True external | payments, SMS | an injected port and a mock adapter, plus sandbox contract tests |

Build a local stand-in only when the dependency is deterministic and small to fake; for a
large stateful one (a search engine) prefer the port. Calling a third-party SDK directly makes
every caller know it, which is what turns the module shallow. A cross-team seam needs a
contract test, or the sides drift.

**Walking the pick.** One decision at a time (plan-interview's loop fits): constraints, what
sits behind the seam, which tests survive. Internal seams a module's own tests use stay out
of its interface; tests are not callers. A test that must reach past the interface means the
module is the wrong shape.

**Replace, don't layer.** Old unit tests on the shallow modules go in the same change that
adds tests at the new interface; keeping both doubles maintenance and makes every refactor
break twice. Remove the shallow modules in that change too. Safe order for a big one:
interface plus stub delegating to the old modules, tests against the stub, migrate callers
one at a time, swap in the real implementation, delete the old code. Each step reverts alone.

**Design it twice** only when the design space is open and the module is costly to get wrong;
skip it when one shape is obvious or the user named the interface. Draft 3-4 designs
independently, because a design written after reading another drifts toward it; parallel
subagents give that for free. Constraints: minimal interface (1-3 entry points), maximum
flexibility, best common-case caller, and ports-and-adapters when the dependency is remote or
external. Each gives interface (with invariants and error modes), a usage example, what hides
behind the seam, dependency strategy, trade-offs. Compare on depth, locality, seam placement,
common-case length, cost of the next requirement, then recommend one or a hybrid. Three
near-identical designs mean the briefs were too similar.

**Docs as decisions land.** Add new concepts to the glossary, creating one only when the
first concept needs it. Mention a contradicted ADR only when present friction justifies
reopening it. When the user rejects a candidate for a reason the code does not show
(regulatory, organizational, a chosen trade-off), offer an ADR so future audits skip it:
Status, Date, Context, Decision, Consequences, Alternatives, readable in 90 seconds.
