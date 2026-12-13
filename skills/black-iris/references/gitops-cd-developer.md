# GitOps CD Developer

## When

GitOps continuous delivery: an App-of-Apps tree (ArgoCD, or Flux 2 with `Kustomization` +
`HelmRelease`), a shareable Helm chart, per-environment values, a rollout strategy, sync
waves and self-heal, a chart pushed to an OCI registry. Not for the CI side (images,
Jenkinsfiles, GitHub Actions, SemVer tags, image scanning): that is
`references/gitops-pipeline-developer.md`.

Targets ArgoCD 2.10+, Helm 3.14+, Kubernetes 1.27+. Optional: Argo Rollouts for canary or
blue-green, Gateway API for HTTPRoute.

CI writes a new image tag and digest into a `values-<env>.yaml` in the GitOps repo; a root
Application renders child Applications; each child renders the shared chart with that env's
values. No `kubectl apply` from a pipeline: the cluster is whatever git says. If the team
already runs ArgoCD or Flux, AppProjects, or a repo layout, extend it rather than adding a
parallel one; migrating Flux to ArgoCD or back is a separate project.

## Layout

```
gitops/
+-- app-of-apps/
|   +-- projects.yaml            # AppProject (security boundary)
|   +-- root-application.yaml    # applied by a human once
|   +-- envs/<env>/              # a Helm chart that renders Applications
|       +-- Chart.yaml
|       +-- values.yaml          # which apps to spawn in this env
|       +-- templates/apps.yaml
+-- helm-chart-template/         # the shareable chart, published to OCI
+-- consumer-chart/              # per-app chart depending on the template
    +-- Chart.yaml               # dependency pinned to a version
    +-- values-<env>.yaml        # tag, digest, env overrides
```

## The work

Templates are under `assets/gitops-cd-developer/templates/`: `argocd/` holds
`appproject`, `root-application`, `child-application`, and `values-env` (N apps per env),
each `.yaml.template`; `chart/` is the starter chart (rename `chart-template`). A worked
example is `assets/gitops-cd-developer/examples/sample-app/`. Deeper notes live under
`references/gitops-cd-developer/`; open the one the task touches:

- `projects-rbac.md`: AppProjects, ArgoCD RBAC, the four secrets tools.
- `app-of-apps.md`: tree depth, ApplicationSet, scaling past ~500 apps, bootstrap.
- `helm-chart-design.md`: chart schema, helpers, probes, versioning.
- `deployment-strategies.md`: strategy choice, Argo Rollouts, abort criteria.
- `multi-environment.md`: env files, `instances:` map, region axis, schema.
- `sync-policies.md`: sync options beyond the template set, `ignoreDifferences`, custom health.

Rollout default: RollingUpdate with `maxSurge: 1, maxUnavailable: 0` for stateless, Recreate
for a single-instance writer, Argo Rollouts only when traffic shaping is needed.

Publish the chart with `bash gitops-cd-developer/package-and-push.sh` (lint, package, push to
OCI, optional cosign signing).

Done when `helm lint` and `helm template ... -f values.yaml -f values-<env>.yaml` render
cleanly for every env, and `argocd app diff` (or `argocd app sync --dry-run --prune` when
removing anything) shows only the intended changes. If a render or diff still fails after
three rounds of fixes, stop and show the user the error.

## Gotchas

- **Child Applications are never `kubectl apply`d by hand.** The root owns them and undoes
  manual changes; the only hand-applied objects are the AppProjects and the root, once.
- **`prune: true` deletes what leaves git.** Removing an entry from `envs/<env>/values.yaml`
  deletes that app's workloads, and a first sync against an empty source repo deletes
  existing state. Preview with `argocd app sync --dry-run --prune`; annotate irreplaceable
  resources (a one-off PVC) with `argocd.argoproj.io/sync-options: Prune=false`.
- **`allowEmpty`: false on the root, true on children.** With `allowEmpty: true` an
  automated sync accepts an empty render and prunes everything; a root that renders zero
  children should fail instead.
- **Server-side apply, not `Replace=true`.** Client-side apply and `Replace` fight
  controllers that own fields: with an HPA, the chart's `replicas` overwrites the HPA's in a
  loop. Use `ServerSideApply=true` plus `ignoreDifferences` on `/spec/replicas`. The first SSA
  sync on an existing cluster reports conflicts from client-side annotations; resolve once
  with `--force-conflicts`.
- **Keep `selfHeal: true` on shared envs**, or `kubectl edit`s accumulate into drift. For an
  incident patch that must survive until the fix lands in git, turn it off for that app
  only, temporarily. Do not turn it off to hide a flaky chart.
- **Production pins images by digest.** CI writes `image.tag` (for humans) and
  `image.digest` (what the kubelet pulls); the chart renders `repo@digest` when set.
- **Pin chart dependencies to an exact version**, not `^0.4` or `~1.2`; a floating range lets
  a chart-only release change production's shape silently.
- **Env values files do not layer on each other.** Prod is `values.yaml` +
  `values-prod.yaml`; nothing from `values-staging.yaml` reaches it. Helm merges maps but
  replaces arrays wholesale.
- **Sync waves order resources within one Application only.** Cross-application ordering
  comes from App-of-Apps levels or ApplicationSet.
- **No plaintext secrets in the GitOps repo.** The chart reads Secrets via `secretKeyRef`
  and never holds values; an encryption key stored in the same repo counts as plaintext.
- **Workload teams never get the `default` AppProject**, `sourceRepos: ["*"]`, or a `*`
  cluster-resource whitelist: each removes the project as a security boundary.
- **Cap retries.** `limit: -1` with a persistent failure fills the controller queue and
  blocks other Applications.
- **A missing values key renders an empty field, not an error.** Render every env before
  merging, and ship `values.schema.json` so typos fail at render time.
