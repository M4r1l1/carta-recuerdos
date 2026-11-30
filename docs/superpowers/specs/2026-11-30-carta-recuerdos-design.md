# Carta de recuerdos — diseño

Aprobado por Lina el 2026-11-30.

## Intención
Una carta personal que se siente como recibir un sobre de recuerdos hecho a mano, a la antigua, con acabado premium. Unos 5 recuerdos (fotos) y una carta personal.

Referencias (Pinterest):
- 26740191533200884 — sobre de papel que se abre y deja asomar fotos; fondo oscuro con textura y estrellitas plateadas.
- 817403401156571912 — papel translúcido, sello de color, cursiva elegante: lo premium.
- 612841461785541695 — sobres de papel cebolla con fotos que se ven a través y etiqueta a mano: lo hecho a mano.

## Cómo sabemos que funcionó
Se le muestra a alguien sin explicación. Si abre el sobre solo, recorre las fotos y lee la carta hasta el final, funciona. Falla si se siente como una página web y no como un regalo.

## Cambios del 2026-11-30 (ronda 2, Lina)
- Sin estrellas.
- Fondo del mismo color y textura de la carta (crema).
- La carta aparece completa (no palabra por palabra).
- La carta se puede cerrar (✕, tocar fuera o Esc): vuelve al sobre y regresa a las fotos.

## Recorrido (versión original)
1. Fondo oscuro con textura de papel y estrellitas plateadas (confirmado por Lina). Sobre de papel cebolla translúcido con sello de color y el nombre del destinatario en cursiva. Pista pequeña: "toca para abrir".
2. Al tocar: el sello se despega y la solapa se abre.
3. Salen 5 fotos tipo polaroid, una por una, y quedan regadas como sobre una mesa. Cada una con fecha y frase corta a mano.
4. Tocar una foto la agranda; soltarla la devuelve a su lugar.
5. Sale la carta y se escribe sola, palabra por palabra.

## Decisiones
- Una sola página HTML autocontenida (HTML/CSS/JS), con una librería de animación por CDN (GSAP) para movimientos suaves.
- Mobile-first, funciona también en escritorio.
- Tipografías (Google Fonts): Reenie Beanie para carta y frases (elegida por Lina); Mrs Saint Delafield para nombre y fechas (propuesta de Claude).
- Contenido (fotos, fechas, frases, carta) en un bloque de datos fácil de editar al inicio del archivo. Placeholders hasta que Lina entregue el material.

## Enfoques considerados
1. **Página única en un archivo** — elegida: se comparte por link, fácil de editar.
2. Proyecto web con build — sobra para 5 recuerdos.
3. Video animado — pierde la interacción de abrir el sobre.

## Fuera de alcance
Música, varias páginas, editor de contenido.

## Queda al constructor
Colores exactos del sobre y del sello, textura del papel (CSS/SVG, sin imágenes externas pesadas), tiempos de animación, posición aleatoria pero estable de las fotos.
