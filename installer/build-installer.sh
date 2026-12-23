#!/usr/bin/env bash
# Construye installer/MacOptimizer-<VERSION>.dmg con las apps, scripts, config y LaunchAgents.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="1.0"
DMG="$ROOT/installer/MacOptimizer-$VERSION.dmg"
STAGE=$(mktemp -d /private/var/folders/2h/by2j3l257hb8mvhhksf4k45h0000gn/T/opencode/macopt-installer.XXXXXX 2>/dev/null || mktemp -d)

cleanup() { rm -rf "$STAGE"; }
trap cleanup EXIT

echo "Empaquetando MacOptimizer ${VERSION}…"

# Apps compiladas
for app in MacOptimizerPro.app MacOptimizerDesktop.app; do
  if [ -d "$HOME/Desktop/$app" ]; then
    ditto "$HOME/Desktop/$app" "$STAGE/$app"
  elif [ -d "/Applications/$app" ]; then
    ditto "/Applications/$app" "$STAGE/$app"
  else
    echo "AVISO: no encuentro $app (compílala primero con mac-build-*.sh)"
  fi
done

# Herramientas, docs y configuración
mkdir -p "$STAGE/MacOptimizer"
rsync -a --exclude '.DS_Store' "$ROOT/scripts/" "$STAGE/MacOptimizer/scripts/"
rsync -a --exclude '.DS_Store' --exclude "DOCUMENTOS_UBICACIONES.md" --exclude "INDEX.md" "$ROOT/docs/" "$STAGE/MacOptimizer/docs/"
rsync -a --exclude '.DS_Store' --exclude "moves.manifest" --exclude "widget-disks.txt" "$ROOT/config/" "$STAGE/MacOptimizer/config/"
cp "$ROOT/README.md" "$STAGE/MacOptimizer/README.md"
cp "$ROOT/LICENSE" "$STAGE/MacOptimizer/LICENSE"

# Tareas programadas
mkdir -p "$STAGE/LaunchAgents"
cp "$ROOT/installer/LaunchAgents/"*.plist "$STAGE/LaunchAgents/" 2>/dev/null || true

# Instaladores visibles
cp "$ROOT/installer/Instalar MacOptimizer.command" "$STAGE/"
cp "$ROOT/installer/Desinstalar MacOptimizer.command" "$STAGE/"
chmod +x "$STAGE/"*.command

# Nota de bienvenida
cat > "$STAGE/Léeme.txt" <<'EOF'
MacOptimizer
============

1. Abre "Instalar MacOptimizer.command".
   (Si macOS lo bloquea: clic derecho -> Abrir.)
2. Instala las apps en /Applications y las herramientas en ~/MacOptimizer.
3. Para desinstalar: "Desinstalar MacOptimizer.command".
EOF

hdiutil create -volname "MacOptimizer" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
echo "Instalador creado: $DMG"
ls -lh "$DMG" | awk '{print $5, $9}'
