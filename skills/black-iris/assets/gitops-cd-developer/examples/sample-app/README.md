# Sample app: App-of-Apps for `acme-api`

`acme-api` in dev and prod, consuming the chart in `assets/gitops-cd-developer/templates/chart/`.

- `app-of-apps/projects.yaml`: the `acme-platform` AppProject, the security boundary
  (allowed source repos and destination namespaces).
- `app-of-apps/root-application.yaml`: the one Application a human applies; it renders
  `envs/dev/` and manages itself after that.
- `app-of-apps/envs/<env>/values.yaml`: the `apps:` map. Add an entry to deploy an app;
  `templates/apps.yaml` ranges over it and emits one Application each.
- `consumer-chart/`: depends on `chart-template` pinned to `0.1.0`; CI writes the image
  tag and digest into `values-dev.yaml` and `values-prod.yaml`.

```bash
kubectl apply -f app-of-apps/projects.yaml
kubectl apply -f app-of-apps/root-application.yaml   # once
argocd app list                                      # expect app-dev and acme-api-dev
```

Image flow with the CI half: CI builds and pushes the image, runs `yq -i '.image.tag = "..."
| .image.digest = "..."' consumer-chart/values-dev.yaml`, commits with `[skip ci]`; Argo CD
sees the diff, re-renders `acme-api-dev`, and rolls the pods. No human step in between.
