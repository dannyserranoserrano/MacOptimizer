#!/usr/bin/env bash
# Compila y firma MacOptimizer Pro desde la fuente permanente.
# Usa minos 26.0 para que LaunchServices no rechace la app en macOS 27.
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi

SRC="$HOME/MacOptimizer/src/MacOptimizerPro.swift"
APP="$HOME/Desktop/MacOptimizerPro.app"
BIN="$APP/Contents/MacOS/MacOptimizerPro"

[ -f "$SRC" ] || { echo "No existe la fuente: $SRC"; exit 1; }
mkdir -p "$APP/Contents/MacOS"

pkill -f MacOptimizerPro 2>/dev/null || true
sleep 1

swiftc -O -parse-as-library -target arm64-apple-macosx26.0 "$SRC" \
  -framework SwiftUI -framework AppKit -o "$BIN" || exit 1

xattr -cr "$APP" 2>/dev/null || true
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

open "$APP"
echo "MacOptimizer Pro compilado y abierto."
