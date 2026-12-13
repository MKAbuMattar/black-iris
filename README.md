<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/readme/hero-en-dark.svg">
  <img src=".github/assets/readme/hero-en-light.svg" width="100%" alt="black-iris: disciplines for a coding agent in one skill, with its routing table of modes">
</picture>
</p>

<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/readme/logo-dark.svg">
  <img src=".github/assets/readme/logo-light.svg" width="112" alt="black-iris logo, a geometric black iris">
</picture>
</p>

<h1 align="center">black-iris</h1>
<p align="center"><em>السوسنة السوداء</em></p>
<p align="center">Disciplines for a coding agent, in one skill.</p>

<p align="center"><a href="README.md">English</a> | <a href="docs/es/README.md">Espanol</a> | <a href="docs/ar/README.md">العربية</a></p>

<p align="center">One skill of disciplines for a coding agent. It shapes every reply for a reader with ADHD, cuts AI tells from anything the agent writes, keeps code changes surgical, writes completion gates before long work, fans out isolated ideation branches, convenes a council on a decision, races entrants for one answer, builds and reviews a feature end to end, traces a bug to its root, writes prompts for other tools, consolidates session memory, hands the session across compaction, loops a task until every gate is met, keeps bulk data out of the context window, and handles commit text, naming, and diff review. A router of about 13 KB, held under a 16,000-byte budget, routes 18 modes, 15 of them through their own reference file, plus 15 domain entries for work no mode covers.</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/readme/section-install-en-dark.svg">
  <img src=".github/assets/readme/section-install-en-light.svg" width="100%" alt="Install">
</picture>

Claude Code, plugin with the session-start hook:

```bash
claude plugin marketplace add MKAbuMattar/black-iris
claude plugin install black-iris@black-iris
```

Any agent that reads Agent Skills, skill only:

```bash
npx skills add MKAbuMattar/black-iris -g
```

Every other agent, including Codex, Kimi, Gemini CLI, OpenCode, Z Code,
DeepSeek Harness, Copilot, Zed, Hermes, Pi, Antigravity, and Cursor, is in
[docs/en/INSTALL.md](docs/en/INSTALL.md), also in
[Arabic](docs/ar/INSTALL.md) and [Spanish](docs/es/INSTALL.md).

Already installed? Updating is its own page, because `add` and `install` will
not move you to a new version: [docs/en/UPDATE.md](docs/en/UPDATE.md), also in
[Arabic](docs/ar/UPDATE.md) and [Spanish](docs/es/UPDATE.md). Every page is
indexed at [docs/](docs/README.md).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/readme/section-use-en-dark.svg">
  <img src=".github/assets/readme/section-use-en-light.svg" width="100%" alt="Use">
</picture>

Type `/black-iris:black-iris` in Claude Code, or `/black-iris` in other
agents, and the router turns every mode on; each mode reads its reference only
when your ask needs it. Shape, Build, and the Cut list stay on until you say
"stop black-iris". To run one mode directly: `/black-iris:deslop` in Claude
Code, `/black-iris-deslop` in any agent that reads Agent Skills, or ask with
its trigger words.

| | Claude Code | Other agents | Or say | What it does |
|---|---|---|---|---|
| <img src="skills/black-iris/assets/logo.svg" width="80" height="80" alt="black-iris"> | `/black-iris:black-iris` | `/black-iris` | "black-iris" | Every mode, Shape, Build, and the Cut list |
| <img src="skills/black-iris/assets/modes/deslop.svg" width="80" height="80" alt="deslop"> | `/black-iris:deslop` | `/black-iris-deslop` | "deslop", "humanize" | Remove AI tells, keep every fact |
| <img src="skills/black-iris/assets/modes/gates.svg" width="80" height="80" alt="gates"> | `/black-iris:gates` | `/black-iris-gates` | "gates", "do not stop until done" | A checkable ledger before long work |
| <img src="skills/black-iris/assets/modes/ideate.svg" width="80" height="80" alt="ideate"> | `/black-iris:ideate` | `/black-iris-ideate` | "ideate", "brainstorm" | Isolated parallel branches, then a verdict |
| <img src="skills/black-iris/assets/modes/prompt.svg" width="80" height="80" alt="prompt"> | `/black-iris:prompt` | `/black-iris-prompt` | "write a prompt for X" | One paste-ready prompt for a named tool |
| <img src="skills/black-iris/assets/modes/council.svg" width="80" height="80" alt="council"> | `/black-iris:council` | `/black-iris-council` | "council this", "pressure-test this" | Five isolated advisors, anonymous review, one verdict |
| <img src="skills/black-iris/assets/modes/factory.svg" width="80" height="80" alt="factory"> | `/black-iris:factory` | `/black-iris-factory` | "factory this" | Spec, build, parallel reviews scoped to the diff, then merge or escalate a business question to you |
| <img src="skills/black-iris/assets/modes/jerash.svg" width="80" height="80" alt="jerash"> | `/black-iris:jerash` | `/black-iris-jerash` | "race this", "try again" | 100 entrants race in heats of critique and judging; one entry holds the lane |
| <img src="skills/black-iris/assets/modes/siq.svg" width="80" height="80" alt="siq"> | `/black-iris:siq` | `/black-iris-siq` | "handoff", "resume where we left off" | Writes decisions, proof, and corrections before compaction and reads them back after |
| <img src="skills/black-iris/assets/modes/dabke.svg" width="80" height="80" alt="dabke"> | `/black-iris:dabke` | `/black-iris-dabke` | "loop until done", "keep going without stopping" | Loops the task step by step until every gate is met; acts only at high confidence, investigates first otherwise |
| <img src="skills/black-iris/assets/modes/athar.svg" width="80" height="80" alt="athar"> | `/black-iris:athar` | `/black-iris-athar` | "debug this", "why is this failing" | Traces a bug to its root cause: repro first, shrink, bisect, one hypothesis at a time |
| <img src="skills/black-iris/assets/modes/memory.svg" width="80" height="80" alt="memory"> | `/black-iris:memory` | `/black-iris-memory` | "autodream", "consolidate memory" | Harvest and verify session knowledge |
| <img src="skills/black-iris/assets/modes/context.svg" width="80" height="80" alt="context"> | `/black-iris:context` | `/black-iris-context` | "analyze this log" | Derive answers from bulk data, never dump it |
| <img src="skills/black-iris/assets/modes/ship.svg" width="80" height="80" alt="ship"> | `/black-iris:ship` | `/black-iris-ship` | "commit message", "PR body" | Conventional commits with a real why |
| <img src="skills/black-iris/assets/modes/name.svg" width="80" height="80" alt="name"> | `/black-iris:name` | `/black-iris-name` | "rename", "name this" | Identifiers that read true |
| <img src="skills/black-iris/assets/modes/review.svg" width="80" height="80" alt="review"> | `/black-iris:review` | `/black-iris-review` | "review this diff" | Five ranked findings, no rewrites |

Dial the length with `/black-iris lite`, `full`, or `deep`.

**Domains.** Fifteen entries cover work no mode does. Type the command with
the task after it, or just ask: "write a go script that fetches these URLs"
routes to the script entry without the command.

| | Claude Code | Other agents | Example |
|---|---|---|---|
| <img src="skills/black-iris/assets/domains/script.svg" width="80" height="80" alt="script"> | `/black-iris:script` | `/black-iris-script` | `/black-iris:script go fetch all URLs in urls.txt in parallel` |
| <img src="skills/black-iris/assets/domains/gitops-pipeline-developer.svg" width="80" height="80" alt="gitops-pipeline-developer"> | `/black-iris:gitops-pipeline-developer` | `/black-iris-gitops-pipeline-developer` | `/black-iris:gitops-pipeline-developer GitHub Actions release on tag with SemVer and an image scan` |
| <img src="skills/black-iris/assets/domains/gitops-cd-developer.svg" width="80" height="80" alt="gitops-cd-developer"> | `/black-iris:gitops-cd-developer` | `/black-iris-gitops-cd-developer` | `/black-iris:gitops-cd-developer ArgoCD app of apps for staging and prod` |
| <img src="skills/black-iris/assets/domains/terraform-module-developer.svg" width="80" height="80" alt="terraform-module-developer"> | `/black-iris:terraform-module-developer` | `/black-iris-terraform-module-developer` | `/black-iris:terraform-module-developer aws s3 bucket with versioning` |
| <img src="skills/black-iris/assets/domains/pre-commit-setup.svg" width="80" height="80" alt="pre-commit-setup"> | `/black-iris:pre-commit-setup` | `/black-iris-pre-commit-setup` | `/black-iris:pre-commit-setup python repo with ruff and gitleaks` |
| <img src="skills/black-iris/assets/domains/skill-builder.svg" width="80" height="80" alt="skill-builder"> | `/black-iris:skill-builder` | `/black-iris-skill-builder` | `/black-iris:skill-builder turn my release checklist into a skill` |
| <img src="skills/black-iris/assets/domains/generic-by-design.svg" width="80" height="80" alt="generic-by-design"> | `/black-iris:generic-by-design` | `/black-iris-generic-by-design` | `/black-iris:generic-by-design scrub this repo before I open-source it` |
| <img src="skills/black-iris/assets/domains/information-architecture.svg" width="80" height="80" alt="information-architecture"> | `/black-iris:information-architecture` | `/black-iris-information-architecture` | `/black-iris:information-architecture a booking app for a small clinic` |
| <img src="skills/black-iris/assets/domains/deep-discovery.svg" width="80" height="80" alt="deep-discovery"> | `/black-iris:deep-discovery` | `/black-iris-deep-discovery` | `/black-iris:deep-discovery poke holes in a paid tier for the CLI` |
| <img src="skills/black-iris/assets/domains/plan-interview.svg" width="80" height="80" alt="plan-interview"> | `/black-iris:plan-interview` | `/black-iris-plan-interview` | `/black-iris:plan-interview grill me on PLAN.md` |
| <img src="skills/black-iris/assets/domains/architecture-audit.svg" width="80" height="80" alt="architecture-audit"> | `/black-iris:architecture-audit` | `/black-iris-architecture-audit` | `/black-iris:architecture-audit src/billing` |
| <img src="skills/black-iris/assets/domains/qa.svg" width="80" height="80" alt="qa"> | `/black-iris:qa` | `/black-iris-qa` | `/black-iris:qa the checkout button does nothing on Safari` |
| <img src="skills/black-iris/assets/domains/interactive-deck-builder.svg" width="80" height="80" alt="interactive-deck-builder"> | `/black-iris:interactive-deck-builder` | `/black-iris-interactive-deck-builder` | `/black-iris:interactive-deck-builder a 10-slide talk on our Kafka migration` |
| <img src="skills/black-iris/assets/domains/ui-deslop.svg" width="80" height="80" alt="ui-deslop"> | `/black-iris:ui-deslop` | `/black-iris-ui-deslop` | `/black-iris:ui-deslop the landing page in app/page.tsx` |
| <img src="skills/black-iris/assets/domains/teacher-mode.svg" width="80" height="80" alt="teacher-mode"> | `/black-iris:teacher-mode` | `/black-iris-teacher-mode` | `/black-iris:teacher-mode explain Go channels while we fix this test` |

The script entry writes Bash, Python, JavaScript, TypeScript, Go, or Make;
the first word picks the language. A mode outranks an entry on its own
ground: "review this" is Review, "brainstorm" is Ideate.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/readme/section-store-en-dark.svg">
  <img src=".github/assets/readme/section-store-en-light.svg" width="100%" alt="Where it writes">
</picture>

Everything per project goes under `~/.BLACK_IRIS_AGENTS/projects/<slug>/`:
gate ledgers, memory, scratch. Nothing lands in your repo or in `~/.claude`.
Set `~/.BLACK_IRIS_AGENTS/always-on` to have the Claude Code hook re-inject
the router and your project's memory index at every session start; a mode
reads its reference when it fires.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/readme/section-repo-en-dark.svg">
  <img src=".github/assets/readme/section-repo-en-light.svg" width="100%" alt="Repo">
</picture>

- `skills/black-iris/` is the skill: `SKILL.md`, `references/`, `scripts/`.
- `hooks/` holds six Claude Code hooks on two events, each off until you
  turn it on. At session start, `reinject.sh` re-injects the router and
  `siq-start.sh` reads a Siq handoff back. At stop, `gates-stop.sh` refuses a
  stop while gates are unmet, `memory-stop.sh` asks whether a session is
  worth harvesting, `siq-stop.sh` asks for a handoff before compaction, and
  `dabke-stop.sh` walks a Dabke loop to its next step. `docs/en/INSTALL.md`
  has the switch for each.
- Root manifests package the same skill for Codex (plugin and marketplace),
  Kimi, Qwen, Gemini, Antigravity, and Pi.
- `evals/` is the case set and runner. `evals/RESULTS.md` claims no benchmark.
- Each domain entry is laid out like a mode: a reference reached through
  `references/domains.md`, deeper notes and templates beside it, and a typed
  command. Icons for modes and entries come from
  `.github/assets/readme/build.py`.

Where things are going: [docs/en/ROADMAP.md](docs/en/ROADMAP.md). How to contribute:
[.github/CONTRIBUTING.md](.github/CONTRIBUTING.md). Why it is built this way:
[docs/en/DESIGN.md](docs/en/DESIGN.md) and [docs/en/PRODUCT.md](docs/en/PRODUCT.md). How Siq
hands a session across compaction: [docs/en/SIQ.md](docs/en/SIQ.md).

Lint before committing: `python3 skills/black-iris/scripts/universal/check.py`.

License: GPL-2.0-only for the skill and the whole repo. See [.github/LICENSE](.github/LICENSE).
