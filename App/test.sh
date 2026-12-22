#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/App/.build"
SDK="$(xcrun --show-sdk-path)"
mkdir -p "$OUT"

swiftc -swift-version 5 \
  -target arm64-apple-macosx13.0 \
  -sdk "$SDK" \
  -framework Carbon \
  "$ROOT/App/Sources/GridModel.swift" \
  "$ROOT/App/Sources/GridPlacement.swift" \
  "$ROOT/App/Sources/KeyboardLayout.swift" \
  "$ROOT/App/Tests/PlacementTests.swift" \
  -o "$OUT/PlacementTests"

"$OUT/PlacementTests"
