# fkzys-tools

[![CI](https://github.com/fkzys/fkzys-tools/actions/workflows/ci.yml/badge.svg)](https://github.com/fkzys/fkzys-tools/actions/workflows/ci.yml)
![License](https://img.shields.io/github/license/fkzys/fkzys-tools)
[![Spec](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/fkzys/specs/refs/heads/main/version.json&maxAge=300)](https://github.com/fkzys/specs)

Shell line coverage tooling for fkzys projects.

## Docs
- **[man page](man/bash-coverage.8.md)**
- **[tests](tests/README.md)**

## Usage

```sh
# Measure a single test command
bash-coverage -- bash tests/test_config.sh

# Run tests discovered in tests/ from the project root
bash-coverage -p .

# Filter normalized paths
bash-coverage --include 'common\.sh' -- bash tests/test.sh

# Enforce a threshold
bash-coverage --min-coverage 80 -- make test

# Write report and shields.io badge JSON
bash-coverage --report coverage.txt --badge bash-coverage.json -p .
```

## Options

| Option | Description |
|---|---|
| `-p`, `--project DIR` | Run tests discovered in `DIR/tests` from `DIR` |
| `-r`, `--report FILE` | Write report to `FILE`; relative path resolves from original cwd |
| `--badge FILE` | Write shields.io endpoint JSON with overall percentage |
| `--include PATTERN` | Keep only normalized paths matching regex |
| `--exclude PATTERN` | Drop normalized paths matching regex |
| `--min-coverage PCT` | Exit 1 when overall coverage is below PCT |
| `-h`, `--help` | Show help |
| `-V`, `--version` | Show version |

Exit status: `0` on success, `1` on tool error or threshold failure, or the test command status when it fails. Report generation still runs after test failures.

Coverage is collected through `BASH_ENV` and a `DEBUG` trap. Source files are not modified. Test files, blank lines, comments, heredoc bodies, continuation lines, and structural keywords are excluded from totals.

## Badge

CI can publish `bash-coverage.json` produced by `--badge` to a branch and reference it from a README:

```markdown
[![Coverage](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/fkzys/bwrap-common/badges/bash-coverage.json&maxAge=300)](https://github.com/fkzys/bwrap-common/actions/workflows/ci.yml)
```

## Install

```sh
make man
sudo make install
sudo make uninstall
make test
```

`make install` installs the script, man page, and completions; it does not build the man page. `pandoc` is required for `make man`.

## Dependencies

- `bash` >= 4.4
- `coreutils` for `realpath`, `mktemp`, and `sort`
- `findutils`
- `gawk`

## License

AGPL-3.0-or-later
