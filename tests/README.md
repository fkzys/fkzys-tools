# Tests

## Overview

| File | Language | Framework | What it tests |
|------|----------|-----------|---------------|
| `test_bash_coverage.sh` | Bash | Custom assertions | Coverage collection, report percentages, path normalization, include/exclude filters, project mode, exit codes, report and badge output, CLI options |

## Running

```sh
make test
bash tests/test_bash_coverage.sh
```

## How they work

`test_bash_coverage.sh` sources `test_harness.sh` for `ok`/`fail`, `assert_eq`, `assert_contains`, `assert_not_contains`, and `summary`. Fixtures are generated in one temporary directory removed by an `EXIT` trap. Each test invokes `bin/bash-coverage` in a subprocess and checks exit status and output.

## Test environment

- No root privileges required
- Fixtures live under `mktemp -d`; no system paths are modified
- Temp-dir cleanup is verified with a private `TMPDIR`
