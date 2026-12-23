#!/usr/bin/env bash
# Limpieza automática de cachés regenerables (segura)
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="$HOME/MacOptimizer"
LOG="$ROOT/logs/cache-clean-$(date '+%Y%m%d-%H%M%S').log"
FREED=0

clean() {
  local p="$1"
  if [ -e "$p" ]; then
    local sz; sz=$(du -sk "$p" 2>/dev/null | cut -f1)
    if ! rm -rf "$p" 2>/dev/null; then
      # algunos directorios requieren privilegios; se solicita contraseña de forma controlada
      osascript -e "do shell script \"rm -rf '$p'\" with administrator privileges" >/dev/null 2>&1 || true
    fi
    FREED=$((FREED + sz))
    echo "  Limpiado: $p (${sz} KB)" | tee -a "$LOG"
  fi
}

echo "=== Limpieza de cachés - $(date) ===" | tee -a "$LOG"

# Navegadores
clean "$HOME/Library/Caches/Google/Chrome"
clean "$HOME/Library/Caches/com.google.Chrome"
clean "$HOME/Library/Caches/BraveSoftware"
clean "$HOME/Library/Caches/Firefox"
clean "$HOME/Library/Caches/com.apple.Safari"

# App caches regenerables
clean "$HOME/Library/Application Support/Google/GoogleUpdater/crx_cache"
clean "$HOME/Library/Application Support/Dropbox/DropboxUpdater/crx_cache"
clean "$HOME/Library/Application Support/com.wondershare.Installer"
clean "$HOME/Library/Application Support/com.apple.wallpaper/aerials"
clean "$HOME/Library/Application Support/Code/CachedExtensionVSIXs"

# Dev caches
clean "$HOME/.npm/_npx"
clean "$HOME/.npm/_cacache"
clean "$HOME/.continue/.utils/.chromium-browser-snapshots"
clean "$HOME/.platformio/.cache"
clean "$HOME/.gradle/caches"

# App-specific
clean "$HOME/MoneyPrinterTurbo/storage/cache_videos"
clean "$HOME/MoneyPrinterTurbo/storage/temp"

# System user caches (safe)
clean "$HOME/Library/Caches/com.apple.amsengagementd"

echo "Total liberado: ~$((FREED/1024)) MB" | tee -a "$LOG"
osascript -e 'display notification "Cachés limpiados: ~'"$((FREED/1024))"' MB liberados" with title "MacOptimizer"' 2>/dev/null || true