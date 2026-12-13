# SonarQube quality gate

Load when configuring `sonar-project.properties` or the gate. Start from
`assets/gitops-pipeline-developer/templates/sonar-project.properties.template`.

## Pipeline stage

```groovy
stage('SonarQube scan') {
    steps {
        withSonarQubeEnv('sonarqube-server') {       // Manage Jenkins -> Configure System
            sh """
                sonar-scanner \\
                    -Dsonar.projectVersion=${VERSION} \\
                    -Dsonar.pullrequest.key=${env.CHANGE_ID ?: ''} \\
                    -Dsonar.pullrequest.branch=${env.CHANGE_BRANCH ?: ''} \\
                    -Dsonar.pullrequest.base=${env.CHANGE_TARGET ?: ''}
            """
        }
        timeout(time: 10, unit: 'MINUTES') {
            waitForQualityGate abortPipeline: true
        }
    }
}
```

`waitForQualityGate` needs the SonarQube Jenkins plugin and a server webhook back to Jenkins
(`Administration -> Webhooks`); without the webhook it polls forever. GitHub Actions and
GitLab: `sonarsource/sonarqube-quality-gate-action` or a curl loop on
`/api/qualitygates/project_status`.

Fail on `ERROR` and `WARN`. Pipe `sonar.projectVersion` on every run, or Sonar treats every
analysis as one version and new-code conditions never trigger.

## Gate conditions, on new code only

Gating the whole codebase blocks every merge on historical debt; new-code conditions ratchet.

| Condition | Value |
|---|---|
| Coverage | >= 70% (>= 80% for libraries) |
| Duplicated lines | < 3% |
| Reliability, security, maintainability rating | A |
| Security hotspots reviewed | 100% |

## Coverage report paths

The scanner wants the report file, not the source root. A missing file reads as 0% and fails
the gate.

| Language | Report | Property |
|---|---|---|
| JS / TS | `coverage/lcov.info` | `sonar.javascript.lcov.reportPaths` |
| Python | `coverage.xml` | `sonar.python.coverage.reportPaths` |
| Go | `coverage.out` | `sonar.go.coverage.reportPaths` |
| Java (Maven) | `target/site/jacoco/jacoco.xml` | `sonar.coverage.jacoco.xmlReportPaths` |
| Rust (tarpaulin) | `cobertura.xml` | `sonar.coverageReportPaths` |
| .NET | `coverage.cobertura.xml` | `sonar.cs.opencover.reportsPaths` |

Exclude generated code (`**/*.pb.go`, `**/*_pb2.py`), vendored deps, migrations, and fixtures;
tests go in `sonar.tests`, not exclusions. PR decoration is set once per project under
Project Settings -> Pull Request Decoration (GitHub App, GitLab project token with
`sonar.pullrequest.gitlab.repository`, or Bitbucket Cloud OAuth).
