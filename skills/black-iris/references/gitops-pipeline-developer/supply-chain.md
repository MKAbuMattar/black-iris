# Pinned tool installs

Load when the pipeline installs cosign, grype, syft, sonar-scanner, or any other binary. Every
download is pinned and verified, because an unpinned install runs whatever upstream ships today
(Snyk W012).

## Preferred: a pre-baked tools image

Build `assets/gitops-pipeline-developer/templates/Dockerfile.tools-image.template` once
(`FROM alpine/k8s:1.31.4`; `COSIGN_VER=v2.4.1`, `GRYPE_VER=v0.84.0`, `SYFT_VER=v1.18.1`,
`SONAR_VER=5.0.1.3006`), cosign-sign it, and reference it by digest in the pod template:

```yaml
- name: tools
  image: ghcr.io/<your-org>/jenkins-tools@sha256:<digest>
```

A digest can't be swapped by a compromised registry, and runs skip the per-run download.

## Fallback: runtime install

For a shared controller with no team registry, `vars/setupTools.groovy` and the
`Jenkinsfile.template` Setup Tools stage pin a tagged version, check SHA256 before running,
verify cosign signatures where upstream signs, and pin install scripts to a commit SHA.

| Tool | Source | Verify |
|---|---|---|
| cosign | `github.com/sigstore/cosign/releases/download/<TAG>/cosign-linux-amd64` | SHA256, plus `cosign verify-blob` with the prior version |
| grype, syft | `raw.githubusercontent.com/anchore/<tool>/<COMMIT_SHA>/install.sh`, binary tag as `-b <dir> <TAG>` | SHA256 of install.sh; binaries are cosign-signed |
| sonar-scanner | `binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-<VER>-linux.zip` | `<URL>.sha256` |

Record the checksum from the upstream's signed manifest, never from the CDN serving the binary,
or the check verifies nothing. No `releases/latest`, no `/main/install.sh | sh`, and no
"TODO add SHA later".

Self-verify a new cosign release with the previous one:

```bash
cosign verify-blob --certificate cert.pem --signature sig \
    --certificate-identity "https://github.com/sigstore/cosign/.github/workflows/release.yaml@refs/tags/${VER}" \
    --certificate-oidc-issuer "https://token.actions.githubusercontent.com" cosign
```

Pin the grype or syft install script to a commit and check it:

```bash
GRYPE_INSTALL_SHA=$(git ls-remote https://github.com/anchore/grype refs/heads/main | awk '{print $1}')
echo "<SHA>  grype-install.sh" | sha256sum -c -
sh grype-install.sh -b /usr/local/bin v0.84.0
```

Bump a pin in its own PR that touches only version and SHA, after reading the upstream release
notes, so audit and rollback are one line. This does not cover a signed but malicious upstream
release; that needs SLSA provenance and reproducible builds.
