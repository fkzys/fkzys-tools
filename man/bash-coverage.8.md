---
title: BASH-COVERAGE
section: 8
header: System Administration
footer: bash-coverage
---

# NAME

bash-coverage — measure bash line coverage during test runs

# SYNOPSIS

**bash-coverage** [*options*] **--** *command* [*args*...]

**bash-coverage** **-p** *dir* [*options*]

# DESCRIPTION

**bash-coverage** runs a test command with **BASH_ENV** pointing at a
generated script that installs a **DEBUG** trap and enables tracing. The trap
records every executed source line into a temporary log. Source files are not
modified.

In project mode the tool changes to the project root, discovers
`tests/test_*.sh` and `tests/test.sh`, and runs them in sorted order. One
coverage log is shared across all test files.

The report lists covered lines, executable lines, and percentage per file,
excluding test files, blank lines, comments, heredoc bodies, continuation
lines, and structural keywords. An overall percentage is printed at the end.

# OPTIONS

**-p**, **--project** *dir*
:   Run discovered tests from the project root *dir*.

**-r**, **--report** *file*
:   Write the coverage report to *file* instead of stdout. A relative path is
    resolved from the original working directory.

**--badge** *file*
:   Write shields.io endpoint JSON with the overall coverage percentage to
    *file*. Colors follow the report thresholds.

**--include** *pattern*
:   Track only normalized file paths matching the regular expression
    *pattern*.

**--exclude** *pattern*
:   Skip normalized file paths matching the regular expression *pattern*.

**--min-coverage** *percent*
:   Exit 1 when overall coverage is below *percent*. Accepts 0 to 100.

**-h**, **--help**
:   Show usage and exit.

**-V**, **--version**
:   Print version and exit.

# EXAMPLES

Measure a single test file:

    bash-coverage -- bash tests/test_config.sh

Measure all tests in the current project:

    bash-coverage -p .

Enforce a threshold:

    bash-coverage --min-coverage 80 -- make test

Write a report and badge JSON:

    bash-coverage --report coverage.txt --badge bash-coverage.json -p .

# EXIT STATUS

**0**
:   Command succeeded and coverage met the minimum.

**1**
:   Tool error, no coverage data, or coverage below the minimum.

**N**
:   Exit status of a failed test command. Report generation still runs when
    the test command fails.

# FILES

**BASH_ENV**
:   Temporary init script written inside a `mktemp -d` directory. Removed on
    exit.

# SEE ALSO

**shellcheck**(1), **bash**(1)
