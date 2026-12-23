#!/usr/bin/env bash
# Desinstalador limpio: elimina una app y sus restos en ~/Library
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="$HOME/MacOptimizer"
LOG="$ROOT/logs/uninstall-$(date '+%Y%m%d-%H%M%S').log"

if [ $# -lt 1 ]; then
  echo "Uso: mac-app-uninstaller.sh <NombreApp o ruta .app>"
  echo "Ejemplo: mac-app-uninstaller.sh 'BuhoCleaner' o '/Applications/BuhoCleaner.app'"
  exit 1
fi

target="$1"
# resolve app path
if [ -d "$target" ]; then apppath="$target"; else
  apppath=$(find /Applications ~/Applications -maxdepth 2 -iname "${target}*.app" 2>/dev/null | head -1)
fi
if [ -z "$apppath" ] || [ ! -d "$apppath" ]; then echo "App no encontrada: $target"; exit 1; fi

appname=$(basename "$apppath" .app)
auto="${2:-}"
echo "App: $appname ($apppath)"
if [ "$auto" != "--yes" ]; then
  echo "Se eliminará la app y sus datos en ~/Library. Continuar? (s/n)"
  read -r confirm
  [ "$confirm" != "s" ] && { echo "Cancelado."; exit 0; }
fi

log(){ echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOG"; }

# bundle id
bundleid=$(defaults read "$apppath/Contents/Info.plist" CFBundleIdentifier 2>/dev/null || echo "")
log "Bundle ID: $bundleid"

# remove app
log "Eliminando app: $apppath"
rm -rf "$apppath"

# remove leftovers
for d in "Application Support" "Caches" "Containers" "Preferences" "Logs" "Saved Application State" "WebKit"; do
  p="$HOME/Library/$d"
  # match by app name (case-insensitive) and bundle id
  find "$p" -maxdepth 1 -iname "*${appname}*" -exec rm -rf {} + 2>/dev/null
  if [ -n "$bundleid" ]; then
    find "$p" -maxdepth 1 -iname "*${bundleid}*" -exec rm -rf {} + 2>/dev/null
  fi
done
# Group Containers
find "$HOME/Library/Group Containers" -maxdepth 1 -iname "*${appname}*" -exec rm -rf {} + 2>/dev/null
[ -n "$bundleid" ] && find "$HOME/Library/Group Containers" -maxdepth 1 -iname "*${bundleid}*" -exec rm -rf {} + 2>/dev/null

log "Desinstalación de $appname completada."
# verificación de restos
leftovers=$(find "$HOME/Library" -maxdepth 3 \( -iname "*${appname}*" -o -iname "*${bundleid}*" \) 2>/dev/null | head -20)
if [ -z "$leftovers" ]; then
  log "Verificación: NO quedan restos de $appname en ~/Library."
else
  log "Verificación: restos encontrados:"
  log "$leftovers"
fi
echo "Log: $LOG"