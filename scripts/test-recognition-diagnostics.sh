#!/bin/bash
set -euo pipefail
repo_root="$(cd "$(dirname "$0")/.." && pwd)"
test_build="$(mktemp -d "${TMPDIR:-/tmp}/jitouch-recognition-diag.XXXXXX")"
trap 'rm -rf "$test_build"' EXIT
cc -std=c11 -Wall -Wextra -Werror -I "$repo_root/jitouch/Jitouch" \
    "$repo_root/tests/JTRecognitionDiagnosticsTests.c" -o "$test_build/diagnostics"
"$test_build/diagnostics"
