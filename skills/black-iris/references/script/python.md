# Python

Type-hinted, logged, argparsed, `pathlib` throughout, with specific exceptions mapped to
exit codes.

## Skeleton

`main()` returns the exit code so it can be tested and imported; only the guard calls
`sys.exit`.

```python
#!/usr/bin/env python3
"""<one-line description>."""
from __future__ import annotations

import argparse
import logging
import sys
from pathlib import Path

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)
logger = logging.getLogger(__name__)

SCRIPT_DIR = Path(__file__).resolve().parent


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("input", type=Path, help="Input file path")
    p.add_argument("-o", "--output", type=Path, help="Output file path")
    p.add_argument("-v", "--verbose", action="store_true", help="Enable debug logging")
    return p.parse_args()


def main() -> int:
    args = parse_args()
    if args.verbose:
        logger.setLevel(logging.DEBUG)
    try:
        # logic here
        return 0
    except FileNotFoundError as e:
        logger.error("File not found: %s", e)
        return 1
    except KeyboardInterrupt:
        return 130
    except Exception:
        logger.exception("Unexpected error")
        return 1


if __name__ == "__main__":
    sys.exit(main())
```

The opinionated choices: `logging` for diagnostics so they can be silenced, `print` only
for real output; `argparse` over raw `sys.argv`; `pathlib.Path` over `os.path`; one
exception class per failure mode, each with its own exit code (3 permission is the
template's convention). The only place for `except Exception` is the top of `main()`,
paired with `logger.exception`.

## Packages

Lockfiles: `uv.lock` (uv), `poetry.lock` (poetry), `Pipfile.lock` (pipenv), `pdm.lock`
(pdm), `environment.yml` (conda). If the user has no preference and declines to choose,
use uv. Install a package: `uv pip install`, `pip install`, `poetry add`,
`pipenv install`, `conda install`, `pdm add`. Run a one-off tool: `uvx`, `pipx run`,
`poetry run`, `pipenv run`, `pdm run`.

A standalone script declares its own dependencies with a PEP 723 header, so `uv run
script.py` or `pipx run script.py` needs no install step:

```python
# /// script
# requires-python = ">=3.9"
# dependencies = ["tqdm>=4.65,<5", "pyyaml>=6.0"]
# ///
```

## Templates

Start from the closest file in `assets/script/python/templates/`: `script.template.py`
(single purpose), `cli-tool.template.py` (subcommands), `file-processor.template.py`
(batch, parallel, progress). `assets/script/python/examples/csv-analyzer.py` is a complete
worked script.

## Done check

`python3 script/python/validate-script.py <script.py>` scores 90% or more. It AST-parses
the file and checks shebang, docstrings, type hints, main guard, logging, pathlib,
argparse, and exception handling.

## Gotchas

- `from __future__ import annotations` makes `int | None` legal in annotations on 3.9,
  but not at runtime: a type alias, `isinstance`, or `cast` with `X | Y` raises
  `TypeError` before 3.10. Use `Optional` / `Union` there.
- `open()` and `read_text()` default to the locale encoding, which is cp1252 on many
  Windows machines. Pass `encoding="utf-8"` every time.
- Writing CSV without `newline=""` gives `\r\r\n` line endings on Windows.
- `KeyboardInterrupt` is not an `Exception`; catch it on its own and return 130. A bare
  `except:` also swallows it and `SystemExit`.
- Atomic write: `tmp = target.with_suffix(target.suffix + ".tmp")`, write, then
  `tmp.replace(target)`; unlink `tmp` on failure.
- `subprocess.run([...], check=True)` with an argument list; `shell=True` and
  `os.system` take a shell string.
- `signal.SIGHUP` does not exist on Windows, and `SIGTERM` is defined there but never
  delivered. Guard with `hasattr(signal, "SIGHUP")`.
- Log with `%` args (`logger.info("got %s", x)`), not f-strings, so filtered levels skip
  the formatting.
- `logging.basicConfig` does nothing once the root logger has handlers, which happens
  if anything calls a module-level `logging.info()` first. Pass `force=True` to reset.
- `shutil.which("git")` finds executables; it resolves `git.exe` on Windows.
- OS config and cache paths: `platformdirs` (third-party) gets them right, including XDG
  on Linux. Colors on legacy `cmd.exe` need `colorama.init()`.
- Docs: Windows invocation is `python script.py` or `py script.py`; macOS needs
  `python3`, since the system Python may be old.
