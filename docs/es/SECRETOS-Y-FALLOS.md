# Secretos y fallos

No hemos encontrado claves ni textos escondidos.

## El sueldo da la vuelta

Solo tiene **dos cifras de dólares**. Con 120 segundos por piso, un tornillo vale 98,75 en el nivel 78, y en el 79, **cero** (`suma_dinero`, 0xB815). Con 90 segundos pasa en el 56: de 99,50 baja a 1,25.

El dólar que no cabe va a parar a los centavos del marcador: **un centavo de regalo por edificio**.

*Lo hemos comprobado ejecutando esa cuenta. Jugando no hemos llegado tan lejos.*

## El reloj escondido

En el juego sin reloj **hay un reloj**. No se ve, y cuenta por debajo de cero. Solo sirve para saber cuándo cambiar de música.

## Una hora sin tocar nada

Si no te mueves en **una hora**, el cartucho apaga la pantalla y se calla (`reloj_de_la_hora`, 0x877F). Vuelve con F1, F2, F3, STOP o ESC.

## Por el hueco

![por el hueco](../imagenes/por_el_hueco_del_ascensor.gif)

Con el ascensor abajo, el obrero **se puede meter por el hueco**. Cae hasta el techo y vuelve a subir con él. No se pierde nada más que tiempo.

## Cómo se hunde

Cuando se acaba el tiempo, el obrero desaparece en el suelo. Es un truco: el MSX no pinta más de cuatro sprites por línea, y el juego pone delante **doce sprites invisibles** para que al obrero no le toque (`pon_tapaderas`, 0x8912).

## Los restos

- Un sonido, el 12, que nadie pide.
- Tres trozos sueltos que nadie usa. Uno está también en Zenji, otro juego de Activision, y allí también sobra.
- Tres casillas de la memoria que se escriben y no se leen nunca.

## Las otras copias

- **Dos disquetes** que circulan tienen los siete últimos bytes pisados. Son el final de un sonido, y con ellos una de sus voces **se repite sin parar** hasta que das el primer paso. *Lo hemos comprobado con sus bytes, sin arrancar los disquetes.*
- **«Fast Foot»**, cinta italiana de 1988: el mismo juego, con el letrero de Activision borrado.
