#!/bin/bash
# Corre todos los chequeos. Sale con error si alguno falla.
cd "$(dirname "$0")/.."
F=0
ok(){ local got; got=$(scripts/verificar.sh "$1" "$2" "$3" 2>&1); if [ "$got" = "data-stage=\"$4\"" ]; then echo "PASS $1x$2 [$3] → $4"; else echo "FAIL $1x$2 [$3] esperaba $4, salió: $got"; F=1; fi; }
ok 390 844 "" cerrado
ok 1440 900 "" cerrado
cuenta(){ grep -c "$1" capturas/consola.log; }
# Task 2: abrir el sobre
ok 390 844 "auto=1&hasta=abierto" abierto
ok 1440 900 "auto=1&hasta=abierto" abierto
ok 390 844 "auto=1&hasta=abierto&toques=3" abierto
c=$(cuenta 'abrirSobre:inicio'); if [ "$c" = 1 ]; then echo "PASS toques repetidos → 1 apertura"; else echo "FAIL toques repetidos → $c aperturas"; F=1; fi
exit $F
