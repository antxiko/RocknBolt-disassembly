# Secrets and bugs

We have found no codes or hidden texts.

## The wages roll over

They have only **two digits of dollars**. With 120 seconds per floor, a bolt is worth 98.75 on level 78, and on 79, **zero** (`suma_dinero`, 0xB815). With 90 seconds it happens on 56: from 99.50 it drops to 1.25.

The dollar that does not fit ends up in the scoreboard's cents: **one cent free per building**.

*We checked it by running that sum. We have not got that far by playing.*

## The hidden clock

In the game without a clock **there is a clock**. It cannot be seen, and counts below zero. It is only there to know when to change the music.

## An hour without touching anything

If you do not move for **an hour**, the cartridge switches the screen off and goes quiet (`reloj_de_la_hora`, 0x877F). It comes back with F1, F2, F3, STOP or ESC.

## Down the shaft

![down the shaft](imagenes/por_el_hueco_del_ascensor.gif)

With the lift down, the worker **can go into the shaft**. He falls to the roof of it and comes back up with it. Nothing is lost but time.

## How he sinks

When time runs out, the worker disappears into the floor. It is a trick: the MSX does not paint more than four sprites per line, and the game puts **twelve invisible sprites** in front so that the worker gets left out (`pon_tapaderas`, 0x8912).

## The leftovers

- A sound, number 12, that nothing asks for.
- Three loose pieces nothing uses. One is also in Zenji, another Activision game, and it is spare there too.
- Three places in memory that are written and never read.

## The other copies

- **Two disks** going round have the last seven bytes trampled. They are the end of a sound, and with them one of its voices **repeats without stopping** until you take your first step. *We checked it with their bytes, without starting the disks.*
- **"Fast Foot"**, an Italian tape from 1988: the same game, with the Activision sign erased.
