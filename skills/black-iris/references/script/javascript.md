# JavaScript

Node scripts: ESM, `parseArgs`, `node:fs/promises`, `Error` subclasses carrying
`exitCode`. TypeScript: `references/script/typescript.md`. Templates in
`assets/script/javascript/templates/`: `script.template.js`, `cli-tool.template.js`,
`file-processor.template.js` (bounded concurrency). Worked example:
`assets/script/javascript/examples/csv-analyzer.js`. Shape: `main()` returns the code, an
entry guard sets `process.exitCode`. Existing CJS stays CJS unless asked.

## Runtime and packages

Node 20 is the floor (EOL April 2026); Node 24 LTS (to April 2028) or 22 (to April 2027)
is ideal; set `engines.node` past the floor. Bun or Deno only when asked; avoid `Bun.*`
and `Deno.*` globals in portable scripts. Lockfiles: `pnpm-lock.yaml`, `yarn.lock`,
`bun.lock`/`bun.lockb` (text default since Bun 1.2), `package-lock.json`. No preference:
npm, or pnpm for large repos. CI installs frozen: `npm ci`,
`pnpm install --frozen-lockfile`, `yarn install --frozen-lockfile`,
`bun install --frozen-lockfile`. Pin with `"packageManager": "pnpm@9.10.0"` plus
`corepack enable`. Stdlib-only needs no `package.json`; with deps add `"type": "module"`,
`engines`, and `bin` (`npm install -g .` makes the Windows `.cmd` shim too).

## Done check

`node --check <script>` clean and `node script/javascript/validate-script.mjs <script>`
scores 90% or more.

## Gotchas

- Entry guard must compare `realpathSync(process.argv[1])` to
  `fileURLToPath(import.meta.url)`; through an npm `bin` symlink the plain compare fails
  and `main()` silently never runs.
- `process.exit()` can drop queued stdout; set `process.exitCode`.
- No `__dirname` in ESM: `dirname(fileURLToPath(import.meta.url))`;
  `import.meta.dirname` needs 20.11+.
- `execFile` with an array, not `exec`. Windows `.cmd` shims (`npm`, `npx`) need
  `cross-spawn` or an absolute path.
- `parseArgs` has only `string`/`boolean`; validate numbers yourself, `multiple: true`
  for repeats, keep `strict: true`. Its failure is a `TypeError` with `code` starting
  `ERR_PARSE_ARGS_`: rethrow as a usage error so it exits 2. Past five subcommands,
  `commander`.
- Sync fs only for one startup read. Bound `Promise.all` past about 50 items (`p-limit`).
- Streams: `pipeline` from `node:stream/promises`; `.pipe()` leaks descriptors on error.
- `new Error(msg, { cause: err })`; wrap `JSON.parse` to name the file.
- Global `fetch` over `axios`. `chmod` on POSIX only.
