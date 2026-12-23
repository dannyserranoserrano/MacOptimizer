#!/usr/bin/env bash
# MacOptimizer Agent
# Uso: mac-optimizer-agent.sh <comando> [opciones]
# Comandos: status | audit | report | optimize [--dry-run] | help
set -euo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi

ROOT="${MACOPT_ROOT:-$HOME/MacOptimizer}"
LOGS="$ROOT/logs"
REPORTS="$ROOT/reports"
DOCS="$ROOT/docs"
CONFIG="$ROOT/config"
BACKUPS="$ROOT/backups"
ARCHIVE="$ROOT/archive"

mkdir -p "$LOGS" "$REPORTS" "$DOCS" "$CONFIG" "$BACKUPS" "$ARCHIVE"

NOW="$(date '+%Y-%m-%d %H:%M:%S')"
STAMP="$(date '+%Y%m%d-%H%M%S')"
LOGFILE="$LOGS/agent-$STAMP.log"

log() { echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOGFILE"; }
section() { echo; echo "===== $* ====="; }

# ---------- helpers ----------
bytes_to_human() { # input bytes
  awk -v b="$1" 'BEGIN {
    split("B KB MB GB TB",u); i=1; while(b>=1000 && i<5){b/=1000;i++}
    printf "%.2f %s", b, u[i]
  }'
}

check_perms() {
  local ok=1
  for d in "$ROOT" "$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer" "${MACOPT_ICLOUD:-$HOME/Library/Mobile Documents/com~apple~CloudDocs/MacOptimizer}"; do
    if [ -d "$d" ]; then
      if [ -w "$d" ]; then echo "OK   escritura: $d"; else echo "FAIL sin escritura: $d"; ok=0; fi
    else
      echo "WARN no existe: $d"; ok=0
    fi
  done
  # Disco Externo mount
  if [ -d "$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)" ]; then echo "OK   Disco Externo montado"; else echo "FAIL Disco Externo no montado"; ok=0; fi
  return $ok
}

mem_summary() {
  section "MEMORIA"
  vm_stat | awk '/Pages free|Pages active|Pages inactive|Pages wired|Pages purgeable|Pages stored in compressor|Pages occupied by compressor/ {print}'
  echo
  sysctl vm.swapusage 2>/dev/null || true
  echo
  echo "-- Top 8 procesos por RSS --"
  ps aux -m | awk 'NR>1{print $4, $11}' | head -8
  echo
  echo "-- Presion de memoria --"
  memory_pressure 2>/dev/null | grep -iE "free|purgeable|compressor|swap" | head || true
}

disk_summary() {
  section "DISCOS"
  df -H | awk 'NR==1 || /disk3s5|disk5s1|disk6s1/' 
  echo
  echo "Interno (Data):"; df -H /System/Volumes/Data | tail -1
  echo "Disco Externo:"; df -H "$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)" 2>/dev/null | tail -1 || echo "no montado"
}

status_cmd() {
  log "STATUS solicitado"
  disk_summary
  mem_summary
  section "ESPACIO POR CARPETA (home, top 15)"
  du -sh "$HOME"/* 2>/dev/null | sort -hr | head -15
  echo
  section "AGENTES DE TERCEROS (launchd)"
  ls ~/Library/LaunchAgents/ 2>/dev/null | grep -v com.apple || true
  echo
  check_perms
}

audit_cmd() {
  log "AUDIT solicitado"
  local out="$REPORTS/audit-$STAMP.md"
  {
    echo "# Auditoría del sistema — $NOW"
    echo
    echo "## Discos"
    echo '```'
    df -H
    echo '```'
    echo
    echo "## Memoria"
    echo '```'
    vm_stat
    echo '---'
    sysctl vm.swapusage 2>/dev/null || true
    echo '```'
    echo
    echo "## Top procesos por memoria"
    echo '```'
    ps aux -m | head -12
    echo '```'
    echo
    echo "## Top 20 carpetas de \$HOME"
    echo '```'
    du -sh "$HOME"/* 2>/dev/null | sort -hr | head -20
    echo '```'
    echo
    echo "## Top 20 carpetas de Library"
    echo '```'
    du -sh "$HOME/Library"/* 2>/dev/null | sort -hr | head -20
    echo '```'
    echo
    echo "## Archivos > 200 MiB (excl. Library caches pesados listados)"
    echo '```'
    find "$HOME" -type f -size +200M 2>/dev/null | head -40
    echo '```'
    echo
    echo "## Cachés limpias candidatas"
    echo '```'
    for p in "$HOME/Library/Caches" "$HOME/.npm/_npx" "$HOME/.continue/.utils" "$HOME/Library/Application Support/Google/GoogleUpdater/crx_cache" "$HOME/Library/Application Support/com.wondershare.Installer" "$HOME/Library/Application Support/com.apple.wallpaper/aerials"; do
      if [ -e "$p" ]; then printf "%s\t" "$(du -sh "$p" 2>/dev/null | cut -f1)"; echo "$p"; fi
    done
    echo '```'
    echo
    echo "## Permisos"
    echo '```'
    check_perms
    echo '```'
  } > "$out"
  log "Reporte guardado en $out"
  echo "Reporte: $out"
}

report_cmd() { audit_cmd; }

# ---------- optimize ----------
dry_run=0
if [ "${1:-}" = "optimize" ] && [ "${2:-}" = "--dry-run" ]; then dry_run=1; fi

move_one() {
  local src="$1" dst="$2"
  if [ ! -e "$src" ]; then log "SKIP (no existe): $src"; return 0; fi
  local parent; parent="$(dirname "$dst")"
  mkdir -p "$parent"
  if [ "$dry_run" -eq 1 ]; then
    log "DRY-RUN MOVE: '$src' -> '$dst'"
    return 0
  fi
  log "MOVE: '$src' -> '$dst'"
  # backup metadata
  echo "$src|$dst|$(date -Iseconds)" >> "$BACKUPS/moves-$STAMP.txt"
  # copy
  if [ -d "$src" ]; then
    rsync -a --progress "$src/" "$dst/" 2>&1 | tee -a "$LOGFILE" || true
  else
    rsync -a --progress "$src" "$dst" 2>&1 | tee -a "$LOGFILE" || true
  fi
  # verify by content (macOS-compatible)
  local diff_out=""
  if [ -d "$src" ]; then
    diff_out="$(rsync -rc --dry-run --itemize-changes --no-perms --no-times --no-owner --no-group "$src/" "$dst/" 2>&1)"
  else
    if cmp -s "$src" "$dst"; then diff_out=""; else diff_out="DIFFERS"; fi
  fi
  if [ -z "$diff_out" ]; then
    log "VERIFICADO (contenido idéntico). Borrando original."
    rm -rf "$src"
    log "OK movido y original eliminado."
  else
    log "ERROR verificación: diferencias detectadas. NO se borra original. $diff_out"
    return 1
  fi
}

clean_cache() {
  local p="$1"
  # safety: only allow under home caches / known cache dirs
  case "$p" in
    "$HOME/Library/Caches"*|"$HOME/.npm"*|"$HOME/.continue"*|"$HOME/.platformio/.cache"*|"$HOME/Library/Application Support/Google/GoogleUpdater/crx_cache"*|"$HOME/Library/Application Support/Dropbox/DropboxUpdater/crx_cache"*|"$HOME/Library/Application Support/com.wondershare.Installer"*|"$HOME/Library/Application Support/com.apple.wallpaper/aerials"*|"$HOME/Library/Application Support/Code/CachedExtensionVSIXs"*|"$HOME/MoneyPrinterTurbo/storage/cache_videos"*) ;;
    *) log "RECHAZADO (ruta no permitida para limpieza): $p"; return 1 ;;
  esac
  if [ ! -e "$p" ]; then log "SKIP (no existe): $p"; return 0; fi
  if [ "$dry_run" -eq 1 ]; then
    log "DRY-RUN CLEAN: $p ($(du -sh "$p" 2>/dev/null | cut -f1))"
    return 0
  fi
  log "CLEAN: $p"
  rm -rf "$p"
  log "OK limpiado."
}

optimize_cmd() {
  local manifest="$CONFIG/moves.manifest"
  if [ ! -f "$manifest" ]; then
    cat > "$manifest" <<'EOF'
# Formato: ACCION|origen|destino
# ACCION: MOVE o CLEAN
# Lineas que empiezan con # se ignoran.
#
# --- Limpieza de cachés regenerables (Fase 2) ---
# CLEAN|$HOME/Library/Caches
# CLEAN|$HOME/.npm/_npx
# CLEAN|$HOME/Library/Application Support/Google/GoogleUpdater/crx_cache
# CLEAN|$HOME/Library/Application Support/com.wondershare.Installer
# CLEAN|$HOME/Library/Application Support/com.apple.wallpaper/aerials
#
# --- Movimientos a Disco Externo (Fase 3) - descomentar para ejecutar ---
# MOVE|$HOME/Downloads/ejemplo-backup.img.gz|$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer/archive/downloads/backup_sd_sistema_antiguo_20261127-0029.img.gz
# MOVE|$HOME/Downloads/ejemplo-imagen.img|$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer/archive/downloads/rpi-trixie.img
# MOVE|$HOME/Downloads/ejemplo-copia.zip|$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer/archive/downloads/ejemplo-copia.zip
# MOVE|~/proyectos-antiguos|$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer/archive/tv-limpieza
EOF
    log "Manifest creado (todo comentado por seguridad): $manifest"
  fi
  log "OPTIMIZE (dry_run=$dry_run) usando $manifest"
  while IFS= read -r line; do
    line="${line%%#*}"; line="$(echo "$line" | xargs)" # strip comments + trim
    [ -z "$line" ] && continue
    IFS='|' read -r action src dst <<< "$line"
    case "$action" in
      MOVE) move_one "$src" "$dst" ;;
      CLEAN) clean_cache "$src" ;;
      *) log "ACCION desconocida: $action";;
    esac
  done < "$manifest"
  log "OPTIMIZE finalizado."
}

# ---------- dispatch ----------
cmd="${1:-help}"
case "$cmd" in
  status)   status_cmd ;;
  audit)    audit_cmd ;;
  report)   report_cmd ;;
  optimize)
    if [ "${2:-}" = "--dry-run" ]; then dry_run=1; fi
    optimize_cmd
    ;;
  perms)    check_perms ;;
  help|*)
    cat <<'EOF'
MacOptimizer Agent
Uso:
  mac-optimizer-agent.sh status              # estado de disco/RAM/procesos
  mac-optimizer-agent.sh audit               # auditoria completa -> reports/
  mac-optimizer-agent.sh report              # alias de audit
  mac-optimizer-agent.sh optimize --dry-run  # simula acciones del manifest
  mac-optimizer-agent.sh optimize            # ejecuta acciones del manifest
  mac-optimizer-agent.sh perms              # verifica permisos

Config: $MACOPT_ROOT/config/moves.manifest (acciones comentadas por defecto)
Logs:   $MACOPT_ROOT/logs/
EOF
    ;;
esac