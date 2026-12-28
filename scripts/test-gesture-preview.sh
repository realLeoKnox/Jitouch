#!/bin/bash
set -euo pipefail
repo_root="$(cd "$(dirname "$0")/.." && pwd)"
build="$(mktemp -d "${TMPDIR:-/tmp}/jitouch-preview-tests.XXXXXX")"
trap 'rm -rf "$build"' EXIT
sdk="$(xcrun --sdk macosx --show-sdk-path)"
clang="$(xcrun --sdk macosx --find clang)"
"$clang" -arch arm64 -isysroot "$sdk" -mmacosx-version-min=13.0 \
  -fno-objc-arc -I "$repo_root/prefpane" \
  "$repo_root/prefpane/GesturePreviewView.m" "$repo_root/tests/JTGesturePreviewTests.m" \
  -framework Cocoa -o "$build/JTGesturePreviewTests"
"$build/JTGesturePreviewTests"
