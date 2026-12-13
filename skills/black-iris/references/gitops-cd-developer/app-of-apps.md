# The App-of-Apps pattern

Load when choosing the tree's depth, moving to ApplicationSet, or bootstrapping a cluster.

## Depth

| Depth | When | Trade-off |
|---|---|---|
| 1 (no app-of-apps) | < 5 apps, single env | Apply each Application by hand |
| 2 (root -> workload) | One env, ~5-30 apps | The default |
| 3 (root -> env -> workload) | Multi-env, ~30-100 apps | One root spawns `dev-root`, `prod-root` |
| 4+ (root -> tenant -> env -> workload) | Multi-tenant, hundreds of apps | Sync time grows per level |

Each level costs one admission round-trip, one git fetch, and one Helm render. Five levels
means you have reinvented Kustomize bases.

## Past ~500 Applications

One controller handles a few hundred. Beyond ~500: run ArgoCD with
`--application-namespaces` (apps live in tenant namespaces, not all in `argocd`), scale with
`--controller-replicas` or shard by AppProject, generate repetitive children with
ApplicationSet, or fold small children into one chart with subcharts.

## ApplicationSet or hand-templated children

ApplicationSet generates Applications from a list, cluster, git, matrix, or scm-provider
generator. Use it when the children share one shape across N clusters, tenants, or branches,
or the list is discoverable from data. Keep hand-templated children while they differ too much
for a generator, or while reading `envs/<env>/values.yaml` as the literal app list matters.
Teams usually switch at ~30 similar children.

## Sync waves on the root

Wave -1: namespaces, AppProjects, ClusterRoles. Wave 0 (default): child Applications. Wave 1:
post-deploy hooks. Lower syncs first. For ordering across Applications (an operator before the
apps that use it), use tree levels or ApplicationSet, not waves.

## A manual root

For a sensitive environment, leave the root with manual sync and only the children automated:
adding or removing an app then needs a reviewed commit plus a human sync, while each child
still rolls on its own. Automated everywhere is the default.

## Bootstrap a fresh cluster

Order matters: the root cannot register without its project.

1. Install ArgoCD (Helm, manifests, or Argo Bootstrap).
2. `kubectl apply -f projects.yaml`.
3. `kubectl apply -f root-application.yaml`; it renders and admits the children.
4. `argocd app list` shows the root and every child `Synced / Healthy`.

Tear down by deleting the root with `--cascade=true`; deletion propagates to every child.
