#!/usr/bin/env bash
# Compila y firma el widget MacOptimizer Desktop desde la fuente permanente.
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi

SRC="$HOME/MacOptimizer/src/MacOptimizerDesktop.swift"
APP="$HOME/Desktop/MacOptimizerDesktop.app"
BIN="$APP/Contents/MacOS/MacOptimizerDesktop"

[ -f "$SRC" ] || { echo "No existe la fuente: $SRC"; exit 1; }
mkdir -p "$APP/Contents/MacOS"

pkill -f MacOptimizerDesktop 2>/dev/null || true
sleep 1

swiftc -O -parse-as-library -target arm64-apple-macosx26.0 "$SRC" \
  -framework SwiftUI -framework AppKit -framework Carbon -framework CoreGraphics -o "$BIN" || exit 1

xattr -cr "$APP" 2>/dev/null || true
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

open "$APP"
echo "MacOptimizer Desktop compilado y abierto."
