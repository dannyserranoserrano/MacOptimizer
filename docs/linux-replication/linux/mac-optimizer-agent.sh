#!/usr/bin/env bash
# Agente MacOptimizer para Linux: status | audit | report | optimize [--dry-run] | perms
set -uo pipefail
ROOT="${MACOPT_ROOT:-$HOME/MacOptimizer}"
SCRIPTS="$ROOT/scripts"
LOGS="$ROOT/logs"; REPORTS="$ROOT/reports"
mkdir -p "$LOGS" "$REPORTS"
STAMP=$(date '+%Y%m%d-%H%M%S')
LOG="$LOGS/agent-$STAMP.log"
log() { echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOG"; }
section() { echo; echo "===== $* ====="; }

status_cmd() {
  section "SISTEMA"
  hostname; uname -a; uptime
  section "DISCOS"
  df -H -x tmpfs -x devtmpfs | head -8
  section "MEMORIA"
  free -h
  section "TOP PROCESOS"
  "$SCRIPTS/mac-heavy.sh" 2>/dev/null | head -6 || ps -eo pid,%mem,comm --sort=-%mem | head -6
  section "SERVICIOS MACOPTIMIZER"
  systemctl --user list-timers 'macoptimizer-*' --no-pager 2>/dev/null || echo "(sin timers)"
}

audit_cmd() {
  section "AUDITORÍA"
  "$SCRIPTS/mac-storage-health.sh" 2>/dev/null | tee -a "$LOG"
  OUT="$REPORTS/audit-$STAMP.txt"
  cp "$LOG" "$OUT" 2>/dev/null && log "Reporte: $OUT"
}

optimize_cmd() {
  local dry=""
  [ "${1:-}" = "--dry-run" ] && dry="--dry-run"
  section "OPTIMIZAR $dry"
  "$SCRIPTS/mac-cache-clean.sh" $dry 2>&1 | tee -a "$LOG"
  if [ -z "$dry" ]; then
    "$SCRIPTS/mac-storage-health.sh" 2>&1 | tail -6 | tee -a "$LOG"
  fi
}

perms_cmd() {
  section "PERMISOS"
  for d in "$ROOT" "$ROOT/scripts" "$ROOT/reports" "$ROOT/logs"; do
    [ -d "$d" ] && { [ -w "$d" ] && echo "OK   escritura: $d" || echo "FAIL sin escritura: $d"; }
  done
}

cmd="${1:-help}"; shift || true
case "$cmd" in
  status) status_cmd ;;
  audit) audit_cmd ;;
  report) cat "$(ls -t "$REPORTS"/audit-* 2>/dev/null | head -1)" 2>/dev/null || echo "Sin reportes" ;;
  optimize) optimize_cmd "${1:-}" ;;
  perms) perms_cmd ;;
  health) "$SCRIPTS/mac-storage-health.sh" ;;
  monthly) "$SCRIPTS/mac-clean-all.sh" ;;
  *) echo "Uso: $0 {status|audit|report|optimize [--dry-run]|perms|health|monthly}" ;;
esac
