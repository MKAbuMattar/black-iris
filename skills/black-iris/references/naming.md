# Name: variables, functions, files

The load-bearing word goes first.

## The test

Hide the value. Does the name say what is in there, or only its type?
`data` versus `pendingInvoices`. If only data, info, item, thing, handle,
manager, helper, or util fits, you do not yet know what it holds.

## Variables

- **Content, not container.** `users`, not `userList`.
- **No type in the name.** `strName`, `arrItems`, `userObject`.
- **Length scales with scope.**
- **Booleans read as a yes-question:** `isExpired`, `hasWriteAccess`,
  `canRetry`, not `flag`, `status`, `check`.
- **No boolean named for its false case:** `isNotReady`, `disableCache`.
- **Abbreviate only what the domain does:** `id`, `url`, `db`, `api`; not
  `usr`, `calc`, `resp`, `mgr`.

## Functions

- **A true verb phrase.** `getUser` that also writes a cache entry lies.
- **A name that needs "and"** is a function doing two things.
- **Verb matches cost.** `get` reads cheap and local; `fetch`, `load`,
  `query` cross a network or disk.
- **What, not how.** `findUser`, not `binarySearchUsers`.

## Files and modules

Name the file for its primary export, in the repo's casing:
`InvoiceTable.tsx`, not `table.tsx` or a deep `index.tsx`. No `utils`,
`helpers`, `common`, `misc`; a function with no home is a missing concept.

## One concept, one name

One word per concept across variable, function, file, column, API field,
and log line. A word the codebase already picked wins, even over a better
one.

## When not to rename

1. **Public API:** a breaking change, its own commit with a migration note.
2. **An in-repo convention you dislike:** do not fork it in one file.
3. **The rename is the whole diff and nobody asked.**
4. **Only mildly worse:** the bar is "misleads a reader".

A misleading name is worth fixing on sight. Check a new name still holds
after the coming change, collides with no repo word, and reads well at the
call site.
