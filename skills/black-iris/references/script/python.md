# Python

Templates in `assets/script/python/templates/`: `script.template.py`,
`cli-tool.template.py` (subcommands), `file-processor.template.py` (batch, parallel,
progress). Worked example: `assets/script/python/examples/csv-analyzer.py`. Shape:
`main() -> int` with only the guard calling `sys.exit`; `logging` for diagnostics,
`print` for output; `argparse`; `pathlib`; one exception class per failure mode; the
only `except Exception` is at the top of `main()` with `logger.exception`.

## Packages

Lockfiles: `uv.lock`, `poetry.lock`, `Pipfile.lock`, `pdm.lock`, `environment.yml`
(conda). No preference and none chosen: uv. A standalone script declares deps with a
PEP 723 header so `uv run script.py` or `pipx run script.py` needs no install:

```python
# /// script
# requires-python = ">=3.9"
# dependencies = ["tqdm>=4.65,<5"]
# ///
```

## Done check

`python3 script/python/validate-script.py <script.py>` scores 90% or more.

## Gotchas

- `from __future__ import annotations` allows `int | None` in annotations on 3.9 but not
  at runtime (aliases, `isinstance`, `cast` raise `TypeError` before 3.10); use
  `Optional`/`Union` there.
- Pass `encoding="utf-8"` to `open()`/`read_text()`; Windows defaults to cp1252. CSV
  writes need `newline=""` or get `\r\r\n`.
- `KeyboardInterrupt` is not an `Exception`; catch it alone, return 130. Bare `except:`
  swallows it and `SystemExit`.
- Atomic write: `tmp = target.with_suffix(target.suffix + ".tmp")`, write,
  `tmp.replace(target)`; unlink on failure.
- `subprocess.run([...], check=True)`, never `shell=True` or `os.system`.
- `signal.SIGHUP` is missing on Windows and SIGTERM never delivered; guard with
  `hasattr`.
- Log with `%` args, not f-strings. `logging.basicConfig` is a no-op once the root logger
  has handlers; pass `force=True`.
- `shutil.which` resolves `git.exe`. `platformdirs` for config/cache paths (XDG);
  `colorama.init()` for colors on legacy `cmd.exe`.
- Docs: Windows runs `python script.py` or `py script.py`; macOS needs `python3`.
