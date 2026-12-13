# Score and alignments

Load when designing the scorecard or tuning the gate. `gitops-pipeline-developer/compute-score.sh
<sonar.json> <grype.json>` prints `scorecard.md`, writes `score.json`, and always exits 0: the
gate lives in the pipeline.

Two halves, kept apart so a high number can't hide a failed policy (95% coverage must not
drown "no LICENSE file"):

- **Score, 0-100**: weighted quantitative axes. Gate default: fail below 70.
- **Alignments**: pass/fail policies. Any failure fails the gate whatever the score.

Block only at the merge boundary (PR to `main`); elsewhere report. Archive `score.json` and
`scorecard.md` every build so trends are visible. Before setting a threshold on an existing
repo, score the last 10 builds and start near the 60th percentile, then ratchet.

## Score

```
Total = 0.35 x CodeQuality + 0.25 x Coverage + 0.30 x Security + 0.10 x ReleaseHygiene
```

Override weights with `SCORE_W_QUALITY`, `SCORE_W_COVERAGE`, `SCORE_W_SECURITY`,
`SCORE_W_HYGIENE`.

- **CodeQuality**: mean of the new-code reliability, security, and maintainability ratings
  (A=100, B=80, C=60, D=40, E=20) and duplication `(1 - dup_pct/0.10) x 100`, clamped 0-100.
- **Coverage** on new code, piecewise-linear: 0% -> 0, 50% -> 30, 70% -> 60, 80% -> 80,
  90%+ -> 100.
- **Security** from Grype: `100 - 100 x min(critical, 1) - 25 x high - 5 x medium - 1 x low`,
  clamped. Any critical zeros it; four highs zero it.
- **ReleaseHygiene**, 20 points each: >= 90% of the last 50 commits are Conventional;
  `CHANGELOG.md` updated in the last release; image signed this run; branch matches the
  Gitflow regex; merge was squash or rebase.

## Alignments

| Alignment | Check |
|---|---|
| LICENSE present | `[ -f LICENSE ]` |
| README has a Pipeline section | `grep -q '^## *Pipeline' README.md` |
| Last 50 commits >= 90% Conventional | `commitlint --from <50-back> --to HEAD` |
| Branch follows Gitflow | `^(main\|develop\|feature/.+\|release/.+\|hotfix/.+)$` |
| Image signed | `cosign verify --key <pubkey> <image>@<digest>` exits 0 |
| SBOM exists | `[ -s sbom.cdx.json ]` |
| GitOps repo updated | `git log -1 --grep='\[skip ci\]' origin/<gitops-branch>` is this build's commit |
| No uncommented Grype ignores | each `ignore:` entry has a comment above it |
| Sonar gate blocks | `/api/qualitygates/show?name=<gate>` shows `op=BLOCK` |

## Stage

```groovy
stage('Score & Alignments') {
    steps {
        sh 'bash gitops-pipeline-developer/compute-score.sh sonar-report.json grype-report.json'
        archiveArtifacts artifacts: 'score.json,scorecard.md', fingerprint: true
        script {
            def score = readJSON file: 'score.json'
            if (score.aggregate < 70 || score.alignments_failed > 0) {
                error("Score gate failed, see scorecard.md")
            }
        }
    }
}
```
