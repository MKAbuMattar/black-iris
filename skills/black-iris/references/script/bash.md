# Bash

Runs on Linux, macOS, and Windows via Git Bash, WSL, or MSYS2; not plain `cmd.exe` (say
so in docs). Templates in `assets/script/bash/templates/`: `script.template.sh`,
`cli-tool.template.sh` (subcommands), `file-processor.template.sh` (batch). Worked
example: `assets/script/bash/examples/scaffold-example.sh`. Shape: `set -euo pipefail`,
TTY-guarded colors, `usage`, `main "$@"` at the bottom. Short options: `getopts`; long
options: a `while [[ $# -gt 0 ]]; case $1` loop with `--) shift; break` and
`-*) ... exit 2`.

## Done check

`bash -n <script.sh>` clean and `bash script/bash/validate-script.sh <script.sh>` 90%+.

## Gotchas

- `#!/usr/bin/env bash`: `/bin/bash` on macOS is 3.2 and Alpine has none. Stock macOS
  `env bash` is still 3.2 without Homebrew, so associative arrays, `mapfile`, `${var,,}`
  break there; document it.
- `set -e` is suspended inside anything tested by `if`, `while`, `&&`, `||`, including
  functions called that way.
- `deploy && notify || echo failed` exits 0 when `deploy` fails; use `if ! deploy`.
- `((count++))` returns 1 when count is 0 and kills the script; use `count=$((count + 1))`.
- `local x="$(cmd)"` hides cmd's status; `local x; x="$(cmd)"`.
- `while IFS= read -r line` is the only safe line loop. Glob loops need
  `shopt -s nullglob`.
- In-place sed portable form: `sed -i.bak -e '...' f && rm -f f.bak` (`-i''` makes macOS
  write `f-e`). A value with `/` needs another delimiter: `s|{{PATH}}|$v|g`.
- GNU-only: `grep -P`, `readlink -f`, `realpath`, `date -d`, `mktemp --suffix`,
  `xargs -r`, `find -printf`, `stat -c`. Use `grep -E`, `cd "$(dirname ...)" && pwd`,
  `wc -c <`, `mktemp -t prefix.XXXXXX`, `date -v-1d` on macOS.
- Every option `case` branch shifts or exits, or an unknown flag loops forever.
- `trap cleanup EXIT` for temp files and background jobs; `${TMPDIR:-/tmp}`.
- Docs show `./script.sh` and `bash script.sh` (Windows); macOS Bash 3.2 or 5 via
  Homebrew; Windows as Git for Windows 2.x+, WSL, or MSYS2.
