# Carta de recuerdos Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Una página web que se abre como un sobre de papel cebolla: suelta 5 fotos tipo polaroid y luego una carta que se escribe sola.

**Architecture:** Un solo `index.html` con estilos y script en línea. Arriba del script, un objeto `CARTA` con todo el contenido editable. Una línea de tiempo de GSAP por etapa (abrir → fotos → carta). El cuerpo lleva `data-stage` con la etapa actual para poder verificar con Chrome sin cabeza (headless). `?auto=1` recorre todo solo y acelera los tiempos (`?auto=1` → `gsap.globalTimeline.timeScale(20)`).

**Tech Stack:** HTML/CSS/JS sin build. GSAP 3.12.5 por CDN (`https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js`). Google Fonts: Reenie Beanie, Mrs Saint Delafield.

**Spec:** `docs/superpowers/specs/2026-11-30-carta-recuerdos-design.md`

## Global Constraints

- Un solo archivo de página: `index.html`. Fotos en `fotos/`.
- Sin música, sin varias páginas, sin editor.
- Mobile-first (probar a 390×844) y bien en escritorio (1440×900).
- Fondo oscuro con textura de papel y estrellitas plateadas.
- Sobre de papel cebolla translúcido + sello de color + nombre en Mrs Saint Delafield.
- Carta y frases en Reenie Beanie; nombre y fechas en Mrs Saint Delafield.
- Pista "toca para abrir" bajo el sobre.
- Textura y estrellas hechas con CSS/SVG en línea, sin imágenes externas.

## Review Focus

1. **Toques repetidos durante una animación** → no debe reiniciar ni duplicar la etapa. Test en Task 2.
2. **Más o menos de 5 recuerdos en `CARTA.recuerdos`** → se muestran todos los que haya (1 a 8) sin salirse de la pantalla. Test en Task 3.
3. **Foto que no existe** → la polaroid muestra un papel liso con la frase, sin ícono de imagen rota. Test en Task 3.
4. **Carta larga** → la hoja hace scroll por dentro, no rompe la pantalla. Test en Task 4.
5. **"Reducir movimiento" activado en el teléfono** (`prefers-reduced-motion`) → todo aparece con fundidos cortos, sin vuelos. Test en Task 5.

## Verificación común

`scripts/verificar.sh <ancho> <alto> <query>` corre Chrome headless sobre `index.html?<query>`, guarda `capturas/<ancho>x<alto>-<query>.png` y imprime el `data-stage` final del `<body>` (vía `--dump-dom` + `grep -o 'data-stage="[^"]*"'`). Se crea en Task 1. Cada verificación incluye mirar la captura.

---

### Task 1: Escena base y sobre cerrado

**Files:**
- Create: `index.html`, `scripts/verificar.sh`, `fotos/.gitkeep`, `.gitignore` (ignora `capturas/`)

**Interfaces:**
- Produces: objeto global `CARTA = { para: string, sello: string /*color css*/, recuerdos: Array<{foto: string, fecha: string, frase: string}>, carta: string /*párrafos separados por \n\n*/, firma: string }`; función `setStage(nombre: string)` que pone `document.body.dataset.stage`; elementos `#sobre`, `#solapa`, `#sello`, `#pista`, `#mesa`, `#hoja`.
- Contenido de ejemplo: `para: "Para ti"`, 5 recuerdos con fotos `fotos/1.jpg`…`fotos/5.jpg` (aún sin archivos), fechas y frases de ejemplo, carta de 3 párrafos.

- [ ] **Step 1:** Escribir `scripts/verificar.sh` y correrlo. Expected: falla porque no hay `index.html`.
- [ ] **Step 2:** Construir `index.html`: fondo oscuro con textura de papel (ruido SVG `feTurbulence` en línea) y 12 estrellas plateadas SVG en posiciones fijas con brillo suave; sobre centrado de papel cebolla (blanco translúcido con borde y sombra), solapa cerrada, sello circular con `CARTA.sello`, `CARTA.para` en Mrs Saint Delafield, pista "toca para abrir" que late suave. Al cargar: `setStage("cerrado")`.
- [ ] **Step 3:** `scripts/verificar.sh 390 844 ""` → imprime `data-stage="cerrado"`; la captura muestra el sobre centrado, el nombre y las estrellas. Repetir a 1440×900.
- [ ] **Step 4:** Commit `feat: escena base con sobre cerrado`.

### Task 2: Abrir el sobre

**Files:** Modify: `index.html`

**Interfaces:**
- Consumes: `setStage`, `#sobre`, `#solapa`, `#sello`, `#pista`.
- Produces: `abrirSobre(): Promise<void>` → etapas `"abriendo"` → `"abierto"`. Al terminar llama `soltarFotos()` (Task 3; mientras no exista, se omite).

- [ ] **Step 1:** Agregar `?auto=1` (llama `abrirSobre()` al cargar y acelera tiempos). Correr `verificar.sh 390 844 auto=1` → Expected: sigue en `cerrado` (falla).
- [ ] **Step 2:** Implementar `abrirSobre()`: la pista se desvanece, el sello se despega (sube, rota, cae fuera), la solapa gira en 3D hacia atrás (`rotateX`), el sobre baja un poco para dejar espacio. Guardia: si la etapa no es `cerrado`, no hace nada.
- [ ] **Step 3:** Test de toques repetidos: con `?auto=1&toques=3` se llama `abrirSobre()` 3 veces seguidas; la consola registra `abrirSobre:inicio` una sola vez. Verificar con `--enable-logging=stderr --v=0` y `grep -c "abrirSobre:inicio"` → `1`.
- [ ] **Step 4:** `verificar.sh 390 844 auto=1` → `data-stage="abierto"`; la captura muestra el sobre abierto, sin sello.
- [ ] **Step 5:** Commit `feat: abrir el sobre`.

### Task 3: Las fotos salen y quedan sobre la mesa

**Files:** Modify: `index.html`

**Interfaces:**
- Consumes: `CARTA.recuerdos`, `#mesa`, `setStage`.
- Produces: `soltarFotos(): Promise<void>` → etapa `"fotos"`; `posicionFoto(i: number, total: number, ancho: number, alto: number): {x, y, rot}` determinista (misma salida para la misma entrada, sin `Math.random`); botón `#seguir` ("leer la carta") que llama `mostrarCarta()` (Task 4). En `?auto=1` se llama solo.

- [ ] **Step 1:** Test: `?auto=1&n=8` y `?auto=1&n=1` recortan/repiten los recuerdos de ejemplo a `n`. Correr `verificar.sh 390 844 "auto=1&n=8"` → Expected: no llega a `fotos` (falla).
- [ ] **Step 2:** Implementar las polaroids: marco blanco crema con sombra, foto, fecha en Mrs Saint Delafield y frase en Reenie Beanie. Salen del sobre una por una (desde detrás de la solapa hacia arriba y luego a su lugar) con `posicionFoto`: regadas sin taparse por completo, rotación entre −8° y 8°, siempre dentro de la pantalla.
- [ ] **Step 3:** Foto rota: `onerror` cambia la imagen por un papel liso color crema. Test: los recuerdos de ejemplo apuntan a `fotos/1.jpg`…, que no existen → la captura no muestra íconos rotos.
- [ ] **Step 4:** Tocar una foto la trae al centro, grande y derecha, con el fondo oscurecido; tocar de nuevo (o fuera) la regresa a su lugar. Solo una abierta a la vez.
- [ ] **Step 5:** `verificar.sh 390 844 "auto=1&n=8"`, `"auto=1&n=1"` y `"auto=1"` en 390×844 y 1440×900 → `data-stage="fotos"`; ninguna polaroid se sale de la pantalla en las capturas.
- [ ] **Step 6:** Commit `feat: fotos sobre la mesa`.

### Task 4: La carta se escribe sola

**Files:** Modify: `index.html`

**Interfaces:**
- Consumes: `CARTA.carta`, `CARTA.firma`, `#hoja`, `setStage`.
- Produces: `mostrarCarta(): Promise<void>` → etapas `"carta"` → `"carta-lista"`.

- [ ] **Step 1:** En `?auto=1` encadenar `mostrarCarta()` después de las fotos. `verificar.sh 390 844 auto=1` → Expected: queda en `fotos` (falla).
- [ ] **Step 2:** Implementar: las fotos se hacen a un lado y se oscurecen; la hoja (papel crema con líneas suaves, como en la hoja de tipografías) sale del sobre y se despliega. Esperar `document.fonts.ready`; el texto aparece palabra por palabra en Reenie Beanie (≈90 ms por palabra a velocidad normal), con pausa al final de cada párrafo; al final la firma.
- [ ] **Step 3:** Carta larga: `?auto=1&larga=1` repite la carta 4 veces. La hoja hace scroll por dentro y sigue la última palabra. Captura sin desbordes.
- [ ] **Step 4:** `verificar.sh 390 844 auto=1` y `1440 900 auto=1` → `data-stage="carta-lista"`.
- [ ] **Step 5:** Commit `feat: carta que se escribe sola`.

### Task 5: Reducir movimiento y pulido final

**Files:** Modify: `index.html`; Create: `README.md` (cómo cambiar el contenido y las fotos, en lenguaje simple)

- [ ] **Step 1:** Con `prefers-reduced-motion: reduce` (o `?quieto=1` para probar), cada etapa usa fundidos de ≤300 ms sin vuelos ni giros, y la carta aparece párrafo por párrafo. `verificar.sh 390 844 "auto=1&quieto=1"` → `data-stage="carta-lista"`.
- [ ] **Step 2:** Revisar todas las capturas de 390×844 y 1440×900 de cada etapa.
- [ ] **Step 3:** Escribir `README.md`: dónde están los textos (`CARTA`), dónde poner las fotos (`fotos/1.jpg`…), cómo abrirla.
- [ ] **Step 4:** Commit `feat: reducir movimiento y guía de uso`.
