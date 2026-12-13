# Information Architecture

## When

Plan what to build and in what order, before building it: an `INFORMATION_ARCHITECTURE.md`
(site map, navigation, content hierarchy, flows, naming, URLs, component reuse) and a phased
`PLAN.md`, or a flat `TASKS.md` for a small feature. Also for revising either document.
Generating options for an open design question is Ideate; a one-shot stress-test report is
deep-discovery; resolving a plan's decisions through live Q&A is plan-interview; refactors in
existing code are architecture-audit.

Done means a builder can pick up the first task without asking what it means, and the IA
extends the code that exists.

## Output

Save under `<feature-slug>/` at the repo root, unless the repo already keeps plans somewhere
(`.design/<slug>/`, `docs/specs/<slug>/`). Templates:
`assets/information-architecture/templates/INFORMATION_ARCHITECTURE.template.md`,
`PLAN.template.md`, and `TASKS.template.md` in the same folder. `TASKS.md` (no phases) for one
page or a focused refactor; promote to `PLAN.md` past about 10 tasks or when estimates,
dependencies, or parallel workers matter.

## The work

- Find a brief (`*BRIEF*.md`, `*SPEC*.md`, the feature README) or ask for one paragraph.
- Discover the existing routing, nav, layouts, content models, and naming first; classify each
  piece reuse, modify, or create. Only modify and create become tasks; reuse goes in the
  Component Reuse Map.
- Ask 4-6 structural questions (top goals, max nav depth, user types, the page 80% of visits
  hit, URL conventions), each with your proposed answer.
- Write the IA, then the plan; hand off the five highest-impact items and ask whether to start.

## Phases

Phase by impact x effort x risk, not by area. Large scope: Quick Wins, Core Feature Upgrades,
Advanced Capabilities, Code Quality & Maintainability, Accessibility & Polish. Small:
Foundation, Core UI, Polish & A11y. One interactive UI feature: Foundation, Core UI,
Interactions & States, Responsive & Polish, Review. Tasks in a phase have comparable effort.
Inside a phase: dependencies, then foundations, then risk-first.

## Tasks

- A task is a vertical slice: structure, style, and behavior together, verifiable alone, one
  session. No "init the repo" task; the first slice that needs a tool installs it.
- Name the outcome ("Sidebar collapses on mobile"), end with `_Reuses: X._`, `_Modifies: X._`,
  or `_New component._`.
- `Blocked by` only when B cannot be built or verified without A; else "None, can start
  immediately".
- Each `PLAN.md` TODO gets Why, How, Impact, Effort; one you cannot write Why for is not ready.
- Commands use the lockfile's package manager (`uv.lock` beats `requirements.txt`: `uv add
  --dev ruff`). No lockfile: ask once.
- One word per concept; the Naming Conventions table is the contract.
