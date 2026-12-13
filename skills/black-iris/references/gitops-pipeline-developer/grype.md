# Grype image scanning

Load when configuring `grype.yaml` or tuning the severity gate. Start from
`assets/gitops-pipeline-developer/templates/grype.yaml.template`.

## Flow

Build an OCI tarball, generate a CycloneDX SBOM with `syft`, scan the SBOM, archive both. Scan
the SBOM rather than the image: it is faster, catches binaries extracted in multi-stage builds
that an image scan can miss, and the SBOM you scan is the one you ship.

```groovy
stage('Scan image (Grype)') {
    steps {
        sh """
            syft "oci-archive:${WORKSPACE}/image.oci" -o cyclonedx-json=sbom.cdx.json -o table
            grype "sbom:./sbom.cdx.json" -c grype.yaml \\
                --fail-on \${GRYPE_FAIL_ON:-high} -o json=grype-report.json -o table
        """
        archiveArtifacts artifacts: 'sbom.cdx.json,grype-report.json', fingerprint: true
    }
}
```

GitHub Actions: `anchore/scan-action@v3`. GitLab CI: a `grype/grype` image step.

Attest the SBOM next to the image signature:

```bash
cosign attest --predicate sbom.cdx.json --type cyclonedx \
    --key hashivault://cosign-key "${REGISTRY}/${IMAGE}@${DIGEST}"
```

## `grype.yaml` knobs

- `fail-on: high` for production images; `critical` only for the first rollout over an existing
  backlog, then ratchet to `high`, because staying at `critical` hides every high.
- `only-fixed: true` gates only on CVEs with a fix, for legacy bases with unpatchable findings.
- `db.auto-update: true` hits the public DB every run; air-gapped builds mirror it and set
  `db.update-url`.
- Every `ignore:` entry carries a comment above it citing an issue, a `RISK-` id, or a reason
  with a date, so a later reader can tell whether it still holds. The scorecard alignment
  checks this.
