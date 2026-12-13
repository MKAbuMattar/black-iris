# Domains: work no mode covers

Open the one entry that matches the ask. Each has a `## When` section, then
the work; it names its deeper files under `references/<entry>/`, templates
under `assets/<entry>/`, and scripts under `<entry>/`, relative to the skill
root. On style, the repo's convention wins, then the entry, then black-iris.

A mode outranks an entry on its own ground: "review this" is Review,
"brainstorm" is Ideate, "council this" is Council, "humanize" is Deslop,
memory is Memory.

| The ask | Entry |
|---|---|
| A script or small CLI in Bash, Python, JavaScript, TypeScript, Go, or Make; a cron job; a make target | `references/script.md` |
| A CI pipeline: Jenkinsfile, GitHub Actions, SemVer, SonarQube, image scanning | `references/gitops-pipeline-developer.md` |
| GitOps delivery: ArgoCD or Flux, Helm charts, rollout strategy | `references/gitops-cd-developer.md` |
| A Terraform or OpenTofu module | `references/terraform-module-developer.md` |
| Pre-commit hooks, Husky, lint-staged | `references/pre-commit-setup.md` |
| Build, scaffold, or fix an Agent Skill | `references/skill-builder.md` |
| Scrub org names and internal details before publishing | `references/generic-by-design.md` |
| Plan a product or feature: site map, phased build plan | `references/information-architecture.md` |
| Stress-test an idea in one written report, "poke holes in this" | `references/deep-discovery.md` |
| Walk a plan's open decisions one question at a time, "grill me" | `references/plan-interview.md` |
| Find shallow modules and refactors in existing code | `references/architecture-audit.md` |
| A QA session that files GitHub issues | `references/qa.md` |
| An interactive HTML deck with Three.js scenes | `references/interactive-deck-builder.md` |
| A UI that looks AI-generated, "de-slop this design" | `references/ui-deslop.md` |
| Teaching mode: explain as a tutor while working | `references/teacher-mode.md` |

Each entry also has a typed command, `/black-iris:<entry>`.
