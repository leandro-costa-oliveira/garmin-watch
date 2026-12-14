#!/usr/bin/env bash
# SDK 9.3.1 on Linux can return 1 even for a successful test run.
set -eu
status=0
output=$("$@" 2>&1) || status=$?
printf '%s\n' "$output"
if (( status > 1 )); then exit "$status"; fi
summary=$(printf '%s\n' "$output" | tr -d '\r' | sed '/^[[:space:]]*$/d' | tail -n 1)
[[ $summary =~ ^PASSED\ \(passed=[1-9][0-9]*,\ failed=0,\ errors=0\)$ ]]
