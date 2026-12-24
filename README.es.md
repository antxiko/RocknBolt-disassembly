# Rock n' Bolt - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Rock n' Bolt** (Activision / Pony Canyon, 1985) para MSX, un cartucho de 16 KB.

- **100 %** del binario explicado: 10.344 bytes de código y 6.040 de datos con nombre; ni un byte sin asignar.
- **50,1 %** de las instrucciones comentadas, 565 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las 20 plantas con que se hacen todos los edificios: [LOS EDIFICIOS](docs/es/LOS-EDIFICIOS.md). Cómo se atornilla, se cobra y se gana una vida: [EL JUEGO](docs/es/EL-JUEGO.md).
- El sueldo que da la vuelta, el reloj escondido y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/RocknBolt-disassembly/es/>
(en inglés: <https://antxiko.github.io/RocknBolt-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `rocknbolt.rom` (sha1 `1edabc32...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
