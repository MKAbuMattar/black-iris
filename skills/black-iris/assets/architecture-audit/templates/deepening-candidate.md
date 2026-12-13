# Deepening candidate template

One block per candidate. Keep it tight: the user compares several of these, not a design doc.

```markdown
### Candidate <N>: <short name using domain vocabulary>

**Files / modules**
- `path/to/file_one.ext`
- `path/to/dir/`
- `path/to/another.ext`

**Problem**
<2-4 sentences. What friction is the current architecture causing? Use the audit vocabulary and the project's domain words. A wish ("could improve testability") is not a problem; "bugs land in three files" is.>

**Deletion test**
<1-2 sentences. What happens if you delete the suspected-shallow module? If complexity reappears at N call sites, count and name them. If it vanishes, the candidate is sound.>

**Solution sketch**
<3-5 sentences in plain English. What would change. No interface yet; that waits until the user picks. Describe the *shape* (one deep module owning X, seam moves from A to B, etc.).>

**Dependency category**
<One of: in-process / local-substitutable / remote-but-owned / true-external. Decides the test strategy.>

**Benefits**

- *Locality*: <where change/bugs/knowledge concentrate after the refactor>
- *Leverage*: <what callers gain from a smaller interface>
- *Tests*: <old tests to delete, new tests at the interface>

**Risks / open questions**
<1-3 bullets. Every refactor has some; none named means not thought through.>

**ADR conflict** (omit if none)
<Only fill in if a candidate contradicts an existing ADR. Format: "Contradicts ADR-NNNN (<title>). Worth reopening because: <load-bearing reason>." Skip if friction isn't real.>
```
