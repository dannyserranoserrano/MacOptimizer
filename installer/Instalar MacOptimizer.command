#!/bin/bash
# Instalador de MacOptimizer: apps + herramientas + tareas programadas.
set -uo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/MacOptimizer"

echo "===== MacOptimizer: instalación ====="
echo "Origen: $SRC"
echo "Destino herramientas: $DEST"
echo

# 1. Aplicaciones
mkdir -p /Applications
for app in "MacOptimizerPro.app" "MacOptimizerDesktop.app"; do
  if [ -d "$SRC/$app" ]; then
    rm -rf "/Applications/$app"
    ditto "$SRC/$app" "/Applications/$app"
    echo "Instalada: /Applications/$app"
  fi
done

# Retirar apps antiguas si aún existen
for old in "MacOptimizer.app" "MacOptimizerBar.app"; do
  if [ -d "/Applications/$old" ]; then
    mv "/Applications/$old" "$HOME/.Trash/" 2>/dev/null && echo "Retirada (a la Papelera): $old"
  fi
done

# 2. Herramientas
mkdir -p "$DEST"/{scripts,docs,config,logs,reports,backups,archive}
rsync -a "$SRC/MacOptimizer/scripts/" "$DEST/scripts/"
rsync -a "$SRC/MacOptimizer/docs/" "$DEST/docs/"
[ -f "$SRC/MacOptimizer/README.md" ] && cp "$SRC/MacOptimizer/README.md" "$DEST/README.md"
for f in "$SRC/MacOptimizer/config/"*; do
  [ -e "$f" ] || continue
  base=$(basename "$f")
  [ -e "$DEST/config/$base" ] || cp "$f" "$DEST/config/$base"
done
chmod +x "$DEST/scripts/"*.sh 2>/dev/null
echo "Herramientas instaladas en: $DEST"

# 3. Tareas programadas (LaunchAgents)
mkdir -p "$HOME/Library/LaunchAgents"
for pl in "$SRC/LaunchAgents/"*.plist; do
  [ -e "$pl" ] || continue
  n=$(basename "$pl")
  sed "s|__HOME__|$HOME|g" "$pl" > "$HOME/Library/LaunchAgents/$n"
  launchctl unload "$HOME/Library/LaunchAgents/$n" 2>/dev/null
  launchctl load "$HOME/Library/LaunchAgents/$n" 2>/dev/null
  echo "Tarea programada: $n"
done

echo
echo "===== Instalación completada ====="
echo "Abriendo MacOptimizer Pro…"
open "/Applications/MacOptimizerPro.app" 2>/dev/null
open "/Applications/MacOptimizerDesktop.app" 2>/dev/null
echo "Si macOS bloquea las apps: clic derecho → Abrir."
