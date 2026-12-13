# Jenkins Shared Library

The whole GitOps pipeline as one call:

```groovy
@Library('gitops-pipeline@main') _

pipelineGitOps([
    registry:  'ghcr.io',
    org:       'acme',
    image:     'api',
    chartRepo: 'git@github.com:acme/charts.git',
])
```

Each file in `vars/` is a callable named after the file, one per stage; `pipelineGitOps`
orders them, and `resources/pod-template.yaml` is the agent pod. Stage flow:

```
Setup -> LintCommits -> ComputeVersion -> ResolveSecurity -> LintAndTest ->
  Sonar (if !SKIP_SCAN) -> BuildImage -> SBOM+Grype (if !SKIP_SCAN) ->
  EncryptImage (if IMG_DO_ENCRYPT) -> PushImage ->
  SignImage (if IMG_DO_SIGN) -> GitOpsUpdate -> Score
```

## Install

- **Global library** (recommended): push this directory to its own repo, then Manage
  Jenkins -> System -> Global Pipeline Libraries -> Add, name `gitops-pipeline`, default
  version `main`, Git source pointing at that repo.
- **Folder library** (no admin): the job's folder -> Configure -> Pipeline Libraries, same
  fields, scoped to that folder.
- **Inline** (no separate repo, most fragile): commit `shared-library/` into the app repo
  and load it with the `library` step and a `legacySCM` retriever.

`gitops-pipeline-developer/bootstrap-jenkins.sh --library-repo <url>` registers it on a
fresh Jenkins.

## Configuration

`registry`, `org`, `image`, and `chartRepo` are required. Everything else has a default
in the `vars/` file that reads it: `chartBranch` (`main`), `valuesFile` (`values.yaml`),
`imageKey`, `dockerfile`, `platform`, `buildArgs`, `cosignKeyRef`, `vaultAddr`,
`vaultRole`, `encKeyPath`, `encEnv`, `grypeFailOn` (`high`), `grypeConfig`,
`sonarServerName`, `scoreThreshold` (`70`), `registryCredsSecret`, `sshKeySecret`.

Build parameters, declared by `pipelineGitOps`: `BUMP` (auto from Conventional Commits),
`CHANNEL` (auto from branch), `SECURITY_LEVEL` (auto from branch: `main`, `release/*`,
`hotfix/*` sign and encrypt; `develop` signs; `feature/*` neither), `SKIP_SCAN` (debug
only; fails the score gate). The full matrix is in
`references/gitops-pipeline-developer/security-levels.md` of the parent skill.

## Calling stages directly

For a different order or a partial run, call the stages yourself:

```groovy
@Library('gitops-pipeline@main') _

pipeline {
    agent { kubernetes { yaml podTemplate([:]) } }
    stages {
        stage('Setup')   { steps { setupTools() } }
        stage('Version') { steps { computeVersion() } }
        stage('Build')   { steps { buildImage([registry: 'ghcr.io', org: 'acme', image: 'api']) } }
        stage('Scan')    { steps { scanImage([grypeFailOn: 'critical']) } }
    }
}
```

`computeSecurityLevel(level)` takes `'auto'` or a concrete level and sets
`env.IMG_DO_ENCRYPT` and `env.IMG_DO_SIGN` for the `when {}` clauses.
