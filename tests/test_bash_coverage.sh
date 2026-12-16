#!/usr/bin/env bash
# Tests for bash-coverage.
# Run: bash tests/test_bash_coverage.sh

# shellcheck source=SCRIPTDIR/test_harness.sh
source "$(dirname "${BASH_SOURCE[0]}")/test_harness.sh"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COVERAGE="${SCRIPT_DIR}/../bin/bash-coverage"
TESTDIR=$(mktemp -d)
trap 'rm -rf "$TESTDIR"' EXIT

run_cov() {
    OUT=$("$COVERAGE" "$@" 2>&1)
    RC=$?
}

section "Basic coverage"

FULL="$TESTDIR/full.sh"
cat > "$FULL" << 'EOF'
#!/bin/bash
set -euo pipefail
echo "covered"
EOF
chmod +x "$FULL"

run_cov -- bash "$FULL"
assert_eq "full script exits 0" 0 "$RC"
assert_contains "report header present" "Coverage Report" "$OUT"
assert_contains "report lists script" "$FULL" "$OUT"
assert_contains "full script is 100%" "100%" "$OUT"

PARTIAL="$TESTDIR/partial.sh"
cat > "$PARTIAL" << 'EOF'
#!/bin/bash
set -euo pipefail
case "${1:-}" in
    a) echo "branch a" ;;
    b) echo "branch b" ;;
esac
EOF
chmod +x "$PARTIAL"

run_cov -- bash "$PARTIAL" a
assert_eq "partial script exits 0" 0 "$RC"
assert_not_contains "partial script is below 100%" "100%" "$OUT"

section "Path handling"

SPACED_DIR="$TESTDIR/space dir"
mkdir -p "$SPACED_DIR"
SPACED="$SPACED_DIR/my script.sh"
cat > "$SPACED" << 'EOF'
#!/bin/bash
echo "spaced path"
EOF
chmod +x "$SPACED"

run_cov -- bash "$SPACED"
assert_eq "script path with spaces exits 0" 0 "$RC"
assert_contains "report preserves path with spaces" "$SPACED" "$OUT"

NORM_DIR="$TESTDIR/norm"
mkdir -p "$NORM_DIR/sub" "$NORM_DIR/proj/bin"
cat > "$NORM_DIR/proj/bin/app.sh" << 'EOF'
#!/bin/bash
echo "normalized"
EOF
chmod +x "$NORM_DIR/proj/bin/app.sh"

OUT=$(cd "$NORM_DIR/sub" && "$COVERAGE" --include 'bin/app\.sh' -- bash ../proj/bin/app.sh 2>&1)
RC=$?
assert_eq "relative path with .. exits 0" 0 "$RC"
assert_contains "include filter matches normalized path" "bin/app.sh" "$OUT"

section "Project mode"

PROJ="$TESTDIR/proj"
mkdir -p "$PROJ/bin" "$PROJ/tests"
cat > "$PROJ/bin/app.sh" << 'EOF'
greet() {
    echo "hello"
}

farewell() {
    echo "bye"
}
EOF
cat > "$PROJ/tests/test_a.sh" << 'EOF'
#!/usr/bin/env bash
set -uo pipefail
. ./bin/app.sh
greet
EOF
cat > "$PROJ/tests/test_b.sh" << 'EOF'
#!/usr/bin/env bash
set -uo pipefail
. ./bin/app.sh
farewell
EOF
chmod +x "$PROJ/tests/test_a.sh" "$PROJ/tests/test_b.sh"

mkdir -p "$TESTDIR/tmp"
OUT=$(TMPDIR="$TESTDIR/tmp" "$COVERAGE" -p "$PROJ" 2>&1)
RC=$?
assert_eq "project mode exits 0 from parent cwd" 0 "$RC"
assert_contains "project mode lists production script" "bin/app.sh" "$OUT"
assert_contains "project mode aggregates test files" "100%" "$OUT"
assert_eq "project mode removes temp dir" "" "$(ls -A "$TESTDIR/tmp")"

OUT=$(cd "$TESTDIR" && "$COVERAGE" -p "$PROJ" --report project-report.txt 2>&1)
RC=$?
assert_eq "relative report path exits 0" 0 "$RC"
assert_contains "relative report is resolved from original cwd" "Report written to" "$OUT"
assert_contains "relative report file exists" "Coverage Report" "$(cat "$TESTDIR/project-report.txt")"

FAILPROJ="$TESTDIR/failproj"
mkdir -p "$FAILPROJ/bin" "$FAILPROJ/tests"
cat > "$FAILPROJ/bin/app.sh" << 'EOF'
boom() {
    echo "before failure"
}
EOF
cat > "$FAILPROJ/tests/test.sh" << 'EOF'
#!/usr/bin/env bash
set -uo pipefail
. ./bin/app.sh
boom
exit 3
EOF
chmod +x "$FAILPROJ/tests/test.sh"

run_cov -p "$FAILPROJ"
assert_eq "failing test exit code propagates" 3 "$RC"
assert_contains "report still generated after test failure" "Coverage Report" "$OUT"

MINPROJ="$TESTDIR/minproj"
mkdir -p "$MINPROJ/bin" "$MINPROJ/tests"
cat > "$MINPROJ/bin/app.sh" << 'EOF'
used() {
    echo "used"
}

unused() {
    echo "unused"
}
EOF
cat > "$MINPROJ/tests/test.sh" << 'EOF'
#!/usr/bin/env bash
set -uo pipefail
. ./bin/app.sh
used
EOF
chmod +x "$MINPROJ/tests/test.sh"

run_cov -p "$MINPROJ" --min-coverage 100
assert_eq "project minimum coverage failure exits 1" 1 "$RC"
assert_contains "project minimum coverage error" "below minimum" "$OUT"

section "Command mode exit codes"

run_cov -- bash -c 'exit 7'
assert_eq "command failure exit code propagates" 7 "$RC"

run_cov --min-coverage 100 -- bash "$PARTIAL" a
assert_eq "minimum coverage failure exits 1" 1 "$RC"
assert_contains "minimum coverage error mentions threshold" "below minimum 100%" "$OUT"

REPORT="$TESTDIR/report.txt"
run_cov --report "$REPORT" --min-coverage 100 -- bash "$PARTIAL" a
assert_eq "minimum coverage failure with report exits 1" 1 "$RC"
assert_contains "report file written on threshold failure" "Coverage Report" "$(cat "$REPORT")"

section "Include and exclude filters"

FILTERPROJ="$TESTDIR/filterproj"
mkdir -p "$FILTERPROJ/bin" "$FILTERPROJ/tests"
cat > "$FILTERPROJ/bin/a.sh" << 'EOF'
echo "a"
EOF
cat > "$FILTERPROJ/bin/b.sh" << 'EOF'
echo "b"
EOF
cat > "$FILTERPROJ/tests/test.sh" << 'EOF'
#!/usr/bin/env bash
set -uo pipefail
. ./bin/a.sh
. ./bin/b.sh
EOF
chmod +x "$FILTERPROJ/tests/test.sh"

run_cov -p "$FILTERPROJ" --include 'bin/a\.sh'
assert_eq "include filter exits 0" 0 "$RC"
assert_contains "include filter keeps matching file" "bin/a.sh" "$OUT"
assert_not_contains "include filter drops other file" "bin/b.sh" "$OUT"

run_cov -p "$FILTERPROJ" --exclude 'bin/b\.sh'
assert_eq "exclude filter exits 0" 0 "$RC"
assert_contains "exclude filter keeps other file" "bin/a.sh" "$OUT"
assert_not_contains "exclude filter drops matching file" "bin/b.sh" "$OUT"

section "Badge JSON"

BADGE="$TESTDIR/badge.json"
run_cov --badge "$BADGE" -- bash "$FULL"
assert_eq "badge run exits 0" 0 "$RC"
assert_contains "badge has schemaVersion" '"schemaVersion":1' "$(cat "$BADGE")"
assert_contains "badge reports percentage" '"message":"100%"' "$(cat "$BADGE")"

BADGE_FAIL="$TESTDIR/badge-fail.json"
run_cov --badge "$BADGE_FAIL" --min-coverage 100 -- bash "$PARTIAL" a
assert_eq "badge threshold failure exits 1" 1 "$RC"
assert_contains "badge written before threshold failure" '"label":"coverage"' "$(cat "$BADGE_FAIL")"

section "CLI options"

run_cov --help
assert_eq "--help exits 0" 0 "$RC"
assert_contains "--help shows usage" "Usage: bash-coverage" "$OUT"

run_cov -V
assert_eq "-V exits 0" 0 "$RC"
assert_contains "-V shows version" "v0.2.0" "$OUT"

run_cov --include
assert_eq "missing --include argument exits 1" 1 "$RC"

run_cov --badge
assert_eq "missing --badge argument exits 1" 1 "$RC"

run_cov --min-coverage 101 -- bash "$FULL"
assert_eq "invalid minimum exits 1" 1 "$RC"

run_cov
assert_eq "missing command exits 1" 1 "$RC"

run_cov -p "$TESTDIR/does-not-exist"
assert_eq "missing project exits 1" 1 "$RC"

section "Syntax"

if bash -n "$COVERAGE"; then
    ok "bash -n passes"
else
    fail "bash -n fails"
fi

summary
