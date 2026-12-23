#!/usr/bin/env bash
# Limpieza de cachés regenerables en Linux, con lista blanca y log.
# Uso: mac-cache-clean.sh [--dry-run]
set -uo pipefail
ROOT="${MACOPT_ROOT:-$HOME/MacOptimizer}"
LOG="$ROOT/logs/cache-clean-$(date '+%Y%m%d-%H%M%S').log"
DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1
mkdir -p "$ROOT/logs"
FREED=0

log() { echo "$*" | tee -a "$LOG"; }
size_kb() { du -sk "$1" 2>/dev/null | awk '{print $1+0}'; }

clean() {
  local p="$1"
  [ -e "$p" ] || return 0
  local sz; sz=$(size_kb "$p")
  if [ "$DRY" -eq 1 ]; then
    log "  [dry-run] limpiaría: $p (${sz} KB)"
  else
    rm -rf "$p" 2>/dev/null || true
    log "  limpiado: $p (${sz} KB)"
  fi
  FREED=$((FREED + sz))
}

log "===== LIMPIEZA DE CACHÉS ($([ "$DRY" -eq 1 ] && echo SIMULACIÓN || echo REAL)) ====="

# Cachés de usuario regenerables
for p in "$HOME"/.cache/thumbnails/* "$HOME"/.cache/pip/* "$HOME"/.cache/yarn/* \
         "$HOME"/.cache/go-build/* "$HOME"/.cache/mozilla/* "$HOME"/.npm/_cacache/*; do
  clean "$p"
done

# Temporales viejos
while IFS= read -r p; do clean "$p"; done < <(find /var/tmp -maxdepth 1 -mtime +7 2>/dev/null)

if [ "$DRY" -eq 0 ]; then
  if sudo -n true 2>/dev/null; then
    sudo apt-get clean 2>/dev/null && log "  apt: caché de paquetes limpiada"
    sudo journalctl --vacuum-time=14d 2>/dev/null | tail -1 | tee -a "$LOG"
  else
    log "  (sin sudo disponible: no se limpian apt/journal; ejecutar a mano si hace falta)"
  fi
fi

log "===== LIBERADO (aprox): $((FREED/1024)) MB ====="
log "Log: $LOG"
