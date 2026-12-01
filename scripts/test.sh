#!/bin/bash
# Corre todos los chequeos. Sale con error si alguno falla.
cd "$(dirname "$0")/.."
F=0
ok(){ local got; got=$(scripts/verificar.sh "$1" "$2" "$3" 2>&1 | head -1); INFO=$(cat capturas/dom.html | grep -o 'data-info="[^"]*"' | sed 's/data-info=//; s/"//g'); if [ "$got" = "data-stage=\"$4\"" ]; then echo "PASS $1x$2 [$3] → $4"; else echo "FAIL $1x$2 [$3] esperaba $4, salió: $got"; F=1; fi; }
ok 390 844 "" cerrado
ok 1440 900 "" cerrado
cuenta(){ grep -c "$1" capturas/consola.log; }
# Task 2: abrir el sobre
ok 390 844 "auto=1&hasta=abierto" abierto
ok 1440 900 "auto=1&hasta=abierto" abierto
ok 390 844 "auto=1&hasta=abierto&toques=3" abierto
c=$(cuenta 'abrirSobre:inicio'); if [ "$c" = 1 ]; then echo "PASS toques repetidos → 1 apertura"; else echo "FAIL toques repetidos → $c aperturas"; F=1; fi
info(){ case " $INFO " in *" $1 "*) echo "PASS   $1";; *) echo "FAIL   esperaba $1, salió: $INFO"; F=1;; esac; }
# Task 3: fotos sobre la mesa (sin salirse, sin íconos rotos)
for tam in "390 844" "1440 900"; do
  for q in "auto=1&hasta=fotos" "auto=1&hasta=fotos&n=8" "auto=1&hasta=fotos&n=1"; do
    ok $tam "$q" fotos; info fuera=0; info rotas=0
  done
done
ok 390 844 "auto=1&hasta=fotos&tocar=2" fotos; info zoom=2
# Task 4: la carta se escribe sola
for tam in "390 844" "1440 900"; do ok $tam "auto=1" carta-lista; info hoja=dentro; done
ok 390 844 "auto=1&larga=1" carta-lista; info hoja=dentro; info scroll=arriba
# Ronda 2 (Lina): sin estrellas, carta completa de una vez, se puede cerrar
ok 390 844 "" cerrado; info estrellas=0
ok 390 844 "auto=1&cerrar=1" fotos; info hoja=no
c=$(cuenta '"palabra:'); if [ "$c" = 0 ]; then echo "PASS   la carta no se anima palabra por palabra"; else echo "FAIL   $c palabras animadas"; F=1; fi
# Task 5: reducir movimiento
for tam in "390 844" "1440 900"; do
  ok $tam "auto=1&quieto=1" carta-lista; info hoja=dentro; info fuera=0

  c=$(cuenta 'movimiento:reducido'); if [ "$c" -ge 1 ]; then echo "PASS   usa la versión quieta"; else echo "FAIL   no usó la versión quieta"; F=1; fi
done
# Revisión final: girar el teléfono
MARCO="luego=844x390&cuando=cerrado" ok 390 844 "" cerrado; info fuera=0
MARCO="luego=844x390&cuando=fotos" ok 390 844 "auto=1&hasta=fotos" fotos; info fuera=0
# Revisión final: sin acceso al CDN de la animación, la carta igual abre
BLOQUEAR=cdnjs.cloudflare.com ok 390 844 "auto=1&hasta=fotos" fotos; info fuera=0
# Ronda 4 (Lina): scroll hacia abajo devuelve las fotos al sobre; si es poquito, vuelven a la mesa
for tam in "390 844" "1440 900"; do
  ok $tam "auto=1&hasta=fotos&scroll=1" guardadas
  ok $tam "auto=1&hasta=fotos&scroll=0.2" fotos; info fuera=0
done
# Ronda 5 (Lina): la carta va en dos hojas
for tam in "390 844" "1440 900"; do ok $tam "auto=1&hoja=2" carta-lista; info hoja=dentro; done
exit $F
