# El juego

![el nivel 1](../imagenes/nivel_1_entero.gif)

*El nivel 1, entero.*

Un edificio en obras, visto desde arriba. Hay vigas quietas y vigas que van y vienen. **Hay que atornillar todas las que se mueven** y volver al ascensor.

## Atornillar

![atornillar](../imagenes/atornillar.gif)

Las vigas que se mueven tienen agujeros. Ponte encima de uno y pulsa el botón **cuando la viga esté parada en una punta**. Con un tornillo basta; si tiene dos agujeros, el segundo también se cobra.

**No te puedes caer**: donde no hay viga, no avanza.

## Con plano y sin plano

![el plano](../imagenes/nivel_2_acabado.png)

En algunos niveles, el tablero de abajo trae un **plano**, y cada viga tiene que quedar donde dice el dibujo.

![mal atornillada](../imagenes/mal_atornillada.gif)

*Un tornillo **rojo** es que la viga no va ahí. Se quita con el mismo botón. Los buenos son negros.*

## El dinero

No hay puntos: **hay dólares**. Cada tornillo bien puesto paga el sueldo del nivel, que está arriba a la derecha. Si lo quitas, te lo descuentan. Y al acabar, cada segundo que sobre son diez centavos.

![edificio acabado](../imagenes/edificio_acabado.gif)

## El tornillo de premio

![el premio](../imagenes/premio_de_dinero.gif)

A veces, un tornillo queda premiado. **No se nota hasta que te alejas**: entonces parpadea durante unos trece segundos. Vuelve y písalo.

- Los **amarillos** pagan cinco sueldos.
- Cada cuatro amarillos, viene uno **verde: una vida** (`coge_el_premio`, 0xB78D).

![el que da una vida](../imagenes/premio_de_vida.gif)

*Para enseñar este hemos cambiado la memoria, y así no juntar cuatro antes.*

## Los controles

| | |
|---|---|
| Flechas o mando | andar |
| Espacio o botón | poner o quitar el tornillo |
| F1, F2, F3 | elegir en los menús |
| ESC | pausa, con la pantalla apagada |
| STOP | quitar o poner el sonido |
| CTRL y STOP | volver a empezar |

En cuanto tocas un mando, **el teclado deja de valer** para ese jugador.

## Los menús

![los menús](../imagenes/menus_y_llegada.gif)

| | F1 | F2 | F3 |
|---|---|---|---|
| PLAYERS | uno | dos | |
| TIME | sin reloj ni dinero, para practicar | 120 segundos por piso | 90 segundos por piso, y más sueldo |
| LEVEL | empezar en el 1 | en el 9 | en el 17 |

## El tiempo

![se acaba el tiempo](../imagenes/se_acaba_el_tiempo.gif)

*Es lo único que te hace perder. El obrero se hunde en el suelo, vuelve con una vida menos y un minuto más. Lo atornillado no se pierde.*

El reloj **no empieza hasta que te mueves**. Y va un poco lento: sus segundos duran 61 cuadros, no 60.

## Acabar

![fin de la partida](../imagenes/fin_de_la_partida.gif)

*Con dos jugadores, los marcadores se turnan.*

No hay final. Hemos jugado **23 niveles seguidos sin perder una vida**, solo con las teclas: 9.186,70 dólares en unos 50 minutos. [Aquí está entera, 16 veces más rápida](../imagenes/partida_entera_acelerada.gif) (9 MB). Las jugadas las elige un programa nuestro. Cuando un edificio se le resistía, volvía al nivel anterior para que tocara otro.
