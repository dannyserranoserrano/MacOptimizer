#!/usr/bin/env bash
# Activa/desactiva extensiones y muestra nombres comerciales
set -uo pipefail
if [ -f "$HOME/MacOptimizer/.env" ]; then set -a; . "$HOME/MacOptimizer/.env"; set +a; fi
ACTION="${1:-list}"
BROWSER="${2:-chrome}"
EXTID="${3:-}"

case "$BROWSER" in
  chrome) D="$HOME/Library/Application Support/Google/Chrome/Default/Extensions" ;;
  brave)  D="$HOME/Library/Application Support/BraveSoftware/Brave-Browser/Default/Extensions" ;;
  *) echo "Navegador no soportado"; exit 1 ;;
esac

friendly() {
  python3 - "$1" "$2" <<'PY'
import sys,os,json,glob
d,i=sys.argv[1],sys.argv[2]
manifest=None
for m in glob.glob(os.path.join(d,i,'*','manifest.json'))[:1]: manifest=m
name=None
if manifest:
    try: name=json.load(open(manifest)).get('name')
    except: pass
if name and name.startswith('__MSG_'):
    key=name[6:-2]
    for msg in glob.glob(os.path.join(d,i,'*','_locales','*','messages.json'))[:1]:
        try: name=json.load(open(msg)).get(key,{}).get('message',key)
        except: pass
print(name or i)
PY
}

if [ "$ACTION" = "list" ]; then
  for e in "$D"/*; do
    [ -d "$e" ] || continue
    id=$(basename "$e" .disabled)
    case "$(basename "$e")" in *.disabled) s="DESACTIVADA";; *) s="ACTIVA";; esac
    echo "$s|$(friendly "$D" "$id")|$id"
  done
  exit 0
fi

[ -z "$EXTID" ] && { echo "Falta ID"; exit 1; }
EXTID=$(echo "$EXTID" | tr -d '[:space:]')
if [ "$ACTION" = "disable" ] && [ -d "$D/$EXTID" ]; then mv "$D/$EXTID" "$D/$EXTID.disabled" && echo "Desactivada"; 
elif [ "$ACTION" = "enable" ] && [ -d "$D/$EXTID.disabled" ]; then mv "$D/$EXTID.disabled" "$D/$EXTID" && echo "Activada";
else echo "No encontrada"; fi