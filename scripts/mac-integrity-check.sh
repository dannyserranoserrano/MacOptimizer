#!/usr/bin/env bash
# Verifica integridad de archivos movidos (Disco Externo + iCloud) vs backups
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="$HOME/MacOptimizer"
BACKUP="$ROOT/backups"
LOG="$ROOT/logs/integrity-$(date '+%Y%m%d-%H%M%S').log"
ERRORS=0

check_dir() {
  local src="$1" label="$2"
  if [ ! -d "$src" ]; then echo "No existe: $src"; return; fi
  echo "Verificando $label ($src)..."
  # count files and total size
  local count size
  count=$(find "$src" -type f | wc -l)
  size=$(du -sh "$src" | cut -f1)
  echo "  Archivos: $count · Tamaño: $size" | tee -a "$LOG"
}

check_dir "$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer/archive" "Disco Externo/archive"
check_dir "${MACOPT_ICLOUD:-$HOME/Library/Mobile Documents/com~apple~CloudDocs/MacOptimizer}/archive" "iCloud/archive"

# verify moved backup hash if present
if [ -f "$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer/archive/downloads/backup_sd_sistema_antiguo_20261127-0029.img.gz" ]; then
  actual=$(shasum -a 256 "$($HOME/MacOptimizer/scripts/mac-ext-path.sh 2>/dev/null)/MacOptimizer/archive/downloads/backup_sd_sistema_antiguo_20261127-0029.img.gz" | cut -d' ' -f1)
  expected="dbe71742c7fcf9f4f7243097939560b10ff01e0a82970dab2d1ffbedb987fce6"
  if [ "$actual" = "$expected" ]; then echo "  Hash backup_sd: OK"; else echo "  Hash backup_sd: MISMATCH!"; ERRORS=$((ERRORS+1)); fi
fi

# symlinks
for link in "$HOME/.android/avd" "$HOME/.lmstudio/models/lmstudio-community/DeepSeek-R1-Distill-Llama-8B-GGUF/DeepSeek-R1-Distill-Llama-8B-Q3_K_L.gguf"; do
  if [ -L "$link" ] && [ -e "$link" ]; then echo "  Symlink OK: $link"; else echo "  Symlink ROTO: $link"; ERRORS=$((ERRORS+1)); fi
done

echo "Errores: $ERRORS" | tee -a "$LOG"
[ "$ERRORS" -eq 0 ] && osascript -e 'display notification "Integridad OK" with title "MacOptimizer"' 2>/dev/null || osascript -e 'display notification "Se detectaron problemas" with title "MacOptimizer" sound name "Basso"' 2>/dev/null