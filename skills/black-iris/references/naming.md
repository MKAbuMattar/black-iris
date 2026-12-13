# Name: variables, functions, files

The load-bearing word goes first. A name is the one piece of documentation
the compiler helps keep true.

## The test

Hide the value. Does the name say what is in there, or only its type?
`data` versus `pendingInvoices`; `process(items)` versus
`dedupeByCustomer(invoices)`. If only data, info, item, thing, handle,
manager, helper, or util fits, you do not yet know what it holds.

## Variables

- **Content, not container.** `users`, not `userList`: the day it becomes a
  Set, the name lies.
- **No type in the name.** `strName`, `arrItems`, `userObject` rot under
  refactoring.
- **Length scales with scope.** `i` in a three-line loop; a name that
  crosses a hundred lines or leaves the file earns every character.
- **Booleans read as a yes-question:** `isExpired`, `hasWriteAccess`,
  `canRetry`, not `flag`, `status`, `check`.
- **No boolean named for its false case.** `isNotReady`, `disableCache`,
  `hideBanner` force `if (!isNotReady)` at the call site.
- **Abbreviate only what the domain does:** `id`, `url`, `db`, `api` read as
  words; `usr`, `calc`, `resp`, `mgr` cost a lookup.

## Functions

- **A true verb phrase.** `getUser` that also writes a cache entry lies, and
  a trusting caller will loop it.
- **A name that needs "and"** is a function doing two things.
- **Verb matches cost.** `get` reads as cheap and local; `fetch`, `load`,
  `query` cross a network or disk.
- **What, not how.** `findUser` survives the change `binarySearchUsers`
  leaks.
- **Predicates** follow the boolean rules: `isEligible(user)`.

## Files and modules

Name the file for its primary export, in the repo's casing:
`InvoiceTable.tsx`, not `table.tsx` or a deep `index.tsx`. `utils`,
`helpers`, `common`, `misc` become dumping grounds; a function with no home
is a missing concept.

## One concept, one name

One word per concept across variable, function, file, column, API field, and
log line. `user`, `account`, and `member` for one thing make every reader
learn they are the same. When the codebase already picked a word, it wins
even when yours is better.

## When not to rename

1. **Public API:** a breaking change, its own commit with a migration note.
2. **An in-repo convention you dislike:** discuss it; do not fork it in one
   file.
3. **The rename is the whole diff and nobody asked:** churn buries the real
   change and poisons `git blame`.
4. **Only mildly worse:** the bar is "misleads a reader".

A misleading name is worth fixing on sight. Before naming: will it still be
true after the change you know is coming, does it collide with a word this
repo uses for something else, and how does it read at the call site?
