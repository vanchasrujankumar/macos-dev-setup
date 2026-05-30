#!/bin/bash
# Test runner script used inside Docker e2e tests
# This is installed as /usr/local/bin/test-runner in the Docker image

pass=0
fail=0

check() {
    if command -v "$1" &>/dev/null; then
        echo "  ✓ $1: $($1 --version 2>&1 | head -1)"
        ((pass++))
    else
        echo "  ✗ $1: not found"
        ((fail++))
    fi
}

# Run checks passed as arguments
for cmd in "$@"; do
    check "$cmd"
done

echo ""
echo "Passed: $pass | Failed: $fail | Total: $((pass+fail))"
[ "$fail" -eq 0 ] || exit 1
