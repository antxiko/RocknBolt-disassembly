#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = "Rock n' Bolt"
EDITOR = 'Activision'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/RocknBolt-disassembly'
SHA1 = '1edabc3226648b54ae98d524b31f37ca47c8c88b'
TAM = 16384
CODIGO = 10344
DATOS = 6040
RUTINAS = 565
INSTRUCCIONES = 4981
COMENTARIOS = 2497


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': "<em>Rock n' Bolt</em> es un juego de Activision de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus "
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': "<em>Rock n' Bolt</em> is a 1985 Activision game for the MSX. All rights in the game remain with their holders. This is "
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': "Rock n' Bolt - desensamblado comentado",
        'claim': 'Un obrero que atornilla vigas que se mueven, y que <b>cobra por cada tornillo</b>. Aqu&iacute; est&aacute;n '
                 '<b>las 20 plantas</b> con que se sortean todos los edificios. Y sus secretos: el tornillo que <b>da una '
                 'vida</b>, el sueldo que <b>vuelve a cero cuando pasa de 99,99 d&oacute;lares</b>, y un reloj escondido en el '
                 'juego sin reloj.',
        'ficha': ['Activision - <b>(c) 1985</b>',
                  'en Jap&oacute;n, <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>1edabc32...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. Donde hemos tocado algo para ense&ntilde;arlo, est&aacute; dicho.'},
 'en': {'titulo': "Rock n' Bolt - commented disassembly",
        'claim': 'A worker who bolts down moving girders, and <b>gets paid for every bolt</b>. Here are <b>the 20 floors</b> all '
                 'the buildings are drawn from. And its secrets: the bolt that <b>gives you a life</b>, the wages that <b>go '
                 'back to zero past 99.99 dollars</b>, and a clock hidden in the game without a clock.',
        'ficha': ['Activision - <b>(c) 1985</b>',
                  'in Japan, <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>1edabc32...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours. Where we changed something to show it, it says so.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'how you bolt, the controls, the time and the money',
   'c&oacute;mo se atornilla, los controles, el tiempo y el dinero'),
  ('THE-BUILDINGS.html',
   'LOS-EDIFICIOS.html',
   'The buildings',
   'Los edificios',
   'the levels, and the 20 floors drawn whole',
   'los niveles, y las 20 plantas dibujadas enteras'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the worker, the bolts and the board',
   'el obrero, los tornillos y el tablero'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'four tunes that take turns, and the effects',
   'cuatro m&uacute;sicas que se turnan, y los efectos'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'all of them, and who made it',
   'todos, y qui&eacute;n lo hizo')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the wages that roll over, the hidden clock, the leftovers and the other copies',
   'el sueldo que da la vuelta, el reloj escondido, los restos y las otras copias')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, the figures and how it moves the girders',
   'rehacer la ROM, las cifras y c&oacute;mo mueve las vigas')]]

VIEJAS = {}

LOGOTIPO = 'nivel_2_acabado.png'
