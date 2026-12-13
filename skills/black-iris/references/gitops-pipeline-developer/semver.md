# SemVer and auto-bump

Load when configuring `.releaserc.json` or debugging "why did it pick this version". The bump
rules and channel table are in the entry file.

## Branches in `.releaserc.json`

```json
{
  "branches": [
    "main",
    { "name": "develop", "prerelease": "beta" },
    { "name": "release/+([0-9])?(.{+([0-9]),x}).x", "prerelease": "rc" },
    { "name": "hotfix/+([0-9]).+([0-9]).+([0-9])", "prerelease": "hotfix" }
  ]
}
```

The globs are `micromatch` syntax. Test with `npx semantic-release --dry-run --debug`.

Custom mappings go in `@semantic-release/commit-analyzer` `releaseRules` (preset
`conventionalcommits`), for example `{ "type": "perf", "release": "minor" }`. A custom type
needs both a commitlint `type-enum` entry and a release rule, or it releases nothing.

## The short-SHA suffix

```bash
SHORT_SHA=$(git rev-parse --short=7 HEAD)
TAG="${BASE_VERSION}-${CHANNEL}.${COUNTER}+${SHORT_SHA}"
```

`+<sha>` is SemVer build metadata, ignored for ordering, so two re-runs of one commit
publishing the same tag are the same artifact. Production tags get no suffix; the git tag is
the identifier.

## Registry tags

| Kind | Tag | Also tagged |
|---|---|---|
| Final | `1.5.0` | `:latest` |
| RC | `1.5.0-rc.1+a8d3538` | `:1.5.0-rc` (mutable) |
| Beta | `1.5.0-beta.3+a8d3538` | none |
| Alpha | `1.5.0-alpha+a8d3538` | none |
| Hotfix | `1.4.2-hotfix.1+a8d3538` | `:1.4.2-hotfix` (mutable) |

Mutable tags are for humans. Production pins the digest, because `kubectl rollout` does not
redeploy when a mutable tag moves.

## Reading the version in CI

Default to a `VERSION` file written by `@semantic-release/exec` (`NEXT_VERSION=$(cat VERSION)`):
Dockerfiles and probes can read it too. To keep the repo from churning, derive it instead:

```bash
NEXT_VERSION=$(npx --no-install semantic-release --dry-run --branches "$BRANCH_NAME" 2>/dev/null \
    | sed -n 's/.*next release version is \(.*\)/\1/p')
```

## Gotchas

- Prerelease counters live in tags: deleting a tag rewinds the counter.
- A missed `BREAKING CHANGE:` ships as minor. Fix it by tagging the major by hand once.
