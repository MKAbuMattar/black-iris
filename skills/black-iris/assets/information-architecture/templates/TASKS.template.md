# Build Tasks: <Feature / Page Name>

> Generated: <YYYY-MM-DD>
> IA: <relative path to INFORMATION_ARCHITECTURE.md, or "captured ad-hoc">

A flat, vertical-slice task list for a small or focused feature. Each task is independently buildable and verifiable in a single session. Use this format when the feature is small enough that a full phased `PLAN.md` would be overkill, typically a single page, a single dialog, a focused refactor, or a tightly-scoped UI feature.

## Foundation

- [ ] **<Outcome-shaped task name>**: <one sentence describing what to build and what "done" looks like>. _Reuses: <component / token>._
- [ ] **<Task name>**: <description>. _New component._

## Core UI

- [ ] **<Task name>**: <description>. _Depends on: <task name from Foundation, or "None, can start immediately">._
- [ ] **<Task name>**: <description>. _Modifies: <component>._

## Interactions & States

- [ ] **<Task name>**: <description>. Covers: <hover, focus, disabled, loading, empty, error states applicable here>.
- [ ] **<Task name>**: <description>.

## Responsive & Polish

- [ ] **<Task name>**: <description>. Breakpoints: <mobile / tablet / desktop / specific values>.
- [ ] **<Task name>**: Accessibility pass, <specific checks: keyboard nav, screen-reader labels, focus indicators, color contrast>.

## Review

- [ ] **Final review**: walk through the brief and confirm every requirement landed. Verify with the user; capture any leftover defects via the `qa` skill.
