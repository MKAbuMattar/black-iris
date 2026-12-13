# JavaScript

Node.js scripts: ESM, `parseArgs`, `node:fs/promises`, `Error` subclasses that carry exit
codes. For a TypeScript script, `references/script/typescript.md` applies instead.

## Skeleton

The entry guard makes the file safe to `import` in a test; `main()` returns the exit code
and only the entry block sets it.

```js
#!/usr/bin/env node
/**
 * <one-line description>.
 *
 * usage: <name> [options] <input>
 * exit:  0 ok, 1 generic, 2 usage, 130 interrupt
 */
import { parseArgs } from "node:util";
import { realpathSync } from "node:fs";
import { fileURLToPath } from "node:url";
import process from "node:process";

let verbose = false;
const log = {
  debug: (...a) => verbose && process.stderr.write(`[debug] ${a.join(" ")}\n`),
  info:  (...a) => process.stderr.write(`[info] ${a.join(" ")}\n`),
  warn:  (...a) => process.stderr.write(`[warn] ${a.join(" ")}\n`),
  error: (...a) => process.stderr.write(`[error] ${a.join(" ")}\n`),
};

class UsageError extends Error {
  constructor(msg) { super(msg); this.exitCode = 2; }
}

async function main() {
  const { values, positionals } = parseArgs({
    options: {
      output:  { type: "string",  short: "o" },
      verbose: { type: "boolean", short: "v" },
      help:    { type: "boolean", short: "h" },
    },
    allowPositionals: true,
    strict: true,
  });
  verbose = values.verbose ?? false;
  if (values.help) { /* print help */ return 0; }

  process.on("SIGINT", () => process.exit(130));
  if (process.platform !== "win32") process.on("SIGTERM", () => process.exit(143));

  // ... real work ...
  return 0;
}

const isEntry =
  process.argv[1] !== undefined &&
  realpathSync(process.argv[1]) === fileURLToPath(import.meta.url);
if (isEntry) {
  main()
    .then((code) => { process.exitCode = code ?? 0; })
    .catch((err) => {
      log.error(err.exitCode != null ? err.message : `unexpected: ${err.stack}`);
      process.exitCode = err.exitCode ?? 1;
    });
}
```

CJS stays CJS in an existing script unless the user asks to migrate.

## Runtime and packages

Node 20 is the floor (end of life since April 2026, kept for older hosts); Node 24 LTS
(supported through April 2028) or Node 22 (maintenance through April 2027) is the ideal.
Set `engines.node` in `package.json` when using anything newer than the floor. Switch
runtime only when asked: Bun for fast cold start and built-in TS, Deno for its permission
model or `deno compile` to one binary. Under Deno, args are `Deno.args`; avoid `Bun.*`
and `Deno.*` globals in a script meant to run anywhere.

Lockfiles: `pnpm-lock.yaml` (pnpm), `yarn.lock` (yarn), `bun.lock` or `bun.lockb` (bun;
text `bun.lock` is the default since Bun 1.2), `package-lock.json` (npm). With no
preference, recommend npm (ships with Node) or pnpm (large repos). Commit the lockfile
and install in CI with the frozen form: `npm ci`, `pnpm install --frozen-lockfile`,
`yarn install --frozen-lockfile`, `bun install --frozen-lockfile`. A shared project pins
the manager with `"packageManager": "pnpm@9.10.0"` and `corepack enable`.

A stdlib-only script needs no `package.json`. A standalone one with deps gets one with
`"type": "module"`, `engines`, and a `bin` entry, which `npm install -g .` turns into a
command on every OS, including the Windows `.cmd` shim.

## Templates

Start from the closest file in `assets/script/javascript/templates/`: `script.template.js`
(single purpose), `cli-tool.template.js` (subcommands), `file-processor.template.js`
(batch with bounded concurrency). `assets/script/javascript/examples/csv-analyzer.js` is a
complete worked script (streaming CSV, gzip, error classes, running stats).

## Done check

`node --check <script>` is clean and `node script/javascript/validate-script.mjs
<script>` scores 90% or more. It checks shebang, ESM, `node:` prefix, parseArgs, stderr
logging, sync fs, `require()`, error subclass, main and entry guard, and SIGINT.

## Gotchas

- A plain `process.argv[1] === fileURLToPath(import.meta.url)` guard fails when the script
  runs through an npm `bin` symlink: `argv[1]` is the link, `import.meta.url` the real
  file, and `main()` silently never runs. Compare against `realpathSync(argv[1])`.
- `process.exit()` ends the process at once and can drop stdout still queued for a pipe.
  Set `process.exitCode` and let the event loop drain. Since Node 15 an unhandled
  rejection already exits 1.
- `__dirname` is undefined in ESM. Use `dirname(fileURLToPath(import.meta.url))`;
  `import.meta.dirname` needs Node 20.11+.
- Use `execFile` with an argument array, not `exec`. On Windows, `npm`, `npx`, and other
  `.cmd` shims do not spawn without a shell; use `cross-spawn` or the absolute path.
- `parseArgs` has only `string` and `boolean` types: coerce and validate numbers yourself;
  `multiple: true` for repeated flags. Keep `strict: true` so unknown flags fail. That
  failure is a `TypeError` whose `code` starts with `ERR_PARSE_ARGS_`; rethrow it as a
  `UsageError` so it exits 2, not 1 with a stack trace. Past about five subcommands,
  `commander` earns its dependency.
- Sync fs (`readFileSync`, `existsSync`, `execSync`) blocks the event loop; fine for one
  config read at startup, not inside the main flow or a loop.
- `Promise.all` over thousands of items opens them all at once and hits file-descriptor
  and rate limits. Use a bounded pool or `p-limit` past about 50 items.
- Large files: `pipeline` from `node:stream/promises` handles backpressure and errors;
  hand-wired `.pipe()` leaks descriptors on error.
- Wrap a lower-level error with `new Error(msg, { cause: err })` so the chain survives,
  and wrap `JSON.parse` to name the file that failed.
- Use global `fetch` (Node 18+) rather than adding `axios` for a few requests.
- `chmod` is a no-op on Windows apart from the read-only bit; call it on POSIX only.
