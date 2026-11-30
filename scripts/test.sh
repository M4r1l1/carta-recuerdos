#!/bin/bash
# Corre todos los chequeos. Sale con error si alguno falla.
cd "$(dirname "$0")/.."
F=0
ok(){ local got; got=$(scripts/verificar.sh "$1" "$2" "$3" 2>&1); if [ "$got" = "data-stage=\"$4\"" ]; then echo "PASS $1x$2 [$3] → $4"; else echo "FAIL $1x$2 [$3] esperaba $4, salió: $got"; F=1; fi; }
ok 390 844 "" cerrado
ok 1440 900 "" cerrado
exit $F
