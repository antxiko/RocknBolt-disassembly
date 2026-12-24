# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `rocknbolt.rom` (16.384 bytes, sha1 `1edabc3226648b54ae98d524b31f37ca47c8c88b`):

    make comprueba    # el sha256 del volcado
    make              # el listado, el reensamblado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes | 16.384 |
| de ellos, código | 10.344 |
| y datos, con nombre | 6.040 |
| bytes sin identificar | 0 |
| instrucciones | 4.981 |
| instrucciones comentadas | 2.497 (50,1 %) |
| rutinas y etiquetas | 565 |

## Las comprobaciones

**79 pisos** de la partida, del nivel 1 al 24, pintados desde la ROM y comparados con el cartucho ejecutado: 0 bytes distintos.

El ritmo está medido en nuestro emulador, no en un MSX.

## Cómo mueve las vigas

**No son sprites**: son parte del fondo. Como están inclinadas a 45 grados, mover una viga un punto es solo **cambiar una diagonal en cada borde** y volver a pintar los agujeros (`invierte_diagonal`, 0xA508). Lo de en medio no se toca.

## No usa nada del ordenador

El cartucho no llama ni una vez a las rutinas del MSX. Habla directamente con la pantalla, el sonido y el teclado. Y **todo el juego corre dentro de la interrupción**, sesenta veces por segundo.

## Los parientes

Tiene trozos iguales en otros cartuchos de Activision. El que más, Zenji, con 858 bytes: el programa de sonido y la lectura de los mandos. Con Pitfall! son 125.

## La memoria

| Zona | Qué hay |
|---|---|
| 0xE08E | el sueldo |
| 0xE091 | el nivel |
| 0xE098 | qué viga hay en cada casilla |
| 0xE129 | los premios que quedan |
| 0xE139 | si el nivel lleva plano |
| 0xE15C | seis relojes, uno para cada cosa que se mueve |
| 0xE2B7 | la altura del obrero |
