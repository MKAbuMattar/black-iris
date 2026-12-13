# Generic by Design

## When

Scrub a skill, template, README, deck, or repo of organization fingerprints before it is
shared. "generic-by-design okay" is the canonical trigger. Skip it when the content genuinely
needs the internal references (a runbook for one environment). Not for git history (use
`git filter-repo`, or `git init` fresh for a fork) and not for building a skill (use
skill-builder).

Done means anyone can install, fork, or read the artifact without learning the author's
stack, history, or environment, and it still works.

## Categories

Internal cloud regions, vendor SaaS asserted as "our stack", cloud service abbreviations used
as the only option, vendor and internal Git or chat URLs, fork-source credits (`upstream:`
frontmatter, "adapted from"), concept-author credits (keep the concept, drop the author), org
names and repo slugs, home paths, stack assertions, real-looking scale numbers, IPs, uptimes,
kernel strings.

## Work

1. Scan first: `bash generic-by-design/scan-fingerprints.sh <path>` reports hits by category
   with line numbers; a read-through misses regions, URLs, paths.
2. Triage each hit keep or mask with `references/generic-by-design/decision-matrix.md`, one
   line of reason per kept hit.
3. Replace with `references/generic-by-design/replacement-conventions.md`.
4. Final check: a re-scan shows only kept hits, and the artifact's own validator (skill
   validator, `terraform validate`, linter, tests) passes; a rename that misses a CSS class or
   config key is what breaks it. After three failed rounds, stop and report what is broken.
   Report hit count, categories, what was masked, what was kept and why.

## Scanner wordlists

Five categories need a wordlist in `generic-by-design/data/`: `vendor-saas.txt`,
`cloud-abbreviations.txt`, `source-authors.txt`, `concept-authors.txt`, `org-names.txt`. Each
ships a `*.txt.example`; the real `.txt` files are gitignored because they name the orgs being
masked. Without one, that category reports `skipped` and the clean verdict is withheld. The
other five categories are structural regexes. Format: `generic-by-design/data/README.md`.

```bash
cd generic-by-design/data && for f in *.txt.example; do cp -n "$f" "${f%.example}"; done
```

## Gotchas

- Keep this entry's prose abstract; real names live only in the wordlists. Scanning this skill
  reports about 27 markdown hits, all teaching content (synthetic names such as Acme,
  FrontEdge, Cumulus, PayLink, Bastion, `ab-north-4`, RFC-reserved IPs, the scanner's regexes).
- The scanner flags; you decide, in the conversation. Inline ignore comments leave traces.
- Fork-source credits always go (unearned credit under the current author). A citation of a
  book, paper, or RFC stays.
- The textbook "don't hardcode this" region may stay in teaching text; a region matching the
  author's real cloud leaks even as an anti-pattern example.
- Comments and config leak: `# Author:`, `team_id: 7301`, `project_id: prod-platform-2024`.
  Fixtures use `example.com`, alice and bob, sequential IDs.
- In HTML write `&lt;placeholder&gt;`; a bare `<placeholder>` is a tag.
- Images leak what the scanner cannot read (browser bars, dashboards, names); ask the user to
  check each visual asset.
