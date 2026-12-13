# Sample pipeline: `acme-api`

The templates in `assets/gitops-pipeline-developer/templates/` filled in for a small
Node/TypeScript service. Diff each file here against its template to see what to change.

| File | Edits from the template |
| --- | --- |
| `Jenkinsfile` | `REGISTRY=ghcr.io`, `IMAGE_ORG=acme`, `IMAGE_NAME=api`, `CHART_REPO=git@github.com:acme/charts.git` |
| `commitlint.config.js` | `scope-enum: ['api','auth','db','deps','infra']` uncommented |
| `.releaserc.json` | `hotfix/*` branch removed (trunk plus `release/*` only) |
| `grype.yaml` | `fail-on-severity: high`; one ignore for a known false positive |

`Jenkinsfile-modular` is the same pipeline through the shared library.

| Push to | Tag | GitOps update | `SECURITY_LEVEL` (auto) |
| --- | --- | --- | --- |
| `feature/*` (PR) | none, build and scan only | no | `none` |
| `develop` | `1.5.0-beta.3+a8d3538` | `dev` values | `sign-only` |
| `release/1.5.x` | `1.5.0-rc.2+a8d3538` | `staging` values | `sign-and-encrypt` |
| `main` | `1.5.0` and `latest` | `prod` values | `sign-and-encrypt` |

Dry-run the score script from this directory:

```bash
echo '{"projectStatus":{"conditions":[{"metricKey":"new_coverage","actualValue":"82"}]}}' > sonar-report.json
echo '{"matches":[]}' > grype-report.json
bash ../../../../gitops-pipeline-developer/compute-score.sh sonar-report.json grype-report.json
cat scorecard.md && rm sonar-report.json grype-report.json score.json scorecard.md
```
