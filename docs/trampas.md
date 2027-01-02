# Las trampas, elemento por elemento

Hablado con el dueño el 28 de diciembre. **Montadas en la v0.162** (`world/traps.gd`, `trap_fx.gd`, `data/trap_data.gd`). Aquí está lo que hace cada una y por qué; los nombres, en `nombres-hechizos.md`; las de luz y oscuridad, en `luz-oscuridad.md` (v0.213). **Ninguna sale igual que otra** (idea del dueño, v0.163): grietas, raíces, copo, charco y jaula se inventan en cada trampa. La hoja grande del acero sale en el centro justo, no sobre el enemigo más cercano (dueño).

Decidido por el dueño: que ninguna sea «una explosión de un color», y que la de planta del mago no sea una boca (el cepo es solo del Acechador del pantano, y cuenta como trampa de planta).

| Elemento | Esperando | Al saltar | Estado |
|---|---|---|---|
| Fuego | Grieta con brasas dentro | Llamarada, y caen brasas alrededor que queman también a los que estaban cerca | aprobada |
| Agua | Charco quieto, con alguna onda | Como una gota en un vaso (dueño): el centro se hunde, el agua vuelve arrastrando a los enemigos, choca y sale una columna hacia arriba, que es la que hace daño. Medio segundo en total | aprobada |
| Tierra | Suelo abombado y agrietado | Sale piedra del suelo de golpe y los lanza por los aires (dueño). Caen casi donde estaban y quedan aturdidos un momento | del dueño; dónde caen, propuesta |
| Viento | Hojas y polvo en remolino | Un tornado pequeño (dueño): los levanta, les da una vuelta y suelta a cada uno en una dirección, lejos | del dueño |
| Relámpago | Aire con electricidad estática, chispas sueltas | Una cárcel de chispas (dueño): electrochoque a todos los que estén dentro, y los retiene un tiempo a base de sacudidas | del dueño; un segundo, propuesta |
| Acero | Círculo de alquimia | Cuchillas: golpe muy fuerte al del centro, flojo al resto | aprobada |
| Planta | Semilla medio enterrada | Revienta en raíces que sujetan a todos | aprobada |
| Escarcha | Suelo con escarcha fina | Una pista de hielo, plana y sin puntas: resbalan sin poder frenar ni girar, unos tres segundos, y el hielo les sube por las piernas y les hace daño (dueño) | del dueño |
| Arena | Embudo de arena | Los traga despacio hacia el centro y los retiene un poco | aprobada |
| Vapor | Rendija que humea | Escape de vapor y una nube que debilita a quien esté dentro | aprobada |

**Todas hacen daño** (dueño, 28 de diciembre), cada una a su manera y unas más que otras, y cuando algo pega dos veces se dice cuánto cada una. Sobre el daño de hoy (100), sin contar el estado de cada elemento (quemar, escaldar...):

| | Primer daño | Segundo daño | Total |
|---|---|---|---|
| Acero | 140 al del centro, 60 a los demás | | 140 o 60 |
| Fuego | 110 la llamarada | 30 las brasas, solo a los que estaban fuera | 110 o 30 |
| Agua | 110 el choque de la columna | | 110 |
| Tierra | 85 el golpe al salir | 15 al caer | 100 |
| Vapor | 80 el escape | 20 la nube: 4 veces 5, si se quedan dentro | 80 a 100 |
| Viento | 70 al soltarlos | Un choque fuerte (7 % de su vida) si dan contra algo (v0.175) | 70 y el choque |
| Relámpago | 30 por sacudida, 3 sacudidas en un segundo | | 90 |
| Planta | 20 por apretón, 4 apretones | | 80 |
| Arena | 13 por vuelta, 5 vueltas mientras los traga | | 65 |
| Escarcha | 25 al helarse el suelo | 10 por segundo mientras pisan el hielo, hasta 3 | 25 a 55 |

Agua subida a petición del dueño («toda la presión del agua golpeándote desde todas las direcciones»): pega como el fuego, pero no quema. Planta en golpes, idea suya. Los golpes repetidos cuentan como uno para lo que se activa «por golpe».

**Que las que retienen no hagan lo mismo:**
- Planta: la que más dura; no pueden andar, pero sí atacar.
- Relámpago: la más corta; ni andan ni atacan.
- Arena: los junta en el centro y los frena; pueden salir, despacio.
- Tierra: solo el momento de levantarse del suelo.

A élites y jefes les afecta menos, como todo control (`CONTROL`). El daño total no sube: si una pega varias veces, se reparte.

**Medidas y momentos** (del código): radio 70 (1,46 casillas), más con mejoras; se arma en 0,9 s; con «Lie in wait» espera 8 s y con «Minefield» 60 s, hasta cinco a la vez, y salta a los 0,15 s de que entren. Las de los jefes llevan el dibujo de su elemento, y tiene que verse de quién es cada una.

## Primero se arma y luego salta (dueño, 28 de diciembre)

Nunca todo en un mismo movimiento. Tiempos aprobados por el dueño, y así están en el juego (el cepo del Acechador sigue en 1,1 s):

1. **Se arma** (0,65 s): las grietas se abren.
2. **Se asienta** (una décima): un golpe seco, el borde se enciende un instante. Es la señal de que está lista.
3. **Quieta** (0,4 s): no se mueve nada. Con «Al acecho», así se queda hasta que alguien pisa.
4. **Salta.**

En total 1,15 s; hoy tu trampa tarda 0,9 y la de los enemigos 1,1.

## El cepo del Acechador (dueño, 28 de diciembre)

- **Su boca avisa:** la planta abre la suya al poner el cepo y la cierra un poco antes de que se cierre el de tus pies. Verla cerrar te da el tiempo justo de salir con el impulso si tienes reflejos; andando, no.
- Propuesta: el cepo se cierra a los 1,1 s, como hoy; su boca, a los 0,75. Quedan 0,35 s, y se ajusta jugando.
- Para que se vea en las dos: los dientes de las dos bocas empiezan a la vez y los suyos llegan antes.
- Decidido (dueño): la planta se queda quieta mientras ataca. **En el juego desde la v0.161** (`world/marsh_art.gd`).

## Dibujo o efecto (dueño, 28 de diciembre)

Su duda: mezclar dibujos con efectos puede quedar raro, y un tornado no se dibuja bien. «Si no, van a aparecer PNGs volando.» **Decidido (dueño, 28 de diciembre, tras ver la prueba):**

- **Los dibujos del Cartógrafo, para la barra, el libro y cuando nace el hechizo.**
- **Todo lo que pasa en el mundo, con efectos de Godot:** orbes en vuelo, explosiones y trampas, de principio a fin con la misma técnica, para que no cambie de estilo a la mitad.
- **Efectos de tonos planos y borde nítido, con los colores del icono,** no fuego realista ni brillos difusos: así pegan con las criaturas y los mapas.
- Lo sólido (piedra, cuchilla, semilla, diente) puede tener una pieza dibujada dentro del efecto, porque es un objeto.

La prueba: `node tools/godot/test.mjs magic_look` (`godot/tests/proto_fire.gdshader`): el orbe de fuego de hoy, el mismo con efectos y un tornado. El juego no ha cambiado.
