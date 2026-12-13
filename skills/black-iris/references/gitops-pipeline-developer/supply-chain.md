# Pinned tool installs

Every downloaded binary is pinned and verified (Snyk W012).

Preferred: build `assets/gitops-pipeline-developer/templates/Dockerfile.tools-image.template`
once (`FROM alpine/k8s:1.31.4`; `COSIGN_VER=v2.4.1`, `GRYPE_VER=v0.84.0`, `SYFT_VER=v1.18.1`,
`SONAR_VER=5.0.1.3006`), cosign-sign it, and reference it by digest in the pod template.

Fallback for a shared controller with no team registry: `vars/setupTools.groovy` and the
`Jenkinsfile.template` Setup Tools stage pin a tag, check SHA256 before running, and pin install
scripts to a commit.

| Tool | Source | Verify |
|---|---|---|
| cosign | `github.com/sigstore/cosign/releases/download/<TAG>/cosign-linux-amd64` | SHA256, plus `cosign verify-blob` with the prior version |
| grype, syft | `raw.githubusercontent.com/anchore/<tool>/<COMMIT_SHA>/install.sh`, then `-b <dir> <TAG>` | SHA256 of install.sh; binaries are cosign-signed |
| sonar-scanner | `binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-<VER>-linux.zip` | `<URL>.sha256` |

Take checksums from the upstream's signed manifest, not the CDN. No `releases/latest`.
Verify a new cosign with the prior one:
`cosign verify-blob --certificate cert.pem --signature sig --certificate-identity
"https://github.com/sigstore/cosign/.github/workflows/release.yaml@refs/tags/${VER}"
--certificate-oidc-issuer "https://token.actions.githubusercontent.com" cosign`.

