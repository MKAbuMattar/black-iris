# App-of-Apps

Depth: 2 (root -> workload) is the default for one env; 3 (root -> env -> workload) for
multi-env around 30-100 apps; 4+ only for multi-tenant. Each level adds a git fetch and a
Helm render.

Past ~500 Applications: `--application-namespaces`, `--controller-replicas` or sharding by
AppProject, ApplicationSet for repetitive children. Switch to ApplicationSet when children
share one shape across clusters, tenants, or branches (usually around 30 similar children).

Root sync waves: -1 namespaces, AppProjects, ClusterRoles; 0 child Applications; 1 post-deploy
hooks. For a sensitive env, leave the root on manual sync and only children automated.

Bootstrap order (the root cannot register without its project):

1. Install ArgoCD.
2. `kubectl apply -f projects.yaml`.
3. `kubectl apply -f root-application.yaml`.
4. `argocd app list` shows every app `Synced / Healthy`.

Tear down by deleting the root with `--cascade=true`.
