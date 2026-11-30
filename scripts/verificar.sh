#!/bin/bash
# Uso: scripts/verificar.sh <ancho> <alto> "<query>"
# Abre index.html en un marco del tamaño exacto (Chrome headless no baja de 500 px),
# guarda una captura en capturas/ e imprime el data-stage final.
set -e
cd "$(dirname "$0")/.."
W=$1; H=$2; Q=$3; PORT=8765
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -f index.html ] || { echo "ERROR: falta index.html"; exit 1; }
if ! curl -s -o /dev/null "http://localhost:$PORT/scripts/marco.html"; then
  (python3 -I -m http.server $PORT --bind 127.0.0.1 >/dev/null 2>&1 &) ; sleep 0.6
fi
ENC=$(python3 -I -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$Q")
URL="http://localhost:$PORT/scripts/marco.html?w=$W&h=$H&q=$ENC${MARCO:+&$MARCO}"
mkdir -p capturas
NOMBRE="capturas/${W}x${H}-$(echo "${Q:-inicio}${MARCO:+_$MARCO}" | tr '&=' '_-').png"
VW=$(( W < 500 ? 500 : W ))
FLAGS=(--headless --disable-gpu --hide-scrollbars --virtual-time-budget=${TIEMPO:-15000} --window-size=$VW,$((H+90)))
[ -n "$BLOQUEAR" ] && FLAGS+=("--host-resolver-rules=MAP $BLOQUEAR 127.0.0.1:9")
"$CHROME" "${FLAGS[@]}" --screenshot="$NOMBRE" "$URL" >/dev/null 2>&1
"$CHROME" "${FLAGS[@]}" --enable-logging=stderr --v=0 --dump-dom "$URL" 2>capturas/consola.log > capturas/dom.html
grep -o 'data-stage="[^"]*"' capturas/dom.html | head -1
grep -o 'data-info="[^"]*"' capturas/dom.html | head -1 | sed 's/data-info=//; s/"//g'
