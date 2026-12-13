# Generic by Design

## When

Scrub a skill, template, README, deck, or repo of organization fingerprints before it is
shared: internal regions, vendor SaaS asserted as "our stack", cloud service abbreviations,
vendor URLs, fork-source and concept-author credits, org names, home paths, real-looking
scale numbers. "generic-by-design okay" is the canonical trigger. Skip it when the content
genuinely needs the internal references (a runbook for one environment). Not for git
history (use `git filter-repo`, or start fresh with `git init` for a fork) and not for
building a skill (use skill-builder).

Done means anyone can install, fork, or read the artifact without learning the author's
stack, history, or environment, and the artifact still works.

## Fingerprint categories

| Category | Example shape | Replacement |
|---|---|---|
| Internal cloud region | `<aa>-<direction>-<n>` hardcoded | `<region>`, `null` (provider default), or another cloud's region |
| Vendor SaaS as the user's stack | "We use `<vendor>`", "runs on `<cdn>`" | role name ("the CDN") or an e.g. list of three |
| Cloud service abbreviation | 2-4 letter vendor code used as the only option | generic role: container registry, managed Kubernetes |
| Vendor URL | `<host>.<vendor>.<tld>/<org>/...`, internal Git or chat hosts | `registry.example.com/<your-org>/<image>:<tag>` |
| Fork-source credit | "adapted from `<author>/<repo>`", `upstream:` frontmatter | drop, or a descriptive label |
| Concept-author credit | "`<Author>`'s `<concept>`" | keep the concept, drop the author |
| Org name | company, team codename, workspace handle, repo slug | `<your-org>` or `acme`; "platform team" is fine |
| Home path | `/home/<user>/Work/<repo>/...`, `C:\Users\<user>` | drop, or `<repo-root>/...` |
| Stack assertion | "Our setup: `<cloud>` X + Y + Z" | role names plus `<Cloud Provider>` |
| Scale numbers | `22 namespaces, 92 pods`, real IPs, uptimes, kernel strings | drop, `<N>`, or round numbers (10, 100) |

## Work

1. Scan before editing: `bash generic-by-design/scan-fingerprints.sh <path>` reports hits
   by category with line numbers. A read-through misses the structural hits: regions, URLs,
   paths.
2. Triage every hit as keep or mask with
   `references/generic-by-design/decision-matrix.md`, one line of reason per kept hit.
3. Replace with the shapes in `references/generic-by-design/replacement-conventions.md`.
   Global replace where one leak repeats identically, targeted edits where context varies.
4. Final check: a re-scan shows only hits you kept with a reason, and the artifact's own
   validator (skill validator, `terraform validate`, linter, tests) passes. A rename that
   misses a CSS class or config key is what breaks it. After three failed rounds, stop and
   report what is still broken. Report hit count, categories, what was masked, what was
   kept and why.

## Scanner wordlists

Five categories need a wordlist in `generic-by-design/data/`: `vendor-saas.txt`,
`cloud-abbreviations.txt`, `source-authors.txt`, `concept-authors.txt`, `org-names.txt`.
Each ships a committed `*.txt.example` with synthetic entries; the populated `.txt` files
are gitignored because they name the orgs being masked. Without a wordlist the scanner
reports that category `skipped` and withholds the clean verdict instead of a false
all-clear. The other five categories use structural regexes and always run. Format: one
pattern per line, `#` comments; see `generic-by-design/data/README.md`.

```bash
cd generic-by-design/data && for f in *.txt.example; do cp -n "$f" "${f%.example}"; done
```

## Gotchas

- **Keep this entry's own prose abstract.** Concrete vendor and author names live only in
  the wordlists, the way a spell checker keeps a dictionary. Scanning this skill reports
  about 27 markdown hits, all teaching content: quoted shapes, synthetic names (Acme,
  FrontEdge, Cumulus, PayLink, Bastion, `ab-north-4`), RFC-reserved IPs, the scanner's own
  regexes.
- **The scanner flags; you decide.** Judgment lives in triage, in the conversation. Inline
  ignore comments would leave the scrub's traces in the artifact.
- **Fork-source credits always go:** carried into an artifact under the current author's
  name, they are unearned credit. A pointer to a specific book, paper, or RFC is a citation
  and usually stays.
- **Region asymmetry.** The textbook "don't hardcode this" region may stay in teaching
  text, because it is everyone's first deploy. A region matching the author's real cloud
  leaks even as an anti-pattern example.
- **Comments and config leak too:** `# Author:`, `# Internal use only, see <link>`,
  `team_id: 7301`, `project_id: prod-platform-2024`. Test fixtures need `example.com`
  emails, names like alice and bob, and sequential IDs.
- **Escape placeholders in HTML:** `<placeholder>` is a tag there; write
  `&lt;placeholder&gt;`.
- **Images leak what the scanner cannot read:** hostnames in browser bars, dashboards,
  customer and employee names. Ask the user to check each visual asset.
