# The game

![level 1](imagenes/nivel_1_entero.gif)

*Level 1, in full.*

A building site, seen from above. There are girders that stay still and girders that come and go. **You have to bolt down all the ones that move** and go back to the lift.

## Bolting

![bolting](imagenes/atornillar.gif)

The girders that move have holes. Stand on one and press the button **when the girder is stopped at one end**. One bolt is enough; if it has two holes, the second is paid too.

**You cannot fall**: where there is no girder, he does not go on.

## With a plan and without

![the plan](imagenes/nivel_2_acabado.png)

On some levels, the board at the bottom has a **plan**, and each girder has to end up where the drawing says.

![badly bolted](imagenes/mal_atornillada.gif)

*A **red** bolt means the girder does not go there. The same button takes it out. The good ones are black.*

## The money

There are no points: **there are dollars**. Each bolt put in right pays the level's wage, shown at top right. Take it out and it is deducted. And at the end, each second left is ten cents.

![building finished](imagenes/edificio_acabado.gif)

## The prize bolt

![the prize](imagenes/premio_de_dinero.gif)

Sometimes a bolt turns out to have a prize. **You do not notice until you walk away**: then it blinks for some thirteen seconds. Go back and step on it.

- The **yellow** ones pay five wages.
- After every four yellow ones comes a **green one: a life** (`coge_el_premio`, 0xB78D).

![the one that gives a life](imagenes/premio_de_vida.gif)

*To show this one we changed memory, so as not to have to collect four first.*

## The controls

| | |
|---|---|
| Arrows or joystick | walk |
| Space or button | put in or take out the bolt |
| F1, F2, F3 | choose in the menus |
| ESC | pause, with the screen off |
| STOP | sound off or on |
| CTRL and STOP | start again |

As soon as you touch a joystick, **the keyboard stops working** for that player.

## The menus

![the menus](imagenes/menus_y_llegada.gif)

| | F1 | F2 | F3 |
|---|---|---|---|
| PLAYERS | one | two | |
| TIME | no clock and no money, to practise | 120 seconds per floor | 90 seconds per floor, and better wages |
| LEVEL | start at 1 | at 9 | at 17 |

## The time

![time runs out](imagenes/se_acaba_el_tiempo.gif)

*It is the only thing that makes you lose. The worker sinks into the floor and comes back with one life fewer and one more minute. What is bolted stays bolted.*

The clock **does not start until you move**. And it runs a little slow: its seconds last 61 frames, not 60.

## Ending

![game over](imagenes/fin_de_la_partida.gif)

*With two players, the scoreboards take turns.*

There is no ending. We played **23 levels in a row without losing a life**, with the keys alone: 9,186.70 dollars in some 50 minutes. [Here it is in full, 16 times faster](imagenes/partida_entera_acelerada.gif) (9 MB). The moves are chosen by a program of ours. When a building beat it, it went back to the level before so that another would come up.
