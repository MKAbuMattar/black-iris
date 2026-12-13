# Go

Templates in `assets/script/go/templates/`: `main.template.go`, `cli-tool.template.go`
(hand-dispatched subcommands), `file-processor.template.go` (`errgroup`, bounded),
`go.mod.template` (default floor 1.22). Worked example:
`assets/script/go/examples/csv-analyzer/main.go`. Shape: `main` parses flags
(`flag.ContinueOnError`), wires `signal.NotifyContext(ctx, os.Interrupt,
syscall.SIGTERM)`, and maps errors to codes via a typed `exitError` with `Unwrap`;
`run(ctx, args) error` does the work; `slog` to stderr. Existing programs keep their CLI
library and logger. Past about five subcommands: `spf13/cobra` or `urfave/cli/v3`.

Floors: 1.21 `log/slog`, 1.22 per-iteration loop vars, 1.23 range-over-func, 1.24 `tool`
directive; `testing/synctest` stable in 1.25.

## Build

`CGO_ENABLED=0 go build -trimpath -ldflags="-s -w -X main.version=..." -o my-tool .`
Without `-X`, `debug.ReadBuildInfo()` gives `vcs.revision`. Reproducible: add
`-buildvcs=false` and `-buildid=`. Windows output needs `.exe`. Releases:
`goreleaser release --clean`. Container: `FROM scratch` plus
`/etc/ssl/certs/ca-certificates.crt`, or `gcr.io/distroless/static-debian12` for DNS or
time zones. Assets via `//go:embed`.

## Done check

`go vet ./...` and `go build ./...` clean, `bash script/go/validate-script.sh <main.go>`
90%+, plus `go test -race ./...` with concurrency.

## Gotchas

- `%v` breaks the chain, so `errors.Is(err, context.Canceled)` misses an interrupt and
  exits 1, not 130. Wrap with `%w` everywhere.
- `os.Exit` skips defers; only in `main` after `run` returns.
- Check `Close` on written files, and `Sync` before an atomic `os.Rename` from
  `os.CreateTemp` in the target dir.
- `NotifyContext` swallows a second Ctrl-C; call `stop()` once ctx is done.
- `flag` stops at the first positional: `tool in.csv -v` treats `-v` as positional.
- `go.mod`'s `go` line triggers toolchain download (`GOTOOLCHAIN=auto`); offline CI sets
  `GOTOOLCHAIN=local`. It also sets semantics (loop vars need `go 1.22`).
- `path/filepath` for disk paths; `//go:embed` patterns are slash-separated, directly
  above the var.
- `//go:build` first non-blank line plus a blank line; `_unix.go` is not a constraint.
- ctx first parameter, never on a struct; `defer cancel()`. `errgroup.WithContext` +
  `SetLimit(n)` over raw `WaitGroup`.
- cgo deps need a C cross-toolchain; prefer `modernc.org/sqlite` over `mattn/go-sqlite3`.
- `os.UserCacheDir`/`UserConfigDir`/`TempDir`; `os.Chmod` on Windows only flips
  read-only.
- No `ioutil` (1.16), no `strings.Title` (1.18, use `golang.org/x/text/cases`), no
  `panic` for expected errors, no I/O in `init()`.
