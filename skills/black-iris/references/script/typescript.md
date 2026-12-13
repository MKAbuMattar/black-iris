# TypeScript

Strict tsconfig, ESM, typed argv from `parseArgs`, an `Error` hierarchy that carries exit
codes, exhaustiveness via `never`. For a plain JavaScript script,
`references/script/javascript.md` applies; its runtime, package-manager, and Node gotchas
hold here too.

## Skeleton

The entry guard makes the file safe to `import` in a test; `main()` returns the exit code
and only the entry block sets it.

```ts
#!/usr/bin/env node
/**
 * <one-line description>.
 *
 * Usage: tsx script.ts [options] <input>
 * Exit:  0 ok, 1 generic, 2 usage, 3 input, 130 interrupt
 */
import { parseArgs } from "node:util";
import { realpathSync } from "node:fs";
import { fileURLToPath } from "node:url";
import process from "node:process";

interface CliArgs {
  readonly input: string;
  readonly verbose: boolean;
}

abstract class ScriptError extends Error {
  abstract readonly kind: string;
  abstract readonly exitCode: number;
}

class UsageError extends ScriptError {
  readonly kind = "usage" as const;
  readonly exitCode = 2;
}

let verbose = false;
const log = {
  debug: (...a: readonly unknown[]): void => {
    if (verbose) process.stderr.write(`[debug] ${a.join(" ")}\n`);
  },
  error: (...a: readonly unknown[]): void => {
    process.stderr.write(`[error] ${a.join(" ")}\n`);
  },
} as const;

async function main(): Promise<number> {
  const { values, positionals } = parseArgs({
    options: {
      verbose: { type: "boolean", short: "v" },
      help: { type: "boolean", short: "h" },
    },
    allowPositionals: true,
    strict: true,
  });

  if (values.help) {
    /* print help */ return 0;
  }
  if (positionals.length !== 1)
    throw new UsageError("expected exactly one positional argument");

  const args: CliArgs = {
    input: positionals[0]!,
    verbose: values.verbose ?? false,
  };
  verbose = args.verbose;

  process.on("SIGINT", () => process.exit(130));
  if (process.platform !== "win32")
    process.on("SIGTERM", () => process.exit(143));

  // ... real work ...
  return 0;
}

const isEntry =
  process.argv[1] !== undefined &&
  realpathSync(process.argv[1]) === fileURLToPath(import.meta.url);
if (isEntry) {
  main()
    .then((code) => {
      process.exitCode = code;
    })
    .catch((err: unknown) => {
      if (err instanceof ScriptError) {
        log.error(err.message);
        process.exitCode = err.exitCode;
        return;
      }
      log.error("unexpected:", err instanceof Error ? err.stack : err);
      process.exitCode = 1;
    });
}
```

In an existing script, keep its conventions and tsconfig.

## Run, build, packages

Dev dependencies: `typescript`, `@types/node` pinned to the Node floor's major (v20 types
differ from v18), and `tsx`. Run with `npx tsx script.ts` (`--watch` to restart), or
`node --import tsx script.ts` to pass node flags. Build with `tsc` only to ship: point
`bin` at `dist/cli.js`, set `"files": ["dist"]`, and add `"prepare": "tsc"` so the build
runs on `npm install -g .` and `npm pack`. `tsc` keeps the shebang.

Start the tsconfig from `assets/script/typescript/templates/tsconfig.template.json`
(`strict`, `noUncheckedIndexedAccess`, `verbatimModuleSyntax`, `NodeNext`), or extend
`@tsconfig/node20`. Match `target` to the lowest runtime: Node 18 ES2022, Node 20 ES2023,
Node 22 and current Bun or Deno ES2024. `NodeNext` module and resolution for Node;
`ESNext` with `Bundler` for Bun or a bundler. Deno ignores tsconfig and reads `deno.json`.

Single binary: `bun build --compile --target=bun src/cli.ts --outfile my-tool` or
`deno compile --allow-read src/cli.ts --output my-tool`. `pkg` is in maintenance mode, and
Node's single-executable support is still experimental.

## Templates

Start from the closest file in `assets/script/typescript/templates/`: `script.template.ts`
(single purpose), `cli-tool.template.ts` (subcommands), `file-processor.template.ts`
(batch with a typed bounded pool). `assets/script/typescript/examples/csv-analyzer.ts` is
a complete worked script (typed CSV streaming, gzip, error hierarchy, running stats).

## Done check

`npx tsc --noEmit` passes and `node script/typescript/validate-script.mjs <script.ts>`
scores 90% or more (shebang, TSDoc, `import type`, `node:` prefix, typed `main`, declared
types, `exitCode` errors, no `any`, parseArgs, stderr logging, no sync fs, entry guard,
SIGINT). The validator wants TSDoc on exports; a `--help` may add a `types:` line per
option.

## Gotchas

- `tsx`, Bun, and plain `node` strip types without checking them. A script that runs can
  still fail `tsc --noEmit`; CI needs both.
- Plain `node script.ts` (Node 22.18+, 23.6+) only erases syntax. Enums, namespaces, and
  constructor parameter properties (`constructor(readonly path: string)`) throw
  `ERR_UNSUPPORTED_TYPESCRIPT_SYNTAX`. Declare fields explicitly and prefer `as const`
  unions; `erasableSyntaxOnly` (TS 5.8+) makes `tsc` enforce it.
- Relative imports under `NodeNext` need an extension: `./helpers.js` when `tsc` or tsx
  builds, the real `./helpers.ts` under plain `node` (with `allowImportingTsExtensions`
  plus `noEmit`, or `rewriteRelativeImportExtensions`, TS 5.7+). `tsc` does not rewrite
  `.js` paths for you.
- An arrow typed `(): void => process.stderr.write(...)` fails to compile, because
  `write` returns `boolean`. Use a block body.
- `noUncheckedIndexedAccess` is outside `strict` and is the flag that catches
  `arr[0].name` on an empty array. A single `!` right after a length check is fine.
- `isolatedModules` keeps each file safe for per-file transpilers (tsx, Bun, esbuild).
- `catch (err)` is `unknown`; narrow with `instanceof` or a guard such as
  `err is NodeJS.ErrnoException` for `.code`. `JSON.parse` returns `any`: assign to
  `unknown`, then validate (zod or a guard) instead of casting.
- `as unknown as T` and `as any` hide real type errors; `@ts-expect-error` (with a
  reason) beats `@ts-ignore` because it fails once the error is gone.
- `Object.keys(obj)` is `string[]` by design; cast deliberately when you own the object.
- Throw `Error` subclasses only; a thrown string loses the stack and `instanceof`.
- `switch` on an error's `kind` with `default: assertNever(err)` makes a new error class
  a compile error until it is handled.
