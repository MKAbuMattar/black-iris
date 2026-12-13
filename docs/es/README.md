<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/hero-es-dark.svg">
  <img src="../../.github/assets/readme/hero-es-light.svg" width="100%" alt="black-iris: disciplinas para un agente de programacion en una sola habilidad, con su tabla de modos">
</picture>
</p>

<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/logo-dark.svg">
  <img src="../../.github/assets/readme/logo-light.svg" width="112" alt="black-iris logo, a geometric black iris">
</picture>
</p>

<h1 align="center">black-iris</h1>
<p align="center"><em>السوسنة السوداء</em></p>
<p align="center">Disciplinas para un agente de programacion, en una sola habilidad.</p>

<p align="center"><a href="../../README.md">English</a> | <a href="README.md">Espanol</a> | <a href="../../docs/ar/README.md">العربية</a></p>

<p align="center">Una sola habilidad de disciplinas para un agente de programacion. Da forma a cada respuesta para un lector con TDAH, elimina las marcas de texto generado por IA de todo lo que el agente escribe, mantiene los cambios de codigo quirurgicos, escribe puertas de finalizacion antes de trabajos largos, lanza ramas de ideacion aisladas, reune un consejo ante una decision, hace competir participantes por una respuesta, construye y revisa una funcionalidad de principio a fin, rastrea un fallo hasta su raiz, redacta prompts para otras herramientas, consolida la memoria de la sesion, lleva la sesion a traves de la compactacion, repite una tarea hasta cumplir cada puerta, mantiene los datos masivos fuera de la ventana de contexto y se ocupa de los mensajes de commit, los nombres y la revision de diffs. Un enrutador de unos 13 KB, bajo un presupuesto de 16.000 bytes, dirige 18 modos, 15 de ellos con su propio archivo de referencia, mas 15 entradas de dominio para el trabajo que ningun modo cubre.</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/section-install-es-dark.svg">
  <img src="../../.github/assets/readme/section-install-es-light.svg" width="100%" alt="Instalacion">
</picture>

Claude Code, plugin con el hook de inicio de sesion:

```bash
claude plugin marketplace add MKAbuMattar/black-iris
claude plugin install black-iris@black-iris
```

Cualquier agente que lea Agent Skills, solo la habilidad:

```bash
npx skills add MKAbuMattar/black-iris -g
```

El resto de agentes, incluidos Codex, Kimi, Gemini CLI, OpenCode, Z Code,
DeepSeek Harness, Copilot, Zed, Hermes, Pi, Antigravity y Cursor, esta en
[INSTALL.md](INSTALL.md).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/section-use-es-dark.svg">
  <img src="../../.github/assets/readme/section-use-es-light.svg" width="100%" alt="Uso">
</picture>

Escribe `/black-iris:black-iris` en Claude Code, o `/black-iris` en otros
agentes, y el enrutador activa todos los modos; cada modo lee su referencia
solo cuando tu peticion la necesita. Shape, Build y la Cut list quedan activos
hasta que digas "stop black-iris". Para ejecutar un solo modo:
`/black-iris:deslop` en Claude Code, `/black-iris-deslop` en cualquier agente
que lea Agent Skills, o pidelo con sus palabras disparadoras.

| | Claude Code | Otros agentes | O di | Que hace |
|---|---|---|---|---|
| <img src="../../skills/black-iris/assets/logo.svg" width="80" alt="black-iris"> | `/black-iris:black-iris` | `/black-iris` | "black-iris" | Todos los modos, Shape, Build y la Cut list |
| <img src="../../skills/black-iris/assets/modes/deslop.svg" width="80" alt="deslop"> | `/black-iris:deslop` | `/black-iris-deslop` | "deslop", "humanize" | Quita las marcas de IA, conserva cada hecho |
| <img src="../../skills/black-iris/assets/modes/gates.svg" width="80" alt="gates"> | `/black-iris:gates` | `/black-iris-gates` | "gates", "do not stop until done" | Un registro comprobable antes de un trabajo largo |
| <img src="../../skills/black-iris/assets/modes/ideate.svg" width="80" alt="ideate"> | `/black-iris:ideate` | `/black-iris-ideate` | "ideate", "brainstorm" | Ramas paralelas aisladas y luego un veredicto |
| <img src="../../skills/black-iris/assets/modes/prompt.svg" width="80" alt="prompt"> | `/black-iris:prompt` | `/black-iris-prompt` | "write a prompt for X" | Un prompt listo para pegar en una herramienta concreta |
| <img src="../../skills/black-iris/assets/modes/council.svg" width="80" alt="council"> | `/black-iris:council` | `/black-iris-council` | "council this", "pressure-test this" | Cinco asesores aislados, revision anonima, un veredicto |
| <img src="../../skills/black-iris/assets/modes/factory.svg" width="80" alt="factory"> | `/black-iris:factory` | `/black-iris-factory` | "factory this" | Especificacion, construccion, revisiones en paralelo segun lo que toca el cambio, luego fusiona o te escala una pregunta de negocio |
| <img src="../../skills/black-iris/assets/modes/jerash.svg" width="80" alt="jerash"> | `/black-iris:jerash` | `/black-iris-jerash` | "race this", "try again" | 100 participantes compiten en rondas de critica y juicio; una respuesta gana la pista |
| <img src="../../skills/black-iris/assets/modes/siq.svg" width="80" alt="siq"> | `/black-iris:siq` | `/black-iris-siq` | "handoff", "resume where we left off" | Escribe decisiones, pruebas y correcciones antes de la compactacion y las lee despues |
| <img src="../../skills/black-iris/assets/modes/dabke.svg" width="80" alt="dabke"> | `/black-iris:dabke` | `/black-iris-dabke` | "loop until done", "keep going without stopping" | Repite la tarea paso a paso hasta cumplir cada puerta; actua solo con alta confianza y si no, investiga primero |
| <img src="../../skills/black-iris/assets/modes/athar.svg" width="80" alt="athar"> | `/black-iris:athar` | `/black-iris-athar` | "debug this", "why is this failing" | Rastrea un fallo hasta su causa raiz: primero reproducirlo, reducirlo, biseccionar, una hipotesis a la vez |
| <img src="../../skills/black-iris/assets/modes/memory.svg" width="80" alt="memory"> | `/black-iris:memory` | `/black-iris-memory` | "autodream", "consolidate memory" | Cosecha y verifica el conocimiento de la sesion |
| <img src="../../skills/black-iris/assets/modes/context.svg" width="80" alt="context"> | `/black-iris:context` | `/black-iris-context` | "analyze this log" | Deriva respuestas de datos masivos, sin volcarlos |
| <img src="../../skills/black-iris/assets/modes/ship.svg" width="80" alt="ship"> | `/black-iris:ship` | `/black-iris-ship` | "commit message", "PR body" | Commits convencionales con un porque real |
| <img src="../../skills/black-iris/assets/modes/name.svg" width="80" alt="name"> | `/black-iris:name` | `/black-iris-name` | "rename", "name this" | Identificadores que dicen la verdad |
| <img src="../../skills/black-iris/assets/modes/review.svg" width="80" alt="review"> | `/black-iris:review` | `/black-iris-review` | "review this diff" | Cinco hallazgos ordenados, sin reescrituras |

Ajusta la longitud con `/black-iris lite`, `full` o `deep`.

**Dominios.** Quince entradas cubren el trabajo que ningun modo hace. Escribe
el comando con la tarea detras, o simplemente pidelo: "escribe un script en
go que descargue estas URLs" llega a la entrada script sin el comando.

| | Claude Code | Otros agentes | Ejemplo |
|---|---|---|---|
| <img src="../../skills/black-iris/assets/domains/script.svg" width="80" height="80" alt="script"> | `/black-iris:script` | `/black-iris-script` | `/black-iris:script go fetch all URLs in urls.txt in parallel` |
| <img src="../../skills/black-iris/assets/domains/gitops-pipeline-developer.svg" width="80" height="80" alt="gitops-pipeline-developer"> | `/black-iris:gitops-pipeline-developer` | `/black-iris-gitops-pipeline-developer` | `/black-iris:gitops-pipeline-developer GitHub Actions release on tag with SemVer and an image scan` |
| <img src="../../skills/black-iris/assets/domains/gitops-cd-developer.svg" width="80" height="80" alt="gitops-cd-developer"> | `/black-iris:gitops-cd-developer` | `/black-iris-gitops-cd-developer` | `/black-iris:gitops-cd-developer ArgoCD app of apps for staging and prod` |
| <img src="../../skills/black-iris/assets/domains/terraform-module-developer.svg" width="80" height="80" alt="terraform-module-developer"> | `/black-iris:terraform-module-developer` | `/black-iris-terraform-module-developer` | `/black-iris:terraform-module-developer aws s3 bucket with versioning` |
| <img src="../../skills/black-iris/assets/domains/pre-commit-setup.svg" width="80" height="80" alt="pre-commit-setup"> | `/black-iris:pre-commit-setup` | `/black-iris-pre-commit-setup` | `/black-iris:pre-commit-setup python repo with ruff and gitleaks` |
| <img src="../../skills/black-iris/assets/domains/skill-builder.svg" width="80" height="80" alt="skill-builder"> | `/black-iris:skill-builder` | `/black-iris-skill-builder` | `/black-iris:skill-builder turn my release checklist into a skill` |
| <img src="../../skills/black-iris/assets/domains/generic-by-design.svg" width="80" height="80" alt="generic-by-design"> | `/black-iris:generic-by-design` | `/black-iris-generic-by-design` | `/black-iris:generic-by-design scrub this repo before I open-source it` |
| <img src="../../skills/black-iris/assets/domains/information-architecture.svg" width="80" height="80" alt="information-architecture"> | `/black-iris:information-architecture` | `/black-iris-information-architecture` | `/black-iris:information-architecture a booking app for a small clinic` |
| <img src="../../skills/black-iris/assets/domains/deep-discovery.svg" width="80" height="80" alt="deep-discovery"> | `/black-iris:deep-discovery` | `/black-iris-deep-discovery` | `/black-iris:deep-discovery poke holes in a paid tier for the CLI` |
| <img src="../../skills/black-iris/assets/domains/plan-interview.svg" width="80" height="80" alt="plan-interview"> | `/black-iris:plan-interview` | `/black-iris-plan-interview` | `/black-iris:plan-interview grill me on PLAN.md` |
| <img src="../../skills/black-iris/assets/domains/architecture-audit.svg" width="80" height="80" alt="architecture-audit"> | `/black-iris:architecture-audit` | `/black-iris-architecture-audit` | `/black-iris:architecture-audit src/billing` |
| <img src="../../skills/black-iris/assets/domains/qa.svg" width="80" height="80" alt="qa"> | `/black-iris:qa` | `/black-iris-qa` | `/black-iris:qa the checkout button does nothing on Safari` |
| <img src="../../skills/black-iris/assets/domains/interactive-deck-builder.svg" width="80" height="80" alt="interactive-deck-builder"> | `/black-iris:interactive-deck-builder` | `/black-iris-interactive-deck-builder` | `/black-iris:interactive-deck-builder a 10-slide talk on our Kafka migration` |
| <img src="../../skills/black-iris/assets/domains/ui-deslop.svg" width="80" height="80" alt="ui-deslop"> | `/black-iris:ui-deslop` | `/black-iris-ui-deslop` | `/black-iris:ui-deslop the landing page in app/page.tsx` |
| <img src="../../skills/black-iris/assets/domains/teacher-mode.svg" width="80" height="80" alt="teacher-mode"> | `/black-iris:teacher-mode` | `/black-iris-teacher-mode` | `/black-iris:teacher-mode explain Go channels while we fix this test` |

La entrada script escribe Bash, Python, JavaScript, TypeScript, Go o Make; la
primera palabra elige el lenguaje. Un modo gana a una entrada en su propio
terreno: "review this" es Review, "brainstorm" es Ideate.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/section-store-es-dark.svg">
  <img src="../../.github/assets/readme/section-store-es-light.svg" width="100%" alt="Donde escribe">
</picture>

Todo lo que es por proyecto va a `~/.BLACK_IRIS_AGENTS/projects/<slug>/`:
registros de puertas, memoria, borradores. Nada cae en tu repositorio ni en
`~/.claude`. Crea `~/.BLACK_IRIS_AGENTS/always-on` para que el hook de Claude
Code reinyecte el enrutador y el indice de memoria de tu proyecto en cada inicio
de sesion; un modo lee su referencia cuando se activa.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/section-repo-es-dark.svg">
  <img src="../../.github/assets/readme/section-repo-es-light.svg" width="100%" alt="Repositorio">
</picture>

- `skills/black-iris/` es la habilidad: `SKILL.md`, `references/`, `scripts/`.
- `hooks/` tiene seis hooks de Claude Code en dos eventos, cada uno apagado
  hasta que lo activas. Al iniciar la sesion, `reinject.sh` reinyecta el
  enrutador y `siq-start.sh` lee un relevo de Siq. Al parar, `gates-stop.sh`
  impide parar con puertas sin cumplir, `memory-stop.sh` pregunta si vale la
  pena cosechar la sesion, `siq-stop.sh` pide un relevo antes de la
  compactacion y `dabke-stop.sh` lleva un bucle de Dabke a su siguiente paso.
  [INSTALL.md](INSTALL.md) explica como activar cada uno.
- Los manifiestos de la raiz empaquetan la misma habilidad para Codex, Kimi,
  Qwen, Gemini, Antigravity y Pi.
- Cada entrada de dominio esta organizada como un modo: una referencia a la
  que se llega por `references/domains.md`, notas y plantillas al lado, y un
  comando. Los iconos de modos y entradas salen de
  `.github/assets/readme/build.py`.

Pasa el lint antes de hacer commit: `python3 skills/black-iris/scripts/universal/check.py`.

Licencia: GPL-2.0-only para la habilidad y todo el repositorio. Ver [.github/LICENSE](../../.github/LICENSE).
