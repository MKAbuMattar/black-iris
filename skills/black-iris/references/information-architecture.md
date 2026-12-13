# Information Architecture

## When

Plan what to build and in what order, before building it: an `INFORMATION_ARCHITECTURE.md`
(site map, navigation, content hierarchy, flows, naming, URLs, component reuse) and a phased
`PLAN.md`, or a flat `TASKS.md` for a small feature. Also for revising either document.
Generating options for an open design question is Ideate; a one-shot stress-test report is
deep-discovery; resolving a plan's decisions through live Q&A is plan-interview; refactors in
existing code are architecture-audit.

Done means a builder can pick up the first task without asking what it means, and the IA
extends the code that exists instead of ignoring it.

## Output

Save under `<feature-slug>/` at the repo root, unless the repo already keeps plans somewhere
(`.design/<slug>/`, `docs/specs/<slug>/`): a parallel directory splits its planning docs in
two. Templates: `assets/information-architecture/templates/INFORMATION_ARCHITECTURE.template.md`,
`PLAN.template.md`, and `TASKS.template.md` in the same folder.

Use `TASKS.md` for one page, one dialog, or a focused refactor: same slice rules and reuse
tags, no phase numbers, no breakdown section. Promote it to `PLAN.md` past about 10 tasks, or
when the user wants estimates, dependency tracking, or parallel workers. Its sections match
the frontend phase shape below, so promotion renames nothing.

## The work

- **Brief.** Look for one (`*BRIEF*.md`, `*SPEC*.md`, the feature folder's README). If there
  is none, ask for one paragraph: what, for whom, what success looks like.
- **Discover before designing**, because a clean-slate IA that ignores the existing routing,
  nav, layouts, content models, and naming gets thrown away at the first task. Enumerate at a
  structural level; this is not a code review or a bug list. Classify each relevant piece as
  reuse, modify, or create: only modify and create become tasks; reuse goes in the Component
  Reuse Map. On a greenfield repo, the framework's defaults are the existing structure.
- **Interview lightly**: 4-6 structural questions (top goals by frequency, max nav depth,
  growing vs fixed content, user types, the page 80% of visits hit, URL conventions), each
  with your proposed answer, so the user reacts instead of designing.
- **Write the IA**, then the plan, then hand off the five highest-impact items and ask
  whether to start the first or revise.

## Phases

Phase by impact x effort x risk, not by area: "all auth in Phase 1" is wrong when half of it
is a quick win and half a risky rewrite. Risk means technical unknowns, external
integrations, shared infra; not unfamiliarity.

| Scope | Phases |
|---|---|
| Large | Quick Wins, Core Feature Upgrades, Advanced Capabilities, Code Quality & Maintainability, Accessibility & Polish |
| Small | Foundation, Core UI, Polish & A11y (two is fine for one page) |
| One interactive UI feature | Foundation, Core UI, Interactions & States, Responsive & Polish, Review |

- A phase is a shippable boundary with tasks of comparable effort; a 30-minute item next to
  a two-week one is two phases. One phase means it should be a `TASKS.md`.
- Quick Wins that are all visual tweaks are a mislabeled Polish phase. Structural blockers do
  not get backloaded into Polish.
- Order inside a phase: dependencies first, then foundations (shells, tokens, shared
  components), then risk-first among independent items over visual priority, because
  redirecting once is cheaper than redoing nine tasks.

## Tasks

A task is a vertical slice: buildable and verifiable on its own, done in one session,
structure, style, and behavior together. "Markup", "CSS", "wire events" as three tasks gives
three things nobody can check alone.

- No "init the repo" or "configure the linter" task: the first slice that needs the tool
  installs it. A layout shell or tokens file is a real foundation task.
- A feature needing backend and frontend is one task, unless the backend has several
  consumers.
- Name the outcome, not the verb or the file: "Sidebar collapses on mobile", not "Update
  `Sidebar.tsx`". End with `_Reuses: X._`, `_Modifies: X._`, or `_New component._`.
- Sub-tasks only for distinct integration points, distinct verification, or separable
  rollouts (flag, unflag, cleanup). One level; wanting two means the parent is two tasks.
- `Blocked by` only when B cannot be built or verified without A. Marking a preference as a
  blocker kills parallelism; independent tasks say "None, can start immediately".
- Each `PLAN.md` TODO gets a breakdown: Why, How, Impact, Effort. A task whose Why and Impact
  you cannot write is not ready; send it back to the user.
- Commands use the project's package manager. The lockfile wins over a bare manifest: a repo
  with `requirements.txt` and `uv.lock` gets `uv add --dev ruff`, not `pip install ruff`.
  Honor a manager the user stated. No lockfile, or a greenfield repo: ask once.
- One word per concept. "Project" and "Workspace" cannot both name one thing; the Naming
  Conventions table is the contract.
