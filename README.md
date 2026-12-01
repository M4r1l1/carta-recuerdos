# Carta de recuerdos

Una página que se abre como un sobre: se despega el sello, salen las fotos y al final aparece una carta que se escribe sola.

## Cómo abrirla
Doble clic en `index.html`. Necesita internet para cargar las letras y la animación.

## Cómo cambiar el contenido
Abre `index.html` y busca el bloque **CONTENIDO** (está arriba del código). Ahí cambias:

- `para`: el nombre en la etiqueta del sobre.
- `sello`: el color del sello (por ejemplo `"#8e2b2b"` es rojo vino).
- `recuerdos`: una línea por foto (solo el archivo; las polaroids van sin texto). Puedes poner entre 1 y 8.
- `carta`: el texto. Deja una línea en blanco entre párrafos.
- `firma` y `despedida`: cómo se firma la carta.
- `sonido`: el archivo de música de fondo (en `soundtrack/`), qué tan fuerte suena (`volumen`, de 0 a 1) y cuántos segundos tarda en entrar y salir (`fundido`).

## Cómo poner las fotos
Guárdalas en la carpeta `fotos/` con los nombres `1.jpg`, `2.jpg`… (o cambia el nombre en `recuerdos`). Si falta una foto, se ve un papel liso en su lugar.

## Para revisar que todo funciona
`scripts/test.sh` abre la carta en tamaño celular y computador y revisa cada etapa. Las capturas quedan en `capturas/`.
