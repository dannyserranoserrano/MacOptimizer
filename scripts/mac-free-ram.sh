#!/usr/bin/env bash
# Liberar memoria SIN privilegios de administrador.
# macOS gestiona la RAM automáticamente; purge requiere root y es poco efectivo.
# Limpiamos cachés de usuario y snapshots locales, que sí liberan memoria file-backed.
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ROOT="$HOME/MacOptimizer"

echo "Liberando memoria (modo usuario)..."
# cachés de usuario (no requieren sudo)
"$ROOT/scripts/mac-cache-clean.sh" 2>&1 | tail -3
# purga de snapshots locales Time Machine (no requiere sudo para el usuario)
tmutil thinlocalsnapshots / 999999999999 4 2>&1 | head -3
# si sudo sin contraseña está disponible, purga real (silenciosa)
if sudo -n true 2>/dev/null; then
  sudo -n purge 2>/dev/null && echo "Purga de sistema completada (sin contraseña)."
else
  echo "Purga de sistema omitida (requeriría contraseña). La limpieza de usuario ya está hecha."
fi
echo "Memoria disponible:"
python3 - <<'PY'
import subprocess,re
out=subprocess.check_output(['vm_stat'],text=True)
d={}
for k,v in re.findall(r'Pages ([^:]+):\s+(\d+)\.',out): d[k.replace(' ','_')]=int(v)
ps=16384/1e9
print(f"  Disponible: {(d.get('free',0)+d.get('inactive',0)+d.get('speculative',0)+d.get('purgeable',0))*ps:.1f} GB")
print(f"  Usada: {(d.get('active',0)+d.get('wired_down',0)+d.get('occupied_by_compressor',0))*ps:.1f} GB")
PY