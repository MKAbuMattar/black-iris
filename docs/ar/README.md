<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/hero-ar-dark.svg">
  <img src="../../.github/assets/readme/hero-ar-light.svg" width="100%" alt="black-iris: قواعد عمل لوكيل البرمجة في مهارة واحدة، مع جدول الأنماط">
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
<p align="center">قواعد عمل لوكيل البرمجة، في مهارة واحدة.</p>

<p align="center"><a href="../../README.md">English</a> | <a href="../../docs/es/README.md">Espanol</a> | <a href="README.md">العربية</a></p>

<p align="center">مهارة واحدة من قواعد العمل لوكيل البرمجة. تُشكّل كل رد لقارئ لديه فرط الحركة ونقص الانتباه، وتحذف علامات النص المولَّد بالذكاء الاصطناعي من كل ما يكتبه الوكيل، وتُبقي تغييرات الكود دقيقة ومحدودة، وتكتب بوابات إنجاز قبل العمل الطويل، وتُطلق فروع أفكار معزولة، وتعقد مجلساً لقرار، وتُسابق متسابقين على إجابة واحدة، وتبني ميزة وتراجعها من أولها إلى آخرها، وتتتبع الخلل حتى جذره، وتكتب أوامر لأدوات أخرى، وتُرتّب ذاكرة الجلسة، وتنقل الجلسة عبر الضغط، وتكرر المهمة حتى تتحقق كل البوابات، وتُبقي البيانات الضخمة خارج نافذة السياق، وتتولى رسائل الالتزام والتسمية ومراجعة الفروقات. موجّه بحجم 13 كيلوبايت تقريباً، تحت ميزانية 16,000 بايت، يوجّه 18 نمطاً، لخمسة عشر منها ملف مرجعي خاص، ومعها 15 مدخلاً لمجالات لا يغطيها أي نمط.</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/section-install-ar-dark.svg">
  <img src="../../.github/assets/readme/section-install-ar-light.svg" width="100%" alt="التثبيت">
</picture>

Claude Code، إضافة مع خطاف بداية الجلسة:

```bash
claude plugin marketplace add MKAbuMattar/black-iris
claude plugin install black-iris@black-iris
```

أي وكيل يقرأ Agent Skills، المهارة فقط:

```bash
npx skills add MKAbuMattar/black-iris -g
```

بقية الوكلاء، ومنهم Codex وKimi وGemini CLI وOpenCode وZ Code وDeepSeek Harness
وCopilot وZed وHermes وPi وAntigravity وCursor، في [INSTALL.md](INSTALL.md).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/section-use-ar-dark.svg">
  <img src="../../.github/assets/readme/section-use-ar-light.svg" width="100%" alt="الاستخدام">
</picture>

اكتب `/black-iris:black-iris` في Claude Code، أو `/black-iris` في الوكلاء
الآخرين، فيُفعِّل الموجِّه كل الأنماط؛ ويقرأ كل نمط مرجعه فقط حين يحتاجه طلبك.
تبقى Shape وBuild وقائمة Cut فعّالة حتى تقول "stop black-iris". لتشغيل نمط
واحد مباشرة: `/black-iris:deslop` في Claude Code، أو `/black-iris-deslop` في
أي وكيل يقرأ Agent Skills، أو اطلبه بكلماته المحفّزة.

| | Claude Code | وكلاء آخرون | أو قل | ماذا يفعل |
|---|---|---|---|---|
| <img src="../../skills/black-iris/assets/logo.svg" width="80" alt="black-iris"> | `/black-iris:black-iris` | `/black-iris` | "black-iris" | كل الأنماط مع Shape وBuild وقائمة Cut |
| <img src="../../skills/black-iris/assets/modes/deslop.svg" width="80" alt="deslop"> | `/black-iris:deslop` | `/black-iris-deslop` | "deslop"، "humanize" | إزالة علامات الذكاء الاصطناعي مع الحفاظ على كل حقيقة |
| <img src="../../skills/black-iris/assets/modes/gates.svg" width="80" alt="gates"> | `/black-iris:gates` | `/black-iris-gates` | "gates"، "do not stop until done" | سجل قابل للتحقق قبل العمل الطويل |
| <img src="../../skills/black-iris/assets/modes/ideate.svg" width="80" alt="ideate"> | `/black-iris:ideate` | `/black-iris-ideate` | "ideate"، "brainstorm" | فروع متوازية معزولة ثم حكم نهائي |
| <img src="../../skills/black-iris/assets/modes/prompt.svg" width="80" alt="prompt"> | `/black-iris:prompt` | `/black-iris-prompt` | "write a prompt for X" | أمر واحد جاهز للصق في أداة محددة |
| <img src="../../skills/black-iris/assets/modes/council.svg" width="80" alt="council"> | `/black-iris:council` | `/black-iris-council` | "council this"، "pressure-test this" | خمسة مستشارين معزولين، مراجعة مجهولة، حكم واحد |
| <img src="../../skills/black-iris/assets/modes/factory.svg" width="80" alt="factory"> | `/black-iris:factory` | `/black-iris-factory` | "factory this" | مواصفة، ثم بناء، ثم مراجعات متوازية بقدر ما يلمسه التغيير، ثم دمج أو تصعيد سؤال تجاري إليك |
| <img src="../../skills/black-iris/assets/modes/jerash.svg" width="80" alt="jerash"> | `/black-iris:jerash` | `/black-iris-jerash` | "race this"، "try again" | مئة متسابق في جولات من النقد والتحكيم حتى تبقى إجابة واحدة |
| <img src="../../skills/black-iris/assets/modes/siq.svg" width="80" alt="siq"> | `/black-iris:siq` | `/black-iris-siq` | "handoff"، "resume where we left off" | تكتب القرارات والأدلة والتصحيحات قبل الضغط وتقرؤها بعده |
| <img src="../../skills/black-iris/assets/modes/dabke.svg" width="80" alt="dabke"> | `/black-iris:dabke` | `/black-iris-dabke` | "loop until done"، "keep going without stopping" | تكرر المهمة خطوة بخطوة حتى تتحقق كل البوابات؛ لا تتصرف إلا بثقة عالية، وإلا تحقق أولاً |
| <img src="../../skills/black-iris/assets/modes/athar.svg" width="80" alt="athar"> | `/black-iris:athar` | `/black-iris-athar` | "debug this"، "why is this failing" | تتبع الخلل حتى سببه الجذري: إعادة إنتاجه أولاً، ثم تصغيره، ثم التنصيف، وفرضية واحدة في كل مرة |
| <img src="../../skills/black-iris/assets/modes/memory.svg" width="80" alt="memory"> | `/black-iris:memory` | `/black-iris-memory` | "autodream"، "consolidate memory" | حصاد معرفة الجلسة والتحقق منها |
| <img src="../../skills/black-iris/assets/modes/context.svg" width="80" alt="context"> | `/black-iris:context` | `/black-iris-context` | "analyze this log" | استخلاص الإجابة من البيانات الكبيرة دون إغراق السياق |
| <img src="../../skills/black-iris/assets/modes/ship.svg" width="80" alt="ship"> | `/black-iris:ship` | `/black-iris-ship` | "commit message"، "PR body" | التزامات اصطلاحية مع سبب حقيقي |
| <img src="../../skills/black-iris/assets/modes/name.svg" width="80" alt="name"> | `/black-iris:name` | `/black-iris-name` | "rename"، "name this" | معرّفات صادقة في القراءة |
| <img src="../../skills/black-iris/assets/modes/review.svg" width="80" alt="review"> | `/black-iris:review` | `/black-iris-review` | "review this diff" | خمس ملاحظات مرتبة دون إعادة كتابة |

اضبط الطول عبر `/black-iris lite` أو `full` أو `deep`.

**المجالات.** خمسة عشر مدخلاً تغطي عملاً لا يقوم به أي نمط. اكتب الأمر
وبعده المهمة، أو اطلبها مباشرة: "اكتب سكربت go يجلب هذه الروابط" يصل إلى
مدخل script دون كتابة الأمر.

| | Claude Code | وكلاء آخرون | مثال |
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

مدخل script يكتب بـ Bash أو Python أو JavaScript أو TypeScript أو Go أو Make،
والكلمة الأولى تختار اللغة. النمط يتقدم على المدخل في ميدانه: "review this"
هو Review، و"brainstorm" هو Ideate.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/section-store-ar-dark.svg">
  <img src="../../.github/assets/readme/section-store-ar-light.svg" width="100%" alt="أين تكتب">
</picture>

كل ما يخص المشروع يُحفظ تحت `~/.BLACK_IRIS_AGENTS/projects/<slug>/`: سجلات
البوابات، الذاكرة، الملفات المؤقتة. لا يُكتب شيء داخل مستودعك أو في
`~/.claude`. أنشئ `~/.BLACK_IRIS_AGENTS/always-on` ليُعيد خطاف Claude Code حقن
الموجّه وفهرس ذاكرة مشروعك عند كل بداية جلسة؛ ويقرأ النمط مرجعه حين يعمل.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.github/assets/readme/section-repo-ar-dark.svg">
  <img src="../../.github/assets/readme/section-repo-ar-light.svg" width="100%" alt="المستودع">
</picture>

- `skills/black-iris/` هو المهارة: `SKILL.md` و`references/` و`scripts/`.
- `hooks/` فيه ستة خطافات لـ Claude Code على حدثين، وكل منها متوقف حتى
  تشغّله. عند بداية الجلسة يعيد `reinject.sh` حقن الموجّه ويقرأ
  `siq-start.sh` تسليم Siq. وعند التوقف يمنع `gates-stop.sh` التوقف ما دامت
  بوابات غير متحققة، ويسأل `memory-stop.sh` هل تستحق الجلسة الحصاد، ويطلب
  `siq-stop.sh` تسليماً قبل الضغط، ويقود `dabke-stop.sh` حلقة Dabke إلى
  خطوتها التالية. طريقة تشغيل كل منها في [INSTALL.md](INSTALL.md).
- ملفات التعريف في الجذر تُغلّف المهارة نفسها لـ Codex وKimi وQwen وGemini
  وAntigravity وPi.
- كل مدخل مجال منظّم مثل النمط: مرجع يُوصَل إليه عبر `references/domains.md`،
  وبجانبه ملاحظات وقوالب، وأمر يُكتب. أيقونات الأنماط والمداخل تُولَّد من
  `.github/assets/readme/build.py`.

افحص قبل الالتزام: `python3 skills/black-iris/scripts/universal/check.py`.

الرخصة: GPL-2.0-only للمهارة وللمستودع كله. انظر [.github/LICENSE](../../.github/LICENSE).
