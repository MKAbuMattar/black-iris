# Bash

Strict mode, validated input, and scripts that run unchanged on Linux, macOS, and Windows
through Git Bash, WSL, or MSYS2. Plain `cmd.exe` cannot run them; say so in the docs.

## Skeleton

`main "$@"` at the bottom keeps logic out of top-level code; the TTY check keeps ANSI
codes out of pipes and CI logs.

```bash
#!/usr/bin/env bash
# <name> - <one-line description>
set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "$0")"

if [ -t 1 ]; then
    RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
else
    RED=''; GREEN=''; YELLOW=''; BLUE=''; NC=''
fi

usage() {
    cat <<EOF
Usage: $SCRIPT_NAME [OPTIONS] <args>
EOF
    exit "${1:-0}"
}

main() {
    [ "$#" -ge 1 ] || { echo -e "${RED}Error: missing args${NC}" >&2; usage 1; }
    # logic here
}

main "$@"
```

## Templates

Start from the closest file in `assets/script/bash/templates/`: `script.template.sh`
(single purpose), `cli-tool.template.sh` (subcommands such as init / build / deploy),
`file-processor.template.sh` (batch over files). `assets/script/bash/examples/scaffold-example.sh`
is a complete worked script.

Parsing: `getopts "hvo:"` for short options only; a `while [[ $# -gt 0 ]]; case $1` loop
for long options, with `--) shift; break` and `-*) ... exit 2`.

## Done check

`bash -n <script.sh>` is clean and `bash script/bash/validate-script.sh <script.sh>`
scores 90% or more. It checks shebang, strict mode, header comment, `usage`/`main`,
quoted positional args, `eval`, user-home paths, TTY-guarded colors, GNU-only flags, and
stderr use.

## Gotchas

- `#!/usr/bin/env bash`, not `#!/bin/bash`: `/bin/bash` on macOS is Bash 3.2, and Alpine
  has no Bash at all. Stock macOS still resolves `env bash` to 3.2 unless Homebrew Bash
  is installed, so associative arrays, `mapfile`, and `${var,,}` break there. Say so in
  the docs when you use them.
- `set -e` is suspended inside anything tested by `if`, `while`, `&&`, or `||`, including
  every command in a function called that way. Check expected failures explicitly.
- `deploy && notify || echo "failed"` exits 0 when `deploy` fails. Use `if ! deploy; then
  ...; exit 1; fi`.
- `((count++))` returns status 1 when `count` is 0, so `set -e` kills the script on the
  first increment. Use `count=$((count + 1))`.
- `local x="$(cmd)"` hides the exit status of `cmd` behind that of `local`. Declare first,
  then assign: `local x; x="$(cmd)"`.
- Quote every expansion: `"$var"`, `"$@"`, `"${arr[@]}"`. Unquoted, a path with a space
  becomes several arguments.
- `while IFS= read -r line` is the only safe line loop: without `IFS=` leading spaces go,
  without `-r` backslashes are eaten. A glob loop needs `shopt -s nullglob`, or a dir with
  no match iterates once over the literal pattern.
- In-place `sed` has no flag spelling that works on both GNU and BSD: `sed -i'' -e` makes
  macOS write a `file-e` backup. Use `sed -i.bak -e '...' file && rm -f file.bak`. A
  substituted value containing `/` needs another delimiter: `s|{{PATH}}|$v|g`.
- GNU-only: `grep -P`, `readlink -f`, `realpath`, `date -d`, `mktemp --suffix`,
  `xargs -r`, `find -printf`, `stat -c`. Use `grep -E`, `cd "$(dirname ...)" && pwd`,
  `wc -c <`, `mktemp -t prefix.XXXXXX`, and `date -v-1d` on macOS.
- An option handler that logs an error but neither shifts nor exits loops forever on an
  unknown flag. Every `case` branch shifts or exits.
- Temp files and background processes need `trap 'cleanup' EXIT`. Use `${TMPDIR:-/tmp}`,
  never a hardcoded `/tmp` or `/home/<user>` path.
- Docs: show both `./script.sh` (Linux, macOS) and `bash script.sh` (Windows), and list
  macOS as Bash 3.2 system or 5 via Homebrew, Windows as Git for Windows 2.x+, WSL, or
  MSYS2.
