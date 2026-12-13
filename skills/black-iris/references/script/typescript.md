# TypeScript

Strict tsconfig, ESM, typed `parseArgs`, an `Error` hierarchy with `exitCode` and `kind`,
exhaustiveness via `never`. The runtime, package, and Node gotchas in
`references/script/javascript.md` hold here too. Templates in
`assets/script/typescript/templates/`: `script.template.ts`, `cli-tool.template.ts`,
`file-processor.template.ts` (typed bounded pool), `tsconfig.template.json` (`strict`,
`noUncheckedIndexedAccess`, `verbatimModuleSyntax`, `NodeNext`). Worked example:
`assets/script/typescript/examples/csv-analyzer.ts`. An existing script keeps its
tsconfig.

## Run and build

Dev deps: `typescript`, `@types/node` at the Node floor's major, `tsx`. Run
`npx tsx script.ts`, or `node --import tsx script.ts` for node flags. Ship with `tsc`:
`bin` at `dist/cli.js`, `"files": ["dist"]`, `"prepare": "tsc"`; `tsc` keeps the shebang.
`target`: Node 18 ES2022, 20 ES2023, 22 and current Bun/Deno ES2024. `NodeNext` for Node,
`ESNext` + `Bundler` for Bun or a bundler; Deno reads `deno.json`, not tsconfig. Single
binary: `bun build --compile --target=bun src/cli.ts --outfile my-tool` or
`deno compile --allow-read src/cli.ts --output my-tool` (`pkg` is unmaintained, Node SEA
experimental).

## Done check

`npx tsc --noEmit` passes and `node script/typescript/validate-script.mjs <script.ts>`
scores 90% or more. It wants TSDoc on exports.

## Gotchas

- tsx, Bun, and `node` strip types unchecked; CI needs `tsc --noEmit` too.
- Plain `node script.ts` (22.18+, 23.6+) only erases: enums, namespaces, and constructor
  parameter properties throw `ERR_UNSUPPORTED_TYPESCRIPT_SYNTAX`. Use `as const` unions;
  `erasableSyntaxOnly` (TS 5.8+) enforces it.
- `NodeNext` relative imports need `./helpers.js` under tsc/tsx, `./helpers.ts` under
  plain node (`allowImportingTsExtensions` + `noEmit`, or
  `rewriteRelativeImportExtensions`, TS 5.7+).
- `(): void => process.stderr.write(...)` fails to compile (`write` returns boolean); use
  a block body.
- `noUncheckedIndexedAccess` is not in `strict`; one `!` after a length check is fine.
- `catch (err)` is `unknown`; narrow with `instanceof` or
  `err is NodeJS.ErrnoException`. `JSON.parse` to `unknown`, then validate.
- `@ts-expect-error` with a reason over `@ts-ignore`; no `as any`.
- `switch` on `kind` with `default: assertNever(err)` forces new error classes handled.
