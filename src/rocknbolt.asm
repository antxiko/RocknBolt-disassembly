; ==========================================================================
; Rockn' Bolt - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x801B
;   0x8000..0x8004  (4 bytes)

; ----------------------------------------------------------------------
; ===== LO QUE HAY EN LA RAM =====
; E008/E00D tecla de funcion de cada jugador (0F, ninguna); E010-E019 la partida del jugador que espera;
; E020-E02A el sonido; E02C ocho bytes de paso; E046-E077 las cinco zonas de las melodias;
; E07C bit 5, el obrero parado por el final del tiempo, bit 6, el boton sigue apretado; E07E bit 0, la tecla sigue apretada;
; E07F-E082 el reloj: cuadros, segundos, decenas y minutos; E083 a quien le toca; E084 si son dos; E088 el juego (0, 1, 2);
; E089 decenas de segundo por piso; E08A-E08D el dinero, en BCD: seis cifras de dolares y dos de centavos; E08E/E08F lo que
; vale un tornillo (dolares y centavos); E090 el nivel en BCD, E091 en binario; E092 las vidas; E093 premios que faltan para la vida;
; E098-E0F6 el mapa del piso: diez columnas, un byte por casilla (FF nada, 00-0D viga tumbada, 0E-17 viga de pie, 18 ascensor);
; E0F7 la casilla del obrero; E0F9/E0FA sus puntos dentro de ella; E0FB/E0FD su sitio en el piso; E105 hacia donde mira;
; E10A la altura del ascensor; E113 el mando; E119 que vigas salen y si el plano es fijo; E137 estado del piso;
; E138 estado de la partida; E139 a 1 si vale cualquier sitio; E13A el piso, E13B el ultimo; E144-E147 como va cada piso;
; E14A el piso del ascensor; E15C-E179 seis relojes de cinco bytes; E17A lo que toca el obrero; E17B y E208 las vigas del piso,
; tumbadas y de pie; E287-E2D6 los 20 sprites; E3C8 el azar; E400-EECF los dibujos desplegados de la ROM.
; ----------------------------------------------------------------------
DATA_cabecera:
	defb 041h,042h,01bh,080h	; 8000

; ----------------------------------------------------------------------
; DATOS relleno_cabecera: Ceros, menos C3 04 01 en 0x8010 (un "jp 0104"): nada
;   de este cartucho lo lee
;   0x8004..0x801b  (23 bytes)
DATA_relleno_cabecera:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c3h,004h,001h,000h	; 8004  ................
	defb 000h,000h,000h,000h,000h,000h,000h	; 8014

; ======================================================================
; CODIGO 0x801b..0x803f  (36 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE E INTERRUPCION =====
; ----------------------------------------------------------------------
arranque:		; INIT; tambien la vuelta a empezar con CTRL+STOP y con el boton al acabar
	di			;801b   ; sin interrupciones
	ld sp,0efffh		;801c   ; la pila, debajo de la RAM alta
	ld hl,interrupcion		;801f   ; el gancho de la interrupcion
	ld (0fd9bh),hl		;8022   ; su direccion
	ld a,0c3h		;8025   ; y el codigo de un jp
	ld (0fd9ah),a		;8027   ; delante
	jp prepara		;802a   ; a preparar el juego
interrupcion:		; El gancho H.KEYI: quita de la pila lo que guardo la BIOS y salta al cuadro del juego
	ld (0fd9dh),hl		;802d   ; HL aparte: hace falta para mover la pila
	push af			;8030   ; no toca los indicadores
	ld hl,00018h		;8031   ; 22 bytes por encima: diez registros y la vuelta del gancho
	add hl,sp			;8034   ; HL = la pila como estaba antes de la BIOS
	pop af			;8035
	ld sp,hl			;8036   ; los tira
	ld hl,(0fd9dh)		;8037   ; HL otra vez
	ex af,af'			;803a   ; la BIOS habia cambiado de juego de registros: se vuelve al bueno
	exx			;803b
	jp cuadro		;803c   ; y de ahi vuelve con su propio reti

; ----------------------------------------------------------------------
; DATOS sin_uso_803f: 24 C9 C9 (inc h, ret, ret): ninguna rutina la llama
;   0x803f..0x8042  (3 bytes)
DATA_sin_uso_803f:
	defb 024h,0c9h,0c9h	; 803f

; ======================================================================
; CODIGO 0x8042..0x82f0  (686 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL VDP, SIN BIOS =====
; ----------------------------------------------------------------------
rellena_vram:		; DE bytes de la VRAM, desde HL, con A
	ld c,a			;8042   ; el valor, aparte
	ld a,l			;8043   ; parte baja de la direccion
	out (099h),a		;8044
	ld a,h			;8046   ; parte alta
	or 040h		;8047   ; bit 6: para escribir
	out (099h),a		;8049
L_804B:
	ld a,c			;804b   ; A otra vez
	out (098h),a		;804c
	dec de			;804e   ; un byte
	ld a,d			;804f   ; y otro, hasta DE
	or e			;8050
	jr nz,L_804B		;8051
	ret			;8053
registros_apagado:		; Los ocho registros, con la pantalla apagada y todo sobre la primera tabla
	ld bc,00000h		;8054   ; registro 0 a cero
	call escribe_registro		;8057
	ld bc,00180h		;805a   ; registro 1: pantalla apagada
	call escribe_registro		;805d
	ld bc,00206h		;8060   ; registro 2: los nombres en 0x1800
	call escribe_registro		;8063
	ld bc,00380h		;8066   ; registro 3
	call escribe_registro		;8069
	ld bc,00400h		;806c   ; registro 4
	call escribe_registro		;806f
	ld bc,00536h		;8072   ; registro 5: los sprites en 0x1B00
	call escribe_registro		;8075
	ld bc,00607h		;8078   ; registro 6: sus dibujos en 0x3800
	call escribe_registro		;807b
	ld bc,00700h		;807e   ; registro 7: borde transparente
	call escribe_registro		;8081
	ret			;8084

; ----------------------------------------------------------------------
; ===== SONIDO: UN INTERPRETE DE TRES CANALES =====
; Cinco zonas de diez bytes en 0xE046: +0 numero de sonido y canal, +1/+2 por donde va, +3/+4 periodo y atenuacion,
; +5 duracion, +6/+7 cambio de tono, +8/+9 cambio de volumen. Es el mismo programa que lleva Zenji (0x006C-0x0386).
; ----------------------------------------------------------------------
toca_sonido:		; Pone en marcha el sonido B, si no esta sonando ya
	push bc			;8085   ; guarda el numero
	call zona_del_sonido		;8086   ; IX = su zona, HL = su entrada en la tabla
	ld a,(ix+000h)		;8089   ; lo que hay ahora en esa zona
	and 03fh		;808c   ; sin el canal
	pop bc			;808e
	cp b			;808f
	ret z			;8090   ; el mismo: sigue como esta
	ld (ix+000h),b		;8091   ; el nuevo numero
	dec hl			;8094   ; atras, al puntero a los datos
	dec hl			;8095
	ld d,(hl)			;8096   ; la direccion de la melodia
	dec hl			;8097
	ld e,(hl)			;8098
	ld (ix+001h),e		;8099   ; por donde va
	ld (ix+002h),d		;809c   ; por donde va, arriba
	call lee_nota		;809f   ; lee la primera nota
reparte_canales:		; Vuelve a decidir que zona suena en cada canal: la ultima activa manda
	push ix		;80a2
	call canales_libres		;80a4   ; todos los canales, en silencio
	ld b,001h		;80a7   ; desde la primera zona
	call zona_del_sonido		;80a9
L_80AC:
	ld a,(ix+000h)		;80ac   ; el sonido de la zona
	or a			;80af
	jr z,L_80CE		;80b0   ; un 0: no hay mas zonas
	inc a			;80b2
	jr z,L_80C7		;80b3   ; FF: zona vacia
	and 0c0h		;80b5   ; los dos bits altos: el canal
	rlca			;80b7   ; a los bits 1 y 2
	rlca			;80b8
	rlca			;80b9
	ld e,a			;80ba
	ld d,000h		;80bb
	ld hl,0e022h		;80bd   ; los punteros de cada canal
	add hl,de			;80c0
	push ix		;80c1
	pop de			;80c3   ; IX, a DE
	ld (hl),e			;80c4   ; el canal suena con esta zona
	inc hl			;80c5
	ld (hl),d			;80c6
L_80C7:
	ld de,0000ah		;80c7   ; la zona siguiente
	add ix,de		;80ca
	jr L_80AC		;80cc
L_80CE:
	pop ix		;80ce
	ret			;80d0
lee_nota:		; Lee la siguiente orden de la melodia y la deja en la zona
	ld a,(ix+000h)		;80d1   ; el sonido que es
	and 03fh		;80d4
	push af			;80d6   ; a la pila: hara falta al volver
	ld (ix+000h),0ffh		;80d7   ; vacia, por si se acaba
	ld l,(ix+001h)		;80db   ; por donde va
	ld h,(ix+002h)		;80de   ; por donde va, arriba
	ld a,(hl)			;80e1   ; la orden
	ld b,a			;80e2
	bit 5,a		;80e3   ; bit 5: silencio
	jr z,L_8103		;80e5   ; no lo es
	push bc			;80e7
	and 01fh		;80e8   ; los cuadros que dura
	inc hl			;80ea
	ld (ix+001h),l		;80eb   ; sigue en el byte de detras
	ld (ix+002h),h		;80ee   ; por donde va, arriba
	ld (ix+004h),0f0h		;80f1   ; atenuacion F: callado
	ld (ix+005h),a		;80f5   ; su duracion
	ld (ix+007h),000h		;80f8   ; sin cambio de tono
	ld (ix+008h),000h		;80fc   ; ni de volumen
	jp cierra_nota		;8100
L_8103:
	bit 4,a		;8103   ; bit 4: fin de la melodia
	jr z,L_8116		;8105
	bit 3,a		;8107   ; bit 3: y vuelta a empezar
	jr z,L_8110		;8109
	pop bc			;810b   ; el numero de sonido
	call toca_sonido		;810c   ; desde el principio
	ret			;810f
L_8110:
	ld a,0ffh		;8110   ; FF: la zona queda libre
	push af			;8112
	jp cierra_nota		;8113   ; a cerrar la zona
L_8116:
	and 03ch		;8116   ; 0x04: una rutina propia
	cp 004h		;8118
	jr nz,L_8144		;811a
	pop iy		;811c   ; el numero de sonido
	push iy		;811e
	push bc			;8120   ; y sigue en la pila
	inc hl			;8121
	ld e,(hl)			;8122   ; la direccion de la rutina
	ld (ix+001h),e		;8123   ; se queda en la zona
	inc hl			;8126
	ld d,(hl)			;8127
	ld (ix+002h),d		;8128   ; por donde va, arriba
	inc hl			;812b
	push iy		;812c
	pop af			;812e   ; el numero, a AF
	push de			;812f
	pop iy		;8130   ; la rutina, a IY
	ld de,vuelve_rutina_sonido		;8132   ; donde volvera
	push de			;8135
	jp (iy)		;8136   ; a la rutina
vuelve_rutina_sonido:		; Vuelta de la rutina propia: salta siete bytes mas alla de donde empezaba
	ld d,000h		;8138
	ld e,007h		;813a
	add iy,de		;813c   ; siete bytes despues
	ld de,cierra_nota		;813e   ; y al volver, a cerrar la nota
	push de			;8141
	jp (iy)		;8142
L_8144:
	push bc			;8144
	ld a,b			;8145   ; los dos bits bajos: la clase de nota
	and 003h		;8146
	cp 000h		;8148   ; clase 0: nota lisa
	jr nz,L_816C		;814a
	inc hl			;814c
	inc hl			;814d
	inc hl			;814e
	inc hl			;814f
	ld (ix+001h),l		;8150   ; la orden siguiente, cuatro bytes despues
	ld (ix+002h),h		;8153   ; por donde va, arriba
	dec hl			;8156   ; el ultimo byte de la nota
	ld de,00005h		;8157   ; a +5 de la zona
	call zona_mas_de		;815a
	ld bc,00003h		;815d   ; tres bytes, de atras adelante
	lddr		;8160
	ld (ix+007h),000h		;8162   ; sin cambio de tono
	ld (ix+008h),000h		;8166   ; ni de volumen
	jr cierra_nota		;816a
L_816C:
	cp 001h		;816c   ; clase 1: cambia de tono
	jr nz,L_818B		;816e
	ld e,006h		;8170
	ld d,000h		;8172
	add hl,de			;8174
	ld (ix+001h),l		;8175   ; la orden siguiente, seis bytes despues
	ld (ix+002h),h		;8178   ; por donde va, arriba
	dec hl			;817b
	inc e			;817c   ; a +7 de la zona
	call zona_mas_de		;817d
	ld bc,00005h		;8180   ; cinco bytes: periodo, atenuacion, duracion, pasos y salto
	lddr		;8183
	ld (ix+008h),000h		;8185   ; sin cambio de volumen
	jr cierra_nota		;8189
L_818B:
	cp 002h		;818b   ; clase 2: cambia de volumen
	jr nz,L_81B7		;818d
	ld e,006h		;818f
	ld d,000h		;8191
	add hl,de			;8193
	pop af			;8194   ; el canal
	push af			;8195
	and 0c0h		;8196   ; canal 0: sin periodo, un byte menos
	jr nz,L_819B		;8198
	dec hl			;819a
L_819B:
	ld (ix+001h),l		;819b   ; la orden siguiente
	ld (ix+002h),h		;819e   ; por donde va, arriba
	dec hl			;81a1   ; a +9 de la zona
	ld e,009h		;81a2
	call zona_mas_de		;81a4
	ld bc,00002h		;81a7   ; los dos bytes del volumen
	lddr		;81aa
	ld a,000h		;81ac   ; sin cambio de tono
	ld (de),a			;81ae
	dec de			;81af
	dec de			;81b0
	ld c,003h		;81b1   ; y los tres de la nota
	lddr		;81b3
	jr cierra_nota		;81b5
L_81B7:
	ld e,008h		;81b7
	ld d,000h		;81b9
	add hl,de			;81bb   ; clase 3: las dos cosas, ocho bytes
	ld (ix+001h),l		;81bc   ; por donde va la melodia
	ld (ix+002h),h		;81bf   ; por donde va, arriba
	dec hl			;81c2
	push ix		;81c3
	pop iy		;81c5
	ld e,009h		;81c7   ; a +9 de la zona
	add iy,de		;81c9
	push iy		;81cb
	pop de			;81cd
	ld bc,00007h		;81ce
	lddr		;81d1   ; siete bytes seguidos
cierra_nota:		; Escribe en la zona el numero y el canal
	push ix		;81d3
	pop hl			;81d5
	pop af			;81d6   ; el numero
	pop bc			;81d7
	cp 0ffh		;81d8   ; FF: se queda vacia
	ret z			;81da
	ld d,a			;81db
	and 03fh		;81dc   ; numero 4: una rutina propia
	cp 004h		;81de
	jr nz,L_81E4		;81e0   ; se guarda como 3E
	ld b,03eh		;81e2   ; el canal
L_81E4:
	ld a,d			;81e4
	and 0c0h		;81e5
	or b			;81e7   ; las dos cosas en +0
	ld (hl),a			;81e8
	ret			;81e9
zona_mas_de:		; DE = la zona IX mas DE
	push ix		;81ea
	pop iy		;81ec
	add iy,de		;81ee   ; IY = IX + DE
	push iy		;81f0
	pop de			;81f2
	ret			;81f3

; ----------------------------------------------------------------------
; ===== UN CUADRO DE SONIDO =====
; ----------------------------------------------------------------------
mueve_sonidos:		; Un cuadro de sonido: hace correr las notas de todas las zonas
	ld b,001h		;81f4
	call zona_del_sonido		;81f6   ; la primera zona
L_81F9:
	ld a,000h		;81f9
	cp (ix+000h)		;81fb   ; un 0: no hay mas
	jp z,escribe_psg		;81fe   ; y al PSG
	call mueve_una_zona		;8201
	ld e,00ah		;8204
	ld d,000h		;8206   ; la siguiente, diez bytes despues
	add ix,de		;8208
	jr L_81F9		;820a
mueve_una_zona:		; Un cuadro de una zona
	call numero_o_rutina		;820c   ; que suena aqui
	cp 0ffh		;820f   ; FF: nada
	ret z			;8211
	cp 03eh		;8212   ; 3E: una rutina propia
	jr nz,L_821C		;8214
	ld e,007h		;8216
	ld d,000h		;8218
	add hl,de			;821a   ; a su segunda entrada, siete bytes despues
	jp (hl)			;821b
L_821C:
	call mueve_volumen		;821c   ; el volumen
	call mueve_tono		;821f   ; el tono y la duracion
	ret nz			;8222   ; la nota no se ha acabado
	ld a,(ix+000h)		;8223   ; el sonido
	push af			;8226   ; se ha acabado: la siguiente
	call lee_nota		;8227
	pop bc			;822a
	ld a,(ix+000h)		;822b   ; el sonido
	cp b			;822e   ; el mismo canal que antes
	ret z			;822f
	jp reparte_canales		;8230   ; si no, se reparten otra vez
mueve_tono:		; Descuenta la duracion; si la nota cambia de tono, le suma el paso
	ld a,(ix+007h)		;8233   ; el salto de tono
	cp 000h		;8236
	jr nz,L_8243		;8238   ; lo tiene
	ld a,(ix+005h)		;823a   ; un cuadro menos
	dec a			;823d
	ret z			;823e   ; cero: se acabo la nota
	ld (ix+005h),a		;823f   ; la duracion
	ret			;8242
L_8243:
	push ix		;8243
	pop hl			;8245
	ld e,006h		;8246
	ld d,000h		;8248
	add hl,de			;824a   ; los cuadros de este paso
	call baja_medio		;824b
	jr nz,L_8265		;824e   ; aun no toca
	call recarga_medio		;8250   ; toca: recarga
	dec hl			;8253
	ld a,(hl)			;8254   ; un paso menos
	dec a			;8255
	ret z			;8256   ; cero: se acabo la nota
	ld (hl),a			;8257
	dec hl			;8258
	dec hl			;8259
	ld a,(ix+007h)		;825a   ; el salto
	call suma_con_signo		;825d   ; sumado al periodo
	inc hl			;8260
	res 2,(hl)		;8261   ; el periodo se queda en diez bits
	or 0ffh		;8263   ; NZ: la nota sigue
L_8265:
	ret			;8265
mueve_volumen:		; Si la nota cambia de volumen, le suma el paso a la atenuacion
	ld a,(ix+008h)		;8266   ; el cambio de volumen
	cp 000h		;8269
	ret z			;826b   ; no cambia
	push ix		;826c
	pop hl			;826e
	ld d,000h		;826f
	ld e,009h		;8271
	add hl,de			;8273   ; los cuadros de este paso
	call baja_medio		;8274
	jr nz,L_829A		;8277   ; aun no toca
	call recarga_medio		;8279   ; recarga
	dec hl			;827c
	call baja_medio		;827d   ; un paso menos
	jr z,L_8298		;8280   ; era el ultimo
	ld a,(hl)			;8282
	and 0f0h		;8283   ; lo que sube cada vez
	ld e,a			;8285
	dec hl			;8286
	dec hl			;8287
	dec hl			;8288
	dec hl			;8289
	ld a,(hl)			;828a   ; la atenuacion
	and 0f0h		;828b
	add a,e			;828d   ; sumada
	ld e,a			;828e
	ld a,(hl)			;828f
	and 00fh		;8290   ; el periodo, sin tocar
	or e			;8292
	ld (hl),a			;8293
	or 0ffh		;8294
	jr L_829A		;8296
L_8298:
	ld (hl),000h		;8298   ; ya no cambia mas
L_829A:
	ret			;829a
escribe_volumen:		; La atenuacion de la nota pasa a volumen del PSG: 15 - atenuacion - 2
	ld a,(ix+004h)		;829b   ; atenuacion y periodo
	rrca			;829e
	rrca			;829f
	rrca			;82a0
	rrca			;82a1
	and 00fh		;82a2   ; la atenuacion
	xor 00fh		;82a4   ; 0 era lo mas fuerte: le da la vuelta
	sub 002h		;82a6   ; y baja dos
	jr nc,L_82AB		;82a8
	xor a			;82aa   ; sin pasar de silencio
L_82AB:
	push af			;82ab
	ld a,c			;82ac
	add a,007h		;82ad   ; el registro 8, 9 o 10
	out (0a0h),a		;82af
	pop af			;82b1
	out (0a1h),a		;82b2   ; el volumen
	ret			;82b4
escribe_periodo:		; El periodo de la nota al PSG, tal cual
	ld a,c			;82b5
	sub 001h		;82b6
	ret c			;82b8   ; el canal 0 no tiene tono
	add a,a			;82b9   ; dos registros por canal
	push af			;82ba
	out (0a0h),a		;82bb
	ld a,(ix+003h)		;82bd   ; la parte baja
	out (0a1h),a		;82c0
	pop af			;82c2
	inc a			;82c3
	out (0a0h),a		;82c4
	ld a,(ix+004h)		;82c6   ; la parte alta, dos bits
	and 003h		;82c9
	out (0a1h),a		;82cb
	ret			;82cd
escribe_canal:		; Un canal del PSG con la zona que manda en el
	ld e,(ix+000h)		;82ce   ; el sonido
	inc e			;82d1   ; FF: nadie
	jr nz,L_82DE		;82d2   ; si hay alguien, a sonar
	ld a,c			;82d4
	add a,007h		;82d5
	out (0a0h),a		;82d7
	ld a,000h		;82d9
	out (0a1h),a		;82db   ; nadie: volumen cero
	ret			;82dd
L_82DE:
	call escribe_volumen		;82de   ; volumen
	call escribe_periodo		;82e1   ; y tono
	ret			;82e4
baja_medio:		; Resta uno a los cuatro bits bajos de (HL)
	ld a,000h		;82e5
	rrd		;82e7   ; los cuatro bits bajos, a A
	sub 001h		;82e9   ; uno menos, y los indicadores a la pila
	push af			;82eb
	rld		;82ec   ; los devuelve
	pop af			;82ee
	ret			;82ef

; ----------------------------------------------------------------------
; DATOS sin_uso_82f0: Lo mismo con los cuatro bits altos (3E 00 ED 6F D6 01 F5
;   ED 67 F1 C9): ninguna rutina la llama
;   0x82f0..0x82fb  (11 bytes)
DATA_sin_uso_82f0:
	defb 03eh,000h,0edh,06fh,0d6h,001h,0f5h,0edh,067h,0f1h,0c9h	; 82f0  >..o....g..

; ======================================================================
; CODIGO 0x82fb..0x839f  (164 bytes)
; ======================================================================


recarga_medio:		; Copia los cuatro bits altos de (HL) en los bajos
	ld a,(hl)			;82fb
	and 0f0h		;82fc   ; los altos
	ld b,a			;82fe
	rrca			;82ff
	rrca			;8300
	rrca			;8301
	rrca			;8302
	or b			;8303   ; repetidos abajo
	ld (hl),a			;8304
	ret			;8305
suma_con_signo:		; Suma A, con signo, a los dos bytes de (HL)
	ld b,000h		;8306   ; positivo: 00 arriba
	bit 7,a		;8308
	jr z,L_830E		;830a
	ld b,0ffh		;830c   ; negativo: FF
L_830E:
	add a,(hl)			;830e   ; la parte baja
	ld (hl),a			;830f
	inc hl			;8310
	ld a,(hl)			;8311
	adc a,b			;8312   ; y la alta con lo que se lleva
	ld (hl),a			;8313
	dec hl			;8314
	ret			;8315
zona_del_sonido:		; IX = la zona de RAM del sonido B; HL = su entrada
	ld hl,(0e020h)		;8316   ; la tabla de sonidos
	dec hl			;8319   ; empieza en el numero 1
	dec hl			;831a
	ld c,b			;831b
	ld b,000h		;831c
	rlc c		;831e   ; cuatro bytes por sonido
	rlc c		;8320
	add hl,bc			;8322
	ld e,(hl)			;8323   ; su zona
	inc hl			;8324
	ld d,(hl)			;8325
	push de			;8326
	pop ix		;8327   ; a IX
	ret			;8329
numero_o_rutina:		; A = el numero de sonido; si es una rutina propia, HL = su direccion
	ld a,(ix+000h)		;832a   ; el sonido
	cp 0ffh		;832d   ; FF: vacia
	ret z			;832f
	and 03fh		;8330
	cp 03eh		;8332   ; 3E: rutina propia
	ret nz			;8334
	push ix		;8335
	pop hl			;8337
	inc hl			;8338
	ld e,(hl)			;8339   ; su direccion esta en +1 y +2
	inc hl			;833a
	ld d,(hl)			;833b
	ex de,hl			;833c
	ret			;833d
escribe_psg:		; Los tres tonos al PSG
	ld c,001h		;833e   ; canal A del PSG
	ld ix,(0e024h)		;8340   ; la zona que manda
	call escribe_canal		;8344
	ld c,002h		;8347   ; canal B
	ld ix,(0e026h)		;8349   ; la voz del canal B
	call escribe_canal		;834d
	ld c,003h		;8350   ; canal C
	ld ix,(0e028h)		;8352   ; la voz del canal C
	call escribe_canal		;8356
	ret			;8359
empieza_sonido:		; HL = la tabla de sonidos, B = cuantas zonas: todas paradas
	ld (0e020h),hl		;835a   ; la tabla
	inc hl			;835d
	inc hl			;835e
	ld e,(hl)			;835f   ; detras del puntero a los datos, el de la primera zona
	inc hl			;8360
	ld d,(hl)			;8361
	ld hl,0000ah		;8362   ; zonas de diez bytes
	ex de,hl			;8365
L_8366:
	ld (hl),0ffh		;8366   ; FF: vacia
	add hl,de			;8368
	djnz L_8366		;8369
	ld (hl),000h		;836b   ; y un 0 detras de la ultima
	ld a,001h		;836d
	ld (0e02ah),a		;836f   ; nadie lee E02A
canales_libres:		; Los cuatro canales apuntan a un FF: nadie suena
	ld hl,0839fh		;8372   ; el FF de 0x839F
	ld (0e022h),hl		;8375   ; el canal 0 no llega nunca al PSG
	ld (0e024h),hl		;8378   ; la voz del canal A
	ld (0e026h),hl		;837b   ; la voz del canal B
	ld (0e028h),hl		;837e   ; la voz del canal C
calla:		; Los tres volumenes a cero y solo tonos
	ld a,007h		;8381   ; registro 7
	out (0a0h),a		;8383
	ld a,0b8h		;8385   ; tres tonos, sin ruido, y los dos puertos del PSG como toca
	out (0a1h),a		;8387
	ld a,008h		;8389   ; volumen A
	out (0a0h),a		;838b
	xor a			;838d   ; a cero
	out (0a1h),a		;838e
	ld a,009h		;8390   ; volumen B
	out (0a0h),a		;8392
	xor a			;8394
	out (0a1h),a		;8395
	ld a,00ah		;8397   ; volumen C
	out (0a0h),a		;8399
	xor a			;839b
	out (0a1h),a		;839c
	ret			;839e

; ----------------------------------------------------------------------
; DATOS ff_de_nadie: El FF de los canales libres
;   0x839f..0x83a0  (1 bytes)
DATA_ff_de_nadie:
	defb 0ffh	; 839f

; ======================================================================
; CODIGO 0x83a0..0x8b5b  (1979 bytes)
; ======================================================================


azar:		; Un numero al azar de 16 bits en 0xE3C8; A = los ocho bajos
	ld hl,(0e3c8h)		;83a0   ; el de antes
	ld a,h			;83a3   ; mezcla dos bits
	rrca			;83a4
	xor h			;83a5
	rla			;83a6
	adc hl,hl		;83a7   ; y desplaza los 16
	ld (0e3c8h),hl		;83a9   ; el azar
	ld a,l			;83ac   ; devuelve la parte baja
	ret			;83ad

; ----------------------------------------------------------------------
; ===== MANDOS Y TECLADO =====
; ----------------------------------------------------------------------
lee_mando:		; El mando B (1 o 2): C = direcciones y botones, A = tecla de funcion
	push bc			;83ae
	ld ix,0e312h		;83af   ; los datos del segundo
	di			;83b3
	ld c,0dfh		;83b4   ; lo que se escribe en el puerto B para leer ese mando
	djnz L_83BE		;83b6   ; es el segundo
	ld ix,0e30bh		;83b8   ; los del primero
	ld c,0afh		;83bc
L_83BE:
	ld a,00fh		;83be   ; registro 15
	out (0a0h),a		;83c0
	ld a,c			;83c2
	out (0a1h),a		;83c3
	ld a,00eh		;83c5   ; registro 14
	out (0a0h),a		;83c7
	in a,(0a2h)		;83c9   ; lee el mando
	and 03fh		;83cb   ; seis bits, a cero lo apretado
	cp 03fh		;83cd
	jr z,L_83D7		;83cf   ; nada apretado
	set 7,(ix+000h)		;83d1   ; este mando se usa: el teclado ya no cuenta para el
	jr L_83FC		;83d5
L_83D7:
	bit 7,(ix+000h)		;83d7   ; si ya se ha tocado el mando
	jr nz,L_83FC		;83db   ; se deja el teclado
	ld a,008h		;83dd   ; fila 8: cursores y espacio
	out (0aah),a		;83df
	in a,(0a9h)		;83e1
	rlca			;83e3   ; los cursores, a los cuatro bits bajos
	rlca			;83e4
	rlca			;83e5
	rlca			;83e6
	ld b,a			;83e7
	or 0e7h		;83e8   ; empieza con todo suelto y el espacio en su sitio
	bit 2,b		;83ea   ; abajo
	jr nz,L_83F0		;83ec
	and 0fdh		;83ee
L_83F0:
	bit 1,b		;83f0   ; arriba
	jr nz,L_83F6		;83f2
	and 0feh		;83f4
L_83F6:
	bit 0,b		;83f6   ; izquierda
	jr nz,L_83FC		;83f8
	and 0fbh		;83fa
L_83FC:
	bit 4,a		;83fc   ; el bit 4, el primer boton
	jr nz,L_840A		;83fe
	ld (ix+004h),002h		;8400   ; el boton cuenta hasta dos cuadros despues de soltarlo
	set 4,(ix+000h)		;8404   ; apretado
	jr L_8413		;8408
L_840A:
	dec (ix+004h)		;840a   ; la espera del boton
	jr nz,L_8413		;840d
	res 4,(ix+000h)		;840f   ; suelto
L_8413:
	bit 5,a		;8413   ; el segundo boton, igual
	jr nz,L_8421		;8415
	ld (ix+004h),002h		;8417   ; la espera del boton
	set 5,(ix+000h)		;841b   ; bit 7, mando usado; 4 y 5, botones
	jr L_842A		;841f
L_8421:
	dec (ix+004h)		;8421   ; la espera del boton
	jr nz,L_842A		;8424
	res 5,(ix+000h)		;8426   ; bit 7, mando usado; 4 y 5, botones
L_842A:
	and 00fh		;842a   ; las cuatro direcciones
	xor 00fh		;842c   ; a uno lo apretado
	jr z,L_8454		;842e   ; ninguna
	ld (ix+005h),002h		;8430   ; la direccion tambien aguanta dos cuadros
L_8434:
	ld b,a			;8434
	ld a,(ix+000h)		;8435   ; bit 7, mando usado; 4 y 5, botones
	and 0f0h		;8438
	or b			;843a   ; se cambian de orden: arriba, derecha, abajo, izquierda
	and 0f1h		;843b
	bit 3,b		;843d
	jr z,L_8443		;843f
	or 002h		;8441   ; derecha
L_8443:
	bit 2,b		;8443   ; izquierda
	jr z,L_8449		;8445
	or 008h		;8447
L_8449:
	bit 1,b		;8449   ; abajo
	jr z,L_844F		;844b
	or 004h		;844d
L_844F:
	ld (ix+000h),a		;844f   ; bit 7, mando usado; 4 y 5, botones
	jr L_8459		;8452
L_8454:
	dec (ix+005h)		;8454   ; suelta: solo cuando se acaba la espera
	jr z,L_8434		;8457
L_8459:
	xor a			;8459
	ld (0e308h),a		;845a   ; CTRL, sin apretar
	ld a,006h		;845d   ; fila 6: F1, F2, F3 y CTRL
	out (0aah),a		;845f
	in a,(0a9h)		;8461
	xor 0ffh		;8463   ; a uno lo apretado
	jr z,L_8479		;8465   ; nada
	call bit_mas_alto		;8467   ; la tecla de numero mas alto
	cp 001h		;846a   ; CTRL
	jr nz,L_8471		;846c
	ld (0e308h),a		;846e   ; se apunta
L_8471:
	cp 005h		;8471   ; F1 es la 5
	jr c,L_8479		;8473
	sub 004h		;8475   ; F1, F2, F3: 1, 2, 3
	jr L_848E		;8477
L_8479:
	ld a,007h		;8479   ; fila 7
	out (0aah),a		;847b
	in a,(0a9h)		;847d
	xor 0ffh		;847f
	and 014h		;8481   ; solo ESC y STOP
	jr z,L_8497		;8483
	call bit_mas_alto		;8485   ; cual
	cp 004h		;8488   ; STOP: 4
	jr z,L_848E		;848a
	ld a,00ch		;848c   ; ESC: 0C
L_848E:
	ld (ix+006h),006h		;848e   ; la tecla tambien aguanta unos cuadros
L_8492:
	ld (ix+001h),a		;8492   ; la tecla
	jr L_849C		;8495
L_8497:
	dec (ix+006h)		;8497   ; al soltarla, seis cuadros mas
	jr z,L_8492		;849a   ; y vuelve a "ninguna"
L_849C:
	pop bc			;849c
	ld a,(ix+000h)		;849d   ; lo que devuelve
	and 03fh		;84a0
	ld c,a			;84a2
	ld a,(ix+001h)		;84a3   ; la tecla
	or c			;84a6   ; nada de nada
	ret z			;84a7
	xor a			;84a8   ; algo hay: el reloj de la hora sin tocar nada, a cero
	ld (0e11ah),a		;84a9   ; el reloj de la hora
	ld a,(ix+001h)		;84ac   ; la tecla
	ret			;84af
bit_mas_alto:		; A = el numero del bit mas alto que este a uno, o FF
	ld b,008h		;84b0   ; del 7 al 0
L_84B2:
	rla			;84b2   ; a la izquierda, hasta que salga un uno
	jr c,L_84B7		;84b3
	djnz L_84B2		;84b5
L_84B7:
	ld a,b			;84b7
	dec a			;84b8   ; B va uno por encima
	ret			;84b9
lee_jugador:		; El mando y las teclas del jugador al que le toca
	ld a,(0e083h)		;84ba   ; a quien le toca
	inc a			;84bd
	ld b,a			;84be   ; su mando
	call lee_mando		;84bf
	or a			;84c2   ; sin tecla
	jr nz,L_84C7		;84c3
	ld a,00fh		;84c5   ; 0F: ninguna
L_84C7:
	ld b,a			;84c7
	bit 4,c		;84c8   ; el segundo boton
	jr z,L_84CE		;84ca   ; no
	set 6,c		;84cc   ; cualquiera de los dos botones: bit 6
L_84CE:
	ld a,(0e083h)		;84ce   ; a quien le toca
	or a			;84d1
	ld a,b			;84d2
	jr nz,L_84DD		;84d3
	ld (0e008h),a		;84d5   ; la tecla del primero
	ld a,c			;84d8
	ld (0e3eeh),a		;84d9   ; y su mando
	ret			;84dc
L_84DD:
	ld (0e00dh),a		;84dd   ; la tecla del segundo
	ld a,c			;84e0
	ld (0e3efh),a		;84e1   ; y su mando
	ret			;84e4
lee_estado_vdp:		; El estado del VDP: apaga el aviso de la interrupcion
	in a,(099h)		;84e5
	ret			;84e7
escribe_registro:		; El registro B del VDP con el valor C
	ld a,c			;84e8   ; el valor
	out (099h),a		;84e9
	ld a,b			;84eb
	or 080h		;84ec   ; el registro
	out (099h),a		;84ee
	cp 080h		;84f0   ; el 0 y el 1 tienen copia en la RAM
	jr z,guarda_registro_0		;84f2
	cp 081h		;84f4
	ret nz			;84f6
	ld a,c			;84f7   ; los demas, no
	ld (0e3c4h),a		;84f8   ; la copia del registro 1
	ret			;84fb
guarda_registro_0:		; La copia del registro 0
	ld a,c			;84fc
	ld (0e3c3h),a		;84fd   ; la copia del registro 0
	ret			;8500

; ----------------------------------------------------------------------
; ===== LA PREPARACION Y EL BUCLE SIN FIN =====
; ----------------------------------------------------------------------
prepara:		; Borra la RAM, despliega los dibujos y deja la presentacion en marcha
	call calla		;8501   ; callado
	ld bc,00180h		;8504   ; pantalla apagada mientras se monta
	call escribe_registro		;8507
	ld hl,0e002h		;850a   ; la RAM del juego
	adc a,(hl)			;850d   ; suma lo que hubiera: semilla para el azar
L_850E:
	ld (hl),000h		;850e   ; a cero
	inc hl			;8510
	bit 2,h		;8511   ; hasta 0xE3FF
	jr z,L_850E		;8513
	ld h,a			;8515
	ld l,033h		;8516   ; la semilla con lo que habia en la RAM
	ld (0e3c8h),hl		;8518   ; el azar
	ld hl,00000h		;851b
	ld de,04000h		;851e
	xor a			;8521
	call rellena_vram		;8522   ; toda la VRAM a cero
	call registros_apagado		;8525   ; los registros
	ld a,r		;8528   ; y el registro R a la semilla
	ld (0e3c8h),a		;852a   ; el azar
	ld hl,0a07fh		;852d   ; los dibujos del obrero y los tornillos
	ld de,0e400h		;8530
	call despliega_en_ram		;8533
	ld hl,09482h		;8536   ; las cifras grandes del reloj
	ld de,0ea6ah		;8539
	call despliega_en_ram		;853c
	ld hl,097d0h		;853f   ; las letras de los menus y el borde de las vidas
	ld de,0ecf4h		;8542
	call despliega_en_ram		;8545
	ld hl,0987fh		;8548   ; el letrero de abajo
	ld de,0edbeh		;854b
	call despliega_en_ram		;854e
	ld hl,copia_a_la_pantalla		;8551   ; la copia a la pantalla de cada cuadro
	ld (0e10dh),hl		;8554   ; la copia a la pantalla
	call pantalla_fija		;8557   ; la pantalla fija
	set 1,(hl)		;855a   ; estado: presentacion, sin partida
	call siguiente_edificio		;855c   ; monta el primer nivel, vacio
	call calla_melodias		;855f   ; y en silencio
	ld hl,09440h		;8562   ; el reloj 1: espera cuantos jugadores
	ld (0e164h),hl		;8565   ; la rutina del reloj 1
	ld hl,00a60h		;8568   ; "PLAYERS 1-2": donde
	ld de,0ed4ch		;856b   ; sus dibujos
	ld b,030h		;856e   ; seis letras
	call copia_a_vram		;8570
	ld hl,00a90h		;8573   ; el 1
	ld de,0ed34h		;8576
	ld b,010h		;8579
	call copia_a_vram		;857b
	ld hl,00aa0h		;857e   ; y el 2
	ld de,0ed7ch		;8581
	ld b,008h		;8584
	call copia_a_vram		;8586
	ld hl,00000h		;8589   ; el reloj de la partida, a cero
	ld (0e081h),hl		;858c   ; las decenas de segundo
	call pinta_reloj		;858f   ; y se pinta
bucle:		; Fuera de la interrupcion solo se mira si las vigas estan en su sitio
	ei			;8592   ; con interrupciones
	call azar		;8593   ; da vueltas al azar
	call mira_vigas		;8596   ; C: bit 0, todas atornilladas; bit 1, todas donde dice el plano
	ld hl,0e144h		;8599   ; el estado de cada piso
	ld de,(0e13ah)		;859c   ; este piso
	ld d,000h		;85a0
	add hl,de			;85a2
	ld (hl),c			;85a3   ; se apunta
	res 1,c		;85a4   ; solo el bit 0
	ld a,(0e137h)		;85a6   ; a E137: este piso, atornillado
	and 0feh		;85a9
	or c			;85ab
	ld (0e137h),a		;85ac   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	ld bc,(0e13ah)		;85af   ; todos los pisos
	inc b			;85b3
	ld hl,0e144h		;85b4   ; como va cada piso
	ld a,003h		;85b7   ; el bit 1 de todos a la vez
L_85B9:
	and (hl)			;85b9   ; basta un piso mal
	inc hl			;85ba
	djnz L_85B9		;85bb
	and 002h		;85bd   ; el edificio entero
	ld c,a			;85bf
	ld a,(0e137h)		;85c0   ; al bit 1 de E137
	and 0fdh		;85c3
	or c			;85c5
	ld (0e137h),a		;85c6   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	jr bucle		;85c9
calla_melodias:		; El sonido 0: todo parado
	xor a			;85cb
pon_sonido:		; Pone el sonido A, sin tocar los registros
	push hl			;85cc
	push bc			;85cd
	push de			;85ce
	push iy		;85cf
	push ix		;85d1
	call pon_sonido_a		;85d3   ; segun la tabla 0xB9F6
	pop ix		;85d6
	pop iy		;85d8
	pop de			;85da
	pop bc			;85db
	pop hl			;85dc
	ret			;85dd
cambia_rutina:		; El reloj IX pasa a otra rutina, HL
	ld (ix+003h),l		;85de   ; su direccion esta en +3 y +4
	ld (ix+004h),h		;85e1   ; su rutina, arriba
	ret			;85e4
teclas_de_juego:		; ESC, pausa; STOP, sonido si o no; CTRL+STOP, vuelta a empezar; y el boton cuando ya se acabo la partida
	ld a,(0e138h)		;85e5   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	bit 1,a		;85e8   ; en la presentacion
	ret nz			;85ea   ; no
	ld a,(0e30ah)		;85eb   ; la partida se ha acabado
	or a			;85ee
	jr z,L_85F9		;85ef
	ld a,(0e3eeh)		;85f1   ; el boton
	bit 6,a		;85f4
	jp nz,arranque		;85f6   ; a empezar de cero
L_85F9:
	call tecla_nueva		;85f9   ; la tecla nueva
	ld hl,0e07eh		;85fc   ; bit 0, la tecla sigue apretada
	set 0,(hl)		;85ff   ; hasta que se suelte no cuenta otra
	cp 00ch		;8601   ; ESC: pausa
	jr z,pausa		;8603
	cp 004h		;8605   ; STOP
	ret nz			;8607
	ld a,(0e308h)		;8608   ; con CTRL
	or a			;860b
	jp nz,arranque		;860c   ; a empezar de cero
	ld a,(0e307h)		;860f   ; STOP solo: el sonido, si estaba, se calla; si no, vuelve
	xor 001h		;8612
	ld (0e307h),a		;8614   ; 1, sin sonido
	ret			;8617
pausa:		; Con ESC, o tras una hora sin tocar el mando: pantalla a oscuras y callado hasta que se pulse F1, F2, F3, STOP o ESC
	ld bc,00182h		;8618   ; registro 1: pantalla apagada y sin interrupciones
	call escribe_registro		;861b
	call calla		;861e
L_8621:
	call lee_jugador		;8621   ; mira las teclas
	call tecla_del_jugador		;8624
	cp 00fh		;8627   ; ninguna: la proxima cuenta
	jr z,L_863E		;8629
	ld a,(0e07eh)		;862b   ; sigue apretada la de antes
	bit 0,a		;862e
	jr nz,L_8621		;8630
	ld hl,0e07eh		;8632   ; bit 0, la tecla sigue apretada
	set 0,(hl)		;8635
	ld bc,001e2h		;8637   ; enciende la pantalla
	call escribe_registro		;863a
	ret			;863d
L_863E:
	ld hl,0e07eh		;863e   ; bit 0, la tecla sigue apretada
	res 0,(hl)		;8641   ; ya se ha soltado
	jr L_8621		;8643

; ----------------------------------------------------------------------
; ===== CADA CUADRO, DENTRO DE LA INTERRUPCION =====
; ----------------------------------------------------------------------
cuadro:		; Un cuadro: relojes, sonido, mando y sprites
	push af			;8645   ; guarda los registros que usa el cuadro
	push bc			;8646
	push de			;8647
	push hl			;8648
	push ix		;8649
	push iy		;864b
	ex af,af'			;864d   ; y el juego de repuesto
	push af			;864e
	call lee_estado_vdp		;864f   ; apaga el aviso del VDP
	ld (0e3c5h),a		;8652   ; nadie mira E3C5
	ld hl,0e138h		;8655   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	bit 2,(hl)		;8658   ; toca cambiar de jugador o de edificio
	jr z,L_8663		;865a   ; no: un cuadro corriente
	res 2,(hl)		;865c   ; la peticion, atendida
	call otro_edificio		;865e   ; se monta otro edificio
	jr L_86D2		;8661   ; y a acabar el cuadro
L_8663:
	ld hl,0e175h		;8663   ; el reloj 5: el obrero
	bit 4,(hl)		;8666   ; El obrero esta en una pasarela
	jr z,L_86A7		;8668   ; pisa suelo corriente
	res 4,(hl)		;866a   ; ya esta apuntado
	bit 5,(hl)		;866c
	jr nz,L_86A7		;866e   ; a medio paso entre dos vigas: espera
	ld a,(0e2b8h)		;8670   ; la X del obrero
	cp 0edh		;8673   ; por la derecha
	jr nc,L_867D		;8675
	cp 00ah		;8677   ; por la izquierda
	jr c,L_8692		;8679   ; a la izquierda del todo: un piso menos
	jr L_86A7		;867b   ; en medio de la pasarela: nada
L_867D:
	ld hl,0e13ah		;867d   ; el piso que se ve
	inc (hl)			;8680   ; un piso mas
	ld hl,0e137h		;8681   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	set 6,(hl)		;8684   ; al montarlo, entra por la otra punta
	ld de,0fff7h		;8686   ; nueve casillas menos
	ld (0e115h),de		;8689   ; lo que se corre la casilla al cambiar de piso
	call otro_piso		;868d
	jr L_86D2		;8690   ; guarda este piso y monta el otro
L_8692:
	ld hl,0e13ah		;8692   ; el piso que se ve
	dec (hl)			;8695   ; un piso menos
	ld hl,0e137h		;8696   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	set 6,(hl)		;8699
	ld de,00009h		;869b
	ld (0e115h),de		;869e   ; nueve casillas mas
	call otro_piso		;86a2   ; guarda este piso y monta el otro
	jr L_86D2		;86a5
L_86A7:
	ld de,L_86AF		;86a7   ; adonde volvera
	push de			;86aa
	ld hl,(0e10dh)		;86ab   ; la copia a la pantalla
	jp (hl)			;86ae   ; de momento, siempre 0x86E4
L_86AF:
	call coge_mando		;86af   ; el mando, a E113
	call mueve_relojes		;86b2   ; los relojes
	ld a,(0e307h)		;86b5   ; el sonido, quitado con STOP
	or a			;86b8
	jr nz,L_86C3		;86b9
	call mueve_sonidos		;86bb   ; las notas
	call escribe_psg		;86be   ; y al PSG
	jr L_86C6		;86c1   ; y sigue
L_86C3:
	call calla		;86c3   ; callado
L_86C6:
	call lee_jugador		;86c6   ; lee el mando para el cuadro siguiente
	call coloca_al_obrero		;86c9   ; coloca al obrero
	call hay_mando		;86cc   ; el reloj de la hora sin tocar nada
	call teclas_de_juego		;86cf   ; pausa, sonido y el final
L_86D2:
	pop af			;86d2   ; los registros, como estaban
	pop iy		;86d3
	pop ix		;86d5
	pop hl			;86d7
	pop de			;86d8
	pop bc			;86d9
	ex af,af'			;86da   ; el otro A
	ei			;86db   ; ya puede entrar otra interrupcion
	ld a,001h		;86dc
	ld (0e309h),a		;86de   ; la copia a la pantalla tiene que hacer
	pop af			;86e1
	reti		;86e2   ; y vuelve a lo que se estuviera haciendo
copia_a_la_pantalla:		; El dibujo del obrero y los sprites
	ld a,(0e309h)		;86e4   ; 1, hay algo que copiar
	or a			;86e7
	ret z			;86e8   ; no hay nada nuevo
	xor a			;86e9
	ld (0e309h),a		;86ea   ; 1, hay algo que copiar
	ld de,(0e155h)		;86ed   ; el dibujo que toca
	ld a,(0e105h)		;86f1   ; el sentido en que mira
	ld b,a			;86f4
	ld c,000h		;86f5
	ld hl,03868h		;86f7   ; su primera fila de la tabla de dibujos
	add hl,bc			;86fa
	ex de,hl			;86fb
	ld b,008h		;86fc
	call vram_para_escribir_de		;86fe
	otir		;8701   ; lleva al sitio de ese lado
	ex de,hl			;8703
	ld bc,00010h		;8704
	add hl,bc			;8707   ; 16 mas alla
	ex de,hl			;8708
	ld b,080h		;8709   ; y 128 bytes
	call vram_para_escribir_de		;870b
	otir		;870e   ; a la VRAM
	ld a,(0e138h)		;8710   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	bit 7,a		;8713   ; El obrero se hunde
	jr nz,L_8740		;8715
	ld b,050h		;8717   ; los veinte sprites
copia_sprites:		; Los atributos a 0x1B00 y los registros del juego
	ld de,01b00h		;8719
	ld hl,0e287h		;871c   ; los sprites
	call vram_para_escribir_de		;871f
	otir		;8722   ; a la VRAM
	call registros_apagado		;8724   ; los ocho registros
	ld bc,00002h		;8727   ; SCREEN 2
	call escribe_registro		;872a
	ld bc,003ffh		;872d   ; colores: una tabla por tercio
	call escribe_registro		;8730
	ld bc,00403h		;8733   ; dibujos: tambien
	call escribe_registro		;8736
	ld bc,001e2h		;8739   ; pantalla encendida, sprites de 16 x 16 y con interrupciones
	call escribe_registro		;873c
	ret			;873f
L_8740:
	ld de,01b30h		;8740   ; los doce que lo tapan, delante del obrero: el VDP solo pinta cuatro por linea
	ld hl,0e2d7h		;8743   ; las doce tapaderas
	ld b,030h		;8746
	call vram_para_escribir_de		;8748
	otir		;874b   ; a la VRAM
	ld hl,0e2b7h		;874d   ; los ocho del obrero, detras
	ld b,020h		;8750
	otir		;8752   ; a la VRAM
	ld b,030h		;8754
	jr copia_sprites		;8756

; ----------------------------------------------------------------------
; ===== EL MANDO DEL JUGADOR Y EL RELOJ DE LA HORA =====
; ----------------------------------------------------------------------
coge_mando:		; El mando de quien juega, a E113
	ld a,(0e083h)		;8758   ; a quien le toca
	or a			;875b
	jr nz,L_876B		;875c   ; el segundo
	ld hl,0e3eeh		;875e   ; el mando 1
	ld a,(0e3f0h)		;8761   ; E3F0 y E3F1 no los escribe nadie
	and 0f0h		;8764
	or (hl)			;8766
	ld (0e113h),a		;8767   ; en la forma de E113
	ret			;876a
L_876B:
	ld hl,0e3efh		;876b   ; el mando del segundo
	ld a,(0e3f1h)		;876e   ; no la escribe nadie
	and 0f0h		;8771
	or (hl)			;8773
	ld (0e113h),a		;8774   ; el mando
	ret			;8777
hay_mando:		; Mira si se mueve la palanca o los cursores
	ld a,(0e113h)		;8778   ; el mando
	and 00fh		;877b   ; las cuatro direcciones
	jr z,una_hora_menos		;877d   ; nada
reloj_de_la_hora:		; 60 x 60 x 60 cuadros por delante
	ld hl,03c3ch		;877f   ; los tres contadores a 60
	ld (0e11ah),hl		;8782   ; el reloj de la hora
	ld (0e11bh),hl		;8785   ; el reloj de la hora
	ret			;8788
una_hora_menos:		; Descuenta un cuadro de los 216.000
	ld hl,0e11ah		;8789   ; el reloj de la hora
	ld b,003h		;878c
L_878E:
	dec (hl)			;878e   ; un cuadro
	ret nz			;878f
	ld (hl),03ch		;8790   ; a cero: recarga
	inc hl			;8792   ; y pasa al siguiente
	djnz L_878E		;8793
	jp pausa		;8795   ; los tres a cero: una hora a 60 Hz

; ----------------------------------------------------------------------
; ===== LOS DOS DESCOMPRESORES =====
; Ordenes de un byte: bits 0-5, cuantos (0, fin); bit 7, saltar ese hueco; bit 6, tantos bytes tal cual; sin ninguno, repetir uno.
; ----------------------------------------------------------------------
despliega_en_ram:		; Despliega en la RAM DE los datos de HL
	ld a,(hl)			;8798
	and 03fh		;8799   ; cuantos
	ret z			;879b   ; fin
	ld b,a			;879c
	bit 7,(hl)		;879d   ; bit 7: dejar un hueco
	jr nz,L_87B5		;879f
	bit 6,(hl)		;87a1   ; bit 6: bytes tal cual
	inc hl			;87a3   ; el byte
	ld a,(hl)			;87a4
	jr nz,L_87AD		;87a5
L_87A7:
	ld (de),a			;87a7   ; el mismo, B veces
	inc de			;87a8
	djnz L_87A7		;87a9
	jr L_87B9		;87ab
L_87AD:
	ld (de),a			;87ad   ; uno detras de otro
	inc de			;87ae
	inc hl			;87af
	ld a,(hl)			;87b0
	djnz L_87AD		;87b1
	jr despliega_en_ram		;87b3
L_87B5:
	add a,e			;87b5   ; salta el hueco: queda lo que hubiera
	jr nc,L_87B9		;87b6
	inc d			;87b8
L_87B9:
	inc hl			;87b9
	jr despliega_en_ram		;87ba

; ----------------------------------------------------------------------
; ===== SEIS RELOJES DE CINCO BYTES (E15C) =====
; +0 bit 0, en marcha (los demas bits, de su rutina); +1 cada cuantos cuadros; +2 cuantos faltan; +3/+4 la rutina, con IX = el reloj.
; 0: el tiempo y el letrero; 1: las vigas; 2: el ascensor; 3: la luz del plano; 4: el tornillo de premio; 5: el obrero.
; ----------------------------------------------------------------------
mueve_relojes:		; Un cuadro de cada reloj; al que le toca, su rutina
	ld hl,0e094h		;87bc   ; cuantos relojes: dos en la presentacion, seis jugando
	ld b,(hl)			;87bf
	xor a			;87c0
	cp b			;87c1
	ret z			;87c2   ; ninguno
	ld hl,09755h		;87c3   ; la tabla de sus sitios
L_87C6:
	push bc			;87c6
	inc hl			;87c7
	ld e,(hl)			;87c8
	inc hl			;87c9
	ld d,(hl)			;87ca
	push de			;87cb   ; IX = el reloj
	pop ix		;87cc
	push hl			;87ce
	dec (ix+002h)		;87cf   ; un cuadro menos
	jr nz,L_87EB		;87d2   ; aun no
	ld a,(ix+001h)		;87d4   ; cada cuantos cuadros
	ld (ix+002h),a		;87d7   ; recarga
	bit 0,(ix+000h)		;87da   ; en marcha
	jr z,L_87EB		;87de   ; parado
	ld l,(ix+003h)		;87e0   ; su rutina
	ld h,(ix+004h)		;87e3   ; HL = su rutina
	ld de,L_87EB		;87e6   ; y al volver, aqui
	push de			;87e9
	jp (hl)			;87ea
L_87EB:
	pop hl			;87eb
	pop bc			;87ec
	djnz L_87C6		;87ed
	ret			;87ef

; ----------------------------------------------------------------------
; ===== EL LETRERO DE ABAJO =====
; ----------------------------------------------------------------------
rueda_el_letrero:		; De "Copyright 1985" a "ACTIVISION", corriendo una linea por paso; y vuelta a empezar de golpe
	ld hl,01b0ch		;87f0   ; la Y del sprite 3
	call vram_para_escribir_hl		;87f3
	ld hl,0e095h		;87f6   ; el paso del letrero
	ld a,009h		;87f9   ; 0 a 9: el paso
	sub (hl)			;87fb
	add a,0b8h		;87fc   ; el arco iris sube con las letras
	ld (0e293h),a		;87fe   ; la Y del arco iris
	out (c),a		;8801   ; al VDP
	ld e,(hl)			;8803   ; y a la VRAM
	ld d,000h		;8804
	push de			;8806
	xor a			;8807
	cp (hl)			;8808
	jr nz,L_8810		;8809   ; al empezar, se para
	ld hl,0e15eh		;880b   ; cuanto le falta al reloj 0
	ld (hl),060h		;880e   ; 96 cuadros en "Copyright 1985"
L_8810:
	ld hl,0edbeh		;8810   ; diez columnas de 17 lineas, desde la que toque
	add hl,de			;8813
	ld de,01710h		;8814   ; sus caracteres
	ld b,00ah		;8817   ; diez
L_8819:
	push bc			;8819
	push de			;881a
	push hl			;881b
	ld b,008h		;881c
	ex de,hl			;881e
	call copia_a_vram		;881f
	pop hl			;8822
	ld de,00011h		;8823   ; la columna siguiente: 17 bytes mas
	add hl,de			;8826
	pop de			;8827
	ex de,hl			;8828   ; ocho mas en la VRAM
	ld bc,00008h		;8829
	add hl,bc			;882c
	ex de,hl			;882d
	pop bc			;882e
	djnz L_8819		;882f
	pop de			;8831
	ld hl,0ee68h		;8832   ; los colores, desde la misma linea
	add hl,de			;8835
	ex de,hl			;8836
	ld b,004h		;8837   ; cuatro caracteres
	ld hl,03700h		;8839   ; sus colores
L_883C:
	push bc			;883c
	push de			;883d
	push hl			;883e
	ld b,008h		;883f
	call copia_a_vram		;8841
	pop hl			;8844
	ld de,00008h		;8845
	add hl,de			;8848
	pop de			;8849
	pop bc			;884a
	djnz L_883C		;884b
	ld hl,0e095h		;884d   ; el paso del letrero
	inc (hl)			;8850   ; el paso siguiente
	ld a,00ah		;8851
	cp (hl)			;8853   ; diez pasos
	ret nz			;8854
	ld (hl),000h		;8855   ; vuelta al principio
	ld hl,0e15eh		;8857   ; cuanto le falta al reloj 0
	ld (hl),03ch		;885a   ; 60 cuadros en "ACTIVISION"
	ret			;885c
turna_los_marcadores:		; Acabada una partida de dos, ensena por turno los puntos de cada uno
	ld a,(0e088h)		;885d   ; el juego: 0, sin reloj
	or a			;8860   ; el juego sin tiempo no lleva dinero
	ret z			;8861
	ld a,(0e084h)		;8862   ; 1, dos jugadores
	or a			;8865
	call nz,cambia_de_jugador		;8866   ; el otro jugador
	jp pinta_sueldo		;8869   ; y su dinero
recorre_bloques:		; HL = cuantos bloques y seis bytes por bloque: HL, DE, A y B para la rutina IX
	ld b,(hl)			;886c   ; cuantos
	inc hl			;886d
L_886E:
	push bc			;886e
	ld e,(hl)			;886f
	inc hl			;8870
	ld d,(hl)			;8871   ; el primer valor
	push de			;8872
	inc hl			;8873
	ld e,(hl)			;8874
	inc hl			;8875
	ld d,(hl)			;8876   ; DE
	inc hl			;8877
	ld a,(hl)			;8878   ; A
	inc hl			;8879
	ld b,(hl)			;887a   ; B
	inc hl			;887b
	ex (sp),hl			;887c   ; HL, y el puntero a la pila
	ld iy,L_8885		;887d   ; la vuelta
	push iy		;8881
	jp (ix)		;8883   ; a la rutina
L_8885:
	pop hl			;8885
	pop bc			;8886
	djnz L_886E		;8887   ; el bloque siguiente
	ret			;8889

; ----------------------------------------------------------------------
; ===== SE ACABA EL TIEMPO: EL OBRERO SE HUNDE Y VUELVE A SALIR =====
; ----------------------------------------------------------------------
se_hunde:		; Un punto menos del obrero cada cuatro cuadros
	ld hl,0e138h		;888a   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	set 7,(hl)		;888d   ; los sprites que tapan, delante
	ld a,004h		;888f   ; cada cuatro cuadros
	ld (0e15dh),a		;8891   ; cada cuanto va el reloj 0
	ld hl,0e112h		;8894   ; lo hundido que esta el obrero
	inc (hl)			;8897   ; un punto mas hundido
	ld a,025h		;8898   ; 37 puntos: ya no se ve
	cp (hl)			;889a
	jp nz,pon_tapaderas		;889b   ; aun no
	ld hl,vuelve_a_salir		;889e
	call cambia_rutina		;88a1   ; lo siguiente: volver a salir
	ld a,020h		;88a4   ; dentro de 32 cuadros
	ld (0e15eh),a		;88a6   ; cuanto le falta al reloj 0
	call calla_melodias		;88a9   ; callado
	ld hl,0e092h		;88ac   ; las vidas
	dec (hl)			;88af   ; una vida menos
	jp z,sin_vidas		;88b0   ; era la ultima
	jr pinta_vidas		;88b3   ; ensena las que quedan
vuelve_a_salir:		; Con la melodia de subir
	ld a,013h		;88b5   ; el sonido 19
	call pon_sonido		;88b7
	ld hl,sube		;88ba
	call cambia_rutina		;88bd   ; ahora, a subir
	ret			;88c0
da_vueltas:		; El obrero gira sobre si mismo
	ld a,(0e109h)		;88c1   ; las vueltas que quedan
	dec a			;88c4
	and 003h		;88c5   ; cuatro sentidos
	ld (0e105h),a		;88c7   ; el que mira
	ld (0e109h),a		;88ca   ; las vueltas que quedan
	jp obrero_quieto		;88cd   ; y su dibujo
pinta_vidas:		; Las vidas que quedan, sin contar la que se juega
	ld de,01410h		;88d0   ; la casilla
	ld a,(0e088h)		;88d3   ; el juego
	or a			;88d6
	jr nz,L_88DC		;88d7
	xor a			;88d9   ; sin tiempo no hay vidas: un 0
	jr L_88E6		;88da
L_88DC:
	ld a,(0e092h)		;88dc   ; las vidas
	dec a			;88df   ; una menos
	cp 009h		;88e0   ; hasta nueve
	jr c,L_88E6		;88e2
	ld a,009h		;88e4
L_88E6:
	jp pinta_cifra_pequena		;88e6
sube:		; Un punto mas del obrero cada cuatro cuadros
	ld hl,0e112h		;88e9   ; lo hundido que esta el obrero
	dec (hl)			;88ec   ; un punto menos hundido
	ld a,000h		;88ed
	cp (hl)			;88ef
	jr nz,pon_tapaderas		;88f0   ; aun no
	call calla_melodias		;88f2   ; callado
	ld hl,sigue_la_partida		;88f5
	call cambia_rutina		;88f8   ; lo siguiente: seguir la partida
	ld a,001h		;88fb
	ld (0e15dh),a		;88fd   ; un cuadro
	ld hl,0ad37h		;8900
	ld (0e178h),hl		;8903   ; el reloj del obrero, a esperar el mando
	ld a,001h		;8906
	ld (0e176h),a		;8908   ; cada cuadro
	xor a			;890b
	ld (0e105h),a		;890c   ; hacia donde mira el obrero
	jp obrero_quieto		;890f   ; mirando arriba
pon_tapaderas:		; La altura de los doce sprites que tapan al obrero
	ld bc,(0e112h)		;8912   ; lo hundido que esta
	ld de,(0e2b7h)		;8916   ; la Y del obrero
	ld hl,0e2d7h		;891a   ; los doce sprites
	ld b,004h		;891d   ; de cuatro en cuatro
	ld a,e			;891f
	add a,c			;8920
	sub 028h		;8921
	call cuatro_y		;8923
	add a,010h		;8926   ; cuatro a la misma altura
	ld b,004h		;8928   ; 16 puntos mas abajo
	call cuatro_y		;892a
	add a,008h		;892d   ; ocho mas
	ld b,004h		;892f
cuatro_y:		; La misma Y para B sprites
	ld (hl),a			;8931   ; la Y
	inc hl			;8932
	inc hl			;8933
	inc hl			;8934
	inc hl			;8935
	djnz cuatro_y		;8936
	ret			;8938

; ----------------------------------------------------------------------
; ===== QUE PLANTA SALE =====
; ----------------------------------------------------------------------
elige_planta:		; BC, HL se conservan; IX = los datos de la planta del piso E13A
	push hl			;8939
	push bc			;893a
	ld a,(0e13bh)		;893b   ; el ultimo piso
	or a			;893e   ; un solo piso
	jr z,L_896C		;893f
	ld c,007h		;8941   ; al azar entre ocho
	ld b,a			;8943
	ld a,(0e119h)		;8944   ; el nivel
	and 00fh		;8947
	jr nz,L_894D		;8949
	ld c,003h		;894b   ; niveles 1 a 8: solo entre las cuatro primeras
L_894D:
	ld a,(0e13ah)		;894d   ; el piso
	ld de,0ad1fh		;8950   ; plantas de abajo
	ld hl,0e12ch		;8953   ; la ultima, para no repetirla
	or a			;8956
	jr z,L_8975		;8957   ; el primer piso
	ld hl,0e12dh		;8959   ; la ultima de arriba
	ld de,0ad0fh		;895c   ; plantas de arriba
	cp b			;895f
	jr z,L_8975		;8960   ; el ultimo piso
	ld de,0ad2fh		;8962   ; plantas de en medio
	ld hl,0e12eh		;8965   ; la ultima de en medio
	ld c,003h		;8968   ; solo cuatro
	jr L_8975		;896a
L_896C:
	ld hl,0ad07h		;896c   ; un solo piso: niveles 1 a 4
	ld a,(0e091h)		;896f   ; una para el 1 y el 2, otra para el 3 y el 4
	dec a			;8972
	jr L_897D		;8973
L_8975:
	ld a,r		;8975   ; al azar
	and c			;8977
	cp (hl)			;8978   ; la misma que la ultima vez
	jr z,L_8975		;8979   ; otra
	ld (hl),a			;897b   ; se apunta
	ex de,hl			;897c
L_897D:
	sla a		;897d   ; dos bytes por planta
	ld c,a			;897f
	ld b,000h		;8980
	add hl,bc			;8982
	ld c,(hl)			;8983
	inc hl			;8984
	ld b,(hl)			;8985
	push bc			;8986   ; su direccion
	pop ix		;8987
	pop bc			;8989   ; a IX
	pop hl			;898a
	ret			;898b

; ----------------------------------------------------------------------
; ===== EL EDIFICIO ACABADO: LOS SEGUNDOS QUE SOBRAN Y EL ASCENSOR =====
; ----------------------------------------------------------------------
cobra_segundos:		; Un segundo menos y diez centavos mas, hasta que no quede ninguno
	ld a,(0e088h)		;898c   ; el juego: 0, sin reloj
	or a			;898f   ; el juego sin tiempo no cobra
	jr z,espera_ascensor		;8990
	ld hl,(0e080h)		;8992   ; segundos, decenas y minutos
	ld de,(0e081h)		;8995   ; las decenas de segundo
	adc hl,de		;8999
	jp z,espera_ascensor		;899b   ; no queda nada
	ld hl,0e138h		;899e   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	set 6,(hl)		;89a1   ; sin cambiar de musica
	call un_segundo_menos		;89a3   ; un segundo menos
	ld a,007h		;89a6   ; el sonido 7
	call pon_sonido		;89a8
	ld hl,01000h		;89ab   ; 10 centavos
	ld de,0e08dh		;89ae   ; los centavos del marcador
	call suma_dinero		;89b1   ; al dinero
	ld hl,0e16bh		;89b4   ; el reloj 3: el plano
	set 7,(hl)		;89b7   ; el plano, sin parpadeo
	ld hl,0e16dh		;89b9   ; cuanto le falta al reloj 3
	ld (hl),001h		;89bc   ; y sigue en el cuadro siguiente
	jp pinta_dinero		;89be
espera_ascensor:		; Cuenta acabada: 32 cuadros y se va
	ld a,020h		;89c1   ; ensena el dinero
	ld (0e168h),a		;89c3   ; cuanto le falta al ascensor
	ld hl,se_va_el_ascensor		;89c6
	ld (0e169h),hl		;89c9   ; la rutina del ascensor
	ret			;89cc
se_va_el_ascensor:		; Empieza la melodia y el ascensor sube
	ld hl,08d97h		;89cd   ; lo siguiente: subir
	ld (0e169h),hl		;89d0   ; la rutina del ascensor
	xor a			;89d3
	ld a,001h		;89d4   ; en marcha y cada cuadro
	ld (0e167h),a		;89d6   ; cada cuanto va el ascensor
	ld (0e168h),a		;89d9   ; cuanto le falta al ascensor
	ld a,003h		;89dc   ; el sonido 3
	call pon_sonido		;89de
	ld hl,0e16bh		;89e1   ; el reloj 3: el plano
	set 7,(hl)		;89e4
	ld hl,0e138h		;89e6   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	res 6,(hl)		;89e9   ; la musica puede volver a cambiar
	ret			;89eb

; ----------------------------------------------------------------------
; ===== EL TIEMPO =====
; ----------------------------------------------------------------------
corre_el_tiempo:		; Reloj 0 jugando: un cuadro menos; al llegar a cero, el obrero se hunde
	ld a,(0e088h)		;89ec   ; el juego: 0, sin reloj
	or a			;89ef   ; el juego sin tiempo
	jp z,un_cuadro_menos		;89f0   ; no corre
	ld hl,(0e080h)		;89f3   ; segundos, decenas y minutos
	ld de,(0e081h)		;89f6   ; las decenas de segundo
	or a			;89fa
	adc hl,de		;89fb
	jp nz,un_cuadro_menos		;89fd   ; queda algo
	ld a,(0e175h)		;8a00   ; el reloj 5: el obrero
	bit 5,a		;8a03
	ret nz			;8a05   ; a medio paso entre dos vigas: espera
	ld a,064h		;8a06   ; el reloj, a 1:00
	ld (0e07fh),a		;8a08   ; los cuadros del segundo
	xor a			;8a0b
	ld (0e080h),a		;8a0c   ; los segundos
	ld (0e081h),a		;8a0f   ; las decenas de segundo
	ld (0e161h),a		;8a12   ; las vigas se paran
	ld a,001h		;8a15   ; un minuto
	ld (0e082h),a		;8a17   ; los minutos
	ld hl,0e07ch		;8a1a   ; bit 5, el obrero parado; bit 6, el boton sigue apretado
	set 5,(hl)		;8a1d   ; El obrero no se mueve
	ld hl,empieza_a_hundirse		;8a1f
	call cambia_rutina		;8a22   ; lo siguiente
	ld a,019h		;8a25
	ld (0e15eh),a		;8a27   ; dentro de 25 cuadros
	ld a,004h		;8a2a   ; el sonido 4
	call pon_sonido		;8a2c
	ret			;8a2f
empieza_a_hundirse:		; Un cuadro despues
	xor a			;8a30
	ld (0e112h),a		;8a31   ; aun sin hundir
	ld hl,se_hunde		;8a34
	call cambia_rutina		;8a37
	ld hl,da_vueltas		;8a3a   ; El obrero gira
	ld (0e178h),hl		;8a3d   ; la rutina del obrero
	ld a,002h		;8a40   ; cada dos cuadros
	ld (0e176h),a		;8a42   ; cada cuanto va el obrero
	call calla_melodias		;8a45
	ld a,012h		;8a48   ; el sonido 18
	call pon_sonido		;8a4a
	ret			;8a4d
sin_vidas:		; El jugador se queda sin vidas
	ld a,(0e018h)		;8a4e   ; las vidas del otro
	or a			;8a51
	jr z,fin_de_la_partida		;8a52   ; tampoco: se acabo
	xor a			;8a54   ; sigue el otro
	ld (0e15ch),a		;8a55   ; el tiempo, parado
	ld hl,0e138h		;8a58   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	set 2,(hl)		;8a5b   ; en el cuadro siguiente se monta su edificio
	jr sigue_la_partida		;8a5d
fin_de_la_partida:		; Vuelve el letrero; con el boton se empieza de cero
	ld hl,0e16bh		;8a5f   ; el reloj 3: el plano
	set 7,(hl)		;8a62
	ld a,006h		;8a64   ; el letrero
	ld (0e15dh),a		;8a66   ; cada cuanto va el reloj 0
	ld de,rueda_el_letrero		;8a69   ; otra vez al reloj 0
	ld (0e15fh),de		;8a6c   ; la rutina del reloj 0
	ld de,turna_los_marcadores		;8a70   ; el reloj 3
	ld (0e16eh),de		;8a73   ; turna los marcadores de los dos
	ld a,080h		;8a77
	ld (0e16ch),a		;8a79   ; cada 128 cuadros
	ld (0e30ah),a		;8a7c   ; desde ahora, el boton empieza de cero
	ret			;8a7f
sigue_la_partida:		; El obrero ya esta arriba: el tiempo y las vigas, en marcha
	ld hl,corre_el_tiempo		;8a80
	call cambia_rutina		;8a83
	ld hl,0e07ch		;8a86   ; bit 5, el obrero parado; bit 6, el boton sigue apretado
	res 5,(hl)		;8a89   ; El obrero se mueve
	ld hl,0e161h		;8a8b   ; el reloj 1: las vigas
	set 0,(hl)		;8a8e   ; las vigas
	ld hl,0e138h		;8a90   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	res 7,(hl)		;8a93   ; fuera las tapaderas
	ld hl,01b50h		;8a95   ; borra de la VRAM los sprites que sobran
	ld de,00030h		;8a98
	xor a			;8a9b
	call rellena_vram		;8a9c
	jp pinta_reloj		;8a9f   ; y ensena el 1:00
un_cuadro_menos:		; El segundo del juego son 61 cuadros: cuenta de 60 a -1. A 50 Hz va igual, asi que alli el tiempo cunde mas
	ld a,0ffh		;8aa2
	ld hl,0e07fh		;8aa4   ; los cuadros del segundo
	dec (hl)			;8aa7   ; un cuadro
	cp (hl)			;8aa8
	ret nz			;8aa9   ; aun no
	ld (hl),03ch		;8aaa
un_segundo_menos:		; Descuenta un segundo y pinta el reloj
	ld a,(0e080h)		;8aac   ; los segundos
	or a			;8aaf
	jr nz,L_8ABF		;8ab0   ; no es en punto
	ld a,(0e081h)		;8ab2   ; las decenas
	or a			;8ab5
	jr z,L_8ABC		;8ab6   ; al llegar a cada minuto
	cp 003h		;8ab8   ; y a cada medio
	jr nz,L_8ABF		;8aba
L_8ABC:
	call otra_musica		;8abc   ; cambia la musica
L_8ABF:
	ld hl,0e080h		;8abf   ; los segundos
	ld a,0ffh		;8ac2
	dec (hl)			;8ac4   ; un segundo
	cp (hl)			;8ac5
	jr nz,L_8AE3		;8ac6   ; no hay que llevarse
	ld (hl),009h		;8ac8   ; 9 y uno a las decenas
	inc hl			;8aca
	dec (hl)			;8acb
	cp (hl)			;8acc
	jr nz,L_8ADB		;8acd
	ld (hl),005h		;8acf   ; 5 y uno a los minutos
	inc hl			;8ad1
	dec (hl)			;8ad2
pinta_reloj:		; Las tres cifras grandes: minutos, decenas y segundos
	ld a,(0e082h)		;8ad3   ; minutos
	ld c,000h		;8ad6   ; en la primera casilla
	call pinta_cifra		;8ad8
L_8ADB:
	ld a,(0e081h)		;8adb   ; decenas
	ld c,001h		;8ade
	call pinta_cifra		;8ae0
L_8AE3:
	ld a,(0e080h)		;8ae3   ; segundos
	ld c,002h		;8ae6
	jr pinta_cifra		;8ae8
otra_musica:		; La siguiente de las cuatro musicas (sonidos 8 a 11), cada medio minuto
	ld hl,0e138h		;8aea   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	bit 6,(hl)		;8aed   ; mientras se cobran los segundos, no
	ret nz			;8aef
	ld hl,0e114h		;8af0   ; cual de las cuatro melodias
	inc (hl)			;8af3   ; el siguiente
	ld a,003h		;8af4
	and (hl)			;8af6
	add a,008h		;8af7   ; del 8 al 11
	call pon_sonido		;8af9
	ret			;8afc
pinta_cifra:		; La cifra A en la casilla C del reloj, de 24 x 16 puntos: contorno en los caracteres y relleno en un sprite
	ld hl,0e138h		;8afd   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	bit 0,(hl)		;8b00   ; en el juego sin tiempo, siempre 0:00
	jr z,L_8B05		;8b02
	xor a			;8b04
L_8B05:
	ld e,a			;8b05   ; 64 bytes por cifra
	ld d,000h		;8b06
	ld b,006h		;8b08
L_8B0A:
	sla e		;8b0a
	rl d		;8b0c
	djnz L_8B0A		;8b0e
	ld hl,0ea6ah		;8b10   ; las cifras grandes
	add hl,de			;8b13
	ex de,hl			;8b14
	ld b,000h		;8b15
	sla c		;8b17   ; 16 puntos por casilla
	sla c		;8b19
	sla c		;8b1b
	sla c		;8b1d
	push bc			;8b1f
	jr z,L_8B26		;8b20
	ld a,008h		;8b22   ; y ocho de los dos puntos
	add a,c			;8b24
	ld c,a			;8b25
L_8B26:
	ld hl,01518h		;8b26   ; su sitio en los dibujos
	add hl,bc			;8b29
	ld b,010h		;8b2a
	call copia_a_vram		;8b2c   ; la mitad de arriba
	ld bc,00100h		;8b2f
	add hl,bc			;8b32
	ld b,010h		;8b33   ; la de abajo
	call copia_a_vram		;8b35
	ld hl,03fa0h		;8b38   ; los sprites F4, F8 y FC: el relleno gris
	pop bc			;8b3b
	sla c		;8b3c
	add hl,bc			;8b3e
	ld b,020h		;8b3f   ; 32 bytes
	call copia_a_vram		;8b41
	ret			;8b44
pinta_cifra_pequena:		; La cifra A (10, una raya; 11 y 12, para los jugadores), de cinco puntos, en los dibujos de DE
	ld hl,08b5bh		;8b45   ; la tabla
	or a			;8b48
	jr z,L_8B54		;8b49   ; la primera
	ld b,a			;8b4b
	push de			;8b4c
	ld de,00005h		;8b4d   ; cinco bytes por cifra
L_8B50:
	add hl,de			;8b50
	djnz L_8B50		;8b51
	pop de			;8b53
L_8B54:
	ex de,hl			;8b54
	ld b,005h		;8b55   ; cinco lineas
	call copia_a_vram		;8b57
	ret			;8b5a

; ----------------------------------------------------------------------
; DATOS cifras_pequenas: Trece dibujos de cinco lineas: 0 a 9, la raya y dos
;   mas para el numero del jugador
;   0x8b5b..0x8b9c  (65 bytes)
DATA_cifras_pequenas:
	defb 00fh,01bh,036h,06ch,0f8h	; 8b5b
	defb 00eh,01ch,018h,030h,0f8h	; 8b60
	defb 00fh,003h,03eh,060h,0f8h	; 8b65
	defb 00fh,003h,01eh,00ch,0f8h	; 8b6a
	defb 009h,013h,03eh,00ch,018h	; 8b6f
	defb 00fh,018h,03eh,00ch,0f8h	; 8b74
	defb 00fh,018h,03eh,06ch,0f8h	; 8b79
	defb 00fh,003h,006h,00ch,018h	; 8b7e
	defb 00fh,01bh,03eh,06ch,0f8h	; 8b83
	defb 00fh,01bh,01eh,00ch,0f8h	; 8b88
	defb 000h,000h,000h,000h,000h	; 8b8d
	defb 007h,00ch,018h,030h,03ch	; 8b92
	defb 03ch,00ch,018h,030h,0e0h	; 8b97

; ======================================================================
; CODIGO 0x8b9c..0x8bed  (81 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PIEZAS DE LA PANTALLA =====
; ----------------------------------------------------------------------
diagonal_de_caracteres:		; El mismo caracter B veces, cada uno una fila mas abajo y una columna a la izquierda, con el color A
	push bc			;8b9c
	push af			;8b9d
	push de			;8b9e
L_8B9F:
	push bc			;8b9f
	push hl			;8ba0
	call vram_para_escribir_de		;8ba1   ; el dibujo es siempre el mismo
	ld b,008h		;8ba4
	otir		;8ba6   ; a la VRAM
	ld hl,000f8h		;8ba8   ; ocho lineas
	add hl,de			;8bab   ; 31 caracteres mas alla: abajo a la izquierda
	ex de,hl			;8bac
	pop hl			;8bad
	pop bc			;8bae
	djnz L_8B9F		;8baf
	pop de			;8bb1   ; otra vez arriba
	pop af			;8bb2
	pop bc			;8bb3
	ld hl,02000h		;8bb4   ; ahora los colores: 0x2000 mas alla
	add hl,de			;8bb7
	ex de,hl			;8bb8
	ld h,a			;8bb9   ; el color
L_8BBA:
	push bc			;8bba
	push hl			;8bbb
	call vram_para_escribir_de		;8bbc
	ld b,008h		;8bbf
L_8BC1:
	out (c),h		;8bc1   ; las ocho lineas
	djnz L_8BC1		;8bc3
	ld hl,000f8h		;8bc5   ; y el siguiente, igual
	add hl,de			;8bc8
	ex de,hl			;8bc9
	pop hl			;8bca
	pop bc			;8bcb
	djnz L_8BBA		;8bcc
	ret			;8bce
columna_roja:		; B filas de dos caracteres de rojo oscuro, desde DE: la pared
	push bc			;8bcf
	call vram_para_escribir_de		;8bd0
	ld b,010h		;8bd3   ; 16 bytes: dos caracteres
	ld a,066h		;8bd5   ; rojo sobre rojo
	call rellena_corto		;8bd7
	ld hl,00100h		;8bda   ; una fila mas abajo
	add hl,de			;8bdd
	ex de,hl			;8bde
	pop bc			;8bdf
	djnz columna_roja		;8be0
	ret			;8be2
rellena_corto:		; B bytes de la VRAM, desde DE, con A
	ex af,af'			;8be3   ; A, aparte
	call vram_para_escribir_de		;8be4
	ex af,af'			;8be7   ; el otro A
L_8BE8:
	out (c),a		;8be8   ; al VDP
	djnz L_8BE8		;8bea
	ret			;8bec

; ----------------------------------------------------------------------
; DATOS cunas: Los dos triangulos de las esquinas (el resto queda de paso)
;   0x8bed..0x8bfd  (16 bytes)
DATA_cunas:
	defb 000h,001h,003h,007h,00fh,01fh,03fh,07fh	; 8bed  ......?.
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 8bf5  ........

; ======================================================================
; CODIGO 0x8bfd..0x8d0a  (269 bytes)
; ======================================================================


tapa_el_primero:		; El primer piso no tiene pasarela a la izquierda: esquina negra y pared cerrada
	ld a,(0e13ah)		;8bfd   ; el piso
	or a			;8c00
	ret nz			;8c01   ; los demas, abiertos
	ld ix,08b9ch		;8c02   ; cinco diagonales
	ld hl,09a3bh		;8c06
	call recorre_bloques		;8c09
	ld de,02800h		;8c0c   ; la pared de la izquierda
	ld b,00bh		;8c0f   ; once filas
	call columna_roja		;8c11
	ld bc,00738h		;8c14   ; siete filas, la primera de 56 bytes
	ld de,02000h		;8c17   ; los colores de arriba a la izquierda
L_8C1A:
	push bc			;8c1a
	ld b,c			;8c1b
	xor a			;8c1c   ; todo transparente: se ve el negro
	call rellena_corto		;8c1d
	pop bc			;8c20
	ld a,c			;8c21   ; ocho bytes menos
	sub 008h		;8c22
	ld c,a			;8c24
	ld hl,00100h		;8c25   ; una fila mas abajo
	add hl,de			;8c28
	ex de,hl			;8c29
	djnz L_8C1A		;8c2a
	ret			;8c2c
tapa_el_ultimo:		; El ultimo piso no tiene pasarela a la derecha: lo mismo en la otra esquina
	ld a,(0e13bh)		;8c2d   ; el ultimo piso
	ld hl,0e13ah		;8c30   ; el piso que se ve
	cp (hl)			;8c33
	ret nz			;8c34   ; los demas, abiertos
	ld ix,08b9ch		;8c35   ; otras cinco diagonales
	ld hl,09a5ah		;8c39
	call recorre_bloques		;8c3c
	ld de,021f0h		;8c3f   ; la pared de la derecha
	ld b,00dh		;8c42   ; trece filas
	call columna_roja		;8c44
	ld bc,00808h		;8c47   ; ocho filas, la primera de 8 bytes
	ld de,030f8h		;8c4a   ; los colores de abajo a la derecha
L_8C4D:
	push bc			;8c4d
	ld b,c			;8c4e
	xor a			;8c4f   ; transparente
	call rellena_corto		;8c50
	pop bc			;8c53
	ld a,c			;8c54   ; ocho bytes mas
	add a,008h		;8c55
	ld c,a			;8c57
	ld hl,000f8h		;8c58   ; una fila mas abajo y un caracter a la izquierda
	add hl,de			;8c5b
	ex de,hl			;8c5c
	djnz L_8C4D		;8c5d
	ret			;8c5f
vram_para_escribir_de:		; Direccion DE de la VRAM para escribir; deja C en el puerto de datos
	ld c,099h		;8c60
	out (c),e		;8c62
	ld a,d			;8c64
	or 040h		;8c65   ; bit 6: para escribir
	out (c),a		;8c67   ; al VDP
	ld c,098h		;8c69
	ret			;8c6b
vram_para_escribir_hl:		; Lo mismo con HL
	ld c,099h		;8c6c
	out (c),l		;8c6e
	ld a,h			;8c70
	or 040h		;8c71   ; bit 6: para escribir
	out (c),a		;8c73   ; al VDP
	ld c,098h		;8c75
	ret			;8c77
vram_para_leer:		; Direccion DE de la VRAM para leer
	ld c,099h		;8c78
	out (c),e		;8c7a   ; sin el bit 6
	out (c),d		;8c7c
	ld c,098h		;8c7e
	ret			;8c80

; ----------------------------------------------------------------------
; ===== EL ASCENSOR =====
; Reloj 2. Bits de +0: 3, el obrero dentro; 6, abajo del todo, esperando; 7, a ras de las vigas. E10A es lo hundido que esta: de 01, a ras,
; a 2E, fuera de la vista. Trae al obrero, baja en cuanto sale de el y vuelve a por el cuando todas las vigas estan en su sitio.
; ----------------------------------------------------------------------
ascensor_abajo:		; Espera abajo hasta que todo el edificio este en su sitio
	bit 6,(ix+000h)		;8c81   ; abajo del todo
	jr z,ascensor_llega		;8c85   ; recien montado el piso, sube sin mirar nada
	ld a,(0e137h)		;8c87   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	bit 0,a		;8c8a   ; falta alguna viga del piso
	ret z			;8c8c
	bit 1,a		;8c8d   ; y alguna del edificio
	ret z			;8c8f   ; no
	ld a,(0e175h)		;8c90   ; el reloj 5: el obrero
	bit 5,a		;8c93   ; a medio paso
	ret nz			;8c95
ascensor_llega:		; Sube un punto cada tres cuadros, con el obrero o a buscarlo
	ld a,(0e13ah)		;8c96   ; el piso que se ve
	ld hl,0e14ah		;8c99   ; y el del ascensor
	cp (hl)			;8c9c
	ret nz			;8c9d   ; no es este
	ld hl,0e10ah		;8c9e   ; lo hundido que esta el ascensor
	dec (hl)			;8ca1   ; un punto mas arriba
	ld de,08d93h		;8ca2   ; los colores del techo del ascensor
	ld (0e02ch),de		;8ca5   ; de paso
	ld a,(hl)			;8ca9
	cp 001h		;8caa   ; a ras de las vigas
	jp nz,pinta_ascensor		;8cac   ; aun no
	ld hl,0e175h		;8caf   ; el reloj 5: el obrero
	set 0,(hl)		;8cb2   ; el reloj del obrero, en marcha
	set 7,(ix+000h)		;8cb4   ; se puede entrar y salir
	ld hl,08d12h		;8cb8   ; lo siguiente: irse en cuanto salga
	call cambia_rutina		;8cbb
	ld (ix+002h),001h		;8cbe   ; cuantos faltan
	ld hl,0e175h		;8cc2   ; el reloj 5: el obrero
	set 0,(hl)		;8cc5
	bit 3,(ix+000h)		;8cc7   ; iba el obrero dentro
	ret z			;8ccb   ; no
	ld hl,0e175h		;8ccc   ; el reloj 5: el obrero
	res 5,(hl)		;8ccf   ; El obrero ya puede moverse
	ld a,(0e137h)		;8cd1   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	bit 1,a		;8cd4   ; el edificio entero, bien
	jr nz,edificio_acabado		;8cd6
	ret			;8cd8
edificio_acabado:		; El obrero, en el ascensor, con todas las vigas en su sitio
	ld hl,0e15ch		;8cd9   ; el tiempo, parado
	ld (hl),000h		;8cdc
	ld hl,0e175h		;8cde   ; El obrero
	ld (hl),000h		;8ce1
	ld hl,0e170h		;8ce3   ; el tornillo de premio
	set 7,(hl)		;8ce6
	ld a,09ah		;8ce8   ; el ascensor, abajo del todo
	ld (0e10ah),a		;8cea   ; lo hundido que esta el ascensor
	ld hl,0898ch		;8ced   ; lo siguiente: cobrar los segundos
	ld (0e169h),hl		;8cf0   ; la rutina del ascensor
	ld hl,0e080h		;8cf3   ; uno mas, porque la cuenta empieza quitando
	inc (hl)			;8cf6
	ld a,080h		;8cf7   ; El obrero, abajo de la pantalla
	ld (0e2b7h),a		;8cf9   ; la Y del obrero
	ld de,0e29bh		;8cfc   ; dos sprites para el techo del ascensor
	ld hl,08d0ah		;8cff
	ld bc,00008h		;8d02
	ldir		;8d05
	jp calla_y_pinta		;8d07   ; callado

; ----------------------------------------------------------------------
; DATOS sprites_del_techo: Y, X, dibujo y color de los dos sprites del techo
;   del ascensor que se va
;   0x8d0a..0x8d12  (8 bytes)
DATA_sprites_del_techo:
	defb 0a0h,048h,0e0h,006h	; 8d0a
	defb 0b1h,048h,0f0h,000h	; 8d0e

; ======================================================================
; CODIGO 0x8d12..0x8d8f  (125 bytes)
; ======================================================================


ascensor_baja:		; El obrero ha salido: se hunde un punto cada tres cuadros, y se queda si el edificio esta acabado
	bit 7,(ix+000h)		;8d12   ; a ras
	jr z,L_8D1E		;8d16
	ld a,(0e137h)		;8d18   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	bit 1,a		;8d1b   ; el edificio, acabado: espera al obrero
	ret nz			;8d1d
L_8D1E:
	ld a,(0e13ah)		;8d1e   ; el piso que se ve
	ld hl,0e14ah		;8d21   ; y el del ascensor
	cp (hl)			;8d24
	ret nz			;8d25   ; no es este
	bit 3,(ix+000h)		;8d26   ; El obrero dentro: espera
	ret nz			;8d2a
	ld hl,0e10ah		;8d2b   ; lo hundido que esta el ascensor
	inc (hl)			;8d2e   ; un punto mas hundido
	ld de,08d8fh		;8d2f   ; los colores del hueco
	ld (0e02ch),de		;8d32   ; de paso
	ld a,(hl)			;8d36
	cp 02eh		;8d37   ; fuera de la vista
	jr nz,pinta_ascensor		;8d39   ; aun no
	set 6,(ix+000h)		;8d3b   ; abajo del todo
	ld hl,08c81h		;8d3f   ; y a esperar
	call cambia_rutina		;8d42
	ld (ix+002h),001h		;8d45   ; cuantos faltan
	ret			;8d49
pinta_ascensor:		; Coloca su sprite y repasa la fila de puntos que cambia
	push hl			;8d4a
	bit 3,(ix+000h)		;8d4b   ; El obrero, dentro
	jr z,L_8D56		;8d4f
	add a,07fh		;8d51   ; sube y baja con el
	ld (0e2b7h),a		;8d53   ; la Y del obrero
L_8D56:
	pop hl			;8d56
	ld a,(hl)			;8d57   ; lo hundido que esta
	add a,097h		;8d58
	ld (0e2b3h),a		;8d5a   ; la Y de sus sprites
	ld a,(hl)			;8d5d
	cp 010h		;8d5e
	ret nc			;8d60   ; a partir de 16 no hay nada que repintar
	ld d,a			;8d61
	srl d		;8d62
	srl d		;8d64
	srl d		;8d66
	and 007h		;8d68   ; la fila de caracteres
	ld e,a			;8d6a
	ld hl,03330h		;8d6b   ; los colores del ascensor
	add hl,de			;8d6e
	ld de,(0e02ch)		;8d6f   ; cuatro caracteres
	ld b,004h		;8d73
L_8D75:
	push bc			;8d75
	call vram_para_escribir_hl		;8d76
	ld a,(de)			;8d79   ; el color de esa linea
	out (c),a		;8d7a   ; al VDP
	nop			;8d7c   ; tiempo para el VDP
	nop			;8d7d   ; tiempo para el VDP
	ld bc,00008h		;8d7e   ; el caracter siguiente
	add hl,bc			;8d81
	inc de			;8d82
	pop bc			;8d83
	djnz L_8D75		;8d84
	res 7,(ix+000h)		;8d86   ; a medio camino: ni a ras ni abajo
	res 6,(ix+000h)		;8d8a   ; abajo del todo
	ret			;8d8e

; ----------------------------------------------------------------------
; DATOS colores_ascensor: Los colores de una linea de cuatro caracteres: los
;   del hueco y los del techo del ascensor
;   0x8d8f..0x8d97  (8 bytes)
DATA_colores_ascensor:
	defb 088h,098h,098h,068h	; 8d8f
	defb 0bbh,0bbh,0bbh,06bh	; 8d93

; ======================================================================
; CODIGO 0x8d97..0x8e15  (126 bytes)
; ======================================================================


ascensor_se_va:		; Sube con el obrero hasta salirse por arriba y pasa al edificio siguiente
	xor a			;8d97
	ld (0e105h),a		;8d98   ; El obrero, de frente
	ld a,009h		;8d9b
	ld (0e2a2h),a		;8d9d   ; el color del techo
	ld (ix+001h),002h		;8da0   ; cada dos cuadros
	ld hl,0e10ah		;8da4   ; lo hundido que esta el ascensor
	dec (hl)			;8da7   ; un punto mas arriba
	ld a,010h		;8da8   ; hasta 16
	cp (hl)			;8daa
	jp c,columna_del_ascensor		;8dab   ; aun no
	ld hl,0e138h		;8dae   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	set 2,(hl)		;8db1   ; se monta otro edificio
	ret			;8db3
columna_del_ascensor:		; Pinta la linea nueva y mueve los tres sprites
	ld a,0bbh		;8db4   ; amarillo: el ascensor
	ld (0e02ch),a		;8db6   ; de paso
	ld a,(hl)			;8db9
	ld hl,02030h		;8dba   ; su columna
	call linea_de_cuatro		;8dbd
	ld a,088h		;8dc0   ; y ocho colores por debajo, rojo: el hueco
	ld (0e02ch),a		;8dc2   ; de paso
	ld a,(0e10ah)		;8dc5   ; lo hundido que esta el ascensor
	add a,00eh		;8dc8   ; catorce lineas mas abajo
	ld hl,02028h		;8dca
	call linea_de_cuatro		;8dcd
	call vram_para_escribir_hl		;8dd0   ; el borde
	ld a,099h		;8dd3
	nop			;8dd5   ; tiempo para el VDP
	nop			;8dd6   ; tiempo para el VDP
	out (c),a		;8dd7   ; al VDP
	ld a,(0e10ah)		;8dd9   ; lo hundido que esta el ascensor
	sub 001h		;8ddc
	ld (0e2b3h),a		;8dde   ; la Y del techo
	sub 019h		;8de1
	ld (0e2b7h),a		;8de3   ; la del obrero
	add a,020h		;8de6
	ld (0e29fh),a		;8de8   ; la Y del segundo trozo del techo
	ld hl,01b2ch		;8deb
	call vram_para_escribir_hl		;8dee   ; y a la VRAM el sprite del ascensor
	ld a,(0e2b3h)		;8df1   ; la Y del ascensor
	out (c),a		;8df4   ; al VDP
	ret			;8df6
linea_de_cuatro:		; La linea A de cuatro caracteres seguidos, del color E02C
	ld d,a			;8df7
	srl d		;8df8
	srl d		;8dfa
	srl d		;8dfc
	and 007h		;8dfe   ; la fila de caracteres
	ld e,a			;8e00
	add hl,de			;8e01
	ld b,004h		;8e02
L_8E04:
	call vram_para_escribir_hl		;8e04   ; cuatro
	ld a,(0e02ch)		;8e07   ; de paso
	out (c),a		;8e0a   ; al VDP
	nop			;8e0c   ; tiempo para el VDP
	nop			;8e0d   ; tiempo para el VDP
	ld de,00008h		;8e0e
	add hl,de			;8e11   ; el caracter siguiente
	djnz L_8E04		;8e12
	ret			;8e14

; ----------------------------------------------------------------------
; DATOS viga_ascensor: El ascensor es para el obrero una viga de pie mas, la
;   0x18, fija
;   0x8e15..0x8e1f  (10 bytes)
DATA_viga_ascensor:
	defb 066h,000h,030h,013h,000h,000h,001h,058h,090h,000h	; 8e15  f.0....X..

; ======================================================================
; CODIGO 0x8e1f..0x9048  (553 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PIEZAS PEQUENAS DE LAS VIGAS =====
; ----------------------------------------------------------------------
tapa_la_raya:		; Cuatro lineas de colores enteras: borra la raya que separa dos vigas
	inc hl			;8e1f
	ld b,007h		;8e20   ; siete lineas
	ld a,0ffh		;8e22   ; sin dibujo
	call bytes_iguales		;8e24
	ld de,00008h		;8e27   ; el caracter siguiente
	add hl,de			;8e2a
	ld b,007h		;8e2b
	call bytes_iguales		;8e2d
	ld de,000f7h		;8e30   ; y dos en la fila de debajo
	add hl,de			;8e33
	call ocho_iguales		;8e34
	ld de,00008h		;8e37
	add hl,de			;8e3a
	call ocho_iguales		;8e3b
	ret			;8e3e
ocho_iguales:		; Ocho bytes iguales en HL
	ld b,008h		;8e3f
bytes_iguales:		; B bytes iguales en HL
	ex de,hl			;8e41
	ex af,af'			;8e42   ; A, aparte
	call vram_para_escribir_de		;8e43
	ex af,af'			;8e46   ; el otro A
	ex de,hl			;8e47
L_8E48:
	out (c),a		;8e48   ; al VDP
	nop			;8e4a   ; deja tiempo al VDP
	nop			;8e4b   ; tiempo para el VDP
	push af			;8e4c
	pop af			;8e4d
	djnz L_8E48		;8e4e
	ret			;8e50

; ----------------------------------------------------------------------
; ===== DE CASILLA A SITIO =====
; ----------------------------------------------------------------------
y_de_la_casilla:		; HL = la Y en el piso de la fila de la casilla A: 16 puntos por fila
	call columna_y_fila		;8e51
	and 0f0h		;8e54   ; la cifra alta de la tabla
	ld h,000h		;8e56
	ld l,a			;8e58
	ret			;8e59
vram_de_la_casilla:		; HL = donde estan en la VRAM los dibujos de la casilla A
	ld b,000h		;8e5a   ; la primera pagina
	cp 020h		;8e5c
	jr c,L_8E6E		;8e5e
	cp 040h		;8e60
	jr nc,L_8E6A		;8e62
	sub 020h		;8e64   ; 32 casillas por tercio
	ld b,006h		;8e66   ; seis paginas mas alla: el segundo tercio
	jr L_8E6E		;8e68
L_8E6A:
	sub 040h		;8e6a
	ld b,00ch		;8e6c   ; doce paginas: el tercero
L_8E6E:
	ld e,a			;8e6e
	sla e		;8e6f   ; dos bytes por casilla
	ld d,000h		;8e71
	ld hl,09914h		;8e73   ; la tabla
	add hl,de			;8e76
	ld e,(hl)			;8e77
	inc hl			;8e78
	ld a,(hl)			;8e79   ; la pagina
	add a,b			;8e7a   ; mas la del tercio
	ld d,a			;8e7b
	ex de,hl			;8e7c   ; en HL
	ret			;8e7d
x_de_la_casilla:		; HL = la X en el piso de la columna de la casilla A: 24 puntos por columna y 16 de margen
	call columna_y_fila		;8e7e   ; fila y columna
	ld hl,00010h		;8e81   ; el margen
	and 00fh		;8e84   ; la columna
	ret z			;8e86   ; la primera
	ld b,a			;8e87
	ld de,00018h		;8e88
L_8E8B:
	add hl,de			;8e8b   ; 24 puntos
	djnz L_8E8B		;8e8c   ; por cada columna
	ret			;8e8e
columna_y_fila:		; A = el byte de la tabla 0x9981: fila arriba, columna abajo
	ld d,000h		;8e8f
	ld e,a			;8e91
	ld hl,09981h		;8e92   ; la tabla
	add hl,de			;8e95
	ld a,(hl)			;8e96
	ret			;8e97

; ----------------------------------------------------------------------
; ===== MONTAR UN EDIFICIO =====
; ----------------------------------------------------------------------
otro_edificio:		; Le toca al otro jugador, si tiene vidas; y el edificio siguiente del que juegue
	call cambia_de_jugador		;8e98   ; el otro
	ld a,(0e092h)		;8e9b   ; las vidas
	or a			;8e9e   ; sin vidas, o no lo hay
	call z,cambia_de_jugador		;8e9f   ; vuelve el de antes
siguiente_edificio:		; Sube el nivel, sortea sus plantas y coloca al obrero en un piso
	ld hl,0e137h		;8ea2   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	res 2,(hl)		;8ea5
	ld hl,03f40h		;8ea7   ; el sprite E8: la raya roja del arco iris del letrero
	ld de,0ed8ch		;8eaa
	ld b,008h		;8ead
	call copia_a_vram		;8eaf
	ld hl,0e090h		;8eb2   ; el nivel, en BCD
	ld a,(hl)			;8eb5
	inc a			;8eb6
	daa			;8eb7   ; del 99 pasa al 00
	ld (hl),a			;8eb8
	inc hl			;8eb9
	inc (hl)			;8eba   ; y en binario
	call reglas_del_nivel		;8ebb   ; cuantos pisos, que vigas y si hay plano
	ld a,(0e138h)		;8ebe   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	bit 1,a		;8ec1   ; en la presentacion, ni sueldo ni dinero
	jr nz,L_8ECB		;8ec3
	call sueldo_del_nivel		;8ec5   ; lo que vale un tornillo en este nivel
	call pinta_sueldo		;8ec8   ; y el dinero
L_8ECB:
	call pinta_quien_juega		;8ecb   ; quien juega
	ld de,0e161h		;8ece   ; los relojes 1 a 5, como al empezar
	ld hl,09767h		;8ed1
	ld bc,00019h		;8ed4
	ldir		;8ed7   ; 25 bytes
	ld de,0e287h		;8ed9   ; los sprites
	ld hl,09780h		;8edc
	ld bc,00050h		;8edf
	ldir		;8ee2   ; ochenta bytes
	xor a			;8ee4
	ld (0e105h),a		;8ee5   ; El obrero, de frente
	call obrero_quieto		;8ee8   ; su dibujo
	ld a,02eh		;8eeb   ; el ascensor, abajo del todo
	ld (0e10ah),a		;8eed   ; lo hundido que esta el ascensor
	ld a,003h		;8ef0
	call pon_sonido		;8ef2   ; la melodia de llegar
	ld a,00ch		;8ef5   ; la columna 12 de las 24 de la casilla
	ld (0e0fah),a		;8ef7   ; el punto de la casilla, en X
	ld a,008h		;8efa   ; la fila 8 de las 16
	ld (0e0f9h),a		;8efc   ; el punto de la casilla, en Y
	ld hl,000c4h		;8eff   ; su X en el piso
	ld (0e0fbh),hl		;8f02   ; la X del obrero en el piso
	ld hl,00098h		;8f05   ; su Y
	ld (0e0fdh),hl		;8f08   ; la Y del obrero en el piso
	ld hl,0e0f0h		;8f0b   ; la casilla de la izquierda del ascensor
	ld (0e0f7h),hl		;8f0e   ; la casilla del obrero
	call pon_tiempo		;8f11   ; el tiempo
	ld hl,0e14ch		;8f14   ; a cero
	ld (hl),000h		;8f17   ; ningun piso mirado
	ld hl,00000h		;8f19
	ld (0e144h),hl		;8f1c   ; como va cada piso
	ld (0e146h),hl		;8f1f   ; los pisos 3 y 4
	xor a			;8f22
	ld (0e137h),a		;8f23   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	ld (0e13ah),a		;8f26   ; el primer piso
	ld a,00fh		;8f29
	ld (0e110h),a		;8f2b   ; nadie lee E110
	ld bc,001a2h		;8f2e
	call escribe_registro		;8f31   ; pantalla apagada: va a tardar
	ld bc,(0e13ah)		;8f34   ; el piso que se ve
	inc b			;8f38   ; tantas plantas como pisos
	ld hl,01b80h		;8f39   ; las copias de los pisos, en la VRAM
L_8F3C:
	push bc			;8f3c
	push hl			;8f3d
	call elige_planta		;8f3e   ; la planta de este piso
	call guarda_planta		;8f41   ; sus vigas, a la VRAM
	ld hl,0e13ah		;8f44   ; el piso que se ve
	inc (hl)			;8f47   ; el piso siguiente
	pop hl			;8f48
	pop bc			;8f49
	ld de,000beh		;8f4a   ; 190 bytes por piso
	add hl,de			;8f4d
	djnz L_8F3C		;8f4e
	ld a,(0e13bh)		;8f50   ; el ultimo piso
	ld hl,0e3c8h		;8f53   ; al azar
	and (hl)			;8f56   ; cero, uno o dos
	ld (0e13ah),a		;8f57   ; el piso del ascensor y del obrero
	ld (0e14ah),a		;8f5a   ; el piso del ascensor
	ld a,(0e13bh)		;8f5d   ; el ultimo piso
	inc a			;8f60   ; un tornillo de premio por piso
	ld (0e129h),a		;8f61   ; los premios que quedan en el edificio
	jp monta_piso		;8f64   ; y a verlo
pon_tiempo:		; El tiempo del edificio: tantas decenas de segundo por piso
	ld a,001h		;8f67   ; el segundo empieza ya
	ld (0e07fh),a		;8f69   ; los cuadros del segundo
	ld c,000h		;8f6c   ; desde el nivel 16, diez segundos menos cada cuatro niveles
	ld a,(0e091h)		;8f6e   ; el nivel
	sub 010h		;8f71
	jr c,L_8F7A		;8f73   ; hasta el 15, nada
	srl a		;8f75
	srl a		;8f77
	ld c,a			;8f79
L_8F7A:
	ld a,(0e089h)		;8f7a   ; doce o nueve, segun el juego
	ld hl,0e139h		;8f7d   ; 1, sin plano
	bit 0,(hl)		;8f80
	jr z,L_8F86		;8f82   ; con plano, el tiempo entero
	sub 002h		;8f84   ; sin plano, veinte segundos menos
L_8F86:
	sub c			;8f86   ; lo de los niveles altos
	cp 004h		;8f87   ; cuatro como poco
	jp m,L_8F90		;8f89
	jr c,L_8F90		;8f8c
	jr L_8F92		;8f8e
L_8F90:
	ld a,004h		;8f90
L_8F92:
	ld bc,(0e13ah)		;8f92   ; el piso que se ve
	inc b			;8f96   ; por cada piso
	ld c,a			;8f97   ; las decenas de cada uno
	xor a			;8f98
L_8F99:
	add a,c			;8f99
	djnz L_8F99		;8f9a
	ld c,000h		;8f9c   ; ningun minuto todavia
	ld b,a			;8f9e   ; a cero esta: B no se usa
L_8F9F:
	sub 006h		;8f9f   ; seis decenas, un minuto
	jr c,L_8FA6		;8fa1
	inc c			;8fa3   ; un minuto mas
	jr L_8F9F		;8fa4
L_8FA6:
	add a,006h		;8fa6   ; lo que sobra: las decenas
	ld (0e081h),a		;8fa8   ; a su sitio
	ld a,c			;8fab   ; los minutos
	ld (0e082h),a		;8fac   ; y a su sitio
	xor a			;8faf
	ld (0e080h),a		;8fb0   ; cero segundos
	ret			;8fb3
cambia_de_jugador:		; Los diez bytes de la partida, por los del que espera
	ld de,0e02ch		;8fb4   ; lo de quien juega, aparte
	ld hl,0e08ah		;8fb7   ; el dinero
	ld bc,0000ah		;8fba   ; diez bytes
	ldir		;8fbd
	ld de,0e08ah		;8fbf   ; lo del que espera, en su sitio
	ld hl,0e010h		;8fc2   ; la partida del que espera
	ld bc,0000ah		;8fc5
	ldir		;8fc8
	ld de,0e010h		;8fca   ; y lo otro, a esperar
	ld hl,0e02ch		;8fcd   ; de paso
	ld bc,0000ah		;8fd0
	ldir		;8fd3
	ld hl,0e083h		;8fd5   ; y pasa al otro jugador
	ld a,(0e084h)		;8fd8   ; 1, dos jugadores
	xor (hl)			;8fdb   ; si son dos
	ld (hl),a			;8fdc
	ret			;8fdd

; ----------------------------------------------------------------------
; ===== LAS VIGAS DE UN PISO: DE LA VRAM A LA RAM =====
; Cada piso guarda 190 bytes en la VRAM, desde 0x1B80: cuantas vigas tumbadas y diez bytes de cada una; cuantas de pie y diez de cada una.
; Los diez bytes: +0 estado (bit 0, donde la quiere el plano: 0 al principio, 1 al final; bit 1, fija; bit 2, un solo agujero;
; bits 3 y 4, tornillo en cada agujero; bits 5 y 6, parada al principio o al final; bit 7, hacia el final); +1 cuadros hasta el paso
; siguiente; +2/+3 su sitio en los dibujos de la VRAM; +4 puntos que le quedan hasta el final; +5 todo su recorrido; +6 lo que mide;
; +7 la casilla donde empieza; +8/+9 su X (tumbadas) o su Y (de pie) en el piso.
; ----------------------------------------------------------------------
trae_vigas:		; Las del piso E13A
	ld hl,01b80h		;8fde
	ld a,(0e13ah)		;8fe1   ; el piso que se ve
	or a			;8fe4
	jr z,L_8FEE		;8fe5
	ld b,a			;8fe7
	ld de,000beh		;8fe8   ; 190 bytes por piso
L_8FEB:
	add hl,de			;8feb
	djnz L_8FEB		;8fec
L_8FEE:
	ld (0e13ch),hl		;8fee   ; donde se guardaran luego
	ld c,099h		;8ff1   ; para leer
	out (c),l		;8ff3
	out (c),h		;8ff5
	ld c,098h		;8ff7
	in b,(c)		;8ff9   ; cuantas tumbadas
	ld hl,0e17bh		;8ffb   ; a E17B
	ld (hl),b			;8ffe
	inc hl			;8fff
	call lee_vigas		;9000   ; sus diez bytes
	push hl			;9003
	in b,(c)		;9004   ; cuantas de pie
	ld hl,0e208h		;9006   ; a E208
	ld (hl),b			;9009
	inc hl			;900a
	call lee_vigas		;900b
	pop de			;900e
	xor a			;900f
	ld (0e111h),a		;9010   ; sin pasarelas
	ld a,(0e13bh)		;9013   ; el ultimo piso
	or a			;9016
	ret z			;9017   ; un solo piso: no las hay
	ld b,a			;9018
	ld a,(0e13ah)		;9019   ; el piso que se ve
	cp b			;901c
	jr z,L_902C		;901d   ; el ultimo no tiene la de subir
	ld hl,09048h		;901f   ; dos vigas fijas mas
	ld bc,00014h		;9022
	ldir		;9025
	ld hl,0e111h		;9027   ; cuantas pasarelas
	inc (hl)			;902a   ; una mas en cada lista
	inc (hl)			;902b
L_902C:
	ld a,(0e13ah)		;902c   ; el piso que se ve
	or a			;902f
	ret z			;9030   ; el primero no tiene la de bajar
	ld hl,0905ch		;9031   ; otras dos
	ld bc,00014h		;9034
	ldir		;9037
	ld hl,0e111h		;9039   ; cuantas pasarelas
	inc (hl)			;903c
	inc (hl)			;903d
	ret			;903e
lee_vigas:		; B vigas de diez bytes, de la VRAM a HL
	push bc			;903f
	ld b,00ah		;9040   ; diez bytes
	inir		;9042   ; de la VRAM
	pop bc			;9044
	djnz lee_vigas		;9045
	ret			;9047

; ----------------------------------------------------------------------
; DATOS pasarelas: Las vigas fijas que llevan de un piso a otro: dos (tumbada
;   y de pie) hacia el siguiente y dos hacia el anterior
;   0x9048..0x9070  (40 bytes)
DATA_pasarelas:
	defb 062h,00ch,0d0h,005h,002h,002h,028h,014h,0e8h,000h	; 9048  b.....(...
	defb 066h,00ah,0e0h,00fh,002h,002h,018h,04ah,048h,001h	; 9052  f......JH.
	defb 066h,009h,008h,00fh,001h,001h,018h,041h,068h,000h	; 905c  f......Ah.
	defb 062h,00bh,008h,005h,001h,001h,020h,00bh,018h,000h	; 9066  b..... ...

; ======================================================================
; CODIGO 0x9070..0x91ae  (318 bytes)
; ======================================================================


guarda_vigas:		; Las vigas del piso, a la VRAM HL: las pasarelas no se cuentan
	call vram_para_escribir_hl		;9070
	ld hl,0e17bh		;9073   ; las vigas tumbadas
	ld b,(hl)			;9076   ; cuantas tumbadas
	out (c),b		;9077
	inc hl			;9079
L_907A:
	push bc			;907a
	ld b,00ah		;907b   ; diez bytes cada una
	otir		;907d   ; a la VRAM
	pop bc			;907f
	djnz L_907A		;9080
	ld hl,0e208h		;9082   ; y las de pie
	ld b,(hl)			;9085
	out (c),b		;9086
	inc hl			;9088
L_9089:
	push bc			;9089
	ld b,00ah		;908a
	otir		;908c   ; a la VRAM
	pop bc			;908e
	djnz L_9089		;908f
	ret			;9091

; ----------------------------------------------------------------------
; ===== MONTAR UN PISO =====
; ----------------------------------------------------------------------
otro_piso:		; Guarda el que se deja y monta el E13A
	call calla		;9092   ; callado
	ld bc,001a2h		;9095   ; pantalla apagada
	call escribe_registro		;9098
	ld hl,(0e13ch)		;909b   ; donde se trajo
	call guarda_vigas		;909e
monta_piso:		; La pantalla entera del piso E13A
	ld hl,0e137h		;90a1   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	set 7,(hl)		;90a4   ; los sprites esperan
	call trae_vigas		;90a6   ; sus vigas
	ld ix,08042h		;90a9   ; los colores lisos
	ld hl,099dah		;90ad
	call recorre_bloques		;90b0
	ld a,0ffh		;90b3   ; el mapa, vacio
	ld (0e098h),a		;90b5   ; el mapa del piso
	ld de,0e099h		;90b8
	ld hl,0e098h		;90bb   ; el mapa del piso
	ld bc,0005eh		;90be   ; 95 casillas
	ldir		;90c1
	ld hl,09b90h		;90c3   ; los dibujos del marco
	call despliega_en_vram		;90c6
	ld hl,09cc0h		;90c9   ; sus colores
	call despliega_en_vram		;90cc
	ld de,017b8h		;90cf   ; un caracter vacio
	xor a			;90d2
	ld b,008h		;90d3
	call rellena_corto		;90d5
	ld a,(0e13ah)		;90d8   ; el piso que se ve
	ld hl,0e14ah		;90db   ; el del ascensor
	cp (hl)			;90de
	jr nz,L_90F6		;90df   ; no es este
	ld hl,0e0efh		;90e1   ; dos casillas del mapa para el ascensor
	ld (hl),018h		;90e4
	inc hl			;90e6
	ld (hl),018h		;90e7
	ld de,0e26dh		;90e9   ; la viga 0x18: siempre la misma
	ld hl,08e15h		;90ec
	ld bc,0000ah		;90ef
	ldir		;90f2
	jr L_911A		;90f4
L_90F6:
	ld a,066h		;90f6   ; sin ascensor: rojo por encima
	ld de,03328h		;90f8
	ld b,028h		;90fb
	call rellena_corto		;90fd
	ld a,066h		;9100
	ld de,03428h		;9102
	ld b,028h		;9105
	call rellena_corto		;9107
	ld hl,08c81h		;910a
	ld (0e169h),hl		;910d   ; espera abajo, por si se vuelve a su piso
	ld a,02dh		;9110
	ld (0e10ah),a		;9112   ; fuera de la vista
	add a,098h		;9115
	ld (0e2b3h),a		;9117   ; la Y del ascensor
L_911A:
	ld a,(0e090h)		;911a   ; el nivel, en BCD
	and 00fh		;911d   ; las unidades del nivel
	ld de,015b0h		;911f
	call pinta_cifra_pequena		;9122
	ld a,(0e090h)		;9125   ; el nivel, en BCD
	srl a		;9128   ; las decenas
	srl a		;912a
	srl a		;912c
	srl a		;912e
	ld de,015a8h		;9130
	call pinta_cifra_pequena		;9133
	ld a,(0e090h)		;9136   ; el nivel, en BCD
	cp 00ah		;9139
	jr c,L_913F		;913b
	ld a,00ah		;913d   ; el dibujo del papel sube con el nivel, hasta el 10
L_913F:
	ld b,a			;913f
	ld a,0a8h		;9140
	sub b			;9142
	ld e,a			;9143   ; su X
	ld a,0feh		;9144
	and b			;9146
	srl a		;9147
	ld c,a			;9149
	add a,0b0h		;914a
	ld d,a			;914c   ; y su Y
	ld a,b			;914d
	inc a			;914e   ; y mide el doble
	sla a		;914f
	sub c			;9151
	ld c,a			;9152
	call raya_invertida		;9153
	ld a,0b8h		;9156   ; el sprite del arco iris, en su sitio
	ld (0e293h),a		;9158   ; la Y del arco iris
	ld a,001h		;915b   ; el plano, quieto
	ld (0e16bh),a		;915d   ; el reloj 3: el plano
	call tapa_el_primero		;9160   ; la esquina de la izquierda
	call tapa_el_ultimo		;9163   ; la de la derecha
	call haz_mapa		;9166   ; el mapa de casillas
	call pinta_plano		;9169   ; el plano del piso
	ld a,(0e137h)		;916c   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	bit 6,a		;916f
	jr z,L_9190		;9171
	ld de,(0e115h)		;9173   ; viene de otro piso: entra por la otra pasarela
	ld hl,(0e0f7h)		;9177   ; la casilla del obrero
	add hl,de			;917a
	ld ix,0e175h		;917b   ; el reloj 5: el obrero
	call que_toca		;917f   ; en que viga cae
	ld a,(0e15ah)		;9182   ; lo que falta para el centro
	ld b,a			;9185
L_9186:
	ld de,vuelve_a_centrar		;9186   ; la vuelta de cada punto
	push de			;9189
	ld hl,(0e101h)		;918a   ; como corregir la X
	jp (hl)			;918d   ; punto a punto
vuelve_a_centrar:		; Vuelta de cada punto
	djnz L_9186		;918e   ; otro
L_9190:
	ld a,(0e138h)		;9190   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	bit 1,a		;9193   ; en la presentacion no hay vigas
	call z,pinta_vigas		;9195   ; las vigas
	ld hl,0e137h		;9198   ; montado
	res 6,(hl)		;919b
	call pinta_reloj		;919d   ; el reloj
	call pinta_vidas		;91a0   ; las vidas
	ld hl,0e137h		;91a3   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	res 7,(hl)		;91a6
	call coloca_al_obrero		;91a8   ; El obrero
	jp copia_a_la_pantalla		;91ab   ; y a la pantalla

; ----------------------------------------------------------------------
; DATOS sin_uso_91ae: 02 05 08 0B 0E 11: ninguna rutina lee esta tabla
;   0x91ae..0x91b4  (6 bytes)
DATA_sin_uso_91ae:
	defb 002h,005h,008h,00bh,00eh,011h	; 91ae

; ======================================================================
; CODIGO 0x91b4..0x92ce  (282 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== DE LA PLANTA DE LA ROM A LAS VIGAS =====
; Cada planta: tres cantidades de vigas tumbadas (niveles 1-8, 9-16 y 17 en adelante) y dos bytes por viga, y lo mismo con las de pie.
; Primer byte: bits 0-6, la casilla; bit 7, donde la quiere el plano. Segundo: bits 0-2, casillas de recorrido (0, fija);
; bits 3 y 4, casillas que mide; bits 7, 6 y 5: en cada grupo de niveles, si el plano es ese (0) o se sortea (1).
; ----------------------------------------------------------------------
escribe_vigas:		; Una lista: cuantas y sus diez bytes, a la VRAM
	ld c,098h		;91b4
	push ix		;91b6
	ld a,(0e119h)		;91b8   ; el grupo de niveles
	and 00fh		;91bb
	ld e,a			;91bd
	ld d,000h		;91be
	add ix,de		;91c0
	ld b,(ix+000h)		;91c2   ; cuantas de las que hay
	pop ix		;91c5
	inc ix		;91c7   ; la primera, tres bytes mas alla
	inc ix		;91c9
	inc ix		;91cb
	out (c),b		;91cd   ; a la VRAM
L_91CF:
	push bc			;91cf
	ld b,062h		;91d0   ; fija: cuenta como parada en las dos puntas
	ld a,(ix+001h)		;91d2   ; recorrido y largo
	and 007h		;91d5   ; sin recorrido
	jr z,L_91DB		;91d7
	ld b,0a0h		;91d9   ; se mueve: parada al principio y hacia el final
L_91DB:
	ld a,(ix+001h)		;91db   ; recorrido y largo
	and 018h		;91de   ; lo que mide
	cp 008h		;91e0   ; una casilla
	jr nz,L_91E6		;91e2
	set 2,b		;91e4   ; un solo agujero
L_91E6:
	ld a,(0e119h)		;91e6   ; los bits de este grupo de niveles
	and 0f0h		;91e9
	and (ix+001h)		;91eb   ; recorrido y largo
	jr nz,L_91F5		;91ee   ; a uno: al azar
	ld a,(ix+000h)		;91f0   ; a cero: el bit 7 de la planta
	jr L_91FB		;91f3
L_91F5:
	ld hl,0e3c8h		;91f5   ; el azar
	rlc (hl)		;91f8
	ld a,(hl)			;91fa
L_91FB:
	and 080h		;91fb   ; el bit 7 del numero al azar, que rota con cada viga
	rlc a		;91fd
	or b			;91ff   ; al bit 0 del estado
	out (c),a		;9200   ; +0
	ld a,(ix+000h)		;9202   ; casilla y punta
	and 07fh		;9205   ; la casilla
	ld b,a			;9207
	ld a,r		;9208   ; al azar, hasta 31 cuadros mas
	and 01fh		;920a
	add a,b			;920c
	out (c),a		;920d   ; +1: cuando empieza
	ld a,b			;920f
	call vram_de_la_casilla		;9210   ; donde estan sus dibujos en la VRAM
	out (c),l		;9213   ; +2 y +3
	out (c),h		;9215
	ld hl,0e02ch		;9217   ; E02C: 24 puntos por casilla en las tumbadas, 16 en las de pie
	ld a,(ix+001h)		;921a   ; el segundo byte de la planta
	and 007h		;921d
	jr z,L_9226		;921f   ; las casillas de recorrido
	ld b,a			;9221
	xor a			;9222
L_9223:
	add a,(hl)			;9223   ; por los puntos de cada una
	djnz L_9223		;9224   ; una vuelta por casilla
L_9226:
	or a			;9226
	jr z,L_922E		;9227   ; fija
	bit 3,(hl)		;9229
	jr nz,L_922E		;922b
	inc a			;922d   ; las de pie, un punto mas
L_922E:
	out (c),a		;922e   ; +4: todo por andar
	out (c),a		;9230   ; +5
	ld a,(ix+001h)		;9232   ; recorrido y largo
	and 018h		;9235   ; lo que mide
	srl a		;9237
	srl a		;9239
	srl a		;923b
	bit 3,(hl)		;923d   ; las de pie, en casillas
	jr z,L_9246		;923f
	ld b,a			;9241
	xor a			;9242   ; desde cero
L_9243:
	add a,(hl)			;9243   ; las tumbadas, en puntos
	djnz L_9243		;9244   ; una vuelta por casilla
L_9246:
	out (c),a		;9246   ; +6
	ld a,(ix+000h)		;9248   ; casilla y punta
	and 07fh		;924b
	out (c),a		;924d   ; +7: la casilla
	ld de,acaba_la_viga		;924f   ; donde sigue
	push de			;9252
	bit 3,(hl)		;9253
	jp nz,x_de_la_casilla		;9255   ; +8 y +9: la X de las tumbadas
	jp y_de_la_casilla		;9258   ; o la Y de las de pie
acaba_la_viga:		; Escribe HL y pasa a la viga siguiente
	out (c),l		;925b
	out (c),h		;925d
	inc ix		;925f   ; los dos bytes siguientes de la planta
	inc ix		;9261
	pop bc			;9263
	dec b			;9264   ; otra
	jp nz,L_91CF		;9265
	ret			;9268
es_pasarela:		; Con acarreo, si la viga IY es una pasarela: 1, la de bajar; 2, la de subir
	ld a,(iy+005h)		;9269   ; su recorrido, que en ellas es 1 o 2
	or a			;926c
	ret z			;926d
	cp 003h		;926e
	ret c			;9270   ; con acarreo
	or a			;9271
	ret			;9272
guarda_planta:		; La planta IX del piso, a la VRAM HL
	call vram_para_escribir_hl		;9273
	push ix		;9276
	ld a,018h		;9278   ; 24 puntos por casilla
	ld (0e02ch),a		;927a   ; de paso
	call escribe_vigas		;927d   ; las tumbadas
	pop ix		;9280
	ld e,(ix+002h)		;9282   ; las que hay en la ROM
	inc ix		;9285
	inc ix		;9287
	inc ix		;9289
	sla e		;928b   ; dos bytes por viga
	ld d,000h		;928d
	add ix,de		;928f
	ld a,010h		;9291   ; 16 puntos
	ld (0e02ch),a		;9293   ; de paso
	jp escribe_vigas		;9296   ; y las de pie

; ----------------------------------------------------------------------
; ===== CADA NIVEL =====
; ----------------------------------------------------------------------
reglas_del_nivel:		; Cuantos pisos, que vigas salen y si hay plano
	ld hl,0e119h		;9299   ; el grupo de niveles
	ld a,(0e091h)		;929c   ; el nivel
	cp 009h		;929f   ; 1 a 8
	jr c,L_92B2		;92a1
	ld de,092d6h		;92a3
	cp 011h		;92a6   ; 9 a 16
	jr c,L_92AE		;92a8
	ld (hl),022h		;92aa   ; 17 en adelante: el tercer grupo
	jr L_92B7		;92ac
L_92AE:
	ld (hl),041h		;92ae   ; el segundo
	jr L_92B7		;92b0
L_92B2:
	ld (hl),080h		;92b2   ; el primero
	ld de,092ceh		;92b4
L_92B7:
	dec a			;92b7   ; se repiten cada ocho
	and 007h		;92b8
	ld l,a			;92ba
	ld h,000h		;92bb
	add hl,de			;92bd
	ld a,(hl)			;92be
	and 00fh		;92bf   ; el ultimo piso
	ld (0e13bh),a		;92c1   ; el ultimo piso
	xor a			;92c4
	bit 7,(hl)		;92c5   ; bit 7
	jr z,L_92CA		;92c7
	inc a			;92c9
L_92CA:
	ld (0e139h),a		;92ca   ; a 1: vale cualquier sitio, no hay plano
	ret			;92cd

; ----------------------------------------------------------------------
; DATOS niveles_1_a_8: Un byte por nivel: bits 0-3, pisos menos uno; bit 7,
;   sin plano
;   0x92ce..0x92d6  (8 bytes)
DATA_niveles_1_a_8:
	defb 080h,000h,080h,000h,081h,001h,082h,002h	; 92ce  ........

; ----------------------------------------------------------------------
; DATOS niveles_9_en_adelante: Lo mismo, de ocho en ocho
;   0x92d6..0x92de  (8 bytes)
DATA_niveles_9_en_adelante:
	defb 081h,001h,002h,001h,081h,001h,001h,002h	; 92d6  ........

; ======================================================================
; CODIGO 0x92de..0x9482  (420 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MAPA DE CASILLAS =====
; ----------------------------------------------------------------------
haz_mapa:		; Apunta en cada casilla que viga la pisa en algun punto de su recorrido
	ld iy,0e17bh		;92de   ; las vigas tumbadas
	ld b,(iy+000h)		;92e2   ; las tumbadas
	ld a,(0e111h)		;92e5   ; con las pasarelas
	add a,b			;92e8
	ld b,a			;92e9
	inc iy		;92ea
	ld c,000h		;92ec
L_92EE:
	push bc			;92ee   ; la primera es la 0
	ld e,(iy+007h)		;92ef   ; la casilla donde empieza
	ld d,000h		;92f2
	ld hl,0e098h		;92f4   ; el mapa del piso
	add hl,de			;92f7
	xor a			;92f8
	bit 1,(iy+000h)		;92f9   ; fija
	jr nz,L_9302		;92fd
	ld a,(iy+005h)		;92ff   ; lo que recorre
L_9302:
	add a,(iy+006h)		;9302   ; mas lo que mide
L_9305:
	ld (hl),c			;9305   ; la casilla es suya
	inc hl			;9306
	sub 018h		;9307   ; 24 puntos menos
	jr z,L_930D		;9309
	jr nc,L_9305		;930b
L_930D:
	ld bc,0000ah		;930d   ; la viga siguiente
	add iy,bc		;9310
	pop bc			;9312
	inc c			;9313
	djnz L_92EE		;9314
	ld iy,0e208h		;9316   ; las de pie
	ld b,(iy+000h)		;931a   ; el estado de la viga
	inc iy		;931d
	ld c,00eh		;931f   ; la primera es la 0E
L_9321:
	push bc			;9321
	ld e,(iy+007h)		;9322   ; su casilla
	ld d,000h		;9325
	ld hl,0e098h		;9327   ; el mapa del piso
	add hl,de			;932a
	ld a,(iy+005h)		;932b   ; su recorrido
	srl a		;932e   ; en filas de 16 puntos
	srl a		;9330
	srl a		;9332
	srl a		;9334
	add a,(iy+006h)		;9336   ; mas las que mide
	ld b,a			;9339
	ld de,0000ah		;933a
L_933D:
	ld (hl),c			;933d   ; una casilla
	add hl,de			;933e   ; y la de debajo
	djnz L_933D		;933f
	ld bc,0000ah		;9341   ; la viga siguiente
	add iy,bc		;9344
	pop bc			;9346
	inc c			;9347
	djnz L_9321		;9348
	ret			;934a

; ----------------------------------------------------------------------
; ===== LOS TRES MENUS Y EL SUELDO =====
; ----------------------------------------------------------------------
elige_nivel:		; "LEVEL 1-3": empezar en el nivel 1, en el 9 o en el 17
	ld hl,00a68h		;934b   ; el sitio de las letras
	ld de,0ed14h		;934e   ; "LEVEL"
	ld b,038h		;9351   ; siete letras
	call copia_a_vram		;9353
	call tecla_nueva		;9356   ; espera una tecla
	or a			;9359
	ret z			;935a
	dec a			;935b   ; de F1 a F3
	cp 003h		;935c
	ret nc			;935e   ; STOP y ESC no valen
	ld (0e085h),a		;935f   ; se apunta
	ld hl,0e138h		;9362   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	res 1,(hl)		;9365   ; ya no es la presentacion
	ld hl,0a4a1h		;9367   ; lo siguiente: mover las vigas
	call cambia_rutina		;936a
	ld hl,0e094h		;936d   ; cuantos relojes corren
	ld (hl),006h		;9370   ; los seis relojes en marcha
	ld a,(0e085h)		;9372   ; la opcion de nivel
	or a			;9375
	jr z,empieza_el_nivel_1		;9376   ; F1: sigue el nivel 1, que ya esta montado
	call pon_nivel_de_salida		;9378   ; F2 o F3
	ld bc,001a2h		;937b
	call escribe_registro		;937e
	call borra_el_menu		;9381
	jp siguiente_edificio		;9384   ; y se monta el que toca
empieza_el_nivel_1:		; Lo que faltaba por pintar
	call borra_el_menu		;9387
	ld a,003h		;938a   ; la melodia de llegar
	call pon_sonido		;938c
	jp pinta_vigas		;938f   ; las vigas
borra_el_menu:		; Los 88 bytes de los dibujos del menu
	ld hl,00a60h		;9392
	ld de,00058h		;9395
	ld a,000h		;9398
	call rellena_vram		;939a
	ret			;939d
pon_nivel_de_salida:		; El nivel de antes del que se va a jugar, en binario y en BCD
	ld a,(0e085h)		;939e   ; la opcion
	ld e,a			;93a1
	ld d,000h		;93a2
	ld hl,0a9d1h		;93a4   ; 0, 8 o 16
	add hl,de			;93a7
	ld a,(hl)			;93a8
	ld (0e091h),a		;93a9   ; el nivel
	ld (0e017h),a		;93ac   ; para el otro jugador tambien
	ld de,00003h		;93af
	add hl,de			;93b2   ; tres mas alla: 00, 08 o 16 en BCD
	ld a,(hl)			;93b3
	ld (0e090h),a		;93b4   ; el nivel, en BCD
	ld (0e016h),a		;93b7   ; el nivel del otro, en BCD
	ret			;93ba
sueldo_del_nivel:		; Lo que vale un tornillo: la base y un aumento por cada nivel
	call base_del_sueldo		;93bb   ; la base
	ld a,(0e091h)		;93be   ; el nivel
	dec a			;93c1
	ret z			;93c2   ; el nivel 1 va sin aumento
	ld b,a			;93c3   ; tantos aumentos como niveles
L_93C4:
	push bc			;93c4
	ld hl,(0e086h)		;93c5   ; el aumento
	ld de,0e08fh		;93c8   ; dolares y centavos
	call suma_dinero		;93cb
	pop bc			;93ce
	djnz L_93C4		;93cf
	ret			;93d1
base_del_sueldo:		; Con 120 segundos, 2,50 y 1,25 por nivel; con 90, 5 y 1,75
	ld hl,00005h		;93d2   ; 5,00 dolares
	ld de,07501h		;93d5   ; 1,75
	ld a,(0e088h)		;93d8   ; el juego
	cp 002h		;93db
	jr z,L_93E5		;93dd
	ld hl,05002h		;93df   ; 2,50
	ld de,02501h		;93e2   ; 1,25
L_93E5:
	ld (0e08eh),hl		;93e5   ; la base
	ld (0e086h),de		;93e8   ; el aumento
	ret			;93ec
elige_tiempo:		; "TIME 1-3": sin reloj ni dinero, 120 segundos por piso o 90
	ld hl,00a68h		;93ed   ; el sitio de las letras
	ld de,0ed94h		;93f0   ; "TIME", sobre "PLAYERS"
	ld b,020h		;93f3
	call copia_a_vram		;93f5
	ld hl,00a88h		;93f8
	ld de,0ed34h		;93fb
	ld b,018h		;93fe
	call copia_a_vram		;9400
	call tecla_nueva		;9403   ; espera una tecla
	or a			;9406
	ret z			;9407
	dec a			;9408
	cp 003h		;9409   ; de F1 a F3
	ret nc			;940b
	ld hl,elige_nivel		;940c   ; lo siguiente: el nivel
	call cambia_rutina		;940f
	ld (0e088h),a		;9412   ; el juego
	or a			;9415
	jr z,juego_sin_reloj		;9416   ; F1: sin reloj
	cp 001h		;9418   ; F2
	ld a,00ch		;941a   ; doce decenas por piso
	jr z,L_9420		;941c
	ld a,009h		;941e   ; F3: nueve
L_9420:
	ld (0e089h),a		;9420   ; las decenas de segundo por piso
	call base_del_sueldo		;9423   ; lo que vale un tornillo
	ld a,003h		;9426
	ld (0e092h),a		;9428   ; tres vidas
	call pon_tiempo		;942b   ; el tiempo
	call pinta_reloj		;942e   ; el reloj
	call pinta_vidas		;9431   ; las vidas
	call pinta_sueldo		;9434   ; y el sueldo
	jp pinta_dinero		;9437   ; y el dinero
juego_sin_reloj:		; El reloj se ve siempre a 0:00
	ld hl,0e138h		;943a   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	set 0,(hl)		;943d
	ret			;943f
elige_jugadores:		; "PLAYERS 1-2"
	call tecla_nueva		;9440   ; espera una tecla
	or a			;9443
	ret z			;9444
	dec a			;9445
	cp 002h		;9446   ; F1 o F2
	ret nc			;9448
	ld (0e084h),a		;9449   ; 1, dos jugadores
	or a			;944c
	jr z,L_9454		;944d   ; uno solo
	ld a,003h		;944f
	ld (0e018h),a		;9451   ; tres vidas tambien para el segundo
L_9454:
	ld hl,elige_tiempo		;9454   ; lo siguiente: el tiempo
	call cambia_rutina		;9457
	call pinta_quien_juega		;945a   ; el numero del jugador
	jp borra_el_menu		;945d
tecla_nueva:		; La tecla recien pulsada; si no la hay, vuelve a donde llamaron a quien llama
	ld hl,0e07eh		;9460   ; bit 0, la tecla sigue apretada
	call tecla_del_jugador		;9463
	cp 00fh		;9466
	jp z,L_9472		;9468   ; ninguna
	bit 0,(hl)		;946b   ; sigue apretada
	jr nz,L_9474		;946d
	set 0,(hl)		;946f   ; esta ya cuenta como vista
	ret			;9471
L_9472:
	res 0,(hl)		;9472   ; la proxima sera nueva
L_9474:
	pop de			;9474   ; se salta una vuelta
	ret			;9475
tecla_del_jugador:		; A = la tecla de funcion de quien juega
	ld a,(0e083h)		;9476   ; a quien le toca
	or a			;9479
	ld a,(0e008h)		;947a   ; el primero
	ret z			;947d
	ld a,(0e00dh)		;947e   ; el segundo
	ret			;9481

; ----------------------------------------------------------------------
; DATOS cifras_grandes_rle: Las diez cifras del reloj, desplegadas en EA6A: 32
;   bytes del contorno y 32 del sprite que lo rellena de gris
;   0x9482..0x967f  (509 bytes)
DATA_cifras_grandes_rle:
	defb 004h,000h,043h,003h,004h,008h,005h,000h,041h,0f0h,008h,000h,041h,07fh,003h,000h	; 9482  ..C.....A...A...
	defb 045h,002h,004h,008h,010h,0e0h,004h,000h,044h,007h,00fh,01ch,038h,005h,070h,042h	; 9492  E.......D...8.pB
	defb 07fh,07fh,005h,000h,042h,0feh,0feh,005h,00eh,044h,01ch,038h,0f0h,0e0h,008h,000h	; 94a2  ....B....D.8....
	defb 041h,001h,006h,000h,044h,002h,004h,008h,010h,005h,000h,049h,07fh,000h,000h,020h	; 94b2  A...D......I... 
	defb 040h,080h,000h,020h,0c0h,005h,000h,04ah,001h,001h,000h,001h,003h,007h,00fh,01fh	; 94c2  @.. ...J........
	defb 07fh,07fh,005h,000h,04bh,07eh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,000h,0e0h,0c0h	; 94d2  ....K~..........
	defb 007h,000h,042h,003h,01ch,006h,000h,052h,0f0h,000h,000h,006h,000h,000h,001h,000h	; 94e2  ..B....R........
	defb 000h,07fh,000h,000h,018h,060h,080h,008h,010h,0e0h,004h,000h,043h,007h,00fh,01ch	; 94f2  .....`......C...
	defb 003h,000h,045h,003h,00fh,03eh,07fh,07fh,005h,000h,04bh,0feh,0feh,00eh,00eh,03eh	; 9502  ..E..>....K....>
	defb 0f8h,0e0h,080h,000h,0f0h,0e0h,007h,000h,042h,001h,00eh,006h,000h,041h,0f0h,008h	; 9512  ........B....A..
	defb 000h,049h,07fh,000h,000h,0e0h,002h,004h,008h,010h,0e0h,004h,000h,043h,007h,00fh	; 9522  .I...........C..
	defb 00eh,005h,000h,043h,070h,07fh,07fh,005h,000h,04bh,0feh,0feh,00eh,00eh,07eh,0feh	; 9532  ...Cp....K....~.
	defb 01eh,03ch,078h,0f0h,0e0h,006h,000h,044h,001h,002h,004h,008h,00ah,000h,041h,07fh	; 9542  .<x....D......A.
	defb 003h,000h,041h,001h,003h,000h,045h,0c2h,004h,008h,010h,0e0h,004h,000h,047h,007h	; 9552  ..A...E.......G.
	defb 00eh,01ch,038h,070h,07fh,07fh,003h,000h,041h,001h,005h,000h,005h,00eh,046h,0feh	; 9562  ..8p....A.....F.
	defb 0feh,03ch,078h,0f0h,0e0h,007h,000h,042h,003h,004h,006h,000h,041h,0feh,003h,000h	; 9572  .<x....B....A...
	defb 041h,07fh,004h,000h,049h,07fh,000h,000h,0e0h,002h,004h,008h,010h,0e0h,004h,000h	; 9582  A...I...........
	defb 046h,007h,00fh,01ch,038h,07fh,07fh,003h,000h,042h,07fh,07fh,005h,000h,04bh,0feh	; 9592  F...8....B....K.
	defb 0feh,000h,000h,0feh,0feh,01eh,03ch,078h,0f0h,0e0h,007h,000h,042h,001h,002h,006h	; 95a2  ......<x....B...
	defb 000h,041h,0feh,003h,000h,041h,007h,004h,000h,049h,07fh,000h,000h,0e0h,002h,004h	; 95b2  .A...A...I......
	defb 008h,010h,0e0h,004h,000h,046h,007h,00fh,01eh,03ch,07fh,07fh,003h,078h,042h,07fh	; 95c2  .....F...<...xB.
	defb 07fh,005h,000h,04bh,0feh,0feh,000h,000h,0feh,0feh,01eh,01ch,038h,0f0h,0e0h,007h	; 95d2  ...K........8...
	defb 000h,042h,001h,01eh,006h,000h,044h,0e0h,000h,002h,004h,005h,000h,048h,01fh,000h	; 95e2  .B....D......H..
	defb 000h,008h,010h,020h,040h,080h,005h,000h,043h,007h,00fh,01eh,003h,000h,045h,001h	; 95f2  ... @...C.....E.
	defb 003h,007h,00fh,01fh,005h,000h,04ah,0feh,0feh,01eh,03eh,07ch,0f8h,0f0h,0e0h,0c0h	; 9602  ......J...>|....
	defb 080h,008h,000h,041h,001h,007h,000h,045h,0f0h,000h,002h,000h,00fh,004h,000h,049h	; 9612  ...A...E.......I
	defb 07fh,000h,000h,0e0h,000h,004h,008h,010h,0e0h,004h,000h,046h,007h,00fh,01eh,01ch	; 9622  ...........F....
	defb 01fh,03fh,003h,070h,042h,07fh,07fh,005h,000h,04bh,0feh,0feh,00eh,01eh,0fch,0fch	; 9632  .?.pB....K......
	defb 01ch,03ch,078h,0f0h,0e0h,007h,000h,042h,001h,002h,006h,000h,041h,0e0h,003h,000h	; 9642  .<x....B....A...
	defb 041h,07fh,004h,000h,049h,07fh,000h,000h,0c0h,002h,004h,008h,010h,0e0h,004h,000h	; 9652  A...I...........
	defb 046h,007h,00fh,01eh,03ch,07fh,07fh,003h,000h,042h,07fh,07fh,005h,000h,04bh,0feh	; 9662  F...<....B....K.
	defb 0feh,01eh,01eh,0feh,0feh,03eh,07ch,0f8h,0f0h,0e0h,003h,000h,000h	; 9672  .....>|......

; ======================================================================
; CODIGO 0x967f..0x9756  (215 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PANTALLA FIJA =====
; ----------------------------------------------------------------------
pantalla_fija:		; SCREEN 2, el marco, el letrero, los sprites y los relojes de la presentacion
	ld bc,00002h		;967f   ; SCREEN 2
	call escribe_registro		;9682
	ld bc,001e2h		;9685   ; registro 1
	call escribe_registro		;9688
	ld bc,003ffh		;968b   ; colores
	call escribe_registro		;968e
	ld bc,00403h		;9691   ; dibujos
	call escribe_registro		;9694
	ld bc,001a2h		;9697   ; pantalla apagada con interrupciones
	call escribe_registro		;969a
	ld a,r		;969d
	ld (0e114h),a		;969f   ; los sonidos 8 a 11 empiezan por cualquiera
	ld de,0e15ch		;96a2   ; el reloj 0: el tiempo
	ld hl,09762h		;96a5   ; el reloj 0, para el letrero
	ld bc,00005h		;96a8   ; cinco bytes
	ldir		;96ab
	call nombres_en_orden		;96ad   ; cada caracter, distinto
	ld hl,00282h		;96b0
	call vram_para_escribir_hl		;96b3
	ld hl,08b5bh		;96b6   ; las cifras pequenas, a los caracteres del dinero
	ld e,00ah		;96b9   ; diez
L_96BB:
	ld b,005h		;96bb   ; cinco lineas de la cifra y tres en blanco
	otir		;96bd   ; a la VRAM
	xor a			;96bf
	out (c),a		;96c0   ; al VDP
	out (c),a		;96c2   ; al VDP
	out (c),a		;96c4   ; al VDP
	dec e			;96c6
	jr nz,L_96BB		;96c7
	ld hl,002d8h		;96c9
	ld de,0ed04h		;96cc   ; el punto de los centavos y el dolar
	ld b,010h		;96cf
	call copia_a_vram		;96d1
	call pinta_sueldo		;96d4
	call pinta_dinero		;96d7   ; el dinero
	ld hl,09a79h		;96da
	call despliega_en_vram		;96dd   ; los dibujos de los sprites
	ld hl,09ac2h		;96e0
	call despliega_en_vram		;96e3
	ld hl,09b02h		;96e6
	call despliega_en_vram		;96e9
	ld hl,09b4fh		;96ec
	call despliega_en_vram		;96ef
	ld a,001h		;96f2
	ld (0e07bh),a		;96f4   ; cuadros con la palanca a medias
	ld (0e092h),a		;96f7   ; una vida: nadie juega aun
	call reloj_de_la_hora		;96fa   ; la hora sin tocar nada
	ld a,004h		;96fd
	ld (0e093h),a		;96ff   ; cuatro premios hasta la vida
	ld (0e019h),a		;9702   ; para los dos jugadores
	call calla_melodias		;9705   ; los sonidos, parados
	ld hl,03f60h		;9708   ; el sprite EC: la esquina roja del plano
	ld de,0ed84h		;970b
	ld b,008h		;970e
	call copia_a_vram		;9710
	ld hl,03f80h		;9713   ; el sprite F0: el lado claro del ascensor
	ld de,0ecf4h		;9716
	ld b,010h		;9719
	call copia_a_vram		;971b
	ld hl,03f00h		;971e
	ld de,0ecf4h		;9721
	ld b,008h		;9724
	call copia_a_vram		;9726
	ld a,002h		;9729
	ld (0e094h),a		;972b   ; solo dos relojes en la presentacion
	ld a,0f0h		;972e
	ld (0e12bh),a		;9730   ; uno de cada 16 tornillos
	ld hl,0e138h		;9733   ; la partida: bit 0, sin reloj; 1, presentacion; 2, otro edificio; 6, cobrando; 7, hundiendose
	ret			;9736
nombres_en_orden:		; La tabla de nombres: del 0 al 255 en cada tercio
	ld b,003h		;9737   ; tres tercios
	ld hl,01800h		;9739
L_973C:
	push bc			;973c
	push hl			;973d
	xor a			;973e
L_973F:
	push af			;973f
	push hl			;9740
	ld de,00001h		;9741   ; un solo byte
	call rellena_vram		;9744
	pop hl			;9747
	inc hl			;9748
	pop af			;9749
	inc a			;974a   ; 256
	jr nz,L_973F		;974b
	pop hl			;974d   ; el tercio siguiente
	ld de,00100h		;974e
	add hl,de			;9751
	pop bc			;9752
	djnz L_973C		;9753
	ret			;9755

; ----------------------------------------------------------------------
; DATOS sitios_de_los_relojes: Donde esta cada uno de los seis relojes
;   0x9756..0x9762  (12 bytes)
DATA_sitios_de_los_relojes:
	defw 0e15ch,0e161h,0e166h,0e16bh,0e170h,0e175h	; 9756

; ----------------------------------------------------------------------
; DATOS reloj_0: El letrero: en marcha, cada siete cuadros
;   0x9762..0x9767  (5 bytes)
DATA_reloj_0:
	defb 001h,007h,001h,0f0h,087h	; 9762

; ----------------------------------------------------------------------
; DATOS relojes_1_a_5: Como empiezan en cada edificio: vigas, ascensor, plano,
;   premio y el obrero
;   0x9767..0x9780  (25 bytes)
DATA_relojes_1_a_5:
	defb 001h,001h,005h,0a1h,0a4h	; 9767
	defb 009h,003h,040h,096h,08ch	; 976c
	defb 001h,020h,005h,033h,09eh	; 9771
	defb 000h,005h,005h,0a2h,0b6h	; 9776
	defb 001h,001h,0c4h,058h,0b1h	; 977b

; ----------------------------------------------------------------------
; DATOS sprites_de_salida: Los veinte sprites: Y, X, dibujo y color. Los ocho
;   ultimos son el obrero
;   0x9780..0x97d0  (80 bytes)
DATA_sprites_de_salida:
	defb 0a7h,018h,0f4h,00eh	; 9780
	defb 0a7h,030h,0f8h,00eh	; 9784
	defb 0a7h,040h,0fch,00eh	; 9788
	defb 0b1h,018h,0e8h,008h	; 978c
	defb 0afh,098h,0ech,006h	; 9790
	defb 0b1h,032h,000h,000h	; 9794
	defb 0b1h,032h,000h,000h	; 9798
	defb 0b1h,032h,000h,000h	; 979c
	defb 0b1h,032h,000h,000h	; 97a0
	defb 0a7h,028h,000h,000h	; 97a4
	defb 0a7h,032h,000h,000h	; 97a8
	defb 0a7h,028h,0f0h,00bh	; 97ac
	defb 0afh,034h,000h,00eh	; 97b0
	defb 000h,000h,004h,001h	; 97b4
	defb 000h,000h,008h,006h	; 97b8
	defb 000h,000h,00ch,00bh	; 97bc
	defb 000h,000h,010h,001h	; 97c0
	defb 000h,000h,014h,00fh	; 97c4
	defb 000h,000h,018h,00fh	; 97c8
	defb 000h,000h,01ch,006h	; 97cc

; ----------------------------------------------------------------------
; DATOS letras_rle: Desplegadas en ECF4: el punto y el dolar, "LEVEL",
;   "PLAYERS", "TIME", las cifras de los menus y cuatro sprites
;   0x97d0..0x987f  (175 bytes)
DATA_letras_rle:
	defb 047h,001h,003h,007h,00fh,01fh,03fh,07fh,007h,0ffh,003h,000h,047h,004h,03eh,048h	; 97d0  G.....?.....G.>H
	defb 07ch,024h,0f8h,040h,006h,000h,05ah,020h,000h,083h,083h,082h,083h,082h,082h,0f3h	; 97e0  |$.@..Z ........
	defb 0f3h,0c8h,0c8h,00ch,087h,007h,003h,0c3h,0c3h,04fh,04fh,0c8h,08eh,088h,008h,00fh	; 97f0  .........OO.....
	defb 00fh,006h,020h,043h,03ch,03ch,018h,005h,008h,042h,03eh,03eh,003h,000h,041h,03ch	; 9800  .. C<<...B>>..A<
	defb 004h,000h,049h,03ch,03ch,004h,00ch,004h,004h,03ch,03ch,003h,003h,002h,041h,003h	; 9810  ..I<<....<<...A.
	defb 003h,002h,041h,088h,004h,0c8h,061h,008h,00fh,00fh,008h,01ch,01ch,036h,036h,03eh	; 9820  ..A...a......66>
	defb 036h,036h,0d3h,0d3h,0d2h,0f3h,022h,022h,023h,023h,0ceh,0cbh,00bh,08bh,00bh,00eh	; 9830  66....""##......
	defb 0cbh,0c9h,03ch,03ch,020h,03ch,004h,004h,004h,03ch,04bh,004h,03ch,020h,020h,03ch	; 9840  ..<< <...<K.<  <
	defb 03ch,006h,00dh,01bh,016h,00fh,005h,000h,048h,002h,006h,000h,01eh,03eh,000h,0f9h	; 9850  <.......H....>..
	defb 0f9h,004h,020h,058h,021h,021h,0f3h,0f3h,043h,043h,042h,042h,0f2h,0f2h,019h,0b9h	; 9860  .. X!!..CCBB....
	defb 0f9h,0f9h,0e9h,049h,009h,009h,0f0h,0f0h,000h,0c0h,000h,000h,002h,0f0h,000h	; 9870  ...I...........

; ----------------------------------------------------------------------
; DATOS letrero_rle: Desplegado en EDBE: diez columnas de 17 lineas con
;   "ACTIVISION" y "Copyright 1985", y sus colores
;   0x987f..0x9914  (149 bytes)
DATA_letrero_rle:
	defb 046h,000h,0f8h,088h,081h,089h,0f9h,00eh,000h,04eh,0e7h,024h,0e7h,004h,004h,000h	; 987f  F........N.$....
	defb 000h,003h,007h,00dh,019h,03fh,061h,0c1h,003h,000h,04ah,0b6h,092h,09eh,002h,01eh	; 988f  .....?a...J.....
	defb 000h,000h,01fh,000h,03ch,003h,020h,047h,03ch,000h,002h,000h,072h,042h,042h,004h	; 989f  ....<. G<...rBB.
	defb 000h,042h,0ffh,080h,005h,088h,057h,000h,001h,001h,079h,049h,079h,008h,078h,000h	; 98af  .B....W...yIy.x.
	defb 000h,083h,086h,08ch,098h,0b0h,0e0h,0c0h,000h,002h,00fh,0e2h,022h,023h,004h,000h	; 98bf  ............"#..
	defb 04dh,0ffh,000h,08fh,088h,08fh,081h,08fh,000h,001h,083h,001h,001h,083h,004h,000h	; 98cf  M...............
	defb 042h,0f0h,000h,005h,011h,046h,000h,01eh,012h,01eh,002h,09eh,006h,000h,041h,0f1h	; 98df  B....F........A.
	defb 003h,011h,047h,0f1h,000h,03ch,024h,03ch,024h,03ch,006h,000h,04bh,010h,090h,050h	; 98ef  ..G..<$<$<..K..P
	defb 030h,010h,000h,078h,040h,078h,008h,078h,00bh,000h,00ah,018h,047h,006h,008h,00ah	; 98ff  0..x@x.x....G...
	defb 00ah,00ch,002h,005h,000h	; 990f

; ----------------------------------------------------------------------
; DATOS vram_por_casilla: Donde empiezan los dibujos de las 32 primeras
;   casillas; las demas, seis y doce paginas mas alla
;   0x9914..0x9956  (66 bytes)
DATA_vram_por_casilla:
	defw 00000h,00308h,00320h,00338h,00350h,00368h,00380h,00398h,003b0h,003c8h,003e0h	; 9914
	defw 004f8h,00510h,00528h,00540h,00558h,00570h,00588h,005a0h,005b8h,005d0h,005e8h	; 992a
	defw 00700h,00718h,00730h,00748h,00760h,00778h,00790h,007a8h,007c0h,007d8h,007f0h	; 9940

; ----------------------------------------------------------------------
; DATOS x_en_el_plano: La X de cada casilla en el plano pequeno: 4 puntos por
;   columna y 3 menos por fila
;   0x9956..0x9981  (43 bytes)
DATA_x_en_el_plano:
	defb 000h,003h,007h,00bh,00fh,013h,017h,01bh,01fh,023h,027h	; 9956  .........#'
	defb 000h,004h,008h,00ch,010h,014h,018h,01ch,020h,024h,028h	; 9961  ........ $(
	defb 001h,005h,009h,00dh,011h,015h,019h,01dh,021h,025h,029h	; 996c  ........!%)
	defb 002h,006h,00ah,00eh,012h,016h,01ah,01eh,022h,026h	; 9977  ........"&

; ----------------------------------------------------------------------
; DATOS fila_y_columna: De numero de casilla a fila (cifra alta) y columna
;   (baja)
;   0x9981..0x99da  (89 bytes)
DATA_fila_y_columna:
	defb 000h,010h,011h,012h,013h,014h,015h,016h,017h,018h	; 9981  ..........
	defb 019h,020h,021h,022h,023h,024h,025h,026h,027h,028h	; 998b  . !"#$%&'(
	defb 029h,02ah,031h,032h,033h,034h,035h,036h,037h,038h	; 9995  )*12345678
	defb 039h,03ah,03bh,042h,043h,044h,045h,046h,047h,048h	; 999f  9:;BCDEFGH
	defb 049h,04ah,04bh,052h,053h,054h,055h,056h,057h,058h	; 99a9  IJKRSTUVWX
	defb 059h,05ah,05bh,05ch,063h,064h,065h,066h,067h,068h	; 99b3  YZ[\cdefgh
	defb 069h,06ah,06bh,06ch,06dh,074h,075h,076h,077h,078h	; 99bd  ijklmtuvwx
	defb 079h,07ah,07bh,07ch,07dh,084h,085h,086h,087h,088h	; 99c7  yz{|}.....
	defb 089h,08ah,08bh,08ch,08dh,08eh,095h,096h,097h	; 99d1  .........

; ----------------------------------------------------------------------
; DATOS rectangulos: 16 zonas lisas del piso: DE la VRAM, cuantos bytes, valor
;   y un byte que no se usa
;   0x99da..0x9a3b  (97 bytes)
DATA_rectangulos:
	defb 010h	; 99da
	defb 000h,022h,000h,006h,074h,000h	; 99db
	defb 000h,028h,000h,008h,074h,000h	; 99e1
	defb 000h,030h,000h,003h,074h,000h	; 99e7
	defb 000h,003h,000h,005h,000h,000h	; 99ed
	defb 000h,008h,000h,008h,000h,000h	; 99f3
	defb 000h,010h,000h,003h,000h,000h	; 99f9
	defb 000h,020h,060h,000h,066h,000h	; 99ff
	defb 060h,020h,0a0h,000h,016h,000h	; 9a05
	defb 000h,021h,050h,000h,088h,000h	; 9a0b
	defb 000h,022h,000h,001h,044h,000h	; 9a11
	defb 050h,021h,0b0h,000h,018h,000h	; 9a17
	defb 020h,037h,0e0h,000h,018h,000h	; 9a1d
	defb 050h,018h,00eh,000h,04fh,000h	; 9a23
	defb 080h,022h,058h,000h,0f6h,000h	; 9a29
	defb 0d0h,022h,018h,000h,016h,000h	; 9a2f
	defb 0a8h,020h,008h,000h,0f6h,000h	; 9a35

; ----------------------------------------------------------------------
; DATOS esquina_izquierda: Cinco diagonales: dibujo, VRAM, color y cuantos
;   caracteres
;   0x9a3b..0x9a5a  (31 bytes)
DATA_esquina_izquierda:
	defb 005h	; 9a3b
	defb 0edh,08bh,038h,000h,061h,008h	; 9a3c
	defb 098h,0e0h,040h,000h,066h,008h	; 9a42
	defb 098h,0e0h,048h,000h,066h,008h	; 9a48
	defb 0f5h,08bh,048h,001h,069h,008h	; 9a4e
	defb 0f5h,08bh,048h,002h,094h,008h	; 9a54

; ----------------------------------------------------------------------
; DATOS esquina_derecha: Otras cinco
;   0x9a5a..0x9a79  (31 bytes)
DATA_esquina_derecha:
	defb 005h	; 9a5a
	defb 0edh,08bh,0e8h,00dh,064h,006h	; 9a5b
	defb 098h,0e0h,0e8h,00eh,066h,005h	; 9a61
	defb 098h,0e0h,0f0h,00eh,066h,005h	; 9a67
	defb 0f5h,08bh,0f8h,00eh,069h,009h	; 9a6d
	defb 0f5h,08bh,0f8h,00fh,091h,009h	; 9a73

; ----------------------------------------------------------------------
; DATOS sprites_a_rle: Dibujos de sprite, directos a la VRAM: los dos primeros
;   bytes son la direccion
;   0x9a79..0x9ac2  (73 bytes)
DATA_sprites_a_rle:
	defb 000h,038h,046h,000h,000h,00fh,01fh,01fh,00fh,00ch,000h,045h,078h,07ch,0beh,0deh	; 9a79  .8F........Ex|..
	defb 01eh,012h,000h,041h,002h,00fh,000h,041h,040h,00ch,000h,047h,003h,004h,006h,002h	; 9a89  ...A...A@..G....
	defb 000h,007h,008h,006h,000h,056h,080h,040h,020h,0e0h,03eh,05eh,05eh,016h,0cch,0e8h	; 9a99  .....V.@ .>^^...
	defb 068h,060h,000h,003h,001h,001h,00fh,000h,007h,00fh,00fh,001h,007h,000h,049h,0c0h	; 9aa9  h`............I.
	defb 0a0h,0a0h,0e8h,030h,010h,090h,080h,0c0h,000h	; 9ab9  ...0.....

; ----------------------------------------------------------------------
; DATOS sprites_b_rle: Mas dibujos de sprite
;   0x9ac2..0x9b02  (64 bytes)
DATA_sprites_b_rle:
	defb 000h,039h,049h,000h,000h,000h,01fh,03fh,07fh,07fh,07fh,03fh,008h,000h,047h,0f0h	; 9ac2  .9I....?...?..G.
	defb 0f8h,078h,0b8h,0b0h,0a0h,080h,02ah,000h,041h,003h,006h,000h,004h,03fh,041h,01fh	; 9ad2  .x....*.A....?A.
	defb 005h,000h,04ch,080h,040h,040h,040h,060h,080h,0a0h,080h,030h,020h,060h,060h,008h	; 9ae2  ..L.@@@`...0 ``.
	defb 000h,042h,003h,003h,008h,000h,048h,060h,040h,070h,0c0h,0d0h,090h,090h,080h,000h	; 9af2  .B....H`@p......

; ----------------------------------------------------------------------
; DATOS sprites_c_rle: Mas dibujos de sprite
;   0x9b02..0x9b4f  (77 bytes)
DATA_sprites_c_rle:
	defb 000h,03ah,048h,000h,000h,01fh,03fh,07fh,07eh,07dh,07ch,00ah,000h,045h,030h,078h	; 9b02  .:H...?.~}|..E0x
	defb 078h,0f0h,0e0h,012h,000h,041h,001h,00fh,000h,041h,020h,00bh,000h,04ah,001h,002h	; 9b12  x....A...A ..J..
	defb 003h,07dh,079h,060h,060h,038h,019h,001h,004h,000h,056h,080h,080h,000h,000h,0e0h	; 9b22  .}y``8....V.....
	defb 020h,020h,000h,070h,0d0h,080h,080h,000h,000h,002h,006h,01fh,01fh,007h,006h,006h	; 9b32    .p............
	defb 003h,008h,000h,048h,0c0h,0c0h,0f0h,080h,020h,070h,070h,080h,000h	; 9b42  ...H.... pp..

; ----------------------------------------------------------------------
; DATOS sprites_d_rle: Mas dibujos de sprite
;   0x9b4f..0x9b90  (65 bytes)
DATA_sprites_d_rle:
	defb 000h,03bh,047h,000h,000h,01ch,03dh,03bh,03bh,01dh,00bh,000h,046h,0f0h,0f8h,0fch	; 9b4f  .;G...=;;...F...
	defb 0fch,0fch,0f8h,02bh,000h,04ch,002h,004h,004h,002h,007h,001h,004h,000h,008h,00ch	; 9b5f  ...+.L..........
	defb 006h,006h,008h,000h,052h,004h,0fch,0fch,07ch,0fch,0f8h,0f0h,000h,000h,000h,006h	; 9b6f  ....R...|.......
	defb 003h,01fh,007h,013h,019h,019h,001h,00ah,000h,046h,080h,000h,000h,000h,0c0h,0c0h	; 9b7f  .........F......
	defb 000h	; 9b8f

; ----------------------------------------------------------------------
; DATOS marco_rle: Los dibujos de los tableros de abajo: vidas, reloj, plano,
;   nivel y papel
;   0x9b90..0x9cc0  (304 bytes)
DATA_marco_rle:
	defb 000h,013h,016h,0ffh,04ah,080h,07fh,0ffh,0f3h,0e1h,0c0h,01eh,01ah,01bh,01eh,006h	; 9b90  ....J...........
	defb 0ffh,04ch,00fh,0efh,0ffh,0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,0ffh,0ffh,006h,000h	; 9ba0  .L..............
	defb 042h,0ffh,0ffh,006h,000h,042h,0ffh,0ffh,006h,000h,042h,0ffh,0ffh,006h,000h,01ah	; 9bb0  B....B....B.....
	defb 0ffh,046h,003h,004h,009h,013h,027h,04fh,02ch,0ffh,004h,01fh,00eh,0ffh,04ah,0feh	; 9bc0  .F....'O,.....J.
	defb 0fch,0ffh,0ffh,0ffh,008h,090h,027h,047h,08fh,00eh,0ffh,04ah,0fch,0f0h,0ffh,0ffh	; 9bd0  ......'G...J....
	defb 0fch,008h,010h,020h,040h,080h,028h,0ffh,008h,0fch,008h,0ffh,042h,0feh,0fdh,004h	; 9be0  ... @.(.....B...
	defb 0fbh,05ah,0f8h,0ffh,00fh,003h,01eh,00ch,0f8h,0ffh,000h,0ffh,016h,018h,01eh,00ch	; 9bf0  .Z..............
	defb 0ffh,0ffh,000h,0ffh,0efh,0efh,0efh,0dfh,0bfh,07fh,0ffh,0ffh,008h,080h,019h,000h	; 9c00  ................
	defb 047h,001h,003h,007h,00fh,01fh,03fh,07fh,011h,0ffh,04ah,001h,002h,004h,009h,013h	; 9c10  G.....?...J.....
	defb 027h,04fh,09fh,03fh,07fh,02dh,0ffh,008h,01fh,006h,0ffh,062h,0feh,0fch,0f9h,0f2h	; 9c20  'O.?.-.....b....
	defb 0e4h,0c8h,090h,020h,040h,080h,00fh,01fh,01fh,03fh,03fh,07fh,07ch,0f0h,0ffh,0ffh	; 9c30  ... @....??.|...
	defb 0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0c1h,002h,004h,008h,010h,020h,040h,080h,030h,0ffh	; 9c40  ........... @.0.
	defb 008h,0fch,02ch,0ffh,042h,00ch,0f3h,02bh,0ffh,04ah,001h,002h,004h,009h,013h,027h	; 9c50  ..,.B..+.J.....'
	defb 04fh,09fh,03fh,07fh,035h,0ffh,006h,01fh,04ah,01eh,01ch,0f9h,0f2h,0e4h,0c8h,090h	; 9c60  O.?.5...J.......
	defb 020h,07fh,080h,008h,0ffh,041h,0c0h,007h,0ffh,048h,001h,002h,004h,008h,010h,020h	; 9c70   ....A...H..... 
	defb 0c0h,080h,038h,0ffh,008h,0fch,028h,0ffh,042h,030h,0cfh,027h,0ffh,04ah,001h,002h	; 9c80  ..8...(.B0.'.J..
	defb 004h,008h,01fh,0ffh,0ffh,09fh,03fh,07fh,038h,0ffh,005h,0ffh,04ch,019h,012h,004h	; 9c90  ......?.8...L...
	defb 009h,010h,0ffh,0ffh,0ffh,039h,043h,085h,0f9h,004h,0ffh,044h,025h,045h,095h,015h	; 9ca0  .....9C....D%E..
	defb 004h,0ffh,046h,051h,052h,044h,048h,010h,0e0h,038h,0ffh,00ah,0ffh,008h,0fch,000h	; 9cb0  ..FQRDH..8......

; ----------------------------------------------------------------------
; DATOS marco_colores_rle: Y sus colores
;   0x9cc0..0x9dfb  (315 bytes)
DATA_marco_colores_rle:
	defb 000h,033h,016h,060h,042h,069h,069h,004h,060h,044h,0f6h,0f6h,0f9h,0f6h,006h,060h	; 9cc0  .3.`Bii.`D.....`
	defb 00ah,069h,020h,068h,01ah,060h,006h,0f6h,044h,060h,060h,0f0h,06fh,004h,05fh,044h	; 9cd0  .i h.`..D``.o._D
	defb 060h,060h,0f0h,06fh,004h,05fh,044h,060h,060h,0f0h,06fh,004h,05fh,044h,060h,060h	; 9ce0  ``.o._D``.o._D``
	defb 0f0h,06fh,004h,05fh,044h,060h,060h,0f0h,06fh,004h,05fh,044h,060h,060h,0f0h,060h	; 9cf0  .o._D``.o._D``.`
	defb 004h,0f5h,044h,060h,060h,0f0h,060h,004h,0f0h,04bh,060h,060h,0f0h,060h,0f0h,0f0h	; 9d00  ..D``.`..K``.`..
	defb 0f6h,0f6h,060h,060h,0f0h,005h,0f6h,052h,060h,060h,0f0h,060h,060h,0f6h,0f6h,0f6h	; 9d10  ..``...R``.``...
	defb 060h,060h,0f0h,060h,060h,0f6h,0f6h,0f6h,060h,060h,006h,0f6h,028h,060h,008h,064h	; 9d20  ``.``...``..(`.d
	defb 008h,060h,008h,069h,005h,0e6h,04bh,069h,099h,060h,0f6h,0f6h,0f6h,0e6h,060h,060h	; 9d30  .`.i..Ki.`....``
	defb 099h,060h,007h,069h,041h,060h,008h,069h,020h,068h,011h,060h,007h,0f6h,008h,0f5h	; 9d40  .`.iA`.i h.`....
	defb 028h,05fh,008h,0f5h,005h,06fh,041h,0f0h,011h,0f6h,041h,066h,005h,0f6h,043h,060h	; 9d50  (_...oA...Af..C`
	defb 060h,060h,008h,0f6h,030h,060h,008h,064h,018h,060h,010h,016h,004h,060h,044h,0b6h	; 9d60  ``..0`.d.`...`D.
	defb 061h,060h,060h,020h,016h,009h,060h,00ah,0f6h,005h,0f0h,008h,0f5h,028h,05fh,008h	; 9d70  a`` ..`......(_.
	defb 0f5h,00dh,0f6h,043h,066h,0f0h,060h,005h,0f6h,043h,066h,0f0h,060h,008h,0f6h,038h	; 9d80  ...Cf.`..Cf.`..8
	defb 060h,008h,064h,018h,060h,010h,016h,041h,0b6h,007h,060h,020h,016h,041h,060h,005h	; 9d90  `.d.`..A..` .A`.
	defb 0f6h,04ah,060h,060h,0f6h,0f6h,0f6h,0f0h,060h,0f0h,060h,060h,004h,0f0h,044h,060h	; 9da0  .J``....`.``..D`
	defb 0f0h,060h,060h,004h,0f5h,044h,060h,0f0h,060h,060h,004h,05fh,044h,06fh,0f0h,060h	; 9db0  .``..D`.``._Do.`
	defb 060h,004h,05fh,044h,06fh,0f0h,060h,060h,004h,05fh,044h,06fh,0f0h,060h,060h,004h	; 9dc0  `._Do.``._Do.``.
	defb 05fh,044h,06fh,0f0h,060h,060h,004h,05fh,044h,06fh,0f0h,060h,060h,004h,0f5h,044h	; 9dd0  _Do.``._Do.``..D
	defb 0f6h,0f0h,060h,060h,004h,0f6h,044h,060h,0f0h,060h,060h,004h,0f6h,044h,060h,0f0h	; 9de0  ..``..D`.``..D`.
	defb 060h,060h,006h,0f6h,038h,060h,00ah,060h,008h,064h,000h	; 9df0  ``..8`.`.d.

; ======================================================================
; CODIGO 0x9dfb..0xa07f  (644 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ESTAN LAS VIGAS EN SU SITIO? =====
; ----------------------------------------------------------------------
mira_vigas:		; C: bit 0, todas atornilladas; bit 1, todas donde dice el plano
	ld c,003h		;9dfb   ; de momento, si
	ld hl,0e17bh		;9dfd   ; las tumbadas
	call mira_una_lista		;9e00
	ld hl,0e208h		;9e03   ; las vigas de pie
mira_una_lista:		; Las vigas de una lista
	ld b,(hl)			;9e06
	inc hl			;9e07
L_9E08:
	ld a,(hl)			;9e08   ; su estado
	bit 1,a		;9e09   ; fija: no cuenta
	jr nz,L_9E29		;9e0b
	and 018h		;9e0d   ; algun tornillo
	jr z,L_9E30		;9e0f   ; ninguno: el piso no esta
	ld a,(0e139h)		;9e11   ; 1, sin plano
	or a			;9e14
	jr nz,L_9E29		;9e15   ; sin plano, basta con eso
	bit 0,(hl)		;9e17   ; donde la quiere
	jr z,L_9E21		;9e19   ; al principio
	bit 6,(hl)		;9e1b   ; al final: y ahi esta
	jr z,L_9E27		;9e1d   ; no
	jr L_9E29		;9e1f
L_9E21:
	bit 5,(hl)		;9e21   ; al principio: y ahi esta
	jr z,L_9E27		;9e23
	jr L_9E29		;9e25
L_9E27:
	res 1,c		;9e27   ; atornillada en la punta que no es
L_9E29:
	ld de,0000ah		;9e29   ; la siguiente
	add hl,de			;9e2c
	djnz L_9E08		;9e2d
	ret			;9e2f
L_9E30:
	ld c,000h		;9e30   ; falta un tornillo: ni una cosa ni otra
	ret			;9e32

; ----------------------------------------------------------------------
; ===== EL PLANO =====
; ----------------------------------------------------------------------
parpadea_el_plano:		; Reloj 3, cada 32 cuadros: acabado un piso, las vigas de su plano parpadean; acabado el edificio, tambien el numero del nivel
	ld a,(ix+000h)		;9e33   ; el estado de su reloj
	bit 6,a		;9e36
	jr nz,L_9E72		;9e38   ; estaba apagado: se enciende
	bit 7,a		;9e3a
	ret nz			;9e3c   ; los segundos que sobran: quieto
	ld de,(0e13ah)		;9e3d   ; el piso que se ve
	ld d,000h		;9e41
	ld hl,0e144h		;9e43   ; como va cada piso
	add hl,de			;9e46
	bit 1,(hl)		;9e47   ; el piso, en su sitio
	ret z			;9e49   ; no
	set 6,(ix+000h)		;9e4a   ; apagado
	ld a,(0e137h)		;9e4e   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	bit 1,a		;9e51
	jr z,L_9E8C		;9e53   ; el edificio, no
	ld hl,035a8h		;9e55   ; los colores del numero del nivel
	ld de,00005h		;9e58
	ld a,016h		;9e5b   ; negro sobre rojo
	call rellena_vram		;9e5d
	ld hl,035b0h		;9e60   ; y la otra
	ld de,00005h		;9e63
	ld a,016h		;9e66
	call rellena_vram		;9e68
	ld a,015h		;9e6b   ; el sonido 21
	call pon_sonido		;9e6d
	jr L_9E8C		;9e70
L_9E72:
	res 6,(ix+000h)		;9e72   ; encendido: otra vez en blanco
	ld hl,035a8h		;9e76
	ld de,00005h		;9e79
	ld a,0f6h		;9e7c
	call rellena_vram		;9e7e
	ld hl,035b0h		;9e81
	ld de,00005h		;9e84
	ld a,0f6h		;9e87
	call rellena_vram		;9e89
L_9E8C:
	ld a,(0e139h)		;9e8c   ; 1, sin plano
	or a			;9e8f
	ret nz			;9e90   ; sin plano, nada que pintar
	jr vigas_del_plano		;9e91   ; las vigas, del reves
pinta_plano:		; El numero del piso y sus vigas donde tienen que quedar
	ld a,(0e13ah)		;9e93   ; el piso, desde el 1
	inc a			;9e96
	ld de,014a0h		;9e97
	call pinta_cifra_pequena		;9e9a
	call esquinas_del_plano		;9e9d   ; las esquinas
	ld a,(0e139h)		;9ea0   ; 1, sin plano
	or a			;9ea3
	ret nz			;9ea4   ; sin plano, vacio
vigas_del_plano:		; Dos rayas por viga, invirtiendo los puntos: la segunda vez las borra
	ld iy,0e17ch		;9ea5   ; las tumbadas
	ld a,(0e111h)		;9ea9   ; con las pasarelas
	ld bc,(0e17ah)		;9eac   ; lo que toca el obrero
	add a,b			;9eb0
	ld b,a			;9eb1
L_9EB2:
	push bc			;9eb2
	call casilla_final_tumbada		;9eb3   ; la casilla del plano
	call sitio_en_el_plano		;9eb6   ; su sitio en el plano
	ld a,(iy+006h)		;9eb9   ; lo que mide
	ld c,00bh		;9ebc   ; tres casillas: once puntos
	cp 048h		;9ebe
	jr nc,L_9ECA		;9ec0
	ld c,007h		;9ec2   ; dos: siete
	cp 030h		;9ec4
	jr nc,L_9ECA		;9ec6
	ld c,003h		;9ec8   ; una: tres
L_9ECA:
	call es_pasarela		;9eca
	jr nc,L_9EE0		;9ecd
	cp 001h		;9ecf   ; la de bajar
	jr nz,L_9EDC		;9ed1   ; no
	ld a,d			;9ed3   ; desde el borde izquierdo
	ld d,071h		;9ed4
	sub 071h		;9ed6
	add a,c			;9ed8
	ld c,a			;9ed9
	jr L_9EE0		;9eda
L_9EDC:
	ld a,09ah		;9edc   ; la de subir, hasta el derecho
	sub d			;9ede
	ld c,a			;9edf
L_9EE0:
	ld b,002h		;9ee0   ; dos puntos de grueso
	call rayas_inclinadas		;9ee2
	ld de,0000ah		;9ee5   ; la siguiente
	add iy,de		;9ee8
	pop bc			;9eea
	djnz L_9EB2		;9eeb
	ld iy,0e209h		;9eed   ; las de pie
	ld bc,(0e207h)		;9ef1   ; cuantas de pie, en B
L_9EF5:
	push bc			;9ef5
	call casilla_final_de_pie		;9ef6
	call sitio_en_el_plano		;9ef9
	ld a,(iy+006h)		;9efc   ; lo que mide en casillas
	ld b,002h		;9eff   ; una: dos rayas
	sub 001h		;9f01
	jr z,L_9F0D		;9f03
	ld b,005h		;9f05   ; dos: cinco
	sub 001h		;9f07
	jr z,L_9F0D		;9f09
	ld b,008h		;9f0b   ; tres: ocho
L_9F0D:
	ld c,003h		;9f0d   ; tres puntos de ancho
	call rayas_inclinadas		;9f0f
	ld de,0000ah		;9f12
	add iy,de		;9f15
	pop bc			;9f17
	djnz L_9EF5		;9f18
	ret			;9f1a
rayas_inclinadas:		; B rayas de C puntos, cada una un punto mas abajo y otro a la izquierda
	push bc			;9f1b
	push de			;9f1c
	call raya_invertida		;9f1d
	pop de			;9f20
	pop bc			;9f21
	inc e			;9f22   ; una linea abajo
	call es_pasarela		;9f23   ; la de bajar, pegada al borde
	cp 001h		;9f26
	jr z,L_9F32		;9f28
	dec d			;9f2a   ; un punto a la izquierda
	cp 002h		;9f2b   ; la de subir se ensancha
	jr z,L_9F35		;9f2d
L_9F2F:
	djnz rayas_inclinadas		;9f2f
	ret			;9f31
L_9F32:
	dec c			;9f32   ; un punto menos
	jr L_9F2F		;9f33
L_9F35:
	inc c			;9f35   ; un punto mas
	jr L_9F2F		;9f36
casilla_final_tumbada:		; A = la casilla de la viga IY segun el plano
	ld a,(iy+007h)		;9f38   ; la del principio
	bit 0,(iy+000h)		;9f3b   ; al principio
	ret z			;9f3f
	bit 1,(iy+000h)		;9f40   ; fija
	ret nz			;9f44
	ld a,(iy+005h)		;9f45   ; el recorrido
	ld b,000h		;9f48
L_9F4A:
	inc b			;9f4a
	sub 018h		;9f4b   ; 24 puntos, una casilla
	jr nz,L_9F4A		;9f4d
	ld a,b			;9f4f
	add a,(iy+007h)		;9f50   ; mas las que recorre
	ret			;9f53
casilla_final_de_pie:		; Lo mismo para una viga de pie
	ld a,(iy+007h)		;9f54   ; su casilla
	bit 0,(iy+000h)		;9f57   ; al principio
	ret z			;9f5b
	bit 1,(iy+000h)		;9f5c   ; fija
	ret nz			;9f60
	ld l,a			;9f61
	ld h,000h		;9f62
	ld de,0000ah		;9f64   ; una fila son diez casillas
	ld a,(iy+005h)		;9f67   ; su recorrido
	dec a			;9f6a   ; el punto de mas
L_9F6B:
	add hl,de			;9f6b
	sub 010h		;9f6c   ; 16 puntos
	jr nz,L_9F6B		;9f6e
	ld a,l			;9f70
	ret			;9f71
sitio_en_el_plano:		; D = la X y E = la Y de la casilla A en el plano
	cp 00bh		;9f72   ; la 0B y la 0C empiezan en el mismo sitio
	jr nz,L_9F78		;9f74
	ld a,00ch		;9f76
L_9F78:
	ld c,a			;9f78
	call vram_de_la_casilla		;9f79   ; su sitio en la VRAM
	ld a,h			;9f7c   ; de ahi, la fila
	sub 003h		;9f7d
	srl a		;9f7f
	ld e,a			;9f81
	xor a			;9f82
	ld b,003h		;9f83
L_9F85:
	add a,e			;9f85
	djnz L_9F85		;9f86   ; tres lineas por fila
	add a,09dh		;9f88   ; mas la primera
	ld e,a			;9f8a
	ld a,c			;9f8b
	sub 02bh		;9f8c   ; la tabla vale para las 43 primeras y se repite
	jr c,L_9F91		;9f8e
	ld c,a			;9f90
L_9F91:
	ld b,000h		;9f91
	ld hl,09956h		;9f93   ; la X
	add hl,bc			;9f96
	ld a,(hl)			;9f97
	add a,071h		;9f98   ; mas la primera
	ld d,a			;9f9a
	ret			;9f9b
raya_invertida:		; Invierte C puntos seguidos desde la X D y la Y E
	push bc			;9f9c
	ld a,e			;9f9d   ; la linea dentro del caracter
	and 007h		;9f9e
	ld l,a			;9fa0
	ld a,e			;9fa1
	srl a		;9fa2
	srl a		;9fa4
	srl a		;9fa6   ; 256 bytes por fila
	ld h,a			;9fa8
	ld a,d			;9fa9
	srl a		;9faa
	srl a		;9fac
	srl a		;9fae
	sla a		;9fb0
	sla a		;9fb2
	sla a		;9fb4
	ld c,a			;9fb6   ; ocho bytes por columna
	ld b,000h		;9fb7
	add hl,bc			;9fb9   ; la columna
	ld a,d			;9fba   ; X
	and 007h		;9fbb
	ld b,a			;9fbd
	ld a,008h		;9fbe
	sub b			;9fc0
	pop bc			;9fc1
	ld b,a			;9fc2
	ex de,hl			;9fc3
	xor a			;9fc4   ; empieza vacia
L_9FC5:
	scf			;9fc5   ; la mascara, de izquierda a derecha
	dec c			;9fc6   ; un punto menos
	jp p,L_9FCD		;9fc7   ; un punto
	or a			;9fca   ; quedan
	ld c,000h		;9fcb
L_9FCD:
	rla			;9fcd
	djnz L_9FC5		;9fce
	push bc			;9fd0   ; lo que queda, a salvo
	call vram_para_leer		;9fd1
	in b,(c)		;9fd4   ; lee lo que hay
	xor b			;9fd6
	ld b,a			;9fd7   ; lo invierte
	nop			;9fd8   ; tiempo para el VDP
	nop			;9fd9   ; tiempo para el VDP
	push af			;9fda
	pop af			;9fdb
	call vram_para_escribir_de		;9fdc   ; el mismo sitio, para escribir
	out (c),b		;9fdf
	pop bc			;9fe1
	ld a,c			;9fe2   ; nada mas
	or a			;9fe3
	ret z			;9fe4   ; justo en el borde: se acabo
	srl a		;9fe5   ; cuantos caracteres mas
	srl a		;9fe7
	srl a		;9fe9
	inc a			;9feb
	ld b,a			;9fec
L_9FED:
	ld h,008h		;9fed
	xor a			;9fef
L_9FF0:
	scf			;9ff0   ; ocho puntos
	dec c			;9ff1
	jp m,L_9FFA		;9ff2
	rr a		;9ff5   ; entra el punto por la izquierda
	dec h			;9ff7
	jr nz,L_9FF0		;9ff8
L_9FFA:
	ld hl,00008h		;9ffa   ; el caracter siguiente
	add hl,de			;9ffd
	ex de,hl			;9ffe
	push bc			;9fff
	call vram_para_leer		;a000
	in b,(c)		;a003
	xor b			;a005   ; lo invierte
	ld b,a			;a006
	nop			;a007   ; tiempo para el VDP
	nop			;a008   ; tiempo para el VDP
	push af			;a009
	pop af			;a00a
	call vram_para_escribir_de		;a00b   ; el mismo sitio, para escribir
	out (c),b		;a00e
	pop bc			;a010
	djnz L_9FED		;a011   ; el caracter siguiente
	ret			;a013
esquinas_del_plano:		; En el primer piso y en el ultimo, los triangulos que cierran el plano
	ld a,(0e13bh)		;a014   ; el ultimo piso
	ld hl,0e13ah		;a017   ; el piso que se ve
	cp (hl)			;a01a
	jr nz,L_A033		;a01b
	ld de,09aabh		;a01d   ; abajo a la derecha
	ld bc,00801h		;a020   ; ocho rayas, cada vez mas largas
L_A023:
	push bc			;a023   ; la longitud y el sitio, a salvo
	push de			;a024
	call raya_invertida		;a025
	pop de			;a028
	pop bc			;a029
	dec d			;a02a   ; una linea mas arriba
	inc e			;a02b   ; y un punto a la derecha
	inc c			;a02c   ; y un punto mas larga
	djnz L_A023		;a02d
	dec c			;a02f   ; la ultima, igual de larga
	call raya_invertida		;a030
L_A033:
	ld a,(0e13ah)		;a033   ; el primer piso
	or a			;a036
	ret nz			;a037
	ld de,0709ch		;a038   ; arriba a la izquierda
	ld bc,00909h		;a03b   ; nueve rayas, cada vez mas cortas
L_A03E:
	push bc			;a03e
	push de			;a03f
	call raya_invertida		;a040
	pop de			;a043
	pop bc			;a044
	inc e			;a045   ; una linea mas abajo
	dec c			;a046   ; y un punto mas corta
	djnz L_A03E		;a047
	ret			;a049
despliega_en_vram:		; Como 0x8798, pero a la VRAM: los dos primeros bytes de los datos dicen donde
	ld e,(hl)			;a04a   ; la direccion
	inc hl			;a04b
	ld d,(hl)			;a04c
L_A04D:
	ld a,e			;a04d
	out (099h),a		;a04e
	ld a,d			;a050   ; para escribir
	or 040h		;a051
	ld d,a			;a053
	out (099h),a		;a054
L_A056:
	inc hl			;a056
L_A057:
	ld a,(hl)			;a057
	and 03fh		;a058   ; la siguiente orden
	ret z			;a05a
	ld b,a			;a05b   ; fin
	bit 7,(hl)		;a05c
	jr nz,L_A078		;a05e   ; bit 7: un hueco
	bit 6,(hl)		;a060   ; bit 6: tal cual
	inc hl			;a062
	ld a,(hl)			;a063   ; el byte
	jr nz,L_A06F		;a064
L_A066:
	out (098h),a		;a066   ; el mismo, B veces
	inc de			;a068
	nop			;a069   ; tiempo para el VDP
	nop			;a06a   ; tiempo para el VDP
	djnz L_A066		;a06b
	jr L_A056		;a06d
L_A06F:
	out (098h),a		;a06f   ; uno detras de otro
	inc de			;a071
	inc hl			;a072
	ld a,(hl)			;a073
	djnz L_A06F		;a074
	jr L_A057		;a076
L_A078:
	add a,e			;a078   ; el hueco: queda lo que hubiera
	jr nc,L_A07C		;a079
	inc d			;a07b
L_A07C:
	ld e,a			;a07c
	jr L_A04D		;a07d

; ----------------------------------------------------------------------
; DATOS obrero_rle: Las doce posturas del obrero, desplegadas en E400: tres
;   por sentido, de 136 bytes (cuatro sprites y un cuarto)
;   0xa07f..0xa461  (994 bytes)
DATA_obrero_rle:
	defb 049h,001h,000h,000h,008h,018h,018h,000h,000h,0c0h,003h,000h,046h,040h,0e0h,0e0h	; a07f  I...........F@..
	defb 000h,002h,006h,006h,007h,055h,006h,00eh,01ch,03ch,01ch,00ch,004h,000h,060h,040h	; a08f  .....U...<....`@
	defb 0c0h,0a0h,000h,000h,0e0h,060h,060h,07eh,03eh,01ch,01ch,007h,000h,041h,001h,003h	; a09f  .....``~>....A..
	defb 003h,00ch,000h,045h,080h,0e0h,0f0h,0f8h,0f8h,008h,000h,047h,007h,001h,001h,003h	; a0af  ...E.......G....
	defb 003h,07eh,07ch,00ah,000h,042h,080h,080h,00ch,000h,042h,005h,001h,00eh,000h,049h	; a0bf  .~|..B....B....I
	defb 090h,0b8h,03ch,00eh,01ch,010h,000h,000h,001h,004h,000h,044h,030h,060h,060h,0c0h	; a0cf  ..<........D0``.
	defb 004h,000h,045h,00ch,01eh,006h,002h,006h,004h,007h,047h,006h,00eh,01ch,01ch,01eh	; a0df  ..E.......G.....
	defb 03fh,03eh,003h,000h,043h,060h,040h,0c0h,003h,0e0h,047h,060h,060h,070h,038h,03ch	; a0ef  ?>..C`@...G``p8<
	defb 03eh,03ch,00ah,000h,043h,001h,003h,003h,00bh,000h,045h,041h,0feh,0fdh,0fbh,0f3h	; a0ff  ><..C.....EA....
	defb 00bh,000h,045h,042h,0feh,0fch,0f8h,0f0h,016h,000h,044h,005h,009h,008h,018h,00ch	; a10f  ..EB......D.....
	defb 000h,044h,090h,0b8h,03ch,00ch,004h,000h,041h,001h,003h,000h,045h,0c0h,0e0h,0c0h	; a11f  .D..<...A...E...
	defb 000h,0c0h,003h,000h,046h,006h,00fh,003h,000h,002h,006h,003h,007h,047h,01fh,01dh	; a12f  ....F........G..
	defb 018h,01ch,01eh,01eh,01ch,004h,000h,043h,060h,040h,0c0h,004h,0e0h,003h,060h,045h	; a13f  .......C`@....`E
	defb 0e0h,0f0h,030h,010h,010h,014h,000h,047h,001h,023h,0ffh,0fbh,003h,003h,001h,00bh	; a14f  ..0....G.#......
	defb 000h,046h,0c0h,0e8h,0e8h,0f8h,0f0h,0f0h,015h,000h,044h,005h,019h,078h,020h,00ch	; a15f  .F........D..x .
	defb 000h,043h,090h,0bch,03eh,005h,000h,041h,003h,007h,000h,041h,080h,003h,000h,062h	; a16f  .C..>..A...A...b
	defb 030h,030h,060h,030h,004h,009h,00eh,00ch,00eh,00fh,00fh,006h,006h,00eh,01ch,004h	; a17f  00`0............
	defb 002h,002h,000h,000h,0c0h,080h,000h,040h,000h,000h,0c0h,0f0h,038h,018h,01ch,01eh	; a18f  .......@....8...
	defb 01eh,01ch,016h,000h,045h,038h,03ch,03dh,01fh,00fh,008h,000h,048h,007h,007h,003h	; a19f  ....E8<=....H...
	defb 001h,001h,003h,08eh,080h,009h,000h,004h,080h,00ah,000h,045h,00bh,016h,011h,013h	; a1af  ...........E....
	defb 001h,00ch,000h,048h,060h,0e0h,080h,0c0h,080h,000h,000h,003h,007h,000h,041h,080h	; a1bf  ...H`.........A.
	defb 005h,000h,044h,00ch,00ch,004h,009h,005h,00fh,04ah,00ch,00ch,01ch,01ch,038h,078h	; a1cf  ..D......J....8x
	defb 0f9h,0f1h,000h,0c0h,003h,000h,003h,080h,042h,0c0h,060h,003h,070h,043h,0f8h,0f8h	; a1df  ........B.`.pC..
	defb 0f0h,008h,000h,042h,001h,001h,00bh,000h,045h,007h,007h,006h,00ch,0f9h,00bh,000h	; a1ef  ...B....E.......
	defb 045h,00fh,007h,007h,00eh,0fch,00bh,000h,042h,080h,080h,00ah,000h,046h,00bh,036h	; a1ff  E.......B....F.6
	defb 070h,070h,030h,010h,00bh,000h,003h,0e0h,045h,070h,030h,010h,000h,003h,004h,000h	; a20f  pp0.....Ep0.....
	defb 044h,060h,0e0h,0c0h,080h,003h,000h,046h,00ch,01eh,006h,000h,004h,009h,005h,00fh	; a21f  D`.....F........
	defb 044h,00dh,006h,007h,006h,005h,000h,041h,0c0h,003h,000h,003h,080h,041h,0c0h,004h	; a22f  D......A.....A..
	defb 0e0h,042h,010h,008h,015h,000h,045h,001h,007h,007h,001h,001h,008h,000h,04ah,030h	; a23f  .B....E.......J0
	defb 018h,018h,010h,000h,0e0h,0f0h,0f8h,0fch,07ch,016h,000h,044h,00bh,036h,070h,060h	; a24f  ........|..D.6p`
	defb 00dh,000h,043h,0f0h,0f8h,090h,004h,000h,041h,003h,004h,000h,048h,060h,070h,060h	; a25f  ..C.....A...H`p`
	defb 080h,000h,000h,00eh,006h,003h,000h,043h,006h,002h,003h,003h,007h,045h,003h,003h	; a26f  .......C.....E..
	defb 00fh,01fh,00eh,005h,000h,042h,040h,040h,004h,0c0h,04ah,0e0h,0f0h,0f0h,0e0h,0e0h	; a27f  .....B@@..J.....
	defb 0f0h,0e0h,0c0h,0c0h,080h,012h,000h,045h,020h,031h,03fh,01fh,000h,003h,001h,00ah	; a28f  .......E 1?.....
	defb 000h,047h,00eh,01fh,03fh,03eh,07ch,0f8h,0f0h,015h,000h,044h,009h,03dh,07ch,060h	; a29f  .G..?>|....D.=|`
	defb 00ch,000h,044h,0a0h,0a0h,030h,038h,004h,000h,041h,003h,004h,000h,052h,008h,00eh	; a2af  ..D..08..A...R..
	defb 00ch,080h,000h,000h,010h,018h,018h,000h,000h,006h,002h,003h,007h,007h,001h,000h	; a2bf  ................
	defb 003h,006h,048h,00eh,00eh,01eh,01eh,03eh,03ch,040h,040h,004h,0c0h,046h,0e0h,060h	; a2cf  ..H....><@@..F.`
	defb 070h,0f0h,0e0h,0c0h,018h,000h,047h,001h,001h,000h,001h,043h,07fh,07fh,007h,000h	; a2df  p.....G....C....
	defb 049h,00fh,01fh,03eh,0fch,000h,0e0h,0e0h,0c0h,080h,015h,000h,046h,009h,01dh,03ch	; a2ef  I..>........F..<
	defb 070h,030h,010h,00ah,000h,044h,0a0h,0a0h,020h,020h,004h,000h,041h,003h,003h,000h	; a2ff  p0...D..  ..A...
	defb 003h,001h,042h,000h,080h,004h,000h,049h,080h,080h,000h,006h,002h,003h,006h,000h	; a30f  ..B....I........
	defb 000h,003h,003h,053h,007h,00eh,03ch,078h,078h,03ch,018h,040h,040h,0c0h,0c0h,040h	; a31f  ...S..<xx<.@@..@
	defb 040h,0e0h,0f0h,038h,01ch,01ch,010h,009h,000h,003h,001h,00ch,000h,047h,0c0h,080h	; a32f  @..8.........G..
	defb 080h,0c0h,0e7h,07fh,03eh,005h,000h,041h,001h,003h,003h,042h,02fh,03eh,00ah,000h	; a33f  ....>..A...B/>..
	defb 041h,0c0h,003h,0e0h,041h,0c0h,00bh,000h,046h,009h,01dh,03ch,038h,01eh,006h,00ah	; a34f  A...A...F..<8...
	defb 000h,042h,0a0h,0a0h,005h,000h,04ah,001h,001h,000h,000h,018h,018h,006h,00eh,00ch	; a35f  .B....J.........
	defb 0c0h,007h,000h,041h,001h,005h,000h,056h,003h,01dh,038h,038h,070h,0f0h,0f0h,070h	; a36f  ...A...V..88p..p
	defb 020h,000h,020h,0a0h,0a0h,060h,020h,040h,0c0h,0c0h,0e0h,07eh,01eh,018h,007h,000h	; a37f   . ..` @...~....
	defb 046h,00eh,01fh,01fh,00fh,007h,001h,00dh,000h,044h,080h,0d0h,0f0h,0e0h,008h,000h	; a38f  F........D......
	defb 045h,001h,001h,007h,0ffh,0fch,00ch,000h,042h,080h,080h,00bh,000h,046h,002h,003h	; a39f  E.......B....F..
	defb 007h,003h,001h,001h,00ah,000h,049h,0d0h,058h,050h,080h,0c0h,080h,000h,000h,001h	; a3af  ......I.XP......
	defb 004h,000h,044h,018h,038h,030h,0c0h,007h,000h,041h,001h,004h,000h,043h,001h,003h	; a3bf  ..D.80...A...C..
	defb 003h,004h,007h,047h,003h,003h,007h,007h,020h,0a0h,0a0h,003h,0e0h,04ah,070h,038h	; a3cf  ...G.... ....Jp8
	defb 01ch,01eh,03ch,080h,0c0h,0e0h,0e0h,0c0h,015h,000h,046h,004h,000h,038h,078h,0ffh	; a3df  ..<.......F..8x.
	defb 0ffh,007h,000h,049h,0e0h,0c2h,07eh,03ch,000h,000h,020h,0c0h,080h,015h,000h,046h	; a3ef  ...I..~<.. ....F
	defb 002h,003h,003h,007h,007h,004h,00ah,000h,045h,0d0h,058h,058h,018h,010h,003h,000h	; a3ff  ........E.XX....
	defb 041h,001h,003h,000h,045h,060h,0e0h,0c0h,000h,0c0h,004h,000h,044h,010h,018h,000h	; a40f  A...E`......D...
	defb 001h,003h,000h,044h,001h,001h,003h,003h,003h,007h,042h,003h,001h,003h,000h,043h	; a41f  ...D......B....C
	defb 020h,0a0h,0a0h,005h,0e0h,046h,080h,000h,0c0h,0f0h,0f0h,0e0h,013h,000h,048h,018h	; a42f   ....F........H.
	defb 078h,078h,03ch,00eh,000h,007h,007h,00bh,000h,045h,008h,00ch,01ch,0f8h,0e0h,017h	; a43f  xx<......E......
	defb 000h,045h,002h,003h,007h,01fh,01ch,00bh,000h,045h,0d0h,058h,05ch,00ch,008h,003h	; a44f  .E.......E.X\...
	defb 000h,000h	; a45f

; ----------------------------------------------------------------------
; DATOS pasos: Cuatro sentidos (abajo, arriba, derecha, izquierda): tres veces
;   sonido y postura, y FF. El sonido 32 no existe: silencio
;   0xa461..0xa489  (40 bytes)
DATA_pasos:
	defb 005h	; a461
	defw 0e400h	; a462
	defb 032h	; a464
	defw 0e488h	; a465
	defb 00eh	; a467
	defw 0e510h	; a468
	defb 0ffh	; a46a
	defb 005h	; a46b
	defw 0e598h	; a46c
	defb 032h	; a46e
	defw 0e620h	; a46f
	defb 00eh	; a471
	defw 0e6a8h	; a472
	defb 0ffh	; a474
	defb 005h	; a475
	defw 0e730h	; a476
	defb 032h	; a478
	defw 0e7b8h	; a479
	defb 00eh	; a47b
	defw 0e840h	; a47c
	defb 0ffh	; a47e
	defb 005h	; a47f
	defw 0e8c8h	; a480
	defb 032h	; a482
	defw 0e950h	; a483
	defb 00eh	; a485
	defw 0e9d8h	; a486
	defb 0ffh	; a488

; ----------------------------------------------------------------------
; DATOS posturas: La de en medio de cada sentido, para el obrero quieto; y las
;   otras dos, para cuando anda sin avanzar
;   0xa489..0xa4a1  (24 bytes)
DATA_posturas:
	defw 0e488h,0e620h,0e7b8h,0e950h	; a489
	defw 0e510h,0e6a8h,0e840h,0e9d8h	; a491
	defw 0e400h,0e598h,0e730h,0e8c8h	; a499

; ======================================================================
; CODIGO 0xa4a1..0xa551  (176 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS VIGAS SE MUEVEN =====
; ----------------------------------------------------------------------
mueve_vigas:		; Reloj 1, cada cuadro: en uno las tumbadas y en el siguiente las de pie
	ld hl,0e103h		;a4a1   ; pares, las tumbadas; impares, las de pie
	inc (hl)			;a4a4
	bit 0,(hl)		;a4a5   ; los cuadros impares, las de pie
	jp nz,L_A4D9		;a4a7
	ld hl,0e17bh		;a4aa   ; las tumbadas, sin las pasarelas
	ld b,(hl)			;a4ad
	inc hl			;a4ae
L_A4AF:
	push bc			;a4af
	push hl			;a4b0
	ld a,01ah		;a4b1   ; fijas o con algun tornillo
	and (hl)			;a4b3
	jr nz,L_A4D0		;a4b4   ; no se mueven
	push hl			;a4b6
	pop iy		;a4b7
	dec (iy+001h)		;a4b9   ; cuadros hasta el paso siguiente
	jr nz,L_A4D0		;a4bc   ; aun parada
	ld (iy+001h),001h		;a4be   ; de aqui en adelante, un punto cada vez
	ld de,L_A4D0		;a4c2   ; la vuelta
	push de			;a4c5
	bit 7,(iy+000h)		;a4c6   ; hacia donde va
	jp nz,tumbada_hacia_el_final		;a4ca
	jp tumbada_hacia_el_principio		;a4cd
L_A4D0:
	pop hl			;a4d0
	ld de,0000ah		;a4d1   ; la viga siguiente
	add hl,de			;a4d4
	pop bc			;a4d5
	djnz L_A4AF		;a4d6
	ret			;a4d8
L_A4D9:
	ld hl,0e208h		;a4d9   ; lo mismo con las de pie
	ld b,(hl)			;a4dc
	inc hl			;a4dd
L_A4DE:
	push bc			;a4de
	push hl			;a4df
	ld a,01ah		;a4e0
	and (hl)			;a4e2
	jr nz,L_A4FF		;a4e3
	push hl			;a4e5
	pop iy		;a4e6
	dec (iy+001h)		;a4e8   ; los cuadros hasta su paso
	jr nz,L_A4FF		;a4eb
	ld (iy+001h),001h		;a4ed   ; los cuadros hasta su paso
	ld de,L_A4FF		;a4f1   ; la vuelta
	push de			;a4f4
	bit 7,(iy+000h)		;a4f5   ; hacia abajo
	jp nz,de_pie_hacia_el_final		;a4f9
	jp de_pie_hacia_el_principio		;a4fc
L_A4FF:
	pop hl			;a4ff
	ld de,0000ah		;a500   ; la viga siguiente
	add hl,de			;a503
	pop bc			;a504
	djnz L_A4DE		;a505
	ret			;a507

; ----------------------------------------------------------------------
; ===== DIBUJAR EL BORDE DE UNA VIGA =====
; Las vigas son rombos de 16 puntos de alto: cada linea va un punto mas a la izquierda que la de encima. Correr una viga un punto es
; cambiar una diagonal de puntos en cada borde y volver a pintar sus agujeros.
; ----------------------------------------------------------------------
invierte_diagonal:		; Los 16 puntos de una diagonal, a partir del punto A del caracter HL
	push hl			;a508
	push af			;a509
	push hl			;a50a
	push hl			;a50b
	call lee_diagonal		;a50c   ; las ocho lineas de arriba
	pop hl			;a50f
	ld de,0e02ch		;a510   ; el bufer
	ld b,008h		;a513
	call copia_a_vram		;a515   ; y a la pantalla
	pop hl			;a518
	ld bc,000f8h		;a519   ; el caracter de abajo a la izquierda
	add hl,bc			;a51c
	push hl			;a51d
	ld a,008h		;a51e   ; las ocho enteras
	call lee_diagonal		;a520
	pop hl			;a523
	ld de,0e02ch		;a524   ; de paso
	ld b,008h		;a527
	call copia_a_vram		;a529
	pop af			;a52c
	pop hl			;a52d
	ret			;a52e
lee_diagonal:		; Lee un caracter y le invierte un punto por linea, salvo en la linea 7 - A
	ld c,099h		;a52f
	out (c),l		;a531   ; para leer
	out (c),h		;a533
	ld c,a			;a535
	inc c			;a536
	ld hl,0a551h		;a537   ; un punto por linea
	ld de,0e02ch		;a53a   ; de paso
	ld b,008h		;a53d
L_A53F:
	ld a,c			;a53f
	cp b			;a540   ; la que no se toca
	jr z,L_A549		;a541
	in a,(098h)		;a543
	xor (hl)			;a545   ; invertida
	jp L_A54B		;a546
L_A549:
	in a,(098h)		;a549   ; tal cual
L_A54B:
	ld (de),a			;a54b
	inc hl			;a54c
	inc de			;a54d
	djnz L_A53F		;a54e
	ret			;a550

; ----------------------------------------------------------------------
; DATOS puntos: Un punto por linea, de derecha a izquierda
;   0xa551..0xa559  (8 bytes)
DATA_puntos:
	defb 001h,002h,004h,008h,010h,020h,040h,080h	; a551  ..... @.

; ======================================================================
; CODIGO 0xa559..0xa5d0  (119 bytes)
; ======================================================================


raya_de_viga:		; Una raya de 24 puntos a partir del punto A del caracter DE: los extremos se invierten y el centro se llena con A'
	nop			;a559   ; tiempo para el VDP
	nop			;a55a   ; tiempo para el VDP
	nop			;a55b   ; tiempo para el VDP
	ex de,hl			;a55c
	ld hl,0a5d0h		;a55d   ; lo que cae en el primer caracter
	ld c,a			;a560
	ld b,000h		;a561
	add hl,bc			;a563
	push hl			;a564
	ld c,099h		;a565   ; para leer mas tarde
	out (c),e		;a567
	out (c),d		;a569
	nop			;a56b   ; deja tiempo al VDP
	nop			;a56c   ; tiempo para el VDP
	nop			;a56d   ; tiempo para el VDP
	nop			;a56e   ; tiempo para el VDP
	in a,(098h)		;a56f   ; lee lo que hay
	xor (hl)			;a571   ; invierte su parte
	ex de,hl			;a572
	ld e,a			;a573
	ld c,099h		;a574   ; y lo escribe
	out (c),l		;a576
	ld a,h			;a578
	or 040h		;a579
	out (c),a		;a57b   ; al VDP
	ld c,098h		;a57d
	out (c),e		;a57f
	ex af,af'			;a581   ; el color liso del centro
	ld e,a			;a582
	ex af,af'			;a583   ; el otro A
	ld c,008h		;a584
	add hl,bc			;a586   ; el segundo caracter
	ld c,099h		;a587
	out (c),l		;a589
	ld a,h			;a58b
	or 040h		;a58c
	out (c),a		;a58e   ; al VDP
	ld c,098h		;a590
	out (c),e		;a592   ; lleno
	nop			;a594   ; tiempo para el VDP
	nop			;a595   ; tiempo para el VDP
	nop			;a596   ; tiempo para el VDP
	ld c,008h		;a597
	add hl,bc			;a599   ; el tercero
	ld c,099h		;a59a
	out (c),l		;a59c
	ld a,h			;a59e
	or 040h		;a59f
	out (c),a		;a5a1   ; al VDP
	ld c,098h		;a5a3
	out (c),e		;a5a5
	ld c,008h		;a5a7
	add hl,bc			;a5a9   ; el cuarto
	nop			;a5aa   ; tiempo para el VDP
	nop			;a5ab   ; tiempo para el VDP
	nop			;a5ac   ; tiempo para el VDP
	nop			;a5ad   ; tiempo para el VDP
	ld c,099h		;a5ae   ; para leer
	out (c),l		;a5b0
	out (c),h		;a5b2
	nop			;a5b4   ; tiempo para el VDP
	nop			;a5b5   ; tiempo para el VDP
	nop			;a5b6   ; tiempo para el VDP
	in a,(098h)		;a5b7
	ex de,hl			;a5b9
	pop hl			;a5ba   ; la tabla
	ld bc,0000ah		;a5bb
	add hl,bc			;a5be   ; diez mas alla: lo que cae en el ultimo
	xor (hl)			;a5bf
	ex de,hl			;a5c0
	ld e,a			;a5c1
	ld c,099h		;a5c2   ; y lo escribe
	out (c),l		;a5c4
	ld a,h			;a5c6
	or 040h		;a5c7
	out (c),a		;a5c9   ; al VDP
	ld c,098h		;a5cb
	out (c),e		;a5cd
	ret			;a5cf

; ----------------------------------------------------------------------
; DATOS bordes: Para cada punto del caracter, lo que queda a su derecha y lo
;   que queda a su izquierda
;   0xa5d0..0xa5e2  (18 bytes)
DATA_bordes:
	defb 000h,001h,003h,007h,00fh,01fh,03fh,07fh,0ffh	; a5d0  ......?..
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,000h	; a5d9  .........

; ======================================================================
; CODIGO 0xa5e2..0xa88e  (684 bytes)
; ======================================================================


borde_entero:		; Escribe el borde diagonal de una viga: ocho lineas del caracter HL y ocho del de abajo a la izquierda, con la tabla DE
	push hl			;a5e2
	push af			;a5e3
	ld b,a			;a5e4   ; el punto por el que va
	push de			;a5e5
	call ocho_del_borde		;a5e6   ; las lineas de arriba
	pop de			;a5e9
	ld bc,000f8h		;a5ea   ; el caracter de abajo a la izquierda
	add hl,bc			;a5ed
	ld b,009h		;a5ee
	call ocho_del_borde		;a5f0
	pop af			;a5f3
	pop hl			;a5f4
	ret			;a5f5
ocho_del_borde:		; Ocho lineas de la tabla DE; en la linea 8 - B, un cero
	ld c,099h		;a5f6   ; para escribir
	out (c),l		;a5f8
	ld a,h			;a5fa
	or 040h		;a5fb
	out (c),a		;a5fd   ; al VDP
	ld c,098h		;a5ff
	ld a,008h		;a601   ; cual
	sub b			;a603
	ld b,008h		;a604   ; ocho lineas
L_A606:
	dec a			;a606
	jr nz,L_A611		;a607
	out (c),a		;a609   ; el cero
	nop			;a60b   ; tiempo para el VDP
	nop			;a60c   ; tiempo para el VDP
	inc de			;a60d
	djnz L_A606		;a60e
	ret			;a610
L_A611:
	ex af,af'			;a611   ; el otro A
	ld a,(de)			;a612   ; de la tabla
	out (c),a		;a613   ; al VDP
	ex af,af'			;a615   ; el otro A
	nop			;a616   ; tiempo para el VDP
	nop			;a617   ; tiempo para el VDP
	inc de			;a618
	djnz L_A606		;a619
	ret			;a61b
pinta_agujero:		; Una lista de trozos: cuantos, y de cada uno lo que hay que saltar, cuantos bytes y los bytes
	ld a,(de)			;a61c   ; cuantos trozos
	ld b,a			;a61d
	inc de			;a61e
L_A61F:
	push bc			;a61f
	ld a,(de)			;a620
	ld c,a			;a621   ; salta
	ld b,000h		;a622
	add hl,bc			;a624
	inc de			;a625
	call escribe_trozo		;a626   ; y lo escribe
	pop bc			;a629
	djnz L_A61F		;a62a   ; el siguiente
	ret			;a62c
escribe_trozo:		; A bytes de DE en la VRAM HL; el primero dice cuantos
	ld a,(de)			;a62d   ; cuantos
	ld b,a			;a62e
	inc de			;a62f
copia_a_vram:		; B bytes de DE en la VRAM HL
	ld c,099h		;a630   ; para escribir
	out (c),l		;a632
	ld a,h			;a634
	or 040h		;a635
	out (c),a		;a637   ; al VDP
	ld c,098h		;a639
L_A63B:
	ld a,(de)			;a63b
	out (c),a		;a63c   ; al VDP
	inc de			;a63e
	nop			;a63f   ; tiempo para el VDP
	nop			;a640   ; tiempo para el VDP
	nop			;a641   ; tiempo para el VDP
	djnz L_A63B		;a642
	ret			;a644

; ----------------------------------------------------------------------
; ===== UN PUNTO DE UNA VIGA =====
; ----------------------------------------------------------------------
tumbada_hacia_el_final:		; Un punto a la derecha
	ld h,(iy+003h)		;a645   ; su sitio en la VRAM
	ld l,(iy+002h)		;a648   ; su sitio en la VRAM, abajo
	inc hl			;a64b   ; su sitio en la VRAM
	ld (iy+003h),h		;a64c   ; su sitio en la VRAM
	ld (iy+002h),l		;a64f   ; su sitio en la VRAM, abajo
	dec (iy+004h)		;a652   ; uno menos por andar
	jp z,llega_al_final		;a655   ; ha llegado
	ld e,(iy+008h)		;a658   ; su X en el piso
	ld d,(iy+009h)		;a65b   ; su sitio en el piso, arriba
	inc de			;a65e
	ld (iy+008h),e		;a65f   ; su sitio en el piso
	ld (iy+009h),d		;a662   ; su sitio en el piso, arriba
	ld a,l			;a665
	dec a			;a666
	and 007h		;a667   ; el punto del caracter
	res 5,(iy+000h)		;a669   ; ya no esta al principio
	push hl			;a66d
	ld c,a			;a66e   ; el punto del borde, en C
	ld a,(iy+005h)		;a66f   ; lo que ha andado
	sub (iy+004h)		;a672   ; lo que le queda por andar
	cp 007h		;a675   ; los siete primeros puntos: el caracter es tambien de lo de al lado
	jp c,L_A684		;a677
	ld a,c			;a67a   ; el punto del borde
	ld de,0a5d0h		;a67b   ; borde izquierdo: el caracter entero
	call borde_entero		;a67e
	jp L_A688		;a681   ; y ahora el otro
L_A684:
	ld a,c			;a684   ; el punto del borde
	call invierte_diagonal		;a685   ; borde izquierdo: solo la diagonal
L_A688:
	ld e,(iy+006h)		;a688   ; su otro extremo
	ld d,000h		;a68b
	add hl,de			;a68d
	ld c,a			;a68e   ; al caracter donde acaba
	ld a,(iy+004h)		;a68f   ; lo que le queda
	cp 007h		;a692   ; los siete ultimos
	jp c,L_A6A1		;a694
	ld a,c			;a697   ; el punto del borde
	ld de,0a5d9h		;a698   ; borde derecho: el caracter entero
	call borde_entero		;a69b
	jp agujeros_tumbada		;a69e   ; y los agujeros
L_A6A1:
	ld a,c			;a6a1   ; el punto del borde
	call invierte_diagonal		;a6a2   ; borde derecho: solo la diagonal
agujeros_tumbada:		; Pinta los agujeros de una viga tumbada: uno al principio y otro al final
	ld c,a			;a6a5
	sla c		;a6a6   ; dos bytes por punto del caracter
	ld b,000h		;a6a8
	ld hl,0a931h		;a6aa
	add hl,bc			;a6ad
	ld e,(hl)			;a6ae   ; la lista que toca
	inc hl			;a6af
	ld d,(hl)			;a6b0
	pop hl			;a6b1   ; el sitio de la viga
	push hl			;a6b2
	push de			;a6b3
	call pinta_agujero		;a6b4   ; el primero
	pop de			;a6b7
	pop hl			;a6b8   ; y otra vez
	ld a,(iy+006h)		;a6b9   ; lo que mide
	sub 018h		;a6bc   ; una sola casilla
	ret z			;a6be   ; uno nada mas
	ld c,a			;a6bf
	ld b,000h		;a6c0
	add hl,bc			;a6c2   ; a la ultima casilla
	jp pinta_agujero		;a6c3   ; el de la ultima casilla
llega_al_final:		; Parada al final
	set 6,(iy+000h)		;a6c6   ; parada al final
	res 7,(iy+000h)		;a6ca   ; la proxima vez, de vuelta
	jp descansa		;a6ce
tumbada_hacia_el_principio:		; Un punto a la izquierda
	ld h,(iy+003h)		;a6d1   ; su sitio en la VRAM
	ld l,(iy+002h)		;a6d4   ; su sitio en la VRAM, abajo
	dec hl			;a6d7
	ld (iy+003h),h		;a6d8   ; su sitio en la VRAM
	ld (iy+002h),l		;a6db   ; su sitio en la VRAM, abajo
	dec (iy+004h)		;a6de   ; uno menos por andar
	jp z,llega_al_principio		;a6e1   ; ha llegado
	ld e,(iy+008h)		;a6e4   ; su X en el piso
	ld d,(iy+009h)		;a6e7   ; su sitio en el piso, arriba
	dec de			;a6ea
	ld (iy+008h),e		;a6eb   ; su sitio en el piso
	ld (iy+009h),d		;a6ee   ; su sitio en el piso, arriba
	ld a,l			;a6f1
	dec a			;a6f2
	and 007h		;a6f3   ; el punto del caracter
	res 6,(iy+000h)		;a6f5   ; ya no esta al final
	push hl			;a6f9
	ld c,a			;a6fa
	ld a,(iy+004h)		;a6fb   ; lo que le queda
	cp 007h		;a6fe   ; los siete ultimos
	jp c,L_A70D		;a700
	ld a,c			;a703
	ld de,0a5d1h		;a704   ; borde izquierdo: el caracter entero
	call borde_entero		;a707
	jp L_A711		;a70a
L_A70D:
	ld a,c			;a70d
	call invierte_diagonal		;a70e   ; borde izquierdo: solo la diagonal
L_A711:
	ld e,(iy+006h)		;a711   ; su otro extremo
	ld d,000h		;a714
	add hl,de			;a716
	ld c,a			;a717
	ld a,(iy+005h)		;a718   ; su recorrido
	sub (iy+004h)		;a71b   ; lo que ha andado
	cp 007h		;a71e   ; los siete primeros
	jp c,L_A72D		;a720
	ld a,c			;a723
	ld de,0a5dah		;a724   ; borde derecho: el caracter entero
	call borde_entero		;a727
	jp un_punto_antes		;a72a
L_A72D:
	ld a,c			;a72d
	call invierte_diagonal		;a72e   ; borde derecho: solo la diagonal
	jp un_punto_antes		;a731
un_punto_antes:		; Los agujeros, para una viga que va hacia atras
	pop hl			;a734   ; el sitio de la viga
	dec hl			;a735   ; un punto antes
	ld a,l			;a736
	dec a			;a737
	and 007h		;a738
	push hl			;a73a   ; otra vez a la pila
	jp agujeros_tumbada		;a73b
llega_al_principio:		; Parada al principio
	set 5,(iy+000h)		;a73e   ; parada al principio
	set 7,(iy+000h)		;a742   ; la proxima vez, hacia el final
descansa:		; La tumbada se queda parada un cuadro de los suyos por cada punto que mide
	ld a,(iy+005h)		;a746   ; otra vez todo por andar
	ld (iy+004h),a		;a749   ; lo que le queda por andar
	ld a,(iy+006h)		;a74c   ; 24, 48 o 72
	ld (iy+001h),a		;a74f   ; los cuadros hasta su paso
	ret			;a752
de_pie_hacia_el_final:		; Un punto hacia abajo
	dec (iy+004h)		;a753   ; uno menos por andar
	jp z,L_A7D8		;a756   ; ha llegado
	ld e,(iy+008h)		;a759   ; su Y en el piso
	ld d,(iy+009h)		;a75c   ; su sitio en el piso, arriba
	inc de			;a75f
	ld (iy+008h),e		;a760   ; su sitio en el piso
	ld (iy+009h),d		;a763   ; su sitio en el piso, arriba
	ld h,(iy+003h)		;a766   ; su sitio en la VRAM
	ld l,(iy+002h)		;a769   ; su sitio en la VRAM, abajo
	inc hl			;a76c   ; la linea de debajo
	ld a,l			;a76d
	and 007h		;a76e   ; la primera del caracter
	jp nz,L_A777		;a770   ; no
	ld de,000f0h		;a773   ; la fila de caracteres de abajo, uno a la izquierda
	add hl,de			;a776
L_A777:
	ld (iy+003h),h		;a777   ; su sitio en la VRAM
	ld (iy+002h),l		;a77a   ; su sitio en la VRAM, abajo
	res 5,(iy+000h)		;a77d   ; ya no esta al principio
	push hl			;a781
	push af			;a782
	push af			;a783
	push hl			;a784
	ex af,af'			;a785   ; el otro A
	ld a,000h		;a786   ; la raya de arriba se borra
	ex af,af'			;a788   ; el otro A
	call raya_de_viga		;a789
	ld b,(iy+006h)		;a78c   ; lo que mide
	ld de,001f0h		;a78f   ; dos filas de caracteres por casilla que mide
	ld hl,00000h		;a792
L_A795:
	add hl,de			;a795   ; una casilla mas
	djnz L_A795		;a796
	dec hl			;a798
	ex de,hl			;a799
	pop hl			;a79a
	add hl,de			;a79b   ; la linea que hay debajo de la viga
	pop af			;a79c
	dec a			;a79d   ; y su linea dentro del caracter
	and 007h		;a79e
	cp 007h		;a7a0   ; la ultima: cambia de fila
	jr nz,L_A7A9		;a7a2
	ld de,000f0h		;a7a4
	sbc hl,de		;a7a7
L_A7A9:
	nop			;a7a9   ; tiempo para el VDP
	nop			;a7aa   ; tiempo para el VDP
	nop			;a7ab   ; tiempo para el VDP
	nop			;a7ac   ; tiempo para el VDP
	ex af,af'			;a7ad   ; el otro A
	ld a,0ffh		;a7ae   ; llena
	ex af,af'			;a7b0   ; el otro A
	call raya_de_viga		;a7b1   ; la raya de abajo se pinta
agujeros_de_pie:		; Pinta los agujeros de una viga de pie: arriba y abajo
	pop af			;a7b4
L_A7B5:
	ld c,a			;a7b5
	sla c		;a7b6   ; dos bytes por punto
	ld b,000h		;a7b8
	ld hl,0a892h		;a7ba   ; la lista que toca
	add hl,bc			;a7bd
	ld e,(hl)			;a7be
	inc hl			;a7bf
	ld d,(hl)			;a7c0
	pop hl			;a7c1
	push de			;a7c2
	push hl			;a7c3
	call pinta_agujero		;a7c4   ; el primero
	pop hl			;a7c7
	pop de			;a7c8
	ld a,(iy+006h)		;a7c9   ; lo que mide
	dec a			;a7cc
	ret z			;a7cd   ; una casilla: uno nada mas
	ld bc,001f0h		;a7ce
L_A7D1:
	add hl,bc			;a7d1   ; la ultima casilla
	dec a			;a7d2
	jr nz,L_A7D1		;a7d3
	jp pinta_agujero		;a7d5   ; el segundo
L_A7D8:
	set 6,(iy+000h)		;a7d8   ; parada al final
	res 7,(iy+000h)		;a7dc   ; la proxima vez, hacia arriba
	ld h,(iy+003h)		;a7e0   ; su sitio en la VRAM
	ld l,(iy+002h)		;a7e3   ; su sitio en la VRAM, abajo
	inc hl			;a7e6
	jp guarda_y_descansa		;a7e7   ; y a descansar
de_pie_hacia_el_principio:		; Un punto hacia arriba
	dec (iy+004h)		;a7ea   ; uno menos por andar
	jp z,llega_arriba		;a7ed   ; ha llegado
	ld e,(iy+008h)		;a7f0   ; su Y en el piso
	ld d,(iy+009h)		;a7f3   ; su sitio en el piso, arriba
	dec de			;a7f6
	ld (iy+008h),e		;a7f7   ; su sitio en el piso
	ld (iy+009h),d		;a7fa   ; su sitio en el piso, arriba
	ld h,(iy+003h)		;a7fd   ; su sitio en la VRAM
	ld l,(iy+002h)		;a800   ; su sitio en la VRAM, abajo
	dec hl			;a803   ; la linea de encima
	ld a,l			;a804
	and 007h		;a805
	cp 007h		;a807
	jp nz,L_A812		;a809   ; sigue en el mismo caracter
	or a			;a80c
	ld de,000f0h		;a80d   ; la fila de caracteres de arriba, uno a la derecha
	sbc hl,de		;a810
L_A812:
	res 6,(iy+000h)		;a812   ; ya no esta al final
	ld (iy+003h),h		;a816   ; su sitio en la VRAM
	ld (iy+002h),l		;a819   ; su sitio en la VRAM, abajo
	push hl			;a81c
	push af			;a81d
	push af			;a81e
	push hl			;a81f
	ex af,af'			;a820   ; el otro A
	ld a,0ffh		;a821   ; llena
	ex af,af'			;a823   ; el otro A
	call raya_de_viga		;a824   ; la raya de arriba se pinta
	ld b,(iy+006h)		;a827   ; lo que mide
	ld de,001f0h		;a82a   ; dos filas por casilla que mide
	ld hl,00000h		;a82d
L_A830:
	add hl,de			;a830   ; una casilla mas
	djnz L_A830		;a831
	dec hl			;a833
	ex de,hl			;a834
	pop hl			;a835
	add hl,de			;a836   ; la linea que hay debajo de la viga
	pop af			;a837
	dec a			;a838   ; y su linea dentro del caracter
	and 007h		;a839
	cp 007h		;a83b   ; la ultima: cambia de fila
	jr nz,L_A844		;a83d
	ld de,000f0h		;a83f
	sbc hl,de		;a842
L_A844:
	nop			;a844   ; tiempo para el VDP
	nop			;a845   ; tiempo para el VDP
	nop			;a846   ; tiempo para el VDP
	nop			;a847   ; tiempo para el VDP
	ex af,af'			;a848   ; el otro A
	ld a,000h		;a849   ; vacia
	ex af,af'			;a84b   ; el otro A
	call raya_de_viga		;a84c   ; la raya de abajo se borra
un_punto_antes_de_pie:		; Los agujeros, para una viga que va hacia atras
	pop af			;a84f
	pop hl			;a850
	dec hl			;a851   ; la linea de encima
	dec a			;a852
	and 007h		;a853
	cp 007h		;a855
	jr nz,L_A85E		;a857
	ld de,000f0h		;a859   ; la fila de caracteres de arriba
	sbc hl,de		;a85c
L_A85E:
	push hl			;a85e
	jp L_A7B5		;a85f
llega_arriba:		; Parada al principio
	set 5,(iy+000h)		;a862   ; parada al principio
	set 7,(iy+000h)		;a866   ; la proxima vez, hacia abajo
	ld h,(iy+003h)		;a86a   ; su sitio en la VRAM
	ld l,(iy+002h)		;a86d   ; su sitio en la VRAM, abajo
	dec hl			;a870   ; la linea de encima
guarda_y_descansa:		; Su sitio, y a esperar segun lo que mide
	ld (iy+003h),h		;a871   ; su sitio en la VRAM
	ld (iy+002h),l		;a874   ; su sitio en la VRAM, abajo
	ld a,(iy+005h)		;a877   ; otra vez todo por andar
	ld (iy+004h),a		;a87a   ; lo que le queda por andar
	jp L_A880		;a87d
L_A880:
	ld e,(iy+006h)		;a880   ; las casillas que mide
	ld d,000h		;a883
	ld hl,0a88eh		;a885   ; la tabla
	add hl,de			;a888
	ld a,(hl)			;a889
	ld (iy+001h),a		;a88a   ; 16, 32 o 48 de sus cuadros
	ret			;a88d

; ----------------------------------------------------------------------
; DATOS descansos_de_pie: Lo que espera parada una viga de pie de una, dos o
;   tres casillas
;   0xa88e..0xa892  (4 bytes)
DATA_descansos_de_pie:
	defb 000h,010h,020h,030h	; a88e

; ----------------------------------------------------------------------
; DATOS agujeros_de_pie_indice: Una lista por cada punto del caracter
;   0xa892..0xa8a2  (16 bytes)
DATA_agujeros_de_pie_indice:
	defw 0a8a2h,0a8b3h,0a8c5h,0a8d7h,0a8e9h,0a8fbh,0a90eh,0a920h	; a892

; ----------------------------------------------------------------------
; DATOS agujeros_de_pie_listas: El agujero de 8 x 6 puntos, corrido de linea
;   en linea
;   0xa8a2..0xa931  (143 bytes)
DATA_agujeros_de_pie_listas:
	defb 003h,00dh,003h,0ffh,0c1h,081h,0f4h,003h,0ffh,0ffh,0ffh,007h,004h,001h,003h,007h	; a8a2  ................
	defb 0ffh,003h,00dh,002h,0ffh,083h,0f3h,004h,0feh,0feh,0feh,0ffh,007h,005h,003h,003h	; a8b2  ................
	defb 007h,00fh,0ffh,003h,00dh,001h,0ffh,0f3h,004h,0fch,0fch,0fch,0ffh,006h,006h,007h	; a8c2  ................
	defb 007h,007h,00fh,01fh,0ffh,002h,0feh,006h,0feh,0fch,0f8h,0f8h,0f8h,0ffh,007h,007h	; a8d2  ................
	defb 0ffh,00fh,00fh,00fh,01fh,03fh,0ffh,002h,0fdh,007h,0ffh,0fch,0f8h,0f0h,0f0h,0f0h	; a8e2  .....?..........
	defb 0ffh,008h,006h,0ffh,01fh,01fh,01fh,03fh,07fh,003h,0fdh,006h,0ffh,0f8h,0f0h,0e0h	; a8f2  .......?........
	defb 0e0h,0e0h,008h,005h,0ffh,03fh,03fh,03fh,07fh,0f6h,001h,0ffh,003h,0fdh,005h,0ffh	; a902  .....???........
	defb 0f0h,0e0h,0c0h,0c0h,008h,004h,0ffh,07fh,07fh,07fh,0f5h,002h,0c1h,0ffh,003h,0fdh	; a912  ................
	defb 004h,0ffh,0e0h,0c0h,080h,008h,003h,0ffh,0ffh,0ffh,0f4h,003h,081h,083h,0ffh	; a922  ...............

; ----------------------------------------------------------------------
; DATOS agujeros_tumbada_indice: Una lista por cada punto del caracter
;   0xa931..0xa941  (16 bytes)
DATA_agujeros_tumbada_indice:
	defw 0a941h,0a952h,0a964h,0a977h,0a98ah,0a99dh,0a9b0h,0a9c2h	; a931

; ----------------------------------------------------------------------
; DATOS agujeros_tumbada_listas: El mismo agujero, corrido de punto en punto
;   0xa941..0xa9d1  (144 bytes)
DATA_agujeros_tumbada_listas:
	defb 004h,00dh,002h,0e0h,0c0h,008h,002h,0ffh,0ffh,0f2h,003h,080h,081h,083h,008h,001h	; a941  ................
	defb 0ffh,004h,00ch,002h,0f0h,0e0h,008h,002h,07fh,07fh,0f2h,003h,0c0h,0c0h,0c1h,008h	; a951  ................
	defb 002h,07fh,0ffh,004h,00bh,002h,0f8h,0f0h,008h,002h,03fh,03fh,0f2h,003h,0e0h,0e0h	; a961  ..........??....
	defb 0e0h,008h,003h,03fh,07fh,0ffh,004h,00ah,002h,0fch,0f8h,008h,002h,01fh,01fh,0f2h	; a971  ...?............
	defb 003h,0f0h,0f0h,0f0h,008h,003h,01fh,03fh,07fh,004h,009h,002h,0feh,0fch,008h,002h	; a981  .......?........
	defb 00fh,00fh,0f2h,003h,0f8h,0f8h,0f8h,008h,003h,00fh,01fh,03fh,004h,008h,002h,0ffh	; a991  ...........?....
	defb 0feh,008h,002h,007h,007h,0f2h,003h,0fch,0fch,0fch,008h,003h,007h,00fh,01fh,004h	; a9a1  ................
	defb 008h,001h,0ffh,007h,002h,083h,003h,0f2h,003h,0feh,0feh,0feh,008h,003h,003h,007h	; a9b1  ................
	defb 00fh,003h,00eh,002h,0c1h,081h,0f2h,003h,0ffh,0ffh,0ffh,008h,003h,001h,003h,007h	; a9c1  ................

; ----------------------------------------------------------------------
; DATOS niveles_de_salida: 0, 8 y 16 en binario y en BCD: el nivel de antes de
;   cada opcion del menu
;   0xa9d1..0xa9d7  (6 bytes)
DATA_niveles_de_salida:
	defb 000h,008h,010h	; a9d1
	defb 000h,008h,016h	; a9d4

; ----------------------------------------------------------------------
; DATOS planta_1: Planta un solo piso, nivel 1; un solo piso, nivel 2; de
;   abajo 7
;   0xa9d7..0xaa01  (42 bytes)

; ----------------------------------------------------------------------
; ===== LAS VEINTE PLANTAS =====
; Tres cantidades y dos bytes por viga (ver 0x91B4): primero las tumbadas y despues las de pie.
; ----------------------------------------------------------------------
DATA_planta_1:
	defb 005h,007h,009h	; a9d7
	defb 00fh,071h	; a9da
	defb 019h,010h	; a9dc
	defb 032h,010h	; a9de
	defb 043h,073h	; a9e0
	defb 04dh,012h	; a9e2
	defb 085h,06ah	; a9e4
	defb 009h,029h	; a9e6
	defb 0a8h,00ah	; a9e8
	defb 0d2h,011h	; a9ea
	defb 006h,008h,009h	; a9ec
	defb 0a4h,00ah	; a9ef
	defb 008h,074h	; a9f1
	defb 025h,010h	; a9f3
	defb 042h,008h	; a9f5
	defb 03dh,008h	; a9f7
	defb 0b4h,08ah	; a9f9
	defb 093h,012h	; a9fb
	defb 0bfh,029h	; a9fd
	defb 004h,00bh	; a9ff

; ----------------------------------------------------------------------
; DATOS planta_2: Planta un solo piso, nivel 3; un solo piso, nivel 4; de
;   abajo 8
;   0xaa01..0xaa2b  (42 bytes)
DATA_planta_2:
	defb 008h,009h,00ah	; aa01
	defb 007h,0eah	; aa04
	defb 010h,010h	; aa06
	defb 01bh,010h	; aa08
	defb 0a6h,0cah	; aa0a
	defb 030h,010h	; aa0c
	defb 0b7h,032h	; aa0e
	defb 044h,010h	; aa10
	defb 04eh,01ah	; aa12
	defb 0c8h,009h	; aa14
	defb 053h,029h	; aa16
	defb 004h,006h,008h	; aa18
	defb 006h,008h	; aa1b
	defb 005h,05ah	; aa1d
	defb 0b2h,0cah	; aa1f
	defb 093h,009h	; aa21
	defb 0a9h,032h	; aa23
	defb 043h,069h	; aa25
	defb 00eh,029h	; aa27
	defb 0aah,00ah	; aa29

; ----------------------------------------------------------------------
; DATOS planta_3: Planta de arriba 5
;   0xaa2b..0xaa55  (42 bytes)
DATA_planta_3:
	defb 006h,008h,00ah	; aa2b
	defb 00eh,012h	; aa2e
	defb 018h,008h	; aa30
	defb 0a2h,032h	; aa32
	defb 026h,072h	; aa34
	defb 04dh,010h	; aa36
	defb 01dh,010h	; aa38
	defb 099h,06ah	; aa3a
	defb 039h,008h	; aa3c
	defb 033h,009h	; aa3e
	defb 0d1h,009h	; aa40
	defb 005h,007h,008h	; aa42
	defb 003h,018h	; aa45
	defb 0aeh,072h	; aa47
	defb 088h,071h	; aa49
	defb 030h,071h	; aa4b
	defb 0b1h,00bh	; aa4d
	defb 009h,069h	; aa4f
	defb 032h,039h	; aa51
	defb 03eh,009h	; aa53

; ----------------------------------------------------------------------
; DATOS planta_4: Planta de abajo 1
;   0xaa55..0xaa7d  (40 bytes)
DATA_planta_4:
	defb 007h,009h,009h	; aa55
	defb 022h,018h	; aa58
	defb 02eh,018h	; aa5a
	defb 032h,018h	; aa5c
	defb 0b7h,0d2h	; aa5e
	defb 03ch,0eah	; aa60
	defb 050h,02ah	; aa62
	defb 0c6h,011h	; aa64
	defb 09ah,011h	; aa66
	defb 005h,054h	; aa68
	defb 006h,006h,008h	; aa6a
	defb 084h,02ah	; aa6d
	defb 0c4h,009h	; aa6f
	defb 093h,034h	; aa71
	defb 04fh,008h	; aa73
	defb 0bfh,0f1h	; aa75
	defb 01fh,0a9h	; aa77
	defb 09eh,029h	; aa79
	defb 08fh,009h	; aa7b

; ----------------------------------------------------------------------
; DATOS planta_5: Planta de en medio 1
;   0xaa7d..0xaaa7  (42 bytes)
DATA_planta_5:
	defb 007h,008h,00ah	; aa7d
	defb 081h,07bh	; aa80
	defb 00dh,010h	; aa82
	defb 012h,010h	; aa84
	defb 0bah,071h	; aa86
	defb 043h,018h	; aa88
	defb 04dh,018h	; aa8a
	defb 0c6h,019h	; aa8c
	defb 026h,009h	; aa8e
	defb 008h,031h	; aa90
	defb 03eh,029h	; aa92
	defb 005h,006h,008h	; aa94
	defb 08fh,033h	; aa97
	defb 010h,008h	; aa99
	defb 007h,034h	; aa9b
	defb 09fh,0f2h	; aa9d
	defb 0c2h,009h	; aa9f
	defb 01ah,0eah	; aaa1
	defb 017h,0e9h	; aaa3
	defb 018h,0e9h	; aaa5

; ----------------------------------------------------------------------
; DATOS planta_6: Planta de arriba 1
;   0xaaa7..0xaad1  (42 bytes)
DATA_planta_6:
	defb 006h,007h,009h	; aaa7
	defb 002h,033h	; aaaa
	defb 008h,010h	; aaac
	defb 010h,0f3h	; aaae
	defb 02dh,018h	; aab0
	defb 037h,032h	; aab2
	defb 04eh,010h	; aab4
	defb 032h,00ah	; aab6
	defb 050h,029h	; aab8
	defb 0a8h,009h	; aaba
	defb 005h,008h,009h	; aabc
	defb 00dh,04ah	; aabf
	defb 00eh,072h	; aac1
	defb 00fh,018h	; aac3
	defb 01ch,018h	; aac5
	defb 09dh,073h	; aac7
	defb 0c2h,049h	; aac9
	defb 0c3h,009h	; aacb
	defb 03eh,011h	; aacd
	defb 01bh,029h	; aacf

; ----------------------------------------------------------------------
; DATOS planta_7: Planta de abajo 2
;   0xaad1..0xaafb  (42 bytes)
DATA_planta_7:
	defb 008h,008h,009h	; aad1
	defb 088h,06ah	; aad4
	defb 018h,034h	; aad6
	defb 023h,018h	; aad8
	defb 02fh,018h	; aada
	defb 03bh,018h	; aadc
	defb 0c3h,00ah	; aade
	defb 0c7h,011h	; aae0
	defb 04dh,013h	; aae2
	defb 039h,029h	; aae4
	defb 003h,006h,009h	; aae6
	defb 007h,010h	; aae9
	defb 09eh,0d1h	; aaeb
	defb 0aah,031h	; aaed
	defb 004h,069h	; aaef
	defb 085h,029h	; aaf1
	defb 0aeh,06ah	; aaf3
	defb 006h,029h	; aaf5
	defb 0adh,009h	; aaf7
	defb 029h,008h	; aaf9

; ----------------------------------------------------------------------
; DATOS planta_8: Planta de en medio 2
;   0xaafb..0xab25  (42 bytes)
DATA_planta_8:
	defb 008h,008h,009h	; aafb
	defb 082h,071h	; aafe
	defb 006h,01ah	; ab00
	defb 00dh,008h	; ab02
	defb 012h,008h	; ab04
	defb 097h,07dh	; ab06
	defb 025h,010h	; ab08
	defb 0c6h,012h	; ab0a
	defb 04dh,015h	; ab0c
	defb 021h,02ah	; ab0e
	defb 005h,007h,009h	; ab10
	defb 005h,010h	; ab13
	defb 024h,0f3h	; ab15
	defb 030h,031h	; ab17
	defb 02dh,010h	; ab19
	defb 03bh,010h	; ab1b
	defb 028h,06ah	; ab1d
	defb 01fh,032h	; ab1f
	defb 0a7h,009h	; ab21
	defb 02fh,02ah	; ab23

; ----------------------------------------------------------------------
; DATOS planta_9: Planta de arriba 2
;   0xab25..0xab4f  (42 bytes)
DATA_planta_9:
	defb 007h,008h,008h	; ab25
	defb 002h,009h	; ab28
	defb 006h,00bh	; ab2a
	defb 004h,010h	; ab2c
	defb 08dh,053h	; ab2e
	defb 012h,010h	; ab30
	defb 045h,072h	; ab32
	defb 04dh,013h	; ab34
	defb 03dh,029h	; ab36
	defb 006h,008h,00ah	; ab38
	defb 01ah,010h	; ab3b
	defb 0aeh,032h	; ab3d
	defb 01bh,052h	; ab3f
	defb 030h,018h	; ab41
	defb 014h,0b3h	; ab43
	defb 033h,008h	; ab45
	defb 099h,072h	; ab47
	defb 018h,069h	; ab49
	defb 017h,029h	; ab4b
	defb 09dh,00ah	; ab4d

; ----------------------------------------------------------------------
; DATOS planta_10: Planta de abajo 3
;   0xab4f..0xab79  (42 bytes)
DATA_planta_10:
	defb 007h,008h,009h	; ab4f
	defb 085h,072h	; ab52
	defb 030h,018h	; ab54
	defb 044h,010h	; ab56
	defb 049h,008h	; ab58
	defb 0c6h,00ah	; ab5a
	defb 04dh,01ah	; ab5c
	defb 03ah,073h	; ab5e
	defb 01eh,069h	; ab60
	defb 053h,029h	; ab62
	defb 005h,006h,009h	; ab64
	defb 00fh,073h	; ab67
	defb 010h,0f1h	; ab69
	defb 009h,072h	; ab6b
	defb 011h,018h	; ab6d
	defb 02fh,018h	; ab6f
	defb 0b8h,049h	; ab71
	defb 0aah,009h	; ab73
	defb 004h,02bh	; ab75
	defb 01ch,029h	; ab77

; ----------------------------------------------------------------------
; DATOS planta_11: Planta de en medio 3
;   0xab79..0xaba3  (42 bytes)
DATA_planta_11:
	defb 007h,008h,009h	; ab79
	defb 002h,037h	; ab7c
	defb 02dh,018h	; ab7e
	defb 031h,018h	; ab80
	defb 037h,06ah	; ab82
	defb 0c5h,071h	; ab84
	defb 0cch,07ah	; ab86
	defb 049h,008h	; ab88
	defb 00fh,06ah	; ab8a
	defb 03ch,009h	; ab8c
	defb 006h,007h,009h	; ab8e
	defb 00dh,051h	; ab91
	defb 00eh,079h	; ab93
	defb 012h,018h	; ab95
	defb 030h,018h	; ab97
	defb 01eh,029h	; ab99
	defb 03eh,0b1h	; ab9b
	defb 0aah,009h	; ab9d
	defb 093h,00ah	; ab9f
	defb 01ah,009h	; aba1

; ----------------------------------------------------------------------
; DATOS planta_12: Planta de arriba 6
;   0xaba3..0xabcb  (40 bytes)
DATA_planta_12:
	defb 005h,006h,008h	; aba3
	defb 082h,031h	; aba6
	defb 005h,00ah	; aba8
	defb 09ah,032h	; abaa
	defb 0cfh,029h	; abac
	defb 04dh,010h	; abae
	defb 001h,008h	; abb0
	defb 031h,009h	; abb2
	defb 013h,029h	; abb4
	defb 006h,008h,009h	; abb6
	defb 00dh,00ah	; abb9
	defb 00fh,05ah	; abbb
	defb 042h,010h	; abbd
	defb 008h,029h	; abbf
	defb 01eh,010h	; abc1
	defb 029h,00ch	; abc3
	defb 034h,072h	; abc5
	defb 0a6h,04bh	; abc7
	defb 02fh,029h	; abc9

; ----------------------------------------------------------------------
; DATOS planta_13: Planta de abajo 4
;   0xabcb..0xabf3  (40 bytes)
DATA_planta_13:
	defb 007h,008h,009h	; abcb
	defb 012h,049h	; abce
	defb 0b8h,015h	; abd0
	defb 0c3h,0f1h	; abd2
	defb 04fh,012h	; abd4
	defb 04dh,010h	; abd6
	defb 053h,010h	; abd8
	defb 031h,008h	; abda
	defb 004h,03ch	; abdc
	defb 026h,02ah	; abde
	defb 004h,006h,008h	; abe0
	defb 091h,072h	; abe3
	defb 0bfh,009h	; abe5
	defb 010h,008h	; abe7
	defb 01fh,02ah	; abe9
	defb 08eh,02ah	; abeb
	defb 0a3h,02ah	; abed
	defb 0aah,009h	; abef
	defb 09ah,00ah	; abf1

; ----------------------------------------------------------------------
; DATOS planta_14: Planta de arriba 7
;   0xabf3..0xac1d  (42 bytes)
DATA_planta_14:
	defb 008h,008h,00ah	; abf3
	defb 002h,08ah	; abf6
	defb 021h,010h	; abf8
	defb 024h,010h	; abfa
	defb 027h,010h	; abfc
	defb 04eh,010h	; abfe
	defb 042h,009h	; ac00
	defb 0cch,009h	; ac02
	defb 045h,0a9h	; ac04
	defb 01ah,029h	; ac06
	defb 02eh,029h	; ac08
	defb 005h,007h,008h	; ac0a
	defb 008h,008h	; ac0d
	defb 085h,07bh	; ac0f
	defb 012h,03bh	; ac11
	defb 029h,053h	; ac13
	defb 00dh,009h	; ac15
	defb 009h,069h	; ac17
	defb 014h,029h	; ac19
	defb 0b4h,009h	; ac1b

; ----------------------------------------------------------------------
; DATOS planta_15: Planta de abajo 5
;   0xac1d..0xac43  (38 bytes)
DATA_planta_15:
	defb 006h,008h,009h	; ac1d
	defb 085h,02ah	; ac20
	defb 042h,010h	; ac22
	defb 04dh,008h	; ac24
	defb 0bbh,009h	; ac26
	defb 04fh,029h	; ac28
	defb 0d2h,031h	; ac2a
	defb 0a3h,00ah	; ac2c
	defb 027h,072h	; ac2e
	defb 037h,031h	; ac30
	defb 004h,005h,007h	; ac32
	defb 088h,01dh	; ac35
	defb 009h,0eah	; ac37
	defb 0b3h,039h	; ac39
	defb 010h,010h	; ac3b
	defb 084h,052h	; ac3d
	defb 0b4h,009h	; ac3f
	defb 0bfh,009h	; ac41

; ----------------------------------------------------------------------
; DATOS planta_16: Planta de en medio 4
;   0xac43..0xac6b  (40 bytes)
DATA_planta_16:
	defb 007h,007h,008h	; ac43
	defb 002h,053h	; ac46
	defb 010h,00ah	; ac48
	defb 037h,010h	; ac4a
	defb 053h,010h	; ac4c
	defb 0c2h,019h	; ac4e
	defb 0c6h,012h	; ac50
	defb 04eh,01ah	; ac52
	defb 024h,009h	; ac54
	defb 006h,008h,009h	; ac56
	defb 08fh,032h	; ac59
	defb 00dh,010h	; ac5b
	defb 013h,033h	; ac5d
	defb 01eh,010h	; ac5f
	defb 018h,031h	; ac61
	defb 0afh,069h	; ac63
	defb 0a6h,029h	; ac65
	defb 09fh,052h	; ac67
	defb 02ah,029h	; ac69

; ----------------------------------------------------------------------
; DATOS planta_17: Planta de arriba 3
;   0xac6b..0xac95  (42 bytes)
DATA_planta_17:
	defb 007h,008h,00ah	; ac6b
	defb 007h,018h	; ac6e
	defb 021h,010h	; ac70
	defb 025h,010h	; ac72
	defb 050h,018h	; ac74
	defb 037h,032h	; ac76
	defb 0c4h,0d9h	; ac78
	defb 0cch,012h	; ac7a
	defb 091h,04ah	; ac7c
	defb 002h,008h	; ac7e
	defb 004h,009h	; ac80
	defb 005h,007h,008h	; ac82
	defb 083h,071h	; ac85
	defb 086h,033h	; ac87
	defb 09dh,012h	; ac89
	defb 01ch,008h	; ac8b
	defb 023h,009h	; ac8d
	defb 029h,051h	; ac8f
	defb 0b4h,00ah	; ac91
	defb 014h,00ah	; ac93

; ----------------------------------------------------------------------
; DATOS planta_18: Planta de abajo 6
;   0xac95..0xacb9  (36 bytes)
DATA_planta_18:
	defb 006h,006h,008h	; ac95
	defb 004h,0f5h	; ac98
	defb 01ah,008h	; ac9a
	defb 0b7h,031h	; ac9c
	defb 045h,032h	; ac9e
	defb 0d0h,01ah	; aca0
	defb 04dh,010h	; aca2
	defb 0a4h,00ah	; aca4
	defb 03eh,009h	; aca6
	defb 006h,006h,007h	; aca8
	defb 08fh,032h	; acab
	defb 012h,009h	; acad
	defb 0a7h,009h	; acaf
	defb 0a9h,051h	; acb1
	defb 01eh,010h	; acb3
	defb 030h,018h	; acb5
	defb 018h,029h	; acb7

; ----------------------------------------------------------------------
; DATOS planta_19: Planta de arriba 4
;   0xacb9..0xace3  (42 bytes)
DATA_planta_19:
	defb 007h,007h,009h	; acb9
	defb 002h,012h	; acbc
	defb 022h,008h	; acbe
	defb 024h,010h	; acc0
	defb 0ach,072h	; acc2
	defb 04ch,018h	; acc4
	defb 04fh,018h	; acc6
	defb 032h,02ah	; acc8
	defb 093h,009h	; acca
	defb 0bch,009h	; accc
	defb 006h,008h,009h	; acce
	defb 00dh,06ah	; acd1
	defb 00fh,0cah	; acd3
	defb 006h,018h	; acd5
	defb 088h,03ch	; acd7
	defb 0b8h,069h	; acd9
	defb 031h,018h	; acdb
	defb 007h,069h	; acdd
	defb 0beh,04ah	; acdf
	defb 09eh,009h	; ace1

; ----------------------------------------------------------------------
; DATOS planta_20: Planta de arriba 8
;   0xace3..0xad07  (36 bytes)
DATA_planta_20:
	defb 005h,005h,006h	; ace3
	defb 002h,032h	; ace6
	defb 007h,04ah	; ace8
	defb 013h,049h	; acea
	defb 01ah,032h	; acec
	defb 0b7h,013h	; acee
	defb 04fh,012h	; acf0
	defb 006h,006h,009h	; acf2
	defb 006h,010h	; acf5
	defb 025h,010h	; acf7
	defb 044h,010h	; acf9
	defb 01eh,012h	; acfb
	defb 029h,072h	; acfd
	defb 043h,069h	; acff
	defb 00dh,009h	; ad01
	defb 018h,00ah	; ad03
	defb 08fh,00bh	; ad05

; ----------------------------------------------------------------------
; DATOS plantas_un_piso: Niveles 1 a 4
;   0xad07..0xad0f  (8 bytes)
DATA_plantas_un_piso:
	defw 0a9d7h,0a9d7h,0aa01h,0aa01h	; ad07  -> DATA_planta_1 DATA_planta_1 DATA_planta_2 DATA_planta_2

; ----------------------------------------------------------------------
; DATOS plantas_de_arriba: El ultimo piso; en los niveles 1 a 8, solo las
;   cuatro primeras
;   0xad0f..0xad1f  (16 bytes)
DATA_plantas_de_arriba:
	defw 0aaa7h,0ab25h,0ac6bh,0acb9h	; ad0f  -> DATA_planta_6 DATA_planta_9 DATA_planta_17 DATA_planta_19
	defw 0aa2bh,0aba3h,0abf3h,0ace3h	; ad17  -> DATA_planta_3 DATA_planta_12 DATA_planta_14 DATA_planta_20

; ----------------------------------------------------------------------
; DATOS plantas_de_abajo: El primer piso; en los niveles 1 a 8, solo las
;   cuatro primeras
;   0xad1f..0xad2f  (16 bytes)
DATA_plantas_de_abajo:
	defw 0aa55h,0aad1h,0ab4fh,0abcbh	; ad1f  -> DATA_planta_4 DATA_planta_7 DATA_planta_10 DATA_planta_13
	defw 0ac1dh,0ac95h,0a9d7h,0aa01h	; ad27  -> DATA_planta_15 DATA_planta_18 DATA_planta_1 DATA_planta_2

; ----------------------------------------------------------------------
; DATOS plantas_de_en_medio: El segundo piso de tres
;   0xad2f..0xad37  (8 bytes)
DATA_plantas_de_en_medio:
	defw 0aa7dh,0aafbh,0ab79h,0ac43h	; ad2f  -> DATA_planta_5 DATA_planta_8 DATA_planta_11 DATA_planta_16

; ======================================================================
; CODIGO 0xad37..0xad87  (80 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL OBRERO =====
; Reloj 5. +0 (E175): bit 3, el pie; 5, pasando de una viga a otra; 6, se ha movido; 7, probando si puede pasar. +5 (E17A), lo que
; toca: bit 7, la viga es tumbada; 5 y 6, justo en el principio o en el final; 3 y 4, encima del primer agujero o del segundo;
; 1, entre las dos puntas; 2, fuera por poco.
; ----------------------------------------------------------------------
un_cuadro_del_obrero:		; La viga que pisa, lo que se mueve con ella, el boton y la palanca
	res 7,(ix+000h)		;ad37   ; probando a pasar
	ld hl,(0e0f7h)		;ad3b   ; la casilla
	call que_toca		;ad3e   ; que toca
	ld (0e117h),iy		;ad41   ; su viga
	call lo_lleva_la_viga		;ad45   ; la viga lo lleva
	call boton		;ad48   ; el boton
	jp mueve_al_obrero		;ad4b   ; la palanca
coloca_al_obrero:		; De la Y y la X del obrero salen las de sus ocho sprites, y sus dibujos segun hacia donde mira
	ld hl,0ad8eh		;ad4e
	ld de,0e2b7h		;ad51   ; la Y
	call reparte_siete		;ad54
	ld hl,0ad87h		;ad57
	ld de,0e2b8h		;ad5a   ; la X
	call reparte_siete		;ad5d
	ld a,(0e105h)		;ad60   ; hacia donde mira el obrero
	ld b,a			;ad63   ; hacia donde mira
	xor a			;ad64
	cp b			;ad65
	jr z,L_AD6C		;ad66   ; abajo: el primer juego
L_AD68:
	add a,020h		;ad68   ; 32 dibujos por sentido
	djnz L_AD68		;ad6a
L_AD6C:
	ld b,008h		;ad6c   ; ocho sprites
	ld hl,0e2b9h		;ad6e   ; el dibujo del obrero
	ld de,00004h		;ad71   ; cuatro bytes cada uno
L_AD74:
	ld (hl),a			;ad74
	add hl,de			;ad75
	add a,e			;ad76   ; el dibujo siguiente
	djnz L_AD74		;ad77
	ret			;ad79
reparte_siete:		; Los otros siete sprites, sumando la tabla HL
	ld a,(de)			;ad7a   ; el primero
	ld b,007h		;ad7b
L_AD7D:
	inc de			;ad7d
	inc de			;ad7e
	inc de			;ad7f
	inc de			;ad80
	add a,(hl)			;ad81   ; lo que se separa
	ld (de),a			;ad82
	inc hl			;ad83
	djnz L_AD7D		;ad84
	ret			;ad86

; ----------------------------------------------------------------------
; DATOS x_del_obrero: Lo que se suma a la X de un sprite para el siguiente
;   0xad87..0xad8e  (7 bytes)
DATA_x_del_obrero:
	defb 000h,000h,000h,000h,0f8h,010h,0f8h	; ad87

; ----------------------------------------------------------------------
; DATOS y_del_obrero: Lo que se suma a la Y
;   0xad8e..0xad95  (7 bytes)
DATA_y_del_obrero:
	defb 000h,000h,007h,009h,007h,000h,0f9h	; ad8e

; ======================================================================
; CODIGO 0xad95..0xb01a  (645 bytes)
; ======================================================================


lo_lleva_la_viga:		; El obrero se mueve con la viga que pisa
	ld a,(0e161h)		;ad95   ; el reloj 1: las vigas
	bit 0,a		;ad98   ; las vigas, paradas
	ret z			;ad9a
	bit 7,(ix+005h)		;ad9b   ; en que clase de viga esta
	jr z,L_ADB6		;ad9f
	ld hl,0e103h		;ada1   ; pares, las tumbadas; impares, las de pie
	bit 0,(hl)		;ada4   ; este cuadro no les toca a las tumbadas
	ret nz			;ada6
	ld a,(iy+000h)		;ada7   ; el estado de la viga
	and 060h		;adaa   ; parada en una punta
	ret nz			;adac
	bit 7,(iy+000h)		;adad   ; hacia el final
	jr z,obrero_menos_x		;adb1
	jp obrero_mas_x		;adb3
L_ADB6:
	ld hl,0e103h		;adb6   ; pares, las tumbadas; impares, las de pie
	bit 0,(hl)		;adb9   ; este no les toca a las de pie
	ret z			;adbb
	ld a,(iy+000h)		;adbc   ; el estado de la viga
	and 060h		;adbf   ; parada en una punta
	ret nz			;adc1
	bit 7,(iy+000h)		;adc2   ; hacia abajo
	jr z,obrero_menos_y		;adc6
	jp obrero_mas_y		;adc8
obrero_mas_x:		; Un punto a la derecha
	call se_ha_movido		;adcb
	inc (hl)			;adce   ; el sprite
	ld hl,(0e0fbh)		;adcf   ; su X en el piso
	inc hl			;add2
	ld (0e0fbh),hl		;add3   ; la X del obrero en el piso
	ld hl,0e0fah		;add6   ; el punto de la casilla, en X
	inc (hl)			;add9   ; el punto de la casilla
	ld a,019h		;adda
	cp (hl)			;addc   ; de 1 a 24
	ret nz			;addd
	ld (hl),001h		;adde   ; vuelve al primero
	ld hl,(0e0f7h)		;ade0   ; la casilla de la derecha
	inc hl			;ade3
	ld (0e0f7h),hl		;ade4   ; la casilla del obrero
	ret			;ade7
obrero_menos_x:		; Un punto a la izquierda
	call se_ha_movido		;ade8
	dec (hl)			;adeb   ; el sprite
	ld hl,(0e0fbh)		;adec   ; su X en el piso
	dec hl			;adef
	ld (0e0fbh),hl		;adf0   ; la X del obrero en el piso
	ld hl,0e0fah		;adf3   ; el punto de la casilla, en X
	dec (hl)			;adf6   ; el punto de la casilla
	ld a,000h		;adf7
	cp (hl)			;adf9
	ret nz			;adfa
	ld (hl),018h		;adfb   ; vuelve al ultimo
	ld hl,(0e0f7h)		;adfd   ; la casilla de la izquierda
	dec hl			;ae00
	ld (0e0f7h),hl		;ae01   ; la casilla del obrero
	ret			;ae04
obrero_mas_y:		; Un punto hacia abajo en el piso: en la pantalla, uno abajo y otro a la izquierda
	call se_ha_movido		;ae05
	dec (hl)			;ae08   ; la X del sprite
	ld hl,0e2b7h		;ae09   ; la Y del obrero
	inc (hl)			;ae0c   ; la Y
	ld hl,(0e0fdh)		;ae0d   ; su Y en el piso
	inc hl			;ae10
	ld (0e0fdh),hl		;ae11   ; la Y del obrero en el piso
	ld hl,0e0f9h		;ae14   ; el punto de la casilla, en Y
	inc (hl)			;ae17
	ld a,011h		;ae18   ; de 1 a 16
	cp (hl)			;ae1a
	ret nz			;ae1b
	ld (hl),001h		;ae1c   ; vuelve al primero
	ld hl,(0e0f7h)		;ae1e   ; la casilla de debajo
	ld de,0000ah		;ae21
	add hl,de			;ae24
	ld (0e0f7h),hl		;ae25   ; la casilla del obrero
	ret			;ae28
obrero_menos_y:		; Un punto hacia arriba en el piso: en la pantalla, uno arriba y otro a la derecha
	call se_ha_movido		;ae29
	inc (hl)			;ae2c   ; la X del sprite
	ld hl,0e2b7h		;ae2d   ; la Y del obrero
	dec (hl)			;ae30   ; la Y
	ld hl,(0e0fdh)		;ae31   ; su Y en el piso
	dec hl			;ae34
	ld (0e0fdh),hl		;ae35   ; la Y del obrero en el piso
	ld hl,0e0f9h		;ae38   ; el punto de la casilla, en Y
	dec (hl)			;ae3b
	ld a,000h		;ae3c
	cp (hl)			;ae3e
	ret nz			;ae3f
	ld (hl),010h		;ae40   ; vuelve al ultimo
	ld hl,(0e0f7h)		;ae42   ; la casilla de encima
	ld de,0000ah		;ae45
	or a			;ae48
	sbc hl,de		;ae49
	ld (0e0f7h),hl		;ae4b   ; la casilla del obrero
	ret			;ae4e
se_ha_movido:		; Lo apunta y deja HL en la X del sprite
	set 6,(ix+000h)		;ae4f   ; se ha movido
	ld hl,0e2b8h		;ae53   ; la X del obrero
	ret			;ae56

; ----------------------------------------------------------------------
; ===== ATORNILLAR Y DESATORNILLAR =====
; ----------------------------------------------------------------------
boton:		; Con el boton recien apretado, encima de un agujero y con la viga parada en una punta: pone o quita el tornillo
	ld a,(0e07ch)		;ae57   ; bit 5, el obrero parado; bit 6, el boton sigue apretado
	bit 5,a		;ae5a   ; El obrero, parado
	ret nz			;ae5c
	ld hl,0e103h		;ae5d   ; pares, las tumbadas; impares, las de pie
	bit 0,(hl)		;ae60   ; uno de cada dos cuadros
	ret nz			;ae62
	ld a,(0e113h)		;ae63   ; el boton
	bit 6,a		;ae66
	jr nz,L_AE70		;ae68
	ld hl,0e07ch		;ae6a   ; bit 5, el obrero parado; bit 6, el boton sigue apretado
	res 6,(hl)		;ae6d   ; suelto: el proximo vale
	ret			;ae6f
L_AE70:
	bit 1,(iy+000h)		;ae70   ; fija
	ret nz			;ae74   ; una viga fija no lleva tornillos
	ld a,(iy+000h)		;ae75   ; el estado de la viga
	and 060h		;ae78
	ret z			;ae7a   ; en marcha no se puede
	ld a,(ix+005h)		;ae7b   ; lo que toca el obrero
	and 018h		;ae7e   ; encima de un agujero
	ret z			;ae80   ; no
	ld c,a			;ae81
	ld hl,0e07ch		;ae82   ; bit 5, el obrero parado; bit 6, el boton sigue apretado
	bit 6,(hl)		;ae85
	ret nz			;ae87   ; aun no lo ha soltado
	set 6,(hl)		;ae88
	pop de			;ae8a   ; ya no hay palanca en este cuadro
	ld (iy+001h),001h		;ae8b   ; la viga echara a andar en cuanto pueda
	ld hl,0b604h		;ae8f   ; lo siguiente: dar vueltas
	call cambia_rutina		;ae92
	ld a,(0e105h)		;ae95   ; hacia donde miraba
	ld (0e107h),a		;ae98   ; el sentido, guardado
	ld a,(iy+000h)		;ae9b   ; el estado de la viga
	bit 2,a		;ae9e   ; un solo agujero
	jr z,L_AEAC		;aea0
	ld c,008h		;aea2   ; siempre es el primero
	set 3,(ix+005h)		;aea4   ; el primer agujero
	res 4,(ix+005h)		;aea8   ; el segundo agujero
L_AEAC:
	xor c			;aeac   ; si estaba puesto, lo quita; si no, lo pone
	ld (iy+000h),a		;aead   ; el estado de la viga
	and c			;aeb0
	jr z,L_AED0		;aeb1   ; lo ha quitado
	ld a,001h		;aeb3   ; el sonido 1
	call pon_sonido		;aeb5
	ld a,014h		;aeb8   ; veinte vueltas
	ld (0e109h),a		;aeba   ; las vueltas que quedan
	call mal_puesta		;aebd   ; en la punta que no es
	jr c,L_AEED		;aec0   ; no cobra
	ld hl,(0e08eh)		;aec2   ; lo que vale
	ld de,0e08dh		;aec5   ; los centavos del marcador
	call suma_dinero		;aec8   ; al dinero
	call pinta_dinero		;aecb   ; y se ve
	jr L_AEED		;aece
L_AED0:
	ld a,002h		;aed0   ; el sonido 2
	call pon_sonido		;aed2
	ld a,023h		;aed5   ; 35 vueltas: quitarlo cuesta mas
	ld (0e109h),a		;aed7   ; las vueltas que quedan
	call mal_puesta		;aeda
	jr c,L_AEED		;aedd   ; estaba mal: no pierde nada
	ld hl,(0e08eh)		;aedf   ; lo que vale
	ld de,0e08dh		;aee2   ; los centavos del marcador
	ld b,0ffh		;aee5   ; sin parar si se lleva uno
	call resta_dinero		;aee7   ; fuera del dinero
	call pinta_dinero		;aeea
L_AEED:
	ld l,(iy+002h)		;aeed   ; el sitio de la viga en la VRAM
	ld h,(iy+003h)		;aef0   ; su sitio en la VRAM
	ld a,l			;aef3
	and 0f8h		;aef4
	ld l,a			;aef6   ; a la primera linea de su caracter
	ld de,0200fh		;aef7
	add hl,de			;aefa   ; la ultima linea de ese caracter en los colores
	bit 7,(ix+005h)		;aefb   ; viga tumbada
	jr nz,tornillos_tumbada		;aeff   ; tumbada
tornillos_de_pie:		; El color de los agujeros de una viga de pie; HL = los colores de su primer caracter
	bit 1,(iy+000h)		;af01   ; fija
	ret nz			;af05   ; fija, no los tiene
	bit 3,(iy+000h)		;af06   ; el primero
	jr nz,L_AF14		;af0a
	ld de,0b026h		;af0c   ; azul: hueco
	call pinta_tornillo		;af0f
	jr L_AF1C		;af12
L_AF14:
	ld de,0b01ah		;af14
	ld c,008h		;af17
	call color_del_tornillo		;af19   ; puesto
L_AF1C:
	ld b,(iy+006h)		;af1c   ; las casillas que mide
	dec b			;af1f
	ret z			;af20   ; una: no hay mas
	ld de,001f0h		;af21   ; dos filas por casilla
L_AF24:
	add hl,de			;af24
	djnz L_AF24		;af25
	bit 4,(iy+000h)		;af27   ; el segundo
	jr nz,L_AF33		;af2b
	ld de,0b026h		;af2d   ; azul: hueco
	jp pinta_tornillo		;af30
L_AF33:
	ld de,0b01ah		;af33
	ld c,010h		;af36   ; puesto
	jr color_del_tornillo		;af38
mal_puesta:		; Con acarreo, si la viga IY no esta en la punta que dice el plano
	ld a,(0e139h)		;af3a   ; 1, sin plano
	or a			;af3d
	ret nz			;af3e   ; sin plano, siempre esta bien
	bit 0,(iy+000h)		;af3f   ; la quiere al final
	jr nz,L_AF4C		;af43
	bit 5,(iy+000h)		;af45   ; al principio: ahi esta
	ret nz			;af49
	scf			;af4a   ; no
	ret			;af4b
L_AF4C:
	bit 6,(iy+000h)		;af4c   ; al final: ahi esta
	ret nz			;af50
	scf			;af51   ; no
	ret			;af52
tornillos_tumbada:		; El color de los agujeros de una viga tumbada
	bit 1,(iy+000h)		;af53   ; fija
	ret nz			;af57   ; fija
	bit 3,(iy+000h)		;af58   ; el primero
	jr nz,L_AF66		;af5c
	ld de,0b026h		;af5e   ; azul: hueco
	call pinta_tornillo		;af61
	jr L_AF6E		;af64
L_AF66:
	ld de,0b01ah		;af66
	ld c,008h		;af69
	call color_del_tornillo		;af6b   ; puesto
L_AF6E:
	ld a,(iy+006h)		;af6e   ; lo que mide
	sub 018h		;af71   ; una casilla: no hay mas
	ret z			;af73
	ld c,a			;af74
	ld b,000h		;af75
	add hl,bc			;af77   ; al ultimo caracter
	bit 4,(iy+000h)		;af78   ; el segundo
	jr nz,L_AF84		;af7c
	ld de,0b026h		;af7e   ; azul: hueco
	jp pinta_tornillo		;af81
L_AF84:
	ld de,0b01ah		;af84
	ld c,010h		;af87   ; puesto
color_del_tornillo:		; Negro, si esta bien; rojo, si la viga no es de esa punta. Y a veces lleva premio
	ld a,(0e139h)		;af89   ; 1, sin plano
	or a			;af8c
	jr nz,L_AFAB		;af8d   ; sin plano: negro
	bit 0,(iy+000h)		;af8f   ; la quiere al final
	jr nz,L_AFA0		;af93
	bit 5,(iy+000h)		;af95   ; al principio: ahi esta
	jr nz,L_AFAB		;af99
	ld de,0b01dh		;af9b   ; rojo
	jr pinta_tornillo		;af9e
L_AFA0:
	bit 6,(iy+000h)		;afa0   ; al final: ahi esta
	jr nz,L_AFAB		;afa4
	ld de,0b01dh		;afa6   ; rojo
	jr pinta_tornillo		;afa9
L_AFAB:
	ld a,(0e138h)		;afab   ; el juego sin reloj
	bit 0,a		;afae   ; no da premios
	jr nz,pinta_tornillo		;afb0
	ld a,(0e137h)		;afb2   ; al montar el piso, tampoco
	bit 7,a		;afb5
	jr nz,pinta_tornillo		;afb7
	ld a,(0e3c8h)		;afb9   ; un numero al azar
	ld b,a			;afbc
	ld a,(0e12bh)		;afbd   ; los que no dan premio: 240 de 256 al empezar
	cp b			;afc0
	jr nc,L_B001		;afc1   ; sin premio
	ld a,c			;afc3   ; el tornillo que se pinta
	and (ix+005h)		;afc4   ; no es el que se acaba de poner
	jr z,pinta_tornillo		;afc7
	ld b,a			;afc9
	ld a,(0e170h)		;afca   ; ya hay un premio pendiente
	bit 0,a		;afcd
	jr nz,L_B001		;afcf
	set 0,a		;afd1   ; el reloj 4, en marcha
	ld (0e170h),a		;afd3   ; el reloj 4: el premio
	ld a,b			;afd6
	ld (0e123h),a		;afd7   ; que agujero
	ld (0e11dh),hl		;afda   ; donde esta su color
	ld de,(0e117h)		;afdd   ; que viga
	ld (0e126h),de		;afe1   ; la viga del premio
	ld a,(de)			;afe5
	and 060h		;afe6   ; en que punta
	ld (0e125h),a		;afe8   ; la punta de la viga del premio
	ld a,0e0h		;afeb   ; dentro de 224 cuadros
	ld (0e172h),a		;afed   ; cuanto le falta al premio
	ld a,(0e13ah)		;aff0   ; en que piso
	ld (0e128h),a		;aff3   ; el piso del premio
	ld de,(0e2b7h)		;aff6   ; y donde estaba el obrero
	ld (0e11fh),de		;affa   ; donde estaba el obrero
	ld de,0b01ah		;affe   ; negro
L_B001:
	ld a,(0e12bh)		;b001   ; el proximo tornillo tiene mas suerte: dos de 256
	sub 002h		;b004
	ld (0e12bh),a		;b006   ; la suerte: por encima, premio
pinta_tornillo:		; Los tres colores de DE en las tres lineas del agujero
	push hl			;b009
	call un_color		;b00a   ; la primera
	ld bc,000f9h		;b00d   ; el caracter de abajo a la izquierda
	add hl,bc			;b010
	call un_color		;b011   ; la segunda
	inc hl			;b014
	call un_color		;b015   ; la tercera
	pop hl			;b018
	ret			;b019

; ----------------------------------------------------------------------
; DATOS colores_tornillo: Tres lineas de cada: negro, rojo, amarillo, verde y
;   azul (sin tornillo)
;   0xb01a..0xb029  (15 bytes)
DATA_colores_tornillo:
	defb 071h,071h,071h	; b01a
	defb 076h,076h,076h	; b01d
	defb 07ah,07ah,07ah	; b020
	defb 073h,073h,073h	; b023
	defb 074h,074h,074h	; b026

; ======================================================================
; CODIGO 0xb029..0xb9f6  (2509 bytes)
; ======================================================================


un_color:		; Un byte de DE en la VRAM HL
	ld c,099h		;b029
	out (c),l		;b02b
	ld a,h			;b02d
	or 040h		;b02e
	out (c),a		;b030   ; al VDP
	ld c,098h		;b032
	ld a,(de)			;b034
	out (c),a		;b035   ; al VDP
	inc de			;b037
	nop			;b038   ; tiempo para el VDP
	nop			;b039   ; tiempo para el VDP
	nop			;b03a   ; tiempo para el VDP
	ret			;b03b

; ----------------------------------------------------------------------
; ===== LA PALANCA =====
; ----------------------------------------------------------------------
mueve_al_obrero:		; El obrero anda tres puntos de cada cuatro cuadros
	ld a,(0e07ch)		;b03c   ; bit 5, el obrero parado; bit 6, el boton sigue apretado
	bit 5,a		;b03f
	jp nz,obrero_quieto		;b041   ; parado por el tiempo
	ld a,(0e103h)		;b044   ; pares, las tumbadas; impares, las de pie
	bit 7,(ix+005h)		;b047   ; en que viga esta
	jr nz,L_B053		;b04b
	bit 0,a		;b04d   ; en la de pie, el cuadro en que no se mueve
	jr nz,L_B060		;b04f
	jr L_B057		;b051
L_B053:
	bit 0,a		;b053   ; en la tumbada, igual
	jr z,L_B060		;b055
L_B057:
	ld hl,0e159h		;b057   ; uno de cada dos
	dec (hl)			;b05a   ; el cuadro en que se mueve la viga
	jr nz,L_B060		;b05b   ; solo uno de cada dos
	ld (hl),002h		;b05d
	ret			;b05f
L_B060:
	ld hl,0e07bh		;b060   ; cuadros con la palanca a medias
	dec (hl)			;b063   ; recien pasado de una viga a otra
	jr z,L_B073		;b064
	ld a,(0e113h)		;b066   ; el mando
	ld b,a			;b069
	ld a,(0e07dh)		;b06a   ; solo las direcciones que tocan
	and b			;b06d
	ld (0e113h),a		;b06e   ; el mando
	jr L_B07A		;b071
L_B073:
	ld (hl),001h		;b073
	ld a,0ffh		;b075
	ld (0e07dh),a		;b077   ; ya valen todas
L_B07A:
	ld a,(0e113h)		;b07a   ; el mando
	and 00fh		;b07d   ; quieto
	jp z,obrero_quieto		;b07f
	res 5,(ix+000h)		;b082   ; pasando
	res 6,(ix+000h)		;b086   ; se ha movido
	ld hl,(0e0f7h)		;b08a   ; la casilla del obrero
	call que_toca		;b08d   ; que toca
	ld a,(0e113h)		;b090   ; el mando
	ld c,a			;b093
	and 005h		;b094   ; arriba o abajo
	jr z,L_B103		;b096
	ld a,c			;b098
	and 00ah		;b099   ; izquierda o derecha
	jr z,L_B103		;b09b
	bit 7,(ix+005h)		;b09d   ; las dos a la vez: primero, la direccion de su viga
	jr nz,L_B0CD		;b0a1
	ld hl,L_B0AF		;b0a3
	push hl			;b0a6
	bit 0,c		;b0a7   ; arriba
	jp nz,arriba		;b0a9
	jp abajo		;b0ac   ; abajo
L_B0AF:
	bit 5,(ix+000h)		;b0af   ; esta pasando a otra viga
	jr nz,paso_en_el_sitio		;b0b3
	bit 6,(ix+000h)		;b0b5   ; ha avanzado: vale
	jr nz,L_B0F5		;b0b9
	call obrero_quieto		;b0bb   ; no puede: quieto y prueba con la otra
	ld hl,L_B0F5		;b0be
	push hl			;b0c1
	ld a,(0e113h)		;b0c2   ; el mando
	bit 1,a		;b0c5   ; derecha
	jp nz,derecha		;b0c7
	jp izquierda		;b0ca   ; izquierda
L_B0CD:
	ld hl,L_B0D9		;b0cd   ; en la tumbada, primero izquierda o derecha
	push hl			;b0d0
	bit 3,c		;b0d1
	jp nz,izquierda		;b0d3
	jp derecha		;b0d6
L_B0D9:
	bit 5,(ix+000h)		;b0d9   ; pasando
	jr nz,paso_en_el_sitio		;b0dd
	bit 6,(ix+000h)		;b0df   ; se ha movido
	call z,obrero_quieto		;b0e3   ; no puede: prueba con la otra
	ld hl,L_B0F5		;b0e6
	push hl			;b0e9
	ld a,(0e113h)		;b0ea   ; el mando
	bit 2,a		;b0ed   ; abajo
	jp nz,abajo		;b0ef
	jp arriba		;b0f2   ; arriba
L_B0F5:
	bit 5,(ix+000h)		;b0f5   ; pasando: anda en el sitio
	jr nz,paso_en_el_sitio		;b0f9
	bit 6,(ix+000h)		;b0fb   ; anda
	jp nz,anda		;b0ff
	ret			;b102
L_B103:
	ld hl,L_B11C		;b103   ; una sola direccion
	push hl			;b106
	ld a,c			;b107
	and 005h		;b108
	jr nz,L_B114		;b10a
	bit 1,c		;b10c   ; derecha
	jp nz,derecha		;b10e
	jp izquierda		;b111   ; izquierda
L_B114:
	bit 0,c		;b114   ; arriba
	jp nz,arriba		;b116
	jp abajo		;b119   ; abajo
L_B11C:
	bit 5,(ix+000h)		;b11c   ; pasando: anda en el sitio
	jr nz,paso_en_el_sitio		;b120
	bit 6,(ix+000h)		;b122   ; anda
	jp nz,anda		;b126
	jr obrero_quieto		;b129   ; no puede: quieto
paso_en_el_sitio:		; Cambia de pie en cada cuadro
	ld hl,0a491h		;b12b   ; las posturas con un pie
	ld a,(ix+000h)		;b12e   ; el estado de su reloj
	xor 008h		;b131   ; el otro
	ld (ix+000h),a		;b133   ; el estado de su reloj
	and 008h		;b136
	jr nz,pon_postura		;b138
	ld hl,0a499h		;b13a   ; las del otro
	jr pon_postura		;b13d
obrero_quieto:		; La postura de en medio, mirando hacia donde mira
	ld hl,0a489h		;b13f
pon_postura:		; La de la tabla HL que toca a su sentido
	ld a,(0e105h)		;b142   ; hacia donde mira el obrero
	ld c,a			;b145
	sla c		;b146
	ld b,000h		;b148
	add hl,bc			;b14a
	ld e,(hl)			;b14b
	inc hl			;b14c
	ld d,(hl)			;b14d
	ld (0e155h),de		;b14e   ; el dibujo que se copiara a la VRAM
	ld a,001h		;b152   ; el paso siguiente, enseguida
	ld (0e158h),a		;b154   ; cuadros hasta el paso siguiente
	ret			;b157
presenta:		; Acabada la melodia de llegar, otra mas corta
	ld a,00fh		;b158   ; el sonido 15
	call pon_sonido		;b15a
	ld hl,espera_la_palanca		;b15d   ; lo siguiente
	call cambia_rutina		;b160
	ld a,030h		;b163   ; dentro de 48 cuadros
	ld (0e177h),a		;b165   ; cuanto le falta al obrero
	ret			;b168
espera_la_palanca:		; El tiempo no corre hasta que se mueve la palanca
	ld a,(0e113h)		;b169   ; el mando
	and 00fh		;b16c   ; una direccion
	ret z			;b16e   ; no
	ld a,(0e114h)		;b16f   ; una de las cuatro melodias
	inc a			;b172
	and 003h		;b173
	add a,008h		;b175   ; del 8 al 11
	call pon_sonido		;b177
	ld hl,0ad37h		;b17a   ; ya manda el jugador
	call cambia_rutina		;b17d
	ld iy,0e15ch		;b180   ; el reloj 0
	ld hl,089ech		;b184   ; deja el letrero y lleva el tiempo
	ld (0e15fh),hl		;b187   ; la rutina del reloj 0
	ld (iy+000h),001h		;b18a   ; en marcha
	ld (iy+002h),001h		;b18e   ; cuantos faltan
	ld (iy+001h),001h		;b192   ; cada cuadro
	ld a,009h		;b196
	ld (0e095h),a		;b198   ; el paso del letrero
	call rueda_el_letrero		;b19b   ; el letrero se queda en "ACTIVISION"
	ld a,015h		;b19e   ; el sonido 21
	call pon_sonido		;b1a0
	ret			;b1a3

; ----------------------------------------------------------------------
; ===== ANDAR Y PASAR DE UNA VIGA A OTRA =====
; ----------------------------------------------------------------------
intenta_pasar_de_lado:		; A la casilla HL, si alli hay viga y el obrero cae en ella
	ld a,(hl)			;b1a4
	cp 018h		;b1a5
	ret nc			;b1a7   ; nada, o el ascensor: no se puede
	set 7,(ix+000h)		;b1a8   ; desde aqui, las vigas en marcha cuentan por donde estaran
	ld a,(0e17ah)		;b1ac   ; lo que tocaba, aparte
	ld (0e108h),a		;b1af   ; lo que tocaba, guardado
	ld (0e14eh),hl		;b1b2   ; la casilla de destino
	call que_toca		;b1b5   ; y que tocaria alli
	bit 7,(ix+005h)		;b1b8   ; viga tumbada
	jr nz,L_B1D1		;b1bc   ; tumbada
	ld a,(ix+005h)		;b1be   ; lo que toca el obrero
	or a			;b1c1   ; de pie: tiene que tocarla
	jr z,L_B1DB		;b1c2   ; no
	ld a,005h		;b1c4   ; al llegar solo valdran arriba y abajo
	ld (0e07dh),a		;b1c6   ; las direcciones que valen
	ld a,007h		;b1c9   ; siete cuadros
	ld (0e07bh),a		;b1cb   ; cuadros con la palanca a medias
	jp salta_a_la_otra		;b1ce   ; pasa
L_B1D1:
	ld a,(0e15ah)		;b1d1   ; tumbada: lo que hay que correrse
	cp 01ah		;b1d4   ; 26 puntos o mas, no
	jr nc,L_B1DB		;b1d6
	jp salta_a_la_otra		;b1d8   ; pasa
L_B1DB:
	ld a,(0e108h)		;b1db   ; no pasa: todo como estaba
	ld (0e17ah),a		;b1de   ; lo que toca el obrero
	ret			;b1e1
derecha:		; El obrero quiere ir a la derecha
	ld a,002h		;b1e2   ; mira a la derecha
	ld (0e105h),a		;b1e4   ; hacia donde mira el obrero
	bit 7,(ix+005h)		;b1e7   ; viga tumbada
	jr z,L_B203		;b1eb   ; en una de pie, a la de al lado
	bit 5,(ix+005h)		;b1ed   ; en el principio
	jr nz,L_B20F		;b1f1
	bit 1,(ix+005h)		;b1f3   ; o entre las puntas
	jr nz,L_B20F		;b1f7
	bit 6,(ix+005h)		;b1f9   ; no: solo desde el final
	ret z			;b1fd
	bit 6,(iy+000h)		;b1fe   ; y con la viga parada alli
	ret z			;b202
L_B203:
	ld hl,(0e0f7h)		;b203   ; la casilla de la derecha
	inc hl			;b206
	ld a,00ah		;b207   ; a diez cuadros
	ld (0e14dh),a		;b209   ; los cuadros que tardara en pasar
	jp intenta_pasar_de_lado		;b20c
L_B20F:
	ld hl,0a475h		;b20f   ; los pasos a la derecha
	ld (0e153h),hl		;b212   ; los pasos de este sentido
	jp obrero_mas_x		;b215   ; un punto
izquierda:		; El obrero quiere ir a la izquierda
	ld a,003h		;b218   ; mira a la izquierda
	ld (0e105h),a		;b21a   ; hacia donde mira el obrero
	bit 7,(ix+005h)		;b21d   ; viga tumbada
	jr z,L_B239		;b221   ; en una de pie, a la de al lado
	bit 6,(ix+005h)		;b223   ; en el final
	jr nz,L_B245		;b227
	bit 1,(ix+005h)		;b229   ; o entre las puntas
	jr nz,L_B245		;b22d
	bit 5,(ix+005h)		;b22f   ; no: solo desde el principio
	ret z			;b233
	bit 5,(iy+000h)		;b234   ; y con la viga parada alli
	ret z			;b238
L_B239:
	ld hl,(0e0f7h)		;b239   ; la casilla de la izquierda
	dec hl			;b23c
	ld a,00ah		;b23d   ; a diez cuadros
	ld (0e14dh),a		;b23f   ; los cuadros que tardara en pasar
	jp intenta_pasar_de_lado		;b242
L_B245:
	ld hl,0a47fh		;b245   ; los pasos a la izquierda
	ld (0e153h),hl		;b248   ; los pasos de este sentido
	jp obrero_menos_x		;b24b   ; un punto
salta_a_la_otra:		; El obrero empieza a pasar: dos puntos mas arriba, y se le lleva al sitio
	ld a,006h		;b24e
	set 5,(ix+000h)		;b250   ; pasando
	ld hl,0e2b7h		;b254   ; la Y del obrero
	dec (hl)			;b257   ; un saltito
	dec (hl)			;b258
	res 7,(ix+000h)		;b259   ; probando a pasar
	ld hl,pasando		;b25d   ; lo siguiente
	jr L_B2CB		;b260
pasando:		; Reloj 5 mientras pasa: dos puntos de X y uno de Y por cuadro como mucho
	ld hl,(0e14eh)		;b262   ; la casilla de destino
	call que_toca		;b265   ; lo que falta
	ld (0e117h),iy		;b268   ; su viga
	ld a,(0e15ah)		;b26c   ; en X
	ld hl,0e15bh		;b26f   ; lo que falta en Y
	or (hl)			;b272   ; o en Y
	jr z,ha_pasado		;b273   ; nada: ha llegado
	ld hl,(0e101h)		;b275   ; un punto en X
	ld de,otro_punto_en_x		;b278
	push de			;b27b
	jp (hl)			;b27c
otro_punto_en_x:		; Y otro mas, uno de cada dos cuadros
	ld a,(0e103h)		;b27d   ; pares, las tumbadas; impares, las de pie
	bit 0,a		;b280   ; el otro cuadro
	jr z,un_punto_en_y		;b282
	ld de,un_punto_en_y		;b284   ; adonde volvera
	push de			;b287
	ld hl,(0e101h)		;b288   ; como corregir la X
	jp (hl)			;b28b
un_punto_en_y:		; Y uno en Y; al volver, recoloca los sprites
	ld hl,(0e0ffh)		;b28c   ; como corregir la Y
	ld de,0ad4eh		;b28f
	push de			;b292
	jp (hl)			;b293
ha_pasado:		; Ya esta en la otra viga, o en el ascensor
	ld hl,(0e0f7h)		;b294   ; la casilla del obrero
	ld a,(hl)			;b297
	cp 018h		;b298   ; la viga 0x18 es el ascensor
	jr nz,L_B2B0		;b29a   ; no
	ld hl,0e488h		;b29c   ; mirando arriba
	ld (0e155h),hl		;b29f   ; la postura del obrero
	ld hl,0e166h		;b2a2   ; el reloj 2
	set 3,(hl)		;b2a5   ; El obrero, dentro
	bit 7,(hl)		;b2a7   ; a ras?
	jr nz,L_B2CF		;b2a9
	ld hl,cae_por_el_hueco		;b2ab   ; no: a caer por el hueco
	jr L_B2CB		;b2ae
L_B2B0:
	ld hl,0e166h		;b2b0   ; el reloj 2: el ascensor
	res 3,(hl)		;b2b3   ; fuera del ascensor
	res 5,(ix+000h)		;b2b5   ; ha acabado de pasar
L_B2B9:
	ld a,001h		;b2b9   ; el reloj del premio, enseguida
	ld (0e172h),a		;b2bb   ; cuanto le falta al premio
	ld a,00dh		;b2be   ; el sonido 13
	call pon_sonido		;b2c0
	ld hl,0e2b7h		;b2c3   ; la Y del obrero
	inc (hl)			;b2c6   ; los dos puntos del saltito
	inc (hl)			;b2c7
	ld hl,0ad37h		;b2c8   ; otra vez manda el jugador
L_B2CB:
	call cambia_rutina		;b2cb
	ret			;b2ce
L_B2CF:
	ld a,(0e137h)		;b2cf   ; el piso: bit 0, atornillado; 1, edificio bien; 6, viene de otro; 7, montandose
	bit 1,a		;b2d2   ; el edificio esta acabado
	jr z,L_B2B9		;b2d4   ; no
	call edificio_acabado		;b2d6   ; acabado
	ret			;b2d9

; ----------------------------------------------------------------------
; ===== QUE TOCA EL OBRERO =====
; ----------------------------------------------------------------------
que_toca:		; IY = la viga de la casilla HL; en +5 del reloj 5, por donde la pisa; en E15A y E15B, lo que falta para estar en ella
	xor a			;b2da
	ld (0e15ah),a		;b2db   ; nada que corregir en X
	ld (0e15bh),a		;b2de   ; ni en Y
	ld (ix+005h),000h		;b2e1   ; lo que toca el obrero
	ld a,(hl)			;b2e5   ; la viga de esa casilla
	ld iy,0e17ch		;b2e6   ; la primera viga tumbada
	set 7,(ix+005h)		;b2ea   ; tumbada, de momento
	cp 00eh		;b2ee   ; las de pie empiezan en la 0E
	jr c,L_B2FC		;b2f0
	ld iy,0e209h		;b2f2   ; la primera viga de pie
	res 7,(ix+005h)		;b2f6   ; viga tumbada
	sub 00eh		;b2fa   ; de pie
L_B2FC:
	or a			;b2fc
	jr z,L_B307		;b2fd
	ld b,a			;b2ff
	ld de,0000ah		;b300   ; diez bytes por viga
L_B303:
	add iy,de		;b303
	djnz L_B303		;b305
L_B307:
	bit 7,(ix+005h)		;b307   ; viga tumbada
	jp z,que_toca_de_pie		;b30b   ; a la parte de las de pie
	ld hl,no_hace_nada		;b30e   ; nada que mover
	ld (0e101h),hl		;b311   ; como corregir la X
	call es_pasarela		;b314   ; una pasarela
	jr nc,L_B31D		;b317   ; no
	set 4,(ix+000h)		;b319   ; en ella no se para: cambia de piso
L_B31D:
	call centra_en_y		;b31d   ; la Y, al centro de la viga
	ld l,(iy+008h)		;b320   ; su X
	ld h,(iy+009h)		;b323   ; su sitio en el piso, arriba
	call donde_estara		;b326   ; donde estara
	ld e,00ch		;b329   ; 12 puntos mas alla: el centro de la primera casilla
	ld d,000h		;b32b
	add hl,de			;b32d
	ex de,hl			;b32e
	ld hl,(0e0fbh)		;b32f   ; la X del obrero
	ex de,hl			;b332
	or a			;b333
	sbc hl,de		;b334   ; centro menos el obrero
	jr c,L_B345		;b336   ; lo ha pasado
	xor a			;b338
	cp l			;b339
	jr nz,L_B35B		;b33a   ; aun no llega
	set 5,(ix+005h)		;b33c   ; justo en el principio
	set 3,(ix+005h)		;b340   ; y encima del primer agujero
	ret			;b344
L_B345:
	bit 2,(iy+000h)		;b345   ; un solo agujero: cuenta como el final
	jr nz,L_B37C		;b349
	ld a,l			;b34b
	neg		;b34c   ; lo que lo ha pasado
	cp 005h		;b34e
	jr nc,L_B37C		;b350   ; cinco puntos o mas
	set 3,(ix+005h)		;b352   ; aun lo toca
	set 1,(ix+005h)		;b356   ; entre las puntas
	ret			;b35a
L_B35B:
	ld a,l			;b35b   ; lo que falta
	ld hl,0adcbh		;b35c   ; a la derecha
	cp 00ch		;b35f
	jr nc,L_B371		;b361   ; lejos
	ld (0e15ah),a		;b363   ; casi: se puede corregir
	set 2,(ix+005h)		;b366   ; fuera por poco
	ld hl,0adcbh		;b36a
	ld (0e101h),hl		;b36d   ; como corregir la X
	ret			;b370
L_B371:
	ld (0e15ah),a		;b371   ; fuera
	ld (0e101h),hl		;b374   ; como corregir la X
	ld (ix+005h),080h		;b377   ; y sin tocar nada
	ret			;b37b
L_B37C:
	ld l,(iy+008h)		;b37c   ; el otro extremo
	ld h,(iy+009h)		;b37f   ; su sitio en el piso, arriba
	call donde_estara		;b382
	ld e,(iy+006h)		;b385   ; lo que mide
	ld a,(iy+005h)		;b388   ; su recorrido
	cp 003h		;b38b   ; una pasarela
	jr nc,L_B396		;b38d
	or a			;b38f
	jr z,L_B396		;b390
	ld a,e			;b392   ; ocho puntos mas larga
	add a,008h		;b393
	ld e,a			;b395
L_B396:
	ld d,000h		;b396
	add hl,de			;b398
	ld e,00bh		;b399   ; el centro de la ultima casilla
	or a			;b39b
	sbc hl,de		;b39c
	ex de,hl			;b39e
	ld hl,(0e0fbh)		;b39f   ; la X del obrero en el piso
	or a			;b3a2
	sbc hl,de		;b3a3   ; El obrero menos centro
	jr c,L_B3B4		;b3a5   ; aun no llega
	xor a			;b3a7
	cp l			;b3a8
	jr nz,L_B3C3		;b3a9   ; lo ha pasado
	set 6,(ix+005h)		;b3ab   ; justo en el final
	set 4,(ix+005h)		;b3af   ; y encima del segundo agujero
	ret			;b3b3
L_B3B4:
	set 1,(ix+005h)		;b3b4   ; entre las puntas
	ld a,l			;b3b8
	neg		;b3b9
	cp 005h		;b3bb
	ret nc			;b3bd   ; a menos de cinco puntos
	set 4,(ix+005h)		;b3be   ; toca el agujero
	ret			;b3c2
L_B3C3:
	ld a,l			;b3c3
	ld hl,0ade8h		;b3c4   ; a la izquierda
	cp 00ch		;b3c7
	jr nc,L_B371		;b3c9   ; lejos
	ld (0e15ah),a		;b3cb   ; casi
	set 2,(ix+005h)		;b3ce   ; fuera por poco
	ld hl,0ade8h		;b3d2
	ld (0e101h),hl		;b3d5   ; como corregir la X
	ret			;b3d8
que_toca_de_pie:		; Lo mismo con una viga de pie, en Y
	call centra_en_x		;b3d9   ; la X, al centro de la viga
	ld hl,no_hace_nada		;b3dc
	ld (0e0ffh),hl		;b3df   ; como corregir la Y
	ld l,(iy+008h)		;b3e2   ; su Y
	ld h,(iy+009h)		;b3e5   ; su sitio en el piso, arriba
	call donde_estara		;b3e8   ; donde estara
	ld e,008h		;b3eb   ; ocho puntos mas alla
	ld d,000h		;b3ed
	add hl,de			;b3ef
	ex de,hl			;b3f0
	ld hl,(0e0fdh)		;b3f1   ; la Y del obrero
	ex de,hl			;b3f4
	or a			;b3f5
	sbc hl,de		;b3f6   ; centro menos el obrero
	jr c,L_B407		;b3f8   ; lo ha pasado
	xor a			;b3fa
	cp l			;b3fb
	jr nz,L_B41D		;b3fc   ; aun no llega
	set 5,(ix+005h)		;b3fe   ; justo en el principio
	set 3,(ix+005h)		;b402   ; y encima del primer agujero
	ret			;b406
L_B407:
	bit 2,(iy+000h)		;b407   ; un solo agujero
	jr nz,L_B43E		;b40b
	ld a,l			;b40d
	neg		;b40e
	cp 005h		;b410
	jr nc,L_B43E		;b412   ; cinco puntos o mas
	set 3,(ix+005h)		;b414   ; aun lo toca
	set 1,(ix+005h)		;b418   ; entre las puntas
	ret			;b41c
L_B41D:
	ld a,l			;b41d
	ld hl,0ae05h		;b41e   ; hacia abajo
	cp 008h		;b421
	jr nc,L_B433		;b423   ; lejos
	ld (0e15bh),a		;b425   ; casi
	set 2,(ix+005h)		;b428   ; fuera por poco
	ld hl,0ae05h		;b42c
	ld (0e0ffh),hl		;b42f   ; como corregir la Y
	ret			;b432
L_B433:
	ld (0e15bh),a		;b433   ; fuera
	ld (0e0ffh),hl		;b436   ; como corregir la Y
	ld (ix+005h),000h		;b439   ; y sin tocar nada
	ret			;b43d
L_B43E:
	ld l,(iy+008h)		;b43e   ; el otro extremo
	ld h,(iy+009h)		;b441   ; su sitio en el piso, arriba
	call donde_estara		;b444
	ld b,(iy+006h)		;b447   ; 16 puntos por casilla
	ld de,00010h		;b44a
L_B44D:
	add hl,de			;b44d
	djnz L_B44D		;b44e
	ld d,000h		;b450
	ld e,007h		;b452   ; el centro de la ultima
	or a			;b454
	sbc hl,de		;b455
	ex de,hl			;b457
	ld hl,(0e0fdh)		;b458   ; la Y del obrero
	or a			;b45b
	sbc hl,de		;b45c
	jr c,L_B46D		;b45e   ; aun no llega
	xor a			;b460
	cp l			;b461
	jr nz,L_B47C		;b462   ; lo ha pasado
	set 6,(ix+005h)		;b464   ; justo en el final
	set 4,(ix+005h)		;b468   ; y encima del segundo agujero
	ret			;b46c
L_B46D:
	set 1,(ix+005h)		;b46d   ; entre las puntas
	ld a,l			;b471
	neg		;b472
	cp 005h		;b474
	ret nc			;b476   ; a menos de cinco puntos
	set 4,(ix+005h)		;b477   ; toca el agujero
	ret			;b47b
L_B47C:
	ld a,l			;b47c
	ld hl,0ae29h		;b47d   ; hacia arriba
	cp 008h		;b480
	jr nc,L_B433		;b482   ; lejos
	ld (0e15bh),a		;b484   ; casi
	set 2,(ix+005h)		;b487   ; fuera por poco
	ld hl,0ae29h		;b48b
	ld (0e0ffh),hl		;b48e   ; como corregir la Y
	ret			;b491
donde_estara:		; HL = donde estara la viga dentro de los cuadros de E14D, si el obrero esta probando a pasar
	bit 7,(ix+000h)		;b492   ; probando a pasar
	ret z			;b496
	ld a,(iy+000h)		;b497   ; fija
	ld c,a			;b49a
	and 01ah		;b49b
	ret nz			;b49d   ; fija o atornillada
	ld a,c			;b49e
	and 060h		;b49f
	jr nz,L_B4B5		;b4a1   ; parada en una punta
	ld a,(0e14dh)		;b4a3   ; los cuadros que tardara
	ld c,a			;b4a6
	ld a,(iy+004h)		;b4a7   ; lo que le queda por andar
	sub c			;b4aa
	jr c,L_B4B0		;b4ab   ; llega antes a la punta
	ld a,c			;b4ad
	jr L_B4BE		;b4ae
L_B4B0:
	ld a,(iy+004h)		;b4b0   ; solo eso
	jr L_B4BE		;b4b3
L_B4B5:
	ld a,(iy+001h)		;b4b5   ; parada: lo que le queda de espera
	ld c,a			;b4b8
	ld a,(0e14dh)		;b4b9   ; los cuadros que tardara en pasar
	sub c			;b4bc
	ret c			;b4bd   ; no echa a andar antes
L_B4BE:
	ld b,000h		;b4be
	bit 7,(iy+000h)		;b4c0   ; hacia donde va
	jr nz,L_B4CA		;b4c4
	neg		;b4c6   ; hacia atras
	ld b,0ffh		;b4c8
L_B4CA:
	ld c,a			;b4ca
	add hl,bc			;b4cb
	ret			;b4cc
centra_en_y:		; En una tumbada, lo que falta para la fila de puntos de su centro
	ld a,(iy+007h)		;b4cd   ; su casilla
	call y_de_la_casilla		;b4d0
	ld de,00008h		;b4d3
	add hl,de			;b4d6   ; ocho puntos mas abajo
	ex de,hl			;b4d7
	ld hl,(0e0fdh)		;b4d8   ; la Y del obrero
	or a			;b4db
	sbc hl,de		;b4dc
	jr z,L_B4F6		;b4de   ; ya esta
	jr nc,L_B4ED		;b4e0
	ld a,l			;b4e2
	neg		;b4e3
	ld (0e15bh),a		;b4e5   ; hacia abajo
	ld hl,0ae05h		;b4e8
	jr L_B4FD		;b4eb
L_B4ED:
	ld a,l			;b4ed
	ld (0e15bh),a		;b4ee   ; hacia arriba
	ld hl,0ae29h		;b4f1
	jr L_B4FD		;b4f4
L_B4F6:
	xor a			;b4f6
	ld (0e15bh),a		;b4f7   ; nada que mover
	ld hl,no_hace_nada		;b4fa
L_B4FD:
	ld (0e0ffh),hl		;b4fd   ; como corregir la Y
	ret			;b500
no_hace_nada:		; Para cuando no hay que corregir
	ret			;b501
centra_en_x:		; En una de pie, lo que falta para la columna de puntos de su centro
	ld a,(iy+007h)		;b502   ; su casilla
	call x_de_la_casilla		;b505
	ld de,0000ch		;b508   ; doce puntos mas alla
	add hl,de			;b50b
	ex de,hl			;b50c
	ld hl,(0e0fbh)		;b50d   ; la X del obrero
	or a			;b510
	sbc hl,de		;b511
	jr z,L_B52B		;b513   ; ya esta
	jr nc,L_B522		;b515
	ld a,l			;b517
	neg		;b518
	ld (0e15ah),a		;b51a   ; hacia la derecha
	ld hl,0adcbh		;b51d
	jr L_B532		;b520
L_B522:
	ld a,l			;b522
	ld (0e15ah),a		;b523   ; hacia la izquierda
	ld hl,0ade8h		;b526
	jr L_B532		;b529
L_B52B:
	xor a			;b52b
	ld (0e15ah),a		;b52c   ; nada que mover
	ld hl,no_hace_nada		;b52f
L_B532:
	ld (0e101h),hl		;b532   ; como corregir la X
	ret			;b535
abajo:		; El obrero quiere ir hacia abajo
	xor a			;b536   ; mira abajo
	ld (0e105h),a		;b537   ; hacia donde mira el obrero
	bit 7,(ix+005h)		;b53a   ; en que viga esta
	jr nz,L_B556		;b53e   ; en una tumbada, a la de debajo
	bit 5,(ix+005h)		;b540   ; en el principio
	jr nz,L_B565		;b544
	bit 1,(ix+005h)		;b546   ; o entre las puntas
	jr nz,L_B565		;b54a
	bit 6,(ix+005h)		;b54c   ; no: solo desde el final
	ret z			;b550
	bit 6,(iy+000h)		;b551   ; y con la viga parada alli
	ret z			;b555
L_B556:
	ld hl,(0e0f7h)		;b556   ; la casilla de debajo
	ld de,0000ah		;b559
	add hl,de			;b55c
	ld a,007h		;b55d   ; a siete cuadros
	ld (0e14dh),a		;b55f   ; los cuadros que tardara en pasar
	jp intenta_pasar_de_pie		;b562
L_B565:
	ld hl,0a461h		;b565   ; los pasos hacia abajo
	ld (0e153h),hl		;b568   ; los pasos de este sentido
	jp obrero_mas_y		;b56b   ; un punto
arriba:		; El obrero quiere ir hacia arriba
	ld a,001h		;b56e   ; mira arriba
	ld (0e105h),a		;b570   ; hacia donde mira el obrero
	bit 7,(ix+005h)		;b573   ; viga tumbada
	jr nz,L_B58F		;b577   ; en una tumbada, a la de encima
	bit 6,(ix+005h)		;b579   ; en el final
	jr nz,L_B5A0		;b57d
	bit 1,(ix+005h)		;b57f   ; o entre las puntas
	jr nz,L_B5A0		;b583
	bit 5,(ix+005h)		;b585   ; no: solo desde el principio
	ret z			;b589
	bit 5,(iy+000h)		;b58a   ; y con la viga parada alli
	ret z			;b58e
L_B58F:
	ld hl,(0e0f7h)		;b58f   ; la casilla de encima
	ld de,0000ah		;b592
	or a			;b595
	sbc hl,de		;b596
	ld a,007h		;b598   ; a siete cuadros
	ld (0e14dh),a		;b59a   ; los cuadros que tardara en pasar
	jp intenta_pasar_de_pie		;b59d
L_B5A0:
	ld hl,0a46bh		;b5a0   ; los pasos hacia arriba
	ld (0e153h),hl		;b5a3   ; los pasos de este sentido
	jp obrero_menos_y		;b5a6   ; un punto
intenta_pasar_de_pie:		; A la casilla HL, si esta en el mapa, hay viga y el obrero cae en ella
	push hl			;b5a9
	ld de,0e098h		;b5aa   ; el mapa del piso
	or a			;b5ad
	sbc hl,de		;b5ae   ; lo que lleva desde el principio del mapa
	ld a,l			;b5b0
	pop hl			;b5b1
	cp 05fh		;b5b2   ; fuera por abajo
	ret nc			;b5b4
	cp 000h		;b5b5
	ret c			;b5b7
	ld a,(hl)			;b5b8
	cp 0ffh		;b5b9   ; nada
	ret z			;b5bb
	cp 018h		;b5bc   ; el ascensor
	jr nz,L_B5C9		;b5be
	ld hl,0e0f0h		;b5c0   ; siempre, a su casilla de la izquierda, este o no este
	ld (0e14eh),hl		;b5c3   ; la casilla de destino
	jp salta_a_la_otra		;b5c6
L_B5C9:
	set 7,(ix+000h)		;b5c9   ; las vigas en marcha cuentan por donde estaran
	ld a,(0e17ah)		;b5cd   ; lo que tocaba, aparte
	ld (0e108h),a		;b5d0   ; lo que tocaba, guardado
	ld (0e14eh),hl		;b5d3   ; la casilla de destino
	call que_toca		;b5d6   ; y que tocaria alli
	bit 7,(ix+005h)		;b5d9   ; viga tumbada
	jr z,L_B5F3		;b5dd   ; de pie
	ld a,(ix+005h)		;b5df   ; lo que toca el obrero
	and 07fh		;b5e2   ; tumbada: tiene que tocarla
	jr z,L_B5FD		;b5e4   ; no
	ld a,00ah		;b5e6   ; al llegar solo valdran izquierda y derecha
	ld (0e07dh),a		;b5e8   ; las direcciones que valen
	ld a,007h		;b5eb   ; siete cuadros
	ld (0e07bh),a		;b5ed   ; cuadros con la palanca a medias
	jp salta_a_la_otra		;b5f0   ; pasa
L_B5F3:
	ld a,(0e15bh)		;b5f3   ; de pie: lo que hay que correrse
	cp 011h		;b5f6   ; 17 puntos o mas, no
	jr nc,L_B5FD		;b5f8
	jp salta_a_la_otra		;b5fa   ; pasa
L_B5FD:
	ld a,(0e108h)		;b5fd   ; no pasa: todo como estaba
	ld (0e17ah),a		;b600   ; lo que toca el obrero
	ret			;b603

; ----------------------------------------------------------------------
; ===== DAR VUELTAS AL TORNILLO =====
; ----------------------------------------------------------------------
atornillando:		; Reloj 5 mientras el obrero gira sobre el agujero
	ld hl,(0e0f7h)		;b604   ; la casilla del obrero
	call que_toca		;b607
	call lo_lleva_la_viga		;b60a   ; la viga lo lleva
	ld hl,0e103h		;b60d   ; pares, las tumbadas; impares, las de pie
	bit 0,(hl)		;b610   ; uno de cada dos cuadros
	ret nz			;b612
	ld hl,0e109h		;b613   ; una vuelta menos
	dec (hl)			;b616   ; acabado
	jr z,L_B622		;b617
	ld a,(hl)			;b619
	and 003h		;b61a   ; cambia de lado
	ld (0e105h),a		;b61c   ; hacia donde mira el obrero
	jp obrero_quieto		;b61f   ; y de dibujo
L_B622:
	ld a,(0e107h)		;b622   ; hacia donde miraba
	ld (0e105h),a		;b625   ; hacia donde mira el obrero
	ld hl,0ad37h		;b628   ; otra vez manda el jugador
	call cambia_rutina		;b62b
	ld a,005h		;b62e   ; el sonido 5
	call pon_sonido		;b630
	ret			;b633
anda:		; El paso siguiente de la animacion, cada tres cuadros
	ld a,(0e152h)		;b634   ; el paso de la animacion
	ld hl,0e158h		;b637   ; cuadros hasta el paso siguiente
	dec (hl)			;b63a   ; aun no toca
	ret nz			;b63b
	add a,003h		;b63c   ; tres bytes por paso
	ld (0e152h),a		;b63e   ; el paso de la animacion
	ld e,a			;b641
	ld d,000h		;b642
	ld hl,(0e153h)		;b644   ; la tabla de su sentido
	add hl,de			;b647
	ld a,(hl)			;b648
	cp 0ffh		;b649   ; FF: vuelta al primero
	jr nz,L_B655		;b64b
	xor a			;b64d
	ld (0e152h),a		;b64e   ; el paso de la animacion
	ld hl,(0e153h)		;b651   ; los pasos de este sentido
	ld a,(hl)			;b654
L_B655:
	call pon_sonido		;b655   ; el sonido del paso
	ld a,003h		;b658   ; tres cuadros
	ld (0e158h),a		;b65a   ; cuadros hasta el paso siguiente
	inc hl			;b65d
	ld e,(hl)			;b65e   ; y su dibujo
	inc hl			;b65f
	ld d,(hl)			;b660
	ld (0e155h),de		;b661   ; la postura del obrero
	ret			;b665

; ----------------------------------------------------------------------
; ===== CAER POR EL HUECO DEL ASCENSOR =====
; ----------------------------------------------------------------------
cae_por_el_hueco:		; Dos puntos por cuadro, hasta el techo del ascensor
	ld hl,0e2b7h		;b666   ; la Y del obrero
	ld a,(0e10ah)		;b669   ; donde esta el techo
	add a,07fh		;b66c
	cp (hl)			;b66e
	jr c,en_el_techo		;b66f   ; ha llegado
	inc (hl)			;b671   ; cae
	inc (hl)			;b672
	ld a,(0e137h)		;b673   ; el edificio
	bit 1,a		;b676
	ret z			;b678   ; sin acabar
	xor a			;b679
	ld (0e15ch),a		;b67a   ; acabado: el tiempo se para
	ret			;b67d
en_el_techo:		; Y sube con el
	ld hl,0ad37h		;b67e
	call cambia_rutina		;b681
	ld hl,0e175h		;b684   ; el reloj del obrero
	res 0,(hl)		;b687   ; parado hasta que llegue arriba
	ld hl,0e166h		;b689   ; el del ascensor
	ld (hl),009h		;b68c   ; en marcha, con el obrero dentro
	ld hl,08c81h		;b68e   ; a subir
	ld (0e169h),hl		;b691   ; la rutina del ascensor
	ld a,(0e10ah)		;b694   ; lo hundido que esta el ascensor
	inc a			;b697
	ld (0e10ah),a		;b698   ; lo hundido que esta el ascensor
	ld hl,0e488h		;b69b
	ld (0e155h),hl		;b69e   ; la postura del obrero
	ret			;b6a1

; ----------------------------------------------------------------------
; ===== EL TORNILLO DE PREMIO =====
; ----------------------------------------------------------------------
aguarda_a_que_se_aleje:		; Reloj 4: el premio no se ensena hasta que el obrero esta lejos del tornillo
	ld a,(0e129h)		;b6a2   ; los premios que quedan en este edificio
	or a			;b6a5
	ret z			;b6a6   ; ninguno
	ld a,(0e128h)		;b6a7   ; el piso del tornillo
	ld hl,0e13ah		;b6aa   ; el piso que se ve
	cp (hl)			;b6ad
	jr nz,L_B70A		;b6ae   ; no es este
	ld (ix+002h),00ah		;b6b0   ; cada cinco cuadros
	ld (ix+001h),005h		;b6b4   ; cada cuantos cuadros
	ld a,(0e120h)		;b6b8   ; la X donde se puso
	ld hl,0e2b8h		;b6bb   ; la X del obrero
	sub (hl)			;b6be   ; a cuanto esta el obrero
	jr nc,L_B6C3		;b6bf
	neg		;b6c1
L_B6C3:
	cp 018h		;b6c3   ; 24 puntos por lo menos
	ret c			;b6c5
	ld hl,0e2b7h		;b6c6   ; El obrero
	ld a,072h		;b6c9
	cp (hl)			;b6cb   ; mas abajo de la linea 114, tampoco
	ret c			;b6cc
	ld a,(0e11fh)		;b6cd   ; la Y donde se puso
	sub (hl)			;b6d0   ; a cuanto esta
	jr nc,L_B6D5		;b6d1
	neg		;b6d3
L_B6D5:
	cp 020h		;b6d5   ; 32 por lo menos
	ret c			;b6d7
	call sigue_atornillada		;b6d8   ; y la viga, donde estaba
	jr c,L_B70A		;b6db   ; no
	ld hl,premio_a_la_vista		;b6dd   ; lo siguiente: que parpadee
	call cambia_rutina		;b6e0
	ld a,0c0h		;b6e3   ; 192 cuentas
	ld (0e124h),a		;b6e5   ; lo que le queda al premio
	ld hl,0e129h		;b6e8   ; un premio menos en el edificio
	dec (hl)			;b6eb
	ret			;b6ec
premio_a_la_vista:		; Lo que dura el premio
	ld hl,0e124h		;b6ed   ; una cuenta menos
	dec (hl)			;b6f0
	jr nz,L_B716		;b6f1   ; aun queda
	ld a,(0e093h)		;b6f3   ; los que faltan para la vida
	or a			;b6f6
	jr nz,L_B6FE		;b6f7
	ld a,004h		;b6f9   ; la vida se ha escapado: otra vez cuatro
	ld (0e093h),a		;b6fb   ; los premios que faltan para la vida
L_B6FE:
	bit 6,(ix+000h)		;b6fe   ; encendido
	call nz,premio_en_negro		;b702   ; lo deja negro
otro_premio:		; La suerte y el reloj 4, como al empezar
	ld a,0fch		;b705   ; tres de 256
	ld (0e12bh),a		;b707   ; la suerte: por encima, premio
L_B70A:
	ld de,0e170h		;b70a   ; el reloj 4: el premio
	ld hl,09776h		;b70d
	ld bc,00005h		;b710
	ldir		;b713
	ret			;b715
L_B716:
	ld a,(0e128h)		;b716   ; el piso del tornillo
	ld hl,0e13ah		;b719   ; el piso que se ve
	cp (hl)			;b71c
	ret nz			;b71d   ; no es este
	ld (ix+001h),004h		;b71e   ; cada cuatro cuadros
	ld a,(0e175h)		;b722   ; el reloj 5: el obrero
	bit 5,a		;b725   ; a medio paso: aun no lo coge
	jr nz,parpadea_el_premio		;b727
	ld de,(0e117h)		;b729   ; la viga que pisa el obrero
	ld hl,(0e126h)		;b72d   ; y la del tornillo
	or a			;b730
	sbc hl,de		;b731
	jr nz,parpadea_el_premio		;b733   ; no es
	ld hl,(0e126h)		;b735   ; la viga del premio
	bit 2,(hl)		;b738   ; un solo agujero: es ese
	jr nz,coge_el_premio		;b73a
	ld a,(0e123h)		;b73c   ; el agujero del tornillo
	ld hl,0e17ah		;b73f   ; y el que pisa el obrero
	and (hl)			;b742
	jr nz,coge_el_premio		;b743   ; lo ha cogido
parpadea_el_premio:		; Un rato encendido y otro negro
	ld a,(ix+000h)		;b745   ; el estado de su reloj
	xor 020h		;b748   ; cuenta de dos en dos
	ld (ix+000h),a		;b74a   ; el estado de su reloj
	bit 5,a		;b74d
	ret nz			;b74f
	bit 6,a		;b750   ; encendido: a negro
	jr nz,premio_en_negro		;b752
	bit 7,a		;b754
	ret nz			;b756
	set 6,(ix+000h)		;b757   ; encendido
	ld hl,(0e11dh)		;b75b   ; donde esta
	ld a,(0e093h)		;b75e   ; los que faltan para la vida
	or a			;b761
	jr z,L_B76E		;b762
	ld a,006h		;b764   ; el sonido 6
	call pon_sonido		;b766
	ld de,0b020h		;b769   ; amarillo: dinero
	jr L_B776		;b76c
L_B76E:
	ld a,011h		;b76e   ; el sonido 17
	call pon_sonido		;b770
	ld de,0b023h		;b773   ; verde: una vida
L_B776:
	jp pinta_tornillo		;b776   ; a los colores del agujero
premio_en_negro:		; Lo deja como un tornillo cualquiera
	res 6,(ix+000h)		;b779   ; encendido
	ld a,(0e128h)		;b77d   ; el piso del premio
	ld hl,0e13ah		;b780   ; el piso que se ve
	cp (hl)			;b783
	ret nz			;b784   ; en otro piso no hay nada que pintar
	ld de,0b01ah		;b785   ; negro
	ld hl,(0e11dh)		;b788   ; donde esta el color del premio
	jr L_B776		;b78b
coge_el_premio:		; Cinco tornillos de sueldo; tras cuatro premios, el quinto es una vida
	xor a			;b78d
	ld (0e07dh),a		;b78e   ; El obrero se queda quieto
	ld a,014h		;b791   ; veinte cuadros
	ld (0e07bh),a		;b793   ; cuadros con la palanca a medias
	ld hl,0e093h		;b796   ; los premios que faltan para la vida
	ld a,(hl)			;b799
	or a			;b79a
	jr nz,L_B7AD		;b79b   ; todavia no
	ld (hl),004h		;b79d   ; otra vez cuatro
	ld hl,0e092h		;b79f   ; una vida mas
	inc (hl)			;b7a2
	call pinta_vidas		;b7a3   ; y se ve
	ld a,014h		;b7a6   ; el sonido 20
	call pon_sonido		;b7a8
	jr L_B7C5		;b7ab
L_B7AD:
	dec (hl)			;b7ad   ; uno menos para la vida
	ld b,005h		;b7ae   ; cinco veces lo que vale un tornillo
L_B7B0:
	push bc			;b7b0
	ld hl,(0e08eh)		;b7b1   ; lo que vale un tornillo
	ld de,0e08dh		;b7b4   ; los centavos del marcador
	call suma_dinero		;b7b7
	pop bc			;b7ba
	djnz L_B7B0		;b7bb
	call pinta_dinero		;b7bd   ; y se ve
	ld a,010h		;b7c0   ; el sonido 16
	call pon_sonido		;b7c2
L_B7C5:
	or a			;b7c5
	ld hl,(0e178h)		;b7c6   ; si esta atornillando,
	ld de,atornillando		;b7c9
	sbc hl,de		;b7cc
	jp z,otro_premio		;b7ce
	jp L_B6FE		;b7d1   ; el tornillo, negro
sigue_atornillada:		; Sin acarreo, si la viga del premio esta donde estaba y con su tornillo
	ld hl,(0e126h)		;b7d4   ; la viga
	ld a,(0e125h)		;b7d7   ; la punta en la que estaba
	and (hl)			;b7da
	jr z,L_B7EA		;b7db   ; se ha movido
	ld a,(hl)			;b7dd
	and 018h		;b7de   ; algun tornillo
	jr z,L_B7EA		;b7e0
	ld a,(0e123h)		;b7e2   ; el del premio
	and (hl)			;b7e5
	jr z,L_B7EA		;b7e6
	or a			;b7e8
	ret			;b7e9
L_B7EA:
	scf			;b7ea   ; ya no: se queda sin premio
	ret			;b7eb

; ----------------------------------------------------------------------
; ===== EL DINERO =====
; ----------------------------------------------------------------------
pinta_sueldo:		; Quien juega y lo que vale un tornillo
	call pinta_quien_juega		;b7ec
	ld a,(0e088h)		;b7ef   ; el juego
	or a			;b7f2
	ret z			;b7f3   ; sin reloj no hay dinero
	ld de,01818h		;b7f4   ; arriba a la derecha
	call vram_para_escribir_de		;b7f7
	ld b,002h		;b7fa   ; dos cifras de dolares
	ld hl,0e08eh		;b7fc   ; y los centavos
	call pinta_cantidad		;b7ff
pinta_dinero:		; Los cuatro bytes del marcador
	ld a,(0e088h)		;b802   ; el juego: 0, sin reloj
	or a			;b805
	ret z			;b806   ; sin reloj no hay dinero
	ld de,01809h		;b807   ; arriba en el centro
	call vram_para_escribir_de		;b80a
	ld b,006h		;b80d   ; seis cifras de dolares
	ld hl,0e08ah		;b80f   ; el dinero
	jp pinta_cantidad		;b812
suma_dinero:		; Suma a DE, en BCD: H, los centavos; L, los dolares
	ld a,(de)			;b815
	add a,h			;b816   ; los centavos
	daa			;b817
	ld (de),a			;b818
	dec de			;b819
	ld a,(de)			;b81a   ; los dolares
	adc a,l			;b81b
	daa			;b81c
	ld (de),a			;b81d
	ret nc			;b81e   ; no se lleva nada
	ld b,000h		;b81f
L_B821:
	dec de			;b821   ; las centenas de dolar, y lo que haga falta
	ld a,(de)			;b822
	adc a,b			;b823
	daa			;b824
	ld (de),a			;b825
	jr c,L_B821		;b826
	ret			;b828
resta_dinero:		; Lo mismo, restando; B, hasta donde se puede pedir prestado
	ld a,(de)			;b829
	sub h			;b82a   ; los centavos
	daa			;b82b
	ld (de),a			;b82c
	dec de			;b82d
	ld a,(de)			;b82e   ; los dolares
	sbc a,l			;b82f
	daa			;b830
	ld (de),a			;b831
	ret nc			;b832   ; no hace falta pedir
	dec b			;b833
	ret z			;b834
	ld c,000h		;b835
L_B837:
	dec de			;b837
	ld a,(de)			;b838   ; las centenas
	sbc a,c			;b839
	daa			;b83a
	ld (de),a			;b83b
	ret nc			;b83c
	djnz L_B837		;b83d
	ret			;b83f
pinta_cantidad:		; B cifras de HL, el punto y dos mas, con el dolar delante de la primera que no sea cero
	ld e,000h		;b840   ; aun no ha salido el dolar
	call pinta_cifras		;b842
	ld a,05ch		;b845   ; el punto
	out (c),a		;b847   ; al VDP
	ld b,002h		;b849   ; los centavos
pinta_cifras:		; B cifras BCD desde HL
	ld a,(hl)			;b84b   ; la alta
	srl a		;b84c
	srl a		;b84e
	srl a		;b850
	srl a		;b852
	call pinta_cifra_de_dinero		;b854
	ld a,(hl)			;b857   ; la baja
	and 00fh		;b858
	call pinta_cifra_de_dinero		;b85a
	inc hl			;b85d   ; el byte siguiente
	xor a			;b85e
	cp b			;b85f   ; quedan
	jr nz,pinta_cifras		;b860
	ret			;b862
pinta_cifra_de_dinero:		; Una cifra; los ceros de delante, en blanco
	bit 0,e		;b863   ; ya ha salido el dolar
	jr nz,L_B86C		;b865
	or a			;b867
	jr nz,pinta_dolar		;b868   ; la primera que no es cero
	ld a,00ah		;b86a   ; en blanco
L_B86C:
	nop			;b86c   ; tiempo para el VDP
	nop			;b86d   ; tiempo para el VDP
	nop			;b86e   ; tiempo para el VDP
	add a,050h		;b86f   ; los caracteres del dinero van desde el 50
	out (c),a		;b871   ; al VDP
	dec b			;b873   ; una menos
	ld a,001h		;b874
	cp b			;b876   ; la ultima antes del punto
	ret nz			;b877
	bit 0,e		;b878
	ret nz			;b87a
	ld e,0ffh		;b87b   ; siempre lleva delante el dolar
	ld a,05bh		;b87d
	out (c),a		;b87f   ; al VDP
	ret			;b881
pinta_dolar:		; El dolar, y despues la cifra
	ld e,05bh		;b882
	out (c),e		;b884
	ld e,0ffh		;b886   ; ya ha salido
	jr L_B86C		;b888
pinta_quien_juega:		; Con dos jugadores, su numero arriba a la izquierda
	ld a,(0e084h)		;b88a   ; 1, dos jugadores
	or a			;b88d   ; uno solo
	ret z			;b88e
	ld de,000a2h		;b88f   ; dos letras
	ld a,00bh		;b892
	call pinta_cifra_pequena		;b894
	ld de,000b2h		;b897
	ld a,00ch		;b89a
	call pinta_cifra_pequena		;b89c
	ld de,000aah		;b89f   ; y el numero
	ld a,(0e083h)		;b8a2   ; desde el 1
	inc a			;b8a5
	jp pinta_cifra_pequena		;b8a6

; ----------------------------------------------------------------------
; ===== LAS VIGAS DE UN PISO RECIEN MONTADO =====
; ----------------------------------------------------------------------
pinta_vigas:		; Las pinta diagonal a diagonal, con sus agujeros y sus tornillos
	ld iy,0e17bh		;b8a9   ; las tumbadas
	ld b,(iy+000h)		;b8ad   ; el estado de la viga
	ld a,(0e111h)		;b8b0   ; con las pasarelas
	add a,b			;b8b3
	ld b,a			;b8b4
	inc iy		;b8b5
	ld c,000h		;b8b7
L_B8B9:
	push bc			;b8b9
	ld l,(iy+002h)		;b8ba   ; su sitio en la VRAM
	ld h,(iy+003h)		;b8bd   ; su sitio en la VRAM
	ld b,(iy+006h)		;b8c0   ; tantas diagonales como puntos mide
	dec b			;b8c3
	bit 1,(iy+000h)		;b8c4   ; en marcha, una mas
	jr nz,L_B8D2		;b8c8
	inc b			;b8ca
	bit 7,(iy+000h)		;b8cb   ; hacia el final
	jr nz,L_B8D2		;b8cf
	dec hl			;b8d1
L_B8D2:
	push hl			;b8d2
L_B8D3:
	inc hl			;b8d3
	ld a,l			;b8d4   ; un punto a la derecha
	dec a			;b8d5
	and 007h		;b8d6
	push bc			;b8d8
	push hl			;b8d9
	push af			;b8da
	call invierte_diagonal		;b8db   ; una diagonal
	pop af			;b8de
	pop hl			;b8df
	pop bc			;b8e0
	djnz L_B8D3		;b8e1
	call es_pasarela		;b8e3   ; una pasarela
	jr nc,L_B91B		;b8e6   ; no
	ld h,(iy+003h)		;b8e8   ; su sitio en la VRAM
	ld l,(iy+002h)		;b8eb   ; su sitio en la VRAM, abajo
	cp 002h		;b8ee   ; la de subir
	jr z,L_B90F		;b8f0
	ld a,(iy+006h)		;b8f2   ; la de bajar: donde tapar la raya segun lo que mide
	ld de,00001h		;b8f5
	cp 028h		;b8f8
	jr z,L_B906		;b8fa
	ld de,00009h		;b8fc
	cp 020h		;b8ff
	jr z,L_B906		;b901
	ld de,00009h		;b903
L_B906:
	or a			;b906
	sbc hl,de		;b907
	inc hl			;b909
	call tapa_la_raya		;b90a
	jr L_B91B		;b90d
L_B90F:
	ld a,(iy+006h)		;b90f   ; la de subir: al final
	sub 008h		;b912
	ld e,a			;b914
	ld d,000h		;b915
	add hl,de			;b917
	call tapa_la_raya		;b918
L_B91B:
	pop hl			;b91b
	bit 1,(iy+000h)		;b91c   ; fija: sin agujeros
	jr nz,tornillos_de_la_viga		;b920
	ld de,tornillos_de_la_viga		;b922   ; la vuelta
	push de			;b925
	push hl			;b926
	ld a,l			;b927
	dec a			;b928
	and 007h		;b929
	bit 5,(iy+000h)		;b92b   ; los agujeros
	jp nz,agujeros_tumbada		;b92f
	pop hl			;b932
	ld de,00001h		;b933
	add hl,de			;b936
	push hl			;b937
	jp un_punto_antes		;b938
tornillos_de_la_viga:		; Y los colores de sus agujeros
	ld h,(iy+003h)		;b93b   ; su sitio en la VRAM
	ld l,(iy+002h)		;b93e   ; su sitio en la VRAM, abajo
	ld a,l			;b941   ; el principio de su caracter
	and 0f8h		;b942
	ld l,a			;b944
	ld de,0200fh		;b945   ; los colores
	add hl,de			;b948
	call tornillos_tumbada		;b949
	ld bc,0000ah		;b94c
	add iy,bc		;b94f   ; la viga siguiente
	pop bc			;b951
	dec b			;b952
	jp nz,L_B8B9		;b953
	ld iy,0e208h		;b956   ; las de pie
	ld b,(iy+000h)		;b95a   ; el estado de la viga
	inc iy		;b95d
	ld c,00eh		;b95f
L_B961:
	push bc			;b961
	ld h,(iy+003h)		;b962   ; su sitio
	ld l,(iy+002h)		;b965   ; su sitio en la VRAM, abajo
	ld b,(iy+006h)		;b968   ; lo que mide
	sla b		;b96b   ; 16 puntos por casilla
	sla b		;b96d
	sla b		;b96f
	sla b		;b971
	dec b			;b973
	ld a,l			;b974
	and 007h		;b975   ; la linea del caracter
	push hl			;b977
	push af			;b978
	bit 1,(iy+000h)		;b979   ; fija: una raya menos
	jr nz,L_B994		;b97d
	bit 7,(iy+000h)		;b97f   ; hacia el final
	jr nz,L_B994		;b983
	dec hl			;b985
	ld a,l			;b986
	and 007h		;b987
	cp 007h		;b989
	jp nz,L_B994		;b98b
	or a			;b98e
	ld de,000f0h		;b98f
	sbc hl,de		;b992
L_B994:
	inc hl			;b994   ; la linea siguiente
	ld a,l			;b995
	and 007h		;b996
	jr nz,L_B99E		;b998
	ld de,000f0h		;b99a   ; la fila de caracteres de abajo
	add hl,de			;b99d
L_B99E:
	push bc			;b99e
	push hl			;b99f
	push af			;b9a0
	ex af,af'			;b9a1   ; el otro A
	ld a,0ffh		;b9a2   ; llena
	ex af,af'			;b9a4   ; el otro A
	call raya_de_viga		;b9a5   ; 24 puntos
	pop af			;b9a8
	pop hl			;b9a9
	pop bc			;b9aa
	djnz L_B994		;b9ab
	pop af			;b9ad
	pop hl			;b9ae
	bit 1,(iy+000h)		;b9af   ; fija: sin agujeros
	jr nz,tornillos_de_la_de_pie		;b9b3
	ld de,tornillos_de_la_de_pie		;b9b5   ; la vuelta
	push de			;b9b8
	push hl			;b9b9
	push af			;b9ba
	bit 7,(iy+000h)		;b9bb   ; hacia el final
	jp nz,agujeros_de_pie		;b9bf   ; los agujeros
	jp un_punto_antes_de_pie		;b9c2
tornillos_de_la_de_pie:		; Y los colores de los suyos
	ld h,(iy+003h)		;b9c5   ; su sitio en la VRAM
	ld l,(iy+002h)		;b9c8   ; su sitio en la VRAM, abajo
	ld a,l			;b9cb   ; el principio de su caracter
	and 0f8h		;b9cc
	ld l,a			;b9ce
	ld de,0200fh		;b9cf   ; los colores
	add hl,de			;b9d2
	call tornillos_de_pie		;b9d3
	ld bc,0000ah		;b9d6
	add iy,bc		;b9d9   ; la viga siguiente
	pop bc			;b9db
	inc c			;b9dc
	dec b			;b9dd
	jp nz,L_B961		;b9de
	ret			;b9e1

; ----------------------------------------------------------------------
; ===== LOS SONIDOS =====
; ----------------------------------------------------------------------
calla_y_pinta:		; Todo callado, al irse el ascensor
	xor a			;b9e2   ; el sonido 0
	call pon_sonido		;b9e3
pon_sonido_a:		; El sonido A, de 0 a 21: hasta tres voces
	cp 016h		;b9e6
	ret nc			;b9e8   ; los que no existen, callados
	ld e,a			;b9e9
	ld d,000h		;b9ea
	ld hl,0b9f6h		;b9ec   ; su rutina
	add hl,de			;b9ef
	add hl,de			;b9f0
	ld a,(hl)			;b9f1
	inc hl			;b9f2
	ld h,(hl)			;b9f3
	ld l,a			;b9f4
	jp (hl)			;b9f5   ; a ella

; ----------------------------------------------------------------------
; DATOS rutinas_de_sonido: Una por sonido, del 0 al 21
;   0xb9f6..0xba22  (44 bytes)
DATA_rutinas_de_sonido:
	defw 0ba22h,0bafeh,0baf3h,0bb33h,0bb53h,0bb2dh	; b9f6
	defw 0bb21h,0bb09h,0bb63h,0bb73h,0bb83h,0bb93h	; ba02
	defw 0bad2h,0bb0fh,0bb27h,0bb43h,0bba9h,0bba3h	; ba0e
	defw 0bae3h,0bad3h,0bb15h,0bb1bh	; ba1a  -> sonido_hundirse sonido_volver_a_salir sonido_vida_ganada sonido_reloj_en_marcha

; ======================================================================
; CODIGO 0xba22..0xba2a  (8 bytes)
; ======================================================================


sonido_0:		; Todo callado: prepara las cinco zonas
	ld hl,0ba2ah		;ba22   ; la tabla de melodias
	ld b,005h		;ba25   ; cinco zonas
	jp empieza_sonido		;ba27

; ----------------------------------------------------------------------
; DATOS melodias: Para cada una de las 42: sus datos y su zona de RAM
;   0xba2a..0xbad2  (168 bytes)
DATA_melodias:
	defw 0bad2h,0e046h,0bc69h,0e064h	; ba2a  -> DATA_melodia_vacia 0xe046 DATA_melodia_2 0xe064
	defw 0bc72h,0e06eh,0bc84h,0e06eh	; ba32  -> DATA_melodia_3 0xe06e DATA_melodia_4 0xe06e
	defw 0bbb4h,0e050h,0bc3fh,0e06eh	; ba3a  -> DATA_melodia_5 0xe050 DATA_melodia_6 0xe06e
	defw 0bfa9h,0e06eh,0bbc7h,0e06eh	; ba42  -> DATA_melodia_7 0xe06e DATA_melodia_8 0xe06e
	defw 0bc7bh,0e064h,0bc94h,0e06eh	; ba4a  -> DATA_melodia_9 0xe064 DATA_melodia_10 0xe06e
	defw 0bc8dh,0e06eh,0bc0fh,0e050h	; ba52  -> DATA_melodia_11 0xe06e DATA_melodia_12 0xe050
	defw 0bc24h,0e05ah,0bc2bh,0e064h	; ba5a  -> DATA_melodia_13 0xe05a DATA_melodia_14 0xe064
	defw 0bfd1h,0e05ah,0bfe6h,0e064h	; ba62  -> DATA_melodia_15 0xe05a DATA_melodia_16 0xe064
	defw 0bfb7h,0e06eh,0bbd6h,0e046h	; ba6a  -> DATA_melodia_17 0xe06e DATA_melodia_18 0xe046
	defw 0bbe9h,0e050h,0bbfch,0e05ah	; ba72  -> DATA_melodia_19 0xe050 DATA_melodia_20 0xe05a
	defw 0bad2h,0e050h,0bef6h,0e046h	; ba7a  -> DATA_melodia_vacia 0xe050 DATA_melodia_22 0xe046
	defw 0bf14h,0e050h,0bf42h,0e05ah	; ba82  -> DATA_melodia_23 0xe050 DATA_melodia_24 0xe05a
	defw 0be03h,0e046h,0be16h,0e050h	; ba8a  -> DATA_melodia_25 0xe046 DATA_melodia_26 0xe050
	defw 0be83h,0e05ah,0bc9bh,0e046h	; ba92  -> DATA_melodia_27 0xe05a DATA_melodia_28 0xe046
	defw 0bcc6h,0e050h,0bad2h,0e05ah	; ba9a  -> DATA_melodia_29 0xe050 DATA_melodia_vacia 0xe05a
	defw 0bcfch,0e046h,0bd95h,0e050h	; baa2  -> DATA_melodia_31 0xe046 DATA_melodia_32 0xe050
	defw 0bc62h,0e06eh,0bda1h,0e05ah	; baaa  -> DATA_melodia_33 0xe06e DATA_melodia_34 0xe05a
	defw 0bfc4h,0e064h,0bc32h,0e064h	; bab2  -> DATA_melodia_35 0xe064 DATA_melodia_36 0xe064
	defw 0bf7ch,0e050h,0bf85h,0e05ah	; baba  -> DATA_melodia_37 0xe050 DATA_melodia_38 0xe05a
	defw 0bf8eh,0e046h,0bf73h,0e046h	; bac2  -> DATA_melodia_39 0xe046 DATA_melodia_40 0xe046
	defw 0bf97h,0e050h,0bfa0h,0e05ah	; baca  -> DATA_melodia_41 0xe050 DATA_melodia_42 0xe05a

; ----------------------------------------------------------------------
; DATOS melodia_vacia: Solo "fin": la usan la 1, la 21 y la 30. La entrada 12
;   de la tabla de sonidos apunta aqui, y nadie pide el sonido 12
;   0xbad2..0xbad3  (1 bytes)
DATA_melodia_vacia:
	defb 010h	; bad2

; ======================================================================
; CODIGO 0xbad3..0xbbb4  (225 bytes)
; ======================================================================


sonido_volver_a_salir:		; Sonido 19: mientras vuelve a salir
	ld b,027h		;bad3   ; la primera voz: melodia 39
	call toca_sonido		;bad5
	ld b,029h		;bad8   ; la segunda: melodia 41
	call toca_sonido		;bada
	ld b,02ah		;badd   ; la tercera: melodia 42
	call toca_sonido		;badf
	ret			;bae2
sonido_hundirse:		; Sonido 18: mientras el obrero se hunde
	ld b,028h		;bae3   ; la primera voz: melodia 40
	call toca_sonido		;bae5
	ld b,025h		;bae8   ; la segunda: melodia 37
	call toca_sonido		;baea
	ld b,026h		;baed   ; la tercera: melodia 38
	call toca_sonido		;baef
	ret			;baf2
sonido_desatornillar:		; Sonido 2: al quitarlo
	ld b,004h		;baf3   ; la primera voz: melodia 4
	call toca_sonido		;baf5
	ld b,009h		;baf8   ; la segunda: melodia 9
	call toca_sonido		;bafa
	ret			;bafd
sonido_atornillar:		; Sonido 1: al poner un tornillo
	ld b,002h		;bafe   ; la primera voz: melodia 2
	call toca_sonido		;bb00
	ld b,003h		;bb03   ; la segunda: melodia 3
	call toca_sonido		;bb05
	ret			;bb08
sonido_cobrar_segundos:		; Sonido 7: por cada segundo que se cobra
	ld b,005h		;bb09   ; una voz: melodia 5
	call toca_sonido		;bb0b
	ret			;bb0e
sonido_cambio_de_viga:		; Sonido 13: al caer en otra viga
	ld b,008h		;bb0f   ; una voz: melodia 8
	call toca_sonido		;bb11
	ret			;bb14
sonido_vida_ganada:		; Sonido 20: una vida mas
	ld b,006h		;bb15   ; una voz: melodia 6
	call toca_sonido		;bb17
	ret			;bb1a
sonido_reloj_en_marcha:		; Sonido 21: al arrancar el tiempo y al acabar un piso o el edificio
	ld b,021h		;bb1b   ; una voz: melodia 33
	call toca_sonido		;bb1d
	ret			;bb20
sonido_premio_dinero:		; Sonido 6: mientras parpadea en amarillo
	ld b,007h		;bb21   ; una voz: melodia 7
	call toca_sonido		;bb23
	ret			;bb26
sonido_paso:		; Sonido 14: al andar
	ld b,00ah		;bb27   ; una voz: melodia 10
	call toca_sonido		;bb29
	ret			;bb2c
sonido_fin_de_las_vueltas:		; Sonido 5: al acabar de girar
	ld b,00bh		;bb2d   ; una voz: melodia 11
	call toca_sonido		;bb2f
	ret			;bb32
sonido_llegada:		; Sonido 3: mientras llega el obrero y cuando se va en el ascensor
	ld b,00ch		;bb33   ; la primera voz: melodia 12
	call toca_sonido		;bb35
	ld b,00dh		;bb38   ; la segunda: melodia 13
	call toca_sonido		;bb3a
	ld b,00eh		;bb3d   ; la tercera: melodia 14
	call toca_sonido		;bb3f
	ret			;bb42
sonido_aviso:		; Sonido 15: antes de poder moverse
	ld b,015h		;bb43   ; la primera voz: melodia 21
	call toca_sonido		;bb45
	ld b,00fh		;bb48   ; la segunda: melodia 15
	call toca_sonido		;bb4a
	ld b,010h		;bb4d   ; la tercera: melodia 16
	call toca_sonido		;bb4f
	ret			;bb52
sonido_fin_del_tiempo:		; Sonido 4: al llegar el reloj a cero
	ld b,012h		;bb53   ; la primera voz: melodia 18
	call toca_sonido		;bb55
	ld b,013h		;bb58   ; la segunda: melodia 19
	call toca_sonido		;bb5a
	ld b,014h		;bb5d   ; la tercera: melodia 20
	call toca_sonido		;bb5f
	ret			;bb62
sonido_musica_1:		; Sonido 8: la primera de las cuatro musicas de fondo; se turnan cada medio minuto
	ld b,01ch		;bb63   ; la primera voz: melodia 28
	call toca_sonido		;bb65
	ld b,01dh		;bb68   ; la segunda: melodia 29
	call toca_sonido		;bb6a
	ld b,01eh		;bb6d   ; la tercera: melodia 30
	call toca_sonido		;bb6f
	ret			;bb72
sonido_musica_2:		; Sonido 9: la segunda musica
	ld b,01fh		;bb73   ; la primera voz: melodia 31
	call toca_sonido		;bb75
	ld b,020h		;bb78   ; la segunda: melodia 32
	call toca_sonido		;bb7a
	ld b,022h		;bb7d   ; la tercera: melodia 34
	call toca_sonido		;bb7f
	ret			;bb82
sonido_musica_3:		; Sonido 10: la tercera
	ld b,019h		;bb83   ; la primera voz: melodia 25
	call toca_sonido		;bb85
	ld b,01ah		;bb88   ; la segunda: melodia 26
	call toca_sonido		;bb8a
	ld b,01bh		;bb8d   ; la tercera: melodia 27
	call toca_sonido		;bb8f
	ret			;bb92
sonido_musica_4:		; Sonido 11: la cuarta
	ld b,016h		;bb93   ; la primera voz: melodia 22
	call toca_sonido		;bb95
	ld b,017h		;bb98   ; la segunda: melodia 23
	call toca_sonido		;bb9a
	ld b,018h		;bb9d   ; la tercera: melodia 24
	call toca_sonido		;bb9f
	ret			;bba2
sonido_premio_vida:		; Sonido 17: mientras parpadea en verde
	ld b,024h		;bba3   ; una voz: melodia 36
	call toca_sonido		;bba5
	ret			;bba8
sonido_premio_cogido:		; Sonido 16: un premio de dinero
	ld b,011h		;bba9   ; la primera voz: melodia 17
	call toca_sonido		;bbab
	ld b,023h		;bbae   ; la segunda: melodia 35
	call toca_sonido		;bbb0
	ret			;bbb3

; ----------------------------------------------------------------------
; DATOS melodia_5: Sonido 7, voz 1 de 1
;   0xbbb4..0xbbc7  (19 bytes)
DATA_melodia_5:
	defb 042h,0ffh,021h,004h,028h,011h	; bbb4
	defb 042h,040h,040h,004h,028h,011h	; bbba
	defb 042h,080h,090h,004h,014h,011h	; bbc0
	defb 010h	; bbc6

; ----------------------------------------------------------------------
; DATOS melodia_8: Sonido 13, voz 1 de 1
;   0xbbc7..0xbbd6  (15 bytes)
DATA_melodia_8:
	defb 0c0h,0ffh,002h,002h	; bbc7
	defb 0e2h	; bbcb
	defb 0c0h,0f7h,042h,001h	; bbcc
	defb 0e3h	; bbd0
	defb 0c0h,0f7h,082h,001h	; bbd1
	defb 010h	; bbd5

; ----------------------------------------------------------------------
; DATOS melodia_18: Sonido 4, voz 1 de 3
;   0xbbd6..0xbbe9  (19 bytes)
DATA_melodia_18:
	defb 042h,03fh,080h,010h,0e4h,022h	; bbd6
	defb 040h,03fh,080h,008h	; bbdc
	defb 043h,03fh,000h,002h,011h,001h,01fh,011h	; bbe0  C?......
	defb 010h	; bbe8

; ----------------------------------------------------------------------
; DATOS melodia_19: Sonido 4, voz 2 de 3
;   0xbbe9..0xbbfc  (19 bytes)
DATA_melodia_19:
	defb 082h,064h,080h,010h,0e4h,022h	; bbe9
	defb 080h,064h,080h,008h	; bbef
	defb 083h,064h,000h,002h,011h,001h,01fh,011h	; bbf3  .d......
	defb 010h	; bbfb

; ----------------------------------------------------------------------
; DATOS melodia_20: Sonido 4, voz 3 de 3
;   0xbbfc..0xbc0f  (19 bytes)
DATA_melodia_20:
	defb 0c2h,097h,080h,010h,0e4h,022h	; bbfc
	defb 0c0h,097h,080h,008h	; bc02
	defb 0c3h,097h,000h,002h,011h,001h,01fh,011h	; bc06  ........
	defb 010h	; bc0e

; ----------------------------------------------------------------------
; DATOS melodia_12: Sonido 3, voz 1 de 3; vuelve a empezar
;   0xbc0f..0xbc24  (21 bytes)
DATA_melodia_12:
	defb 040h,0fah,022h,004h	; bc0f
	defb 068h	; bc13
	defb 040h,05ch,092h,004h	; bc14
	defb 068h	; bc18
	defb 040h,0ffh,063h,004h	; bc19
	defb 068h	; bc1d
	defb 040h,08ah,093h,004h	; bc1e
	defb 068h	; bc22
	defb 018h	; bc23

; ----------------------------------------------------------------------
; DATOS melodia_13: Sonido 3, voz 2 de 3
;   0xbc24..0xbc2b  (7 bytes)
DATA_melodia_13:
	defb 081h,0f9h,063h,0ffh,022h,0fch	; bc24
	defb 010h	; bc2a

; ----------------------------------------------------------------------
; DATOS melodia_14: Sonido 3, voz 3 de 3
;   0xbc2b..0xbc32  (7 bytes)
DATA_melodia_14:
	defb 0c1h,027h,063h,0ffh,022h,0fdh	; bc2b
	defb 010h	; bc31

; ----------------------------------------------------------------------
; DATOS melodia_36: Sonido 17, voz 1 de 1
;   0xbc32..0xbc3f  (13 bytes)
DATA_melodia_36:
	defb 0c0h,022h,0f0h,003h	; bc32
	defb 0c0h,0fch,021h,003h	; bc36
	defb 0c0h,022h,0f0h,003h	; bc3a
	defb 010h	; bc3e

; ----------------------------------------------------------------------
; DATOS melodia_6: Sonido 20, voz 1 de 1
;   0xbc3f..0xbc62  (35 bytes)
DATA_melodia_6:
	defb 040h,0feh,000h,002h	; bc3f
	defb 063h	; bc43
	defb 040h,0a9h,020h,001h	; bc44
	defb 063h	; bc48
	defb 040h,03fh,040h,001h	; bc49
	defb 063h	; bc4d
	defb 040h,0a9h,010h,002h	; bc4e
	defb 062h	; bc52
	defb 040h,0c9h,030h,002h	; bc53
	defb 062h	; bc57
	defb 040h,097h,050h,002h	; bc58
	defb 062h	; bc5c
	defb 040h,0a9h,070h,003h	; bc5d
	defb 010h	; bc61

; ----------------------------------------------------------------------
; DATOS melodia_33: Sonido 21, voz 1 de 1
;   0xbc62..0xbc69  (7 bytes)
DATA_melodia_33:
	defb 041h,0fdh,040h,003h,015h,0c1h	; bc62
	defb 010h	; bc68

; ----------------------------------------------------------------------
; DATOS melodia_2: Sonido 1, voz 1 de 2
;   0xbc69..0xbc72  (9 bytes)
DATA_melodia_2:
	defb 083h,0a0h,0f1h,020h,011h,010h,0fdh,022h	; bc69  ... ..."
	defb 010h	; bc71

; ----------------------------------------------------------------------
; DATOS melodia_3: Sonido 1, voz 2 de 2
;   0xbc72..0xbc7b  (9 bytes)
DATA_melodia_3:
	defb 0c3h,0dfh,0f1h,020h,011h,010h,0fdh,022h	; bc72  ... ..."
	defb 010h	; bc7a

; ----------------------------------------------------------------------
; DATOS melodia_9: Sonido 2, voz 2 de 2
;   0xbc7b..0xbc84  (9 bytes)
DATA_melodia_9:
	defb 083h,0c0h,0f3h,020h,022h,0f0h,0fdh,033h	; bc7b  ... "..3
	defb 010h	; bc83

; ----------------------------------------------------------------------
; DATOS melodia_4: Sonido 2, voz 1 de 2
;   0xbc84..0xbc8d  (9 bytes)
DATA_melodia_4:
	defb 0c3h,0dfh,0f3h,020h,022h,0f0h,0fdh,033h	; bc84  ... "..3
	defb 010h	; bc8c

; ----------------------------------------------------------------------
; DATOS melodia_11: Sonido 5, voz 1 de 1
;   0xbc8d..0xbc94  (7 bytes)
DATA_melodia_11:
	defb 081h,040h,043h,003h,011h,040h	; bc8d
	defb 010h	; bc93

; ----------------------------------------------------------------------
; DATOS melodia_10: Sonido 14, voz 1 de 1
;   0xbc94..0xbc9b  (7 bytes)
DATA_melodia_10:
	defb 081h,080h,043h,004h,011h,020h	; bc94
	defb 010h	; bc9a

; ----------------------------------------------------------------------
; DATOS melodia_28: Sonido 8, voz 1 de 3; vuelve a empezar
;   0xbc9b..0xbcc6  (43 bytes)
DATA_melodia_28:
	defb 040h,0c0h,023h,001h	; bc9b
	defb 07fh	; bc9f
	defb 070h	; bca0
	defb 040h,0e0h,041h,001h	; bca1
	defb 077h	; bca5
	defb 040h,078h,040h,001h	; bca6
	defb 077h	; bcaa
	defb 040h,067h,061h,001h	; bcab
	defb 077h	; bcaf
	defb 040h,0e0h,0a1h,001h	; bcb0
	defb 06bh	; bcb4
	defb 040h,0a6h,041h,001h	; bcb5
	defb 06bh	; bcb9
	defb 040h,0c0h,053h,001h	; bcba
	defb 06bh	; bcbe
	defb 078h	; bcbf
	defb 040h,0c0h,033h,001h	; bcc0
	defb 06bh	; bcc4
	defb 018h	; bcc5

; ----------------------------------------------------------------------
; DATOS melodia_29: Sonido 8, voz 2 de 3; vuelve a empezar
;   0xbcc6..0xbcfc  (54 bytes)
DATA_melodia_29:
	defb 0b8h	; bcc6
	defb 082h,022h,036h,004h,04fh,011h	; bcc7
	defb 080h,000h,0f0h,05ch	; bccd
	defb 0b8h	; bcd1
	defb 082h,021h,026h,004h,04fh,011h	; bcd2
	defb 080h,000h,0f0h,05ch	; bcd8
	defb 080h,000h,014h,001h	; bcdc
	defb 02bh	; bce0
	defb 080h,000h,034h,001h	; bce1
	defb 02bh	; bce5
	defb 080h,000h,055h,001h	; bce6
	defb 02bh	; bcea
	defb 080h,000h,0a5h,001h	; bceb
	defb 02bh	; bcef
	defb 0b8h	; bcf0
	defb 082h,050h,026h,004h,04fh,011h	; bcf1
	defb 080h,000h,0f0h,05ch	; bcf7
	defb 018h	; bcfb

; ----------------------------------------------------------------------
; DATOS melodia_31: Sonido 9, voz 1 de 3; vuelve a empezar
;   0xbcfc..0xbd95  (153 bytes)
DATA_melodia_31:
	defb 0c0h,0ffh,003h,001h	; bcfc
	defb 03fh	; bd00
	defb 0ech	; bd01
	defb 0c2h,07fh,0f0h,015h,0ffh,01ah	; bd02
	defb 03fh	; bd08
	defb 0c0h,000h,023h,001h	; bd09
	defb 027h	; bd0d
	defb 0c0h,040h,053h,001h	; bd0e
	defb 0e7h	; bd12
	defb 0c0h,080h,083h,001h	; bd13
	defb 0e7h	; bd17
	defb 0c0h,0f0h,0a3h,001h	; bd18
	defb 0e7h	; bd1c
	defb 0c0h,0ffh,003h,001h	; bd1d
	defb 03fh	; bd21
	defb 0c0h,000h,023h,001h	; bd22
	defb 0efh	; bd26
	defb 0c0h,000h,023h,001h	; bd27
	defb 0e7h	; bd2b
	defb 0c0h,0ffh,043h,001h	; bd2c
	defb 0e7h	; bd30
	defb 0c0h,0ffh,003h,001h	; bd31
	defb 0f7h	; bd35
	defb 0c0h,0ffh,023h,001h	; bd36
	defb 0e7h	; bd3a
	defb 0c0h,000h,033h,001h	; bd3b
	defb 0e7h	; bd3f
	defb 0c0h,000h,003h,001h	; bd40
	defb 0e7h	; bd44
	defb 0c0h,000h,033h,001h	; bd45
	defb 0e7h	; bd49
	defb 0c0h,000h,053h,001h	; bd4a
	defb 0e7h	; bd4e
	defb 0c0h,0ffh,013h,001h	; bd4f
	defb 03fh	; bd53
	defb 0c2h,000h,023h,008h,027h,011h	; bd54
	defb 0f8h	; bd5a
	defb 0c0h,0ffh,013h,001h	; bd5b
	defb 03fh	; bd5f
	defb 0c2h,000h,023h,008h,027h,011h	; bd60
	defb 0f8h	; bd66
	defb 0c0h,0ffh,013h,001h	; bd67
	defb 03fh	; bd6b
	defb 0c2h,000h,023h,008h,027h,011h	; bd6c
	defb 0f8h	; bd72
	defb 0c0h,0ffh,013h,001h	; bd73
	defb 0efh	; bd77
	defb 0c2h,000h,033h,004h,044h,011h	; bd78
	defb 0ech	; bd7e
	defb 0c2h,000h,033h,004h,044h,011h	; bd7f
	defb 0ech	; bd85
	defb 0c2h,000h,003h,004h,044h,011h	; bd86
	defb 0e4h	; bd8c
	defb 0c2h,000h,003h,004h,044h,011h	; bd8d
	defb 0e4h	; bd93
	defb 018h	; bd94

; ----------------------------------------------------------------------
; DATOS melodia_32: Sonido 9, voz 2 de 3; vuelve a empezar
;   0xbd95..0xbda1  (12 bytes)
DATA_melodia_32:
	defb 080h,0ffh,040h,001h	; bd95
	defb 0afh	; bd99
	defb 080h,07fh,080h,001h	; bd9a
	defb 0afh	; bd9e
	defb 0b0h	; bd9f
	defb 018h	; bda0

; ----------------------------------------------------------------------
; DATOS melodia_34: Sonido 9, voz 3 de 3; vuelve a empezar
;   0xbda1..0xbe03  (98 bytes)
DATA_melodia_34:
	defb 07fh	; bda1
	defb 07fh	; bda2
	defb 07fh	; bda3
	defb 07fh	; bda4
	defb 064h	; bda5
	defb 040h,0f9h,053h,006h	; bda6
	defb 062h	; bdaa
	defb 040h,0f9h,053h,00ch	; bdab
	defb 064h	; bdaf
	defb 040h,0f9h,053h,004h	; bdb0
	defb 064h	; bdb4
	defb 040h,0fch,051h,008h	; bdb5
	defb 078h	; bdb9
	defb 040h,0f9h,033h,004h	; bdba
	defb 064h	; bdbe
	defb 040h,0f9h,063h,004h	; bdbf
	defb 064h	; bdc3
	defb 040h,0f9h,093h,004h	; bdc4
	defb 064h	; bdc8
	defb 040h,0f9h,0b3h,004h	; bdc9
	defb 064h	; bdcd
	defb 078h	; bdce
	defb 040h,0f9h,043h,008h	; bdcf
	defb 040h,03bh,052h,004h	; bdd3
	defb 064h	; bdd7
	defb 042h,03bh,042h,008h,016h,021h	; bdd8
	defb 042h,05ch,042h,010h,016h,021h	; bdde
	defb 042h,0a7h,052h,010h,015h,021h	; bde4
	defb 042h,0fah,052h,010h,015h,021h	; bdea
	defb 042h,027h,053h,010h,01ah,021h	; bdf0
	defb 042h,0fch,051h,011h,013h,021h	; bdf6
	defb 07fh	; bdfc
	defb 07fh	; bdfd
	defb 07fh	; bdfe
	defb 07fh	; bdff
	defb 07fh	; be00
	defb 064h	; be01
	defb 018h	; be02

; ----------------------------------------------------------------------
; DATOS melodia_25: Sonido 10, voz 1 de 3; vuelve a empezar
;   0xbe03..0xbe16  (19 bytes)
DATA_melodia_25:
	defb 080h,0ffh,023h,001h	; be03
	defb 082h,0a7h,032h,005h,092h,011h	; be07
	defb 0aah	; be0d
	defb 082h,0a7h,062h,005h,092h,011h	; be0e
	defb 0abh	; be14
	defb 018h	; be15

; ----------------------------------------------------------------------
; DATOS melodia_26: Sonido 10, voz 2 de 3; vuelve a empezar
;   0xbe16..0xbe83  (109 bytes)
DATA_melodia_26:
	defb 040h,000h,0f0h,030h	; be16
	defb 040h,0ffh,003h,001h	; be1a
	defb 067h	; be1e
	defb 040h,0ffh,003h,001h	; be1f
	defb 067h	; be23
	defb 040h,0fch,041h,008h	; be24
	defb 068h	; be28
	defb 040h,0fch,041h,008h	; be29
	defb 068h	; be2d
	defb 040h,03bh,052h,008h	; be2e
	defb 068h	; be32
	defb 040h,0fch,031h,00ch	; be33
	defb 064h	; be37
	defb 040h,000h,0f0h,0c0h	; be38
	defb 040h,0fch,041h,008h	; be3c
	defb 068h	; be40
	defb 040h,0fch,041h,00ch	; be41
	defb 064h	; be45
	defb 040h,03bh,042h,008h	; be46
	defb 068h	; be4a
	defb 040h,0fch,041h,008h	; be4b
	defb 068h	; be4f
	defb 040h,000h,0f0h,0c0h	; be50
	defb 040h,0fch,041h,006h	; be54
	defb 07ah	; be58
	defb 040h,000h,0f0h,020h	; be59
	defb 040h,093h,041h,006h	; be5d
	defb 06ah	; be61
	defb 040h,093h,041h,006h	; be62
	defb 06ah	; be66
	defb 040h,000h,0f0h,020h	; be67
	defb 040h,07dh,041h,006h	; be6b
	defb 07ah	; be6f
	defb 040h,000h,0f0h,020h	; be70
	defb 040h,053h,041h,006h	; be74
	defb 06ah	; be78
	defb 040h,053h,041h,006h	; be79
	defb 06ah	; be7d
	defb 040h,000h,0f0h,020h	; be7e
	defb 018h	; be82

; ----------------------------------------------------------------------
; DATOS melodia_27: Sonido 10, voz 3 de 3; vuelve a empezar
;   0xbe83..0xbef6  (115 bytes)
DATA_melodia_27:
	defb 0c0h,000h,0f0h,040h	; be83
	defb 0c0h,0a7h,052h,008h	; be87
	defb 068h	; be8b
	defb 0c0h,0a7h,052h,008h	; be8c
	defb 068h	; be90
	defb 0c0h,0fah,052h,008h	; be91
	defb 068h	; be95
	defb 0c0h,0a7h,042h,00ch	; be96
	defb 064h	; be9a
	defb 0c0h,000h,0f0h,0c0h	; be9b
	defb 0c0h,0a7h,052h,008h	; be9f
	defb 068h	; bea3
	defb 0c0h,0a7h,052h,00ch	; bea4
	defb 064h	; bea8
	defb 0c0h,0fah,052h,008h	; bea9
	defb 068h	; bead
	defb 0c0h,0a7h,052h,008h	; beae
	defb 068h	; beb2
	defb 0c0h,000h,0f0h,0c0h	; beb3
	defb 0c0h,0a7h,042h,006h	; beb7
	defb 07ah	; bebb
	defb 0c3h,020h,080h,010h,022h,001h,037h,0f8h	; bebc  . ..".7.
	defb 0c0h,0a7h,042h,006h	; bec4
	defb 06ah	; bec8
	defb 0c0h,0a7h,042h,006h	; bec9
	defb 06ah	; becd
	defb 0c3h,040h,060h,010h,022h,001h,027h,0f8h	; bece  .@`.".'.
	defb 0c0h,05ch,042h,006h	; bed6
	defb 07ah	; beda
	defb 0c3h,080h,080h,010h,022h,002h,037h,0f8h	; bedb  ....".7.
	defb 0c0h,01bh,042h,006h	; bee3
	defb 06ah	; bee7
	defb 0c0h,01bh,042h,006h	; bee8
	defb 06ah	; beec
	defb 0c3h,000h,081h,010h,022h,0fdh,037h,0f8h	; beed  ....".7.
	defb 018h	; bef5

; ----------------------------------------------------------------------
; DATOS melodia_22: Sonido 11, voz 1 de 3; vuelve a empezar
;   0xbef6..0xbf14  (30 bytes)
DATA_melodia_22:
	defb 080h,0ffh,013h,001h	; bef6
	defb 0b7h	; befa
	defb 082h,0fch,011h,006h,035h,011h	; befb
	defb 0b2h	; bf01
	defb 080h,0ffh,013h,001h	; bf02
	defb 0b7h	; bf06
	defb 082h,0fch,031h,002h,027h,011h	; bf07
	defb 0aah	; bf0d
	defb 080h,0ffh,013h,001h	; bf0e
	defb 0abh	; bf12
	defb 018h	; bf13

; ----------------------------------------------------------------------
; DATOS melodia_23: Sonido 11, voz 2 de 3; vuelve a empezar
;   0xbf14..0xbf42  (46 bytes)
DATA_melodia_23:
	defb 042h,0fah,042h,00ch,018h,022h	; bf14
	defb 06ch	; bf1a
	defb 040h,0fah,042h,006h	; bf1b
	defb 072h	; bf1f
	defb 040h,0fah,042h,006h	; bf20
	defb 066h	; bf24
	defb 040h,0fah,042h,006h	; bf25
	defb 066h	; bf29
	defb 078h	; bf2a
	defb 040h,0fah,042h,006h	; bf2b
	defb 066h	; bf2f
	defb 06ch	; bf30
	defb 06ch	; bf31
	defb 040h,0fah,042h,004h	; bf32
	defb 068h	; bf36
	defb 078h	; bf37
	defb 040h,057h,033h,006h	; bf38
	defb 066h	; bf3c
	defb 040h,0fah,032h,00ch	; bf3d
	defb 018h	; bf41

; ----------------------------------------------------------------------
; DATOS melodia_24: Sonido 11, voz 3 de 3; vuelve a empezar
;   0xbf42..0xbf73  (49 bytes)
DATA_melodia_24:
	defb 0c0h,000h,0f0h,0c0h	; bf42
	defb 0c0h,0f7h,042h,060h	; bf46
	defb 0c0h,057h,043h,060h	; bf4a
	defb 0c0h,08ah,043h,060h	; bf4e
	defb 0c0h,0f9h,043h,060h	; bf52
	defb 0ech	; bf56
	defb 0c2h,02fh,060h,00ch,019h,011h	; bf57
	defb 0ech	; bf5d
	defb 0c2h,02fh,060h,00ch,019h,011h	; bf5e
	defb 0ech	; bf64
	defb 0c2h,02fh,060h,00ch,019h,011h	; bf65
	defb 0ech	; bf6b
	defb 0c2h,035h,060h,00ch,019h,011h	; bf6c
	defb 018h	; bf72

; ----------------------------------------------------------------------
; DATOS melodia_40: Sonido 18, voz 1 de 3; vuelve a empezar
;   0xbf73..0xbf7c  (9 bytes)
DATA_melodia_40:
	defb 0c3h,000h,0d0h,010h,011h,010h,0ffh,022h	; bf73  ......."
	defb 018h	; bf7b

; ----------------------------------------------------------------------
; DATOS melodia_37: Sonido 18, voz 2 de 3; vuelve a empezar
;   0xbf7c..0xbf85  (9 bytes)
DATA_melodia_37:
	defb 083h,010h,0d0h,010h,011h,020h,0ffh,022h	; bf7c  ..... ."
	defb 018h	; bf84

; ----------------------------------------------------------------------
; DATOS melodia_38: Sonido 18, voz 3 de 3
;   0xbf85..0xbf8e  (9 bytes)
DATA_melodia_38:
	defb 043h,000h,041h,040h,033h,001h,01ch,0ffh	; bf85  C.A@3...
	defb 010h	; bf8d

; ----------------------------------------------------------------------
; DATOS melodia_39: Sonido 19, voz 1 de 3; vuelve a empezar
;   0xbf8e..0xbf97  (9 bytes)
DATA_melodia_39:
	defb 0c3h,000h,0d1h,00eh,011h,0f0h,0ffh,022h	; bf8e  ......."
	defb 018h	; bf96

; ----------------------------------------------------------------------
; DATOS melodia_41: Sonido 19, voz 2 de 3; vuelve a empezar
;   0xbf97..0xbfa0  (9 bytes)
DATA_melodia_41:
	defb 083h,010h,0d2h,00eh,011h,0e0h,0ffh,022h	; bf97  ......."
	defb 018h	; bf9f

; ----------------------------------------------------------------------
; DATOS melodia_42: Sonido 19, voz 3 de 3
;   0xbfa0..0xbfa9  (9 bytes)
DATA_melodia_42:
	defb 043h,000h,0f2h,040h,033h,0feh,0fch,0cch	; bfa0  C..@3...
	defb 010h	; bfa8

; ----------------------------------------------------------------------
; DATOS melodia_7: Sonido 6, voz 1 de 1
;   0xbfa9..0xbfb7  (14 bytes)
DATA_melodia_7:
	defb 0c1h,028h,030h,002h,011h,028h	; bfa9
	defb 0e2h	; bfaf
	defb 0c1h,032h,090h,002h,011h,032h	; bfb0
	defb 010h	; bfb6

; ----------------------------------------------------------------------
; DATOS melodia_17: Sonido 16, voz 1 de 2
;   0xbfb7..0xbfc4  (13 bytes)
DATA_melodia_17:
	defb 081h,0c9h,060h,010h,011h,0f5h	; bfb7
	defb 082h,032h,040h,00ch,080h,011h	; bfbd
	defb 010h	; bfc3

; ----------------------------------------------------------------------
; DATOS melodia_35: Sonido 16, voz 2 de 2
;   0xbfc4..0xbfd1  (13 bytes)
DATA_melodia_35:
	defb 0c1h,0feh,060h,010h,011h,0f5h	; bfc4
	defb 0c2h,03fh,040h,00ch,080h,011h	; bfca
	defb 010h	; bfd0

; ----------------------------------------------------------------------
; DATOS melodia_15: Sonido 15, voz 2 de 3
;   0xbfd1..0xbfe6  (21 bytes)
DATA_melodia_15:
	defb 082h,05fh,000h,00ah,01fh,011h	; bfd1
	defb 0aah	; bfd7
	defb 082h,05fh,000h,00ah,01fh,011h	; bfd8
	defb 0aah	; bfde
	defb 082h,05fh,000h,00ah,01fh,011h	; bfdf
	defb 010h	; bfe5

; ----------------------------------------------------------------------
; DATOS melodia_16: Sonido 15, voz 3 de 3
;   0xbfe6..0xbfff  (25 bytes)
DATA_melodia_16:
	defb 0c2h,04bh,000h,00ah,01fh,011h	; bfe6
	defb 0eah	; bfec
	defb 0c2h,04bh,000h,00ah,01fh,011h	; bfed
	defb 0eah	; bff3
	defb 0c2h,04bh,000h,00ah,01fh,011h	; bff4
	defb 040h,000h,0f0h,0ffh	; bffa
	defb 010h	; bffe

; ----------------------------------------------------------------------
; DATOS ultimo_byte: Un cero, detras de la ultima melodia
;   0xbfff..0xc000  (1 bytes)
DATA_ultimo_byte:
	defb 000h	; bfff
