# Go

`flag` (or cobra), `log/slog`, `%w` error chains, cancellation via `signal.NotifyContext`,
typed exit errors, `errgroup` concurrency, and cross-compiled single binaries.

## Skeleton

`main` only parses, wires signals, and maps errors to exit codes; `run(ctx, args)` does
the work and returns an error, so it is testable and every `defer` in it runs.

```go
// Package main implements <one-line description>.
//
// Usage: my-tool [options] <input>
// Exit:  0 ok, 1 generic, 2 usage, 3 input, 130 interrupt
package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"log/slog"
	"os"
	"os/signal"
	"syscall"
)

const (
	exitOK = 0; exitGeneric = 1; exitUsage = 2; exitInput = 3
	exitInterrupt = 130
)

type exitError struct{ code int; err error }
func (e *exitError) Error() string { return e.err.Error() }
func (e *exitError) Unwrap() error { return e.err }

type args struct {
	input   string
	verbose bool
}

func parseArgs() (args, error) {
	fs := flag.NewFlagSet("my-tool", flag.ContinueOnError)
	fs.SetOutput(os.Stderr)
	var a args
	fs.BoolVar(&a.verbose, "v", false, "enable debug logging")
	if err := fs.Parse(os.Args[1:]); err != nil { return a, err }
	if fs.NArg() != 1 {
		return a, &exitError{code: exitUsage, err: fmt.Errorf("expected one positional argument")}
	}
	a.input = fs.Arg(0)
	return a, nil
}

func run(ctx context.Context, a args) error {
	slog.Info("processing", "input", a.input)
	// ... real work, respecting ctx
	return nil
}

func main() {
	a, err := parseArgs()
	if err != nil {
		if errors.Is(err, flag.ErrHelp) { os.Exit(exitOK) }
		var ee *exitError
		if errors.As(err, &ee) { fmt.Fprintln(os.Stderr, "error:", err); os.Exit(ee.code) }
		fmt.Fprintln(os.Stderr, "error:", err); os.Exit(exitUsage)
	}

	level := slog.LevelInfo
	if a.verbose { level = slog.LevelDebug }
	slog.SetDefault(slog.New(slog.NewTextHandler(os.Stderr, &slog.HandlerOptions{Level: level})))

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	if err := run(ctx, a); err != nil {
		var ee *exitError
		if errors.As(err, &ee) { slog.Error(ee.Error()); os.Exit(ee.code) }
		if errors.Is(err, context.Canceled) { slog.Info("interrupted"); os.Exit(exitInterrupt) }
		slog.Error("unexpected", "err", err); os.Exit(exitGeneric)
	}
}
```

In an existing program, keep its CLI library, logger, and layout. `flag` covers a few
flags and hand-dispatched subcommands; past about five subcommands, use
`github.com/spf13/cobra` or `github.com/urfave/cli/v3`. A one-file tool is `main.go` plus
`go.mod`; add `internal/` only when it grows.

## Templates

Set the Go floor in `go.mod` from `assets/script/go/templates/go.mod.template` (default
1.22). Start from the closest file in `assets/script/go/templates/`: `main.template.go`
(single file), `cli-tool.template.go` (hand-dispatched subcommands, no dependency),
`file-processor.template.go` (`errgroup` with bounded concurrency).
`assets/script/go/examples/csv-analyzer/main.go` is a complete worked program (streaming
CSV, gzip, typed errors, running stats, JSON or text output).

Floors: 1.21 brings `log/slog`, 1.22 per-iteration loop variables, 1.23 range-over-func
iterators, 1.24 the `tool` directive in `go.mod`. `testing/synctest` is experimental in
1.24 and stable in 1.25.

## Build and ship

Release build: `CGO_ENABLED=0 go build -trimpath -ldflags="-s -w -X main.version=..." -o
my-tool .` (`-s -w` cuts about 30%). Without `-X`, `runtime/debug.ReadBuildInfo()` reads
`vcs.revision` and `vcs.time`. Reproducible: add `-buildvcs=false` and `-buildid=`.
Cross-compile with `GOOS` and `GOARCH`; Windows output needs `.exe`. Multi-platform
releases: `goreleaser release --clean` from a tagged commit. Container: build in
`golang:<ver>-alpine`, run `FROM scratch` with `/etc/ssl/certs/ca-certificates.crt`
copied in, or `gcr.io/distroless/static-debian12` when DNS or time zones are needed.
Non-Go assets go in with `//go:embed` so `go install` stays enough.

## Done check

`go vet ./...` and `go build ./...` are clean and `bash script/go/validate-script.sh
<main.go>` scores 90% or more (package doc, slog, `%w`, `errors.Is`/`As`,
`NotifyContext`, ctx parameters, exit codes, `filepath`, no `ioutil`, no `panic`, flag
parsing, `main`/`run` split, stderr logging, no cgo). Add `go test -race ./...` when there
is concurrency.

## Gotchas

- `fmt.Errorf("...: %v", err)` breaks the chain; `errors.Is(err, context.Canceled)` in
  `main` then misses an interrupt and exits 1 instead of 130. Wrap with `%w` at every
  layer.
- `os.Exit` skips deferred calls. Call it only in `main`, after `run` has returned.
- `defer f.Close()` on a file you wrote discards the close error, which can be the only
  sign the data never reached disk. Check `Close`, and `Sync` before an atomic rename
  (`os.CreateTemp` in the target's directory, then `os.Rename`).
- After the first Ctrl-C, `NotifyContext` keeps capturing the signal, so a second Ctrl-C
  does nothing. Call `stop()` once `ctx` is done if a stuck shutdown should be killable.
  On Windows, `syscall.SIGTERM` is synthetic but the same call works.
- `flag` stops at the first positional argument: `my-tool input.csv -v` treats `-v` as a
  second positional. Document flags-first, or use cobra if users expect otherwise.
- The `go` line in `go.mod` is a minimum; since Go 1.21 an older toolchain downloads the
  newer one (`GOTOOLCHAIN=auto`), which fails in offline CI; set `GOTOOLCHAIN=local` there
  to fail fast. The line also sets language semantics: per-iteration loop variables need
  `go 1.22` or later there.
- `path.Join` always uses `/`; use `path/filepath` for disk paths. `//go:embed` patterns
  are the reverse: slash-separated, relative to the source file, and the directive must
  sit directly above the variable.
- A `//go:build` line must be the first non-blank line, followed by a blank line. A
  `_linux.go` or `_windows.go` suffix constrains the file by itself; `_unix.go` does not
  and needs `//go:build`.
- Pass `ctx` as the first parameter of anything doing I/O; never store it on a struct.
  `defer cancel()` after every `WithCancel` / `WithTimeout`.
- Every goroutine needs a way out through `ctx.Done()`. Use `errgroup.WithContext` plus
  `SetLimit(n)` over a raw `WaitGroup` so the first error cancels the rest.
- `CGO_ENABLED=0` for static, cross-compilable binaries; a cgo dependency (for example
  `mattn/go-sqlite3`) needs a C cross-toolchain. Prefer pure Go: `modernc.org/sqlite`.
- `os.UserHomeDir`, `os.UserCacheDir`, `os.UserConfigDir`, and `os.TempDir` follow each
  OS's convention. `exec.Command("git")` finds `git.exe` on Windows. `os.Chmod` on
  Windows only flips the read-only bit.
- Deprecated: `ioutil` (since 1.16; use `os.ReadFile`, `os.WriteFile`, `io.ReadAll`) and
  `strings.Title` (since 1.18; use `golang.org/x/text/cases`).
- `panic` is for impossible states, not a missing file. `init()` with I/O hides side
  effects at import time; do setup in `main`.
- GoDoc starts with the identifier's name; a paragraph starting `Deprecated:` marks an
  API. Override `fs.Usage` to add examples and exit codes to `-h`.
