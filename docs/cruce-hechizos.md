# Cuando dos hechizos se cruzan en el aire

Idea del dueño (27 de diciembre). **Repasada entera con él el 2 de enero de 2027.** En el juego están los cuatro primeros choques entre orbes (abajo, «En el juego»); lo demás, sin construir.

## En el juego

**Tierra y fuego, acero y tierra, arena y rayo, viento y fuego** (2 de enero). Las reglas están en `world/clashes.gd`, los números en `data/clash_data.gd` y el dibujo en `world/clash_fx.gd`, con las piezas del Cartógrafo (`node tools/carto/clashes.cjs <su carpeta entrega>`). Para añadir otro: su nombre en `ClashData.PAIRS`, lo que hace en `Clashes._clash` y cómo se ve en `ClashFX`. En F1, un blanco que te tira orbes del elemento que elijas. Pruebas: `clashes <parte>`, y `clashes solo-<el tuyo>-<el suyo>` lo filma.

- **Lo que tira una criatura con dibujo propio** (el puño del duende de piedra, la luz del fuego fatuo, el escupitajo de la salamandra) cuenta como orbe de su elemento, y desde que choca se ve como el orbe normal.
- **El fuego de un enemigo que tu viento desvía** puede darle a otro de los suyos; el tuyo, desviado, hace lo de siempre. Si no da a nadie, estalla a tres casillas de donde se suelta.

## La idea (dueño)

Que tus hechizos y los de los enemigos se toquen: tirar una bola de agua a una de fuego y apagarla, o redirigir una de fuego con el viento.

## Decidido por el dueño (2 de enero de 2027)

- **Si dos hechizos no tienen nada que ver, se cruzan sin tocarse.** Solo reacciona lo que tiene lógica, y sin abusar: si todo chocara con todo, disparar sin parar sería mejor que un escudo.
- **Cuentan el elemento y la forma.** Se mira pareja a pareja de formas, con calma: primero bola contra bola, luego bola contra lanza, y así. Muchas compartirán lo que pasa (fuego y agua, vapor), pero un fuego muy dirigido, como un chorro o un haz, puede atravesar una bola de agua.
- **La lanza atraviesa (idea suya, por mirar):** parte por la mitad casi cualquier bola, aunque los elementos no tengan que ver, porque tarda más en volver que una bola.

## Falta: los otros cinco elementos (corrección del dueño, 2 de enero)

**Habrá enemigos que lancen orbes de los doce elementos, y de todas las formas;** aún no están hechos. Nunca se elige ni se descarta una pareja por lo que lanzan hoy. Todas las fichas de abajo se hicieron mirando solo fuego, agua, tierra, viento y hielo (menos el aura de viento), así que un orbe enemigo de rayo, acero, planta, arena o vapor no reacciona con casi nada.

**Decidido (el dueño, el mismo día):** no se toca lo aprobado y cada hechizo lleva una tercera reacción con uno de esos cinco, solo donde tenga sentido. Se va forma por forma, empezando por los orbes. De qué saldrían: fuego y planta (lo aviva), agua y rayo (corriente), tierra y planta (las raíces revientan la roca), viento y arena (tormenta de arena), rayo y acero (conduce), acero y rayo (se carga), planta y vapor (invernadero), hielo y vapor (se vuelve nieve), arena y rayo (la vuelve cristal, como en la playa), vapor y rayo (nube de tormenta).

## Bola contra bola

![Bola contra bola](cruce-orbes.jpg)

Se dibuja con `python tools/planos/cruce_orbes.py`. Cómo se ve cada encuentro, para el Cartógrafo: `cruce-orbes-pedido.md` (aprobado). **Repasada pareja a pareja por el dueño el 2 de enero, con sus cambios ya metidos.** La tabla ya tiene los doce elementos a los dos lados, y cada encuentro vale igual se mire por donde se mire.

**Los cinco encuentros nuevos (aprobados por el dueño el 2 de enero de 2027):**

| Encuentro | Quién gana | Qué pasa |
|---|---|---|
| Acero y rayo | Acero | El rayo se mete en la hoja; al dar a uno, salta a otros dos que estén a tres casillas (30) |
| Arena y rayo | Se acaban los dos | La funde en una vara de cristal que queda clavada seis segundos; quien choque con ella se corta (30) |
| Vapor y rayo | Se acaban los dos | Una nubecita negra; al segundo cae un rayo (40) al más cercano, tú incluido. Con tu propia nube no te da (abajo): aquí la mitad es del enemigo |
| Planta y vapor | Planta | Calor y humedad; la semilla llega abierta y sujeta también a los que estén a casilla y media |
| Arena y agua | Se acaban los dos | Un charco de barro, cuatro segundos; quien lo pise, tú también, anda a la mitad |

**Cambios del dueño:**

- **Fuego y hielo:** el hielo deja un charco que se queda un poco y sirve para el rayo.
- **Planta y fuego:** la semilla aviva el fuego. La cifra (15 % más, y estalla más ancho) es de Claude.
- **Acero y fuego:** no quema; corta mejor: **al rojo atraviesa a todos** los que pille en línea, hasta una pared o el final de su vuelo (idea de Claude, aprobada). Lo que ya atraviesa de por sí, como la lanza, corta un 25 % más.
- **Acero y tierra:** las dos mitades se quedan y sirven para estampar a enemigos. Son las mismas piedras que deja la cadena de tierra con uno solo: seis segundos, paran pasos y no hechizos.
- **Planta y tierra:** la roca revienta desde dentro y hace daño a quien esté cerca, enemigos y tú. De Claude: 60, a casilla y cuarto.
- **Luz y oscuridad se anulan** entre bolas. Con otras formas: misma forma, empate; si no, gana la mayor, sea cual sea de las dos. Con los demás elementos no hacen nada, de momento.

**Cuántas tiene cada uno** (dueño, 2 de enero): entre orbes no van de tres en tres como en las otras formas, porque cada encuentro cuenta para los dos. El vapor se queda con sus cuatro (fuego, hielo, rayo y planta).

**Quién gana solo depende del elemento entre orbes,** y da igual quién lo tire: si tú tiras rayo y él acero, gana su hoja y te llega cargada (al darte, salta a los que luchen contigo). Con las demás formas gana la forma, y el elemento dice qué ganas tú. Dos hechizos grandes entre sí (lanza contra lanza) no se han hablado.

**Cada elemento, dos reacciones por lo menos** (dueño, 2 de enero, hablando de las lanzas: que a uno le afecten dos y a otro una sola queda raro; luz y oscuridad, aparte). Viento, rayo y arena tenían una sola bola con la que reaccionar. **De Claude, aprobadas ese día:**

- **Viento y agua:** se hace lluvia; se acaban las dos y queda un charco.
- **Rayo y hielo:** el cristal parte el rayo en dos centellas, cada una a un 60 %. El haz de rayo ya rebota en el hielo (`haces.md`).
- **Arena y viento:** la nube de polvo se abre donde se encuentran; se acaban las dos.

**Del vapor, aprobado por el dueño el 2 de enero** (con el rayo y con la planta, en la tabla de arriba): apaga el fuego y sale hirviendo, con la nube el doble de larga y un 25 % más fuerte, como en el muro de fuego; con el hielo se acaban los dos y queda un charco.

**Reglas (de Claude):**

- **Hay que acertar de verdad:** las bolas se tocan con su tamaño real, sin ayuda. Cada una reacciona una vez.
- **Vale igual en los dos sentidos:** la roca del enemigo que cruza tu fuego te llega al rojo y te quema.
- **Nunca vuelve hacia quien la tiró:** devolver es del escudo.
- **El acero gasta en la bola su atravesar,** así que luego ya no atraviesa al primer enemigo. Al rojo, no.

**Acertarle a una bola no enseña maestría** (dueño, 2 de enero).

## Tu lanza contra su bola (aprobada por el dueño el 2 de enero de 2027)

![Lanza contra bola](cruce-lanzas.jpg)

Se dibuja con `python tools/planos/cruce_lanzas.py`. **La idea es del dueño:** la lanza atraviesa, así que gana a cualquier bola, tengan o no que ver los elementos. **Cada una reacciona con dos elementos, ni más ni menos** (dueño), salvo luz y oscuridad.

| Tu lanza | Cómo la rompe | Si la bola es de... |
|---|---|---|
| Fuego | El dragón se la come | Viento: lo aviva y crece, como con un enemigo (10 más; con el fuego también crecía, y se quitó para que sean dos). Agua: mengua lo mismo, y deja una nubecita de vapor |
| Agua | El chorro la arrastra y la deshace en la punta | Fuego: una nubecita de vapor. Hielo: se hiela la punta, y los amontonados quedan helados medio segundo |
| Tierra | Un colmillo sube y la ensarta | Fuego: los colmillos siguientes salen al rojo y queman. Hielo: se rajan y revientan en esquirlas, 30 a los de al lado, como la piedra partida de `muros.md` |
| Viento | La engancha y la estampa en el suelo | Fuego: se tiñe de llamas, un viento de fuego (dueño); a los que trae los deja ardiendo. Hielo: se vuelve ventisca; los que trae llegan lentos dos segundos |
| Rayo | La carga. Si queda un enemigo sin pareja, se atraen los dos y chocan (45) | Agua: cae un charco con corriente, dos segundos, 40 por segundo. Hielo: el cristal parte el rayo en dos líneas, abiertas unos 20°, que cargan las dos |
| Acero | La parte en dos sin frenarse | Fuego: la espada, al rojo: un 25 % más de daño, no más gente (la lanza ya atraviesa hasta a cinco). Tierra: las mitades se quedan para estampar |
| Planta | Las zarzas la aprietan hasta romperla | Agua: las zarzas duran tres segundos más. Fuego: arden, y queman en vez de envenenar, la mitad de tiempo |
| Hielo | Se le queda helada en la punta | Agua: la punta crece, un 25 % más. Fuego: se derrite a medias: hiela la mitad de tiempo, y deja un charco |
| Arena | El gusano se la traga, sin gastar bocado | Fuego: los escupe entre cristales, un 25 % más. Agua: los escupe embarrados, tres segundos sin andar y no dos |
| Vapor | Se pierde en la nube | Fuego: el muro hierve, un 25 % más y el doble de tiempo. Hielo: deja un charco debajo |
| Luz | La parte de un destello | Oscuridad: también; la lanza es mayor |
| Oscuridad | Le clava la sombra al suelo: se queda quieta y se apaga | Luz: también |

- **La bola no cuenta** entre los cinco enemigos que atraviesa la lanza.
- **Lo que gana o pierde, una vez por lanza,** aunque corte varias bolas.
- **La corta la lanza al pasar,** no lo que deja después: las zarzas y el muro de vapor ya puestos no paran bolas.
- **La lanza enemiga, igual:** avisa en el suelo y cae de golpe; si tu bola está en la línea en ese momento, la parte. Sin ganar nada.
- **El escudo sigue valiendo más:** la lanza tarda 1,6 segundos en volver, cuesta 16 de maná y solo limpia su línea.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras de las lanzas](terceras-lanzas.jpg)

Las terceras de todas las formas se dibujan con `python tools/planos/terceras.py [lanzas | novas]`.

| Tu lanza | Con | Qué pasa |
|---|---|---|
| Fuego | Planta | Se lo come y arde mejor; el suelo sigue ardiendo cuatro segundos en vez de dos |
| Agua | Rayo | El chorro lleva corriente; al amontonarlos se sacuden todos (30) |
| Tierra | Planta | Salen raíces entre los colmillos; los sujetan un segundo después del golpe |
| Viento | Arena | Vendaval de arena; los que trae llegan sin ver, y fallan dos segundos |
| Rayo | Acero | La hoja se clava imantada en mitad de la línea; se estrellan todos contra ella en vez de dos en dos (45), y ninguno queda sin pareja |
| Acero | Rayo | La hoja que queda clavada hace de pararrayos; un chispazo por segundo al más cercano, a tres casillas, cuatro en total (20) |
| Planta | Vapor | Calor y humedad; las zarzas salen el doble de anchas |
| Hielo | Vapor | Lo hace nieve; por donde pasa andan a la mitad, tres segundos |
| Arena | Acero | Al gusano le salen dientes de acero; cada bocado, un 25 % más |
| Vapor | Rayo | El muro se enciende como un neón; deslumbra a los de dentro, ciegos segundo y medio, y sigue escaldando *(aprobada por el dueño en el repaso, 2 de enero)* |

## Tu nova contra sus bolas (aprobada por el dueño el 2 de enero de 2027)

![Nova contra bola](cruce-novas.jpg)

Se dibuja con `python tools/planos/cruce_novas.py`. **La nova no rompe cualquier bola, al revés que la lanza:** te cubre por todos los lados a la vez, y si lo parara todo sobraría el escudo. Reacciona con dos elementos y lo demás pasa. A cambio, coge todas las bolas que haya dentro y el efecto se nota en todo el anillo.

| Tu nova | Primera | Segunda |
|---|---|---|
| Fuego | Agua: hierve; una nubecita de vapor por bola | Hielo: se derrite; queda un charco en anillo en el borde, uno aunque haya varias bolas |
| Agua | Fuego: se apaga, y su vapor da vueltas con ellos y los escalda | Hielo: gira con ellos como un témpano, 15 cada vez que da a uno |
| Tierra | Fuego: lo apaga de un pisotón; la huella queda al rojo y quema dos segundos | Hielo: lo hace añicos; 30 a los que estén a casilla y media |
| Viento | Fuego: viento de fuego; los que aparta, arden | Agua: cae hecha lluvia y deja charcos |
| Rayo | Agua: la revienta, y cuenta como un enemigo más (10 más a todos, con su tope de 120) | Hielo: el cristal lo reparte; salta a dos que estén fuera del anillo, hasta la mitad más lejos |
| Acero | Fuego: las cuchillas que lo cortan salen al rojo y atraviesan a todos | Tierra: la parten; las mitades sirven para estampar |
| Planta | Fuego: prende las lianas; duran la mitad, pero arden todos los atados | Tierra: atan la roca con ellos, de lastre; andan a la mitad |
| Hielo | Agua: se hiela en el aire; un bloque más, que revienta con los otros (45) | Viento: ventisca; llega un tercio más lejos |
| Arena | Fuego: ese lado del muro se hace cristal; tocarlo corta el doble (30) | Viento: levanta polvo dentro; no ven y fallan, como con el orbe |
| Vapor | Fuego: lo apaga y hierve; escalda un 25 % más | Hielo: lo derrite; un charco en anillo a la distancia a la que lo coge, y con varias bolas, hasta tres, uno dentro de otro |
| Luz | Oscuridad: la borra; la nova es mayor | |
| Oscuridad | Luz: la apaga; la nova es mayor | |

- **Charcos en anillo** (idea del dueño, para que no sean los de siempre): los de fuego y vapor rodean al mago. Duran lo que los demás, cuatro segundos, y un rayo que toque el anillo lo recorre entero. Los de viento siguen sueltos, porque caen como lluvia. Cuáles sí y cuáles no, y el reparto, de Claude.
- **La de viento, además, aparta todas las bolas,** como ya hace en el juego. Es su papel.
- **La de arena** sigue dejando pasar lo demás en los dos sentidos, como estaba aprobado (`novas.md`).
- **Cuándo la coge:** al pasar el borde del anillo. Las que duran (agua, arena y vapor), mientras duren.
- **Lo que mejora a la nova entera** (más daño, más lejos), una vez por nova. Lo que deja cada bola (charcos, nubecitas, bloques), por bola, hasta tres.
- **La nova enemiga contra tu bola:** avisa y cae de golpe; si tu bola está dentro en ese momento y los elementos reaccionan en la tabla de bola contra bola, gana la nova, porque es mayor. Sin ganar nada.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras de las novas](terceras-novas.jpg)

| Tu nova | Con | Qué pasa |
|---|---|---|
| Fuego | Planta | Arde como yesca; el anillo llega media casilla más lejos |
| Agua | Rayo | Remolino con corriente; cada vuelta, un chispazo a todos (20, dos veces) |
| Tierra | Acero | Lo aplasta en abrojos, cuatro segundos; quien los pise se pincha (15, una vez por segundo) |
| Viento | Planta | Esparce semillas; donde caen los que aparta brota una zarza que los sujeta un segundo |
| Rayo | Acero | La hoja, imantada, les arranca el arma; segundo y medio sin atacar. Solo a quien lleve hierro encima; a los jefes, no |
| Acero | Rayo | Saltan chispas entre púa y púa; dan también a quien quede en medio (30) |
| Planta | Vapor | Las lianas dan flor; una dosis de veneno por segundo mientras sigan atados, cuatro como mucho |
| Hielo | Vapor | Lo hace nieve; los que queden fuera de los bloques, a la mitad dos segundos |
| Arena | Vapor | La humedad lo endurece; el muro dura cinco segundos en vez de tres |
| Vapor | Rayo | Se vuelve tormenta; tres rayos (40) a los que estén dentro, y deja de escaldar |

## Tu canalización contra sus bolas (aprobada por el dueño el 2 de enero de 2027)

![Canalización contra bola](cruce-canales.jpg)

Se dibuja con `python tools/planos/cruce_canales.py`. **Como la nova: dos elementos, y lo demás pasa de largo.** Se mantiene segundos seguidos hacia delante, así que si lo parara todo sería un escudo que además pega.

| Tu canalización | Primera | Segunda |
|---|---|---|
| Fuego | Agua: abierta, la apaga un momento y vuelve a empezar ancha; ya cerrada, la perfora (idea del dueño). Las dos veces queda una nubecita de vapor | Viento: lo aviva; dos casillas más de llama, dos segundos |
| Agua | Fuego: lo apaga, y el chorro empuja la nubecita de vapor hasta ellos | Hielo: granizo en el chorro dos segundos; además de empujar, frena |
| Tierra | Fuego: cae al surco y las piedras salen al rojo; el que eliges arde | Agua: el surco se hace barro tres segundos; quien lo pisa se queda pegado un segundo, en vez de medio aturdido |
| Viento | Fuego: viento de fuego; los enganchados arden | Tierra: engancha la roca, que al soltar **sale siempre la última** (dueño): primero dan ellos contra el muro y luego se les estampa la roca encima, 45 a cada uno. Si sueltas quieto, igual. Mientras gira en la punta no golpea |
| Rayo | Agua: un charco con corriente (40 por segundo) que dura mientras mantengas el rayo cerca, cuatro segundos como mucho | Hielo: el cristal queda en el aire dos segundos, y de él salen tres rayos a los de cerca (25 por segundo cada uno) |
| Acero | Fuego: al rojo; resquebraja el doble de deprisa dos segundos, con el mismo tope del 30 % | Tierra: la perfora y engorda de golpe lo de un segundo |
| Planta | Agua: se la beben; crecen el doble de deprisa tres segundos | Fuego: corre por las raíces y revienta a los enredados sin esperar a que sueltes: el daño de soltar, y arden, pero sin enraizar |
| Hielo | Agua: se hiela en el aliento; congela en un segundo y no en dos | Viento: ventisca; el aliento se abre en abanico dos segundos y coge a todos |
| Arena | Fuego: ese trozo del dibujo se hace cristal; corta a quien lo cruza (30) | Agua: mojada, se agarra; el dibujo se cierra solo si falta menos de casilla y media |
| Vapor | Fuego: calienta la caldera; otro cañonazo listo | Hielo: deja un reguero de charcos por donde pasas |
| Luz | Oscuridad: la borra; el chorro es mayor | |
| Oscuridad | Luz: la mano la estruja y la apaga | |

- **La bola tiene que tocar el chorro.** Las de tierra y arena, que van por el suelo, reaccionan con la que pase por encima del surco o del dibujo.
- **Lo que mejora no se suma:** otra bola igual solo lo renueva.
- **La roca del viento no vuelve sola a quien la tiró:** sale hacia donde muevas la punta al soltar, como los enganchados.
- **Un chorro enemigo contra tu bola:** si los elementos reaccionan, gana el chorro. Sin ganar nada.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras](terceras-canales.jpg)

| Tu canalización | Con | Qué pasa |
|---|---|---|
| Fuego | Acero | Gotas de metal fundido; se les pegan y siguen quemando cuatro segundos después (15 por segundo) |
| Agua | Arena | Agua con arena a presión, tres segundos: corta un 25 % más y atraviesa a todos, pero no los empuja |
| Tierra | Acero | Sale a cuchillas por el surco, tres segundos; quien lo cruce se corta (30) además de tropezar |
| Viento | Acero | La hoja gira en el remolino tres segundos y corta a los enganchados (25 por segundo) |
| Rayo | Vapor | Nube de tormenta sobre el que clavas; dos rayos (40), que caen aunque hayas soltado |
| Acero | Rayo | Taladro eléctrico; gira y crece el doble de deprisa dos segundos |
| Planta | Vapor | Invernadero; las raíces llegan a seis, no a cuatro |
| Hielo | Acero | Hielo armado, con hierro dentro, como el hormigón; congelados el doble de tiempo. A los jefes, nada |
| Arena | Rayo | El rayo recorre tu dibujo de punta a punta; sacude a quien lo esté pisando (30) y le corta lo que hacía |
| Vapor | Rayo | Aterrizas como un rayo; al soltar, una descarga (40) a casilla y media que los aparta dos pasos *(aprobada por el dueño en el repaso, 2 de enero)* |

## Tu cadena contra sus bolas (aprobada por el dueño el 2 de enero de 2027)

![Cadena contra bola](cruce-cadenas.jpg)

Se dibuja con `python tools/planos/cruce_cadenas.py`. **La cadena va a buscar la bola:** es la forma que salta, así que salta también a una bola como si fuera un enemigo más. Solo a las de sus dos elementos; las demás ni las mira.

| Tu cadena | Primera | Segunda |
|---|---|---|
| Fuego | Viento: aviva la mecha; el estallido llega una casilla más lejos | Tierra: la mecha se mete en la roca, que estalla en cascotes (60 a casilla y media), y sigue |
| Agua | Fuego: lo apaga, y el montón acaba dentro de la nube de vapor | Hielo: el montón se hiela entero, un segundo |
| Tierra | Fuego: los trozos que quedan salen al rojo y queman | Hielo (el dueño, en vez de tierra): se le pega a la roca; cada trozo, al dar, frena a la mitad dos segundos |
| Viento | Fuego: viento de fuego; prende a los que pase hasta que acabe | Hielo: le sale un filo de hielo; cada pase corta un 25 % más (aprobado por el dueño el 2 de enero) |
| Rayo | Agua: conduce; desde ella cada salto llega el doble de lejos | Hielo: el cristal la parte en dos ramas, que se reparten los saltos que queden |
| Acero | Fuego: al rojo; el tirón hace un 25 % más | Tierra: se clava en la roca y la hace maza; al tirar, la roca viene hacia ti y barre a los que pille (45 y un choque) |
| Planta | Agua: la riega; se agarra a dos a la vez | Tierra: arraiga en la roca; cae al suelo, y una segunda hiedra se agarra al primero que pase en seis segundos |
| Hielo | Agua: crece; se congelan los dos últimos | Viento: la ventisca la lleva; un salto más, y el doble de largo |
| Arena | Fuego: el espejismo se hace de cristal (dueño); aguanta dos golpes, y al romperse corta a quien lo rompe (30) | Viento: lo esparce; alcanza a dos más |
| Vapor | Fuego: hierven; revientan media casilla más lejos y un 25 % más fuerte | Viento: flotan como globos mientras están hinchados; cada empujón los lleva el doble |
| Luz | Oscuridad: la borra, y queda ahí una estrella más para cerrar la figura | |
| Oscuridad | Luz: la ata y la apaga | |

- **Ningún elemento reacciona consigo mismo** para sacar una mejora (dueño): tierra con tierra o viento con viento no dice nada. Vale para todas las formas.
- **Una bola por cadena,** la primera que tenga a menos de tres casillas de donde pasa. Como va sola y vuelve en poco más de un segundo, sin ese tope defendería mejor que el escudo.
- **No gasta salto,** y desde la bola sigue hacia el siguiente enemigo.
- **Sin enemigos cerca** también sale a por la bola, y se acaba ahí.
- **A los jefes,** lo que los congela o empuja no les hace nada, como siempre.
- **Una cadena enemiga contra tu bola:** si los elementos reaccionan, gana la cadena. Sin ganar nada.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras](terceras-cadenas.jpg)

| Tu cadena | Con | Qué pasa |
|---|---|---|
| Fuego | Planta | La mecha echa dos ramas y estalla en dos sitios, cada uno a un 70 %. Con un solo enemigo, las dos en él, con el daño de siempre |
| Agua | Arena | El montón acaba en un barrizal; pegados un segundo |
| Tierra | Planta | Las raíces la parten mejor; se rompe de tres en tres (1, 3, 9), con los trozos del mismo daño que hoy. Con uno solo, tres piedras detrás de él en vez de dos |
| Viento | Rayo | Vuela cargada hasta que acabe; cada pase salta también al de al lado (20) |
| Rayo | Acero | La hoja se clava en el primero y hace de pararrayos; puede recibir hasta cinco golpes de la cadena, no tres |
| Acero | Rayo | La corriente corre por la cadena mientras siga clavada (15 por segundo a cada uno) |
| Planta | Vapor | Invernadero; salta al que esté a dos casillas, sin que tengan que tocarse |
| Hielo | Vapor | Niebla helada alrededor del último, tres segundos; los de cerca, a la mitad |
| Arena | Planta | Un oasis; los tres de la cadena van hacia él dos segundos y se olvidan de ti. A los fuertes, uno; a los jefes, nada |
| Vapor | Rayo | Hinchados y cargados; al reventar, cada uno suelta un rayo (40) al más cercano |

## Tu ola contra sus bolas (aprobada por el dueño el 2 de enero de 2027)

![Ola contra bola](cruce-olas.jpg)

Se dibuja con `python tools/planos/cruce_olas.py`. **La ola se lleva puesta la bola:** la recoge en su frente y cambia para lo que le quede de camino, así que cuanto antes la pille, más le saca. Dos elementos; las demás pasan de largo.

| Tu ola | Primera | Segunda |
|---|---|---|
| Fuego | Viento: aviva los bordes; arden seis segundos en vez de tres | Tierra: la funde; un charco de lava en mitad del pasillo, tres segundos, 40 por segundo |
| Agua | Hielo: al acabar se hiela de pie; un muro de hielo, cuatro segundos, como el del haz de hielo | Tierra: arrastra la roca, y al romper se la echa encima (45) |
| Tierra | Agua: alud de barro; por donde pasa andan a la mitad, cuatro segundos | Fuego: se calienta por dentro; donde los derriba entra en erupción (40 más, y arden) |
| Viento | Fuego: viento de fuego; a los que empuja, los prende | Tierra: la hace polvo; tormenta de arena, y a quien le pase por encima falla dos segundos |
| Rayo | Agua: la nube se carga; una fila más, cinco | Hielo: graniza entre fila y fila, y los frena |
| Acero | Fuego: al rojo; remata antes, como si a cada uno le quedara un cuarto menos de vida | Hielo: lo siega, y las esquirlas ensanchan la hoja un tercio |
| Planta | Viento: rueda más deprisa, y dos segundos más | Fuego: bola de fuego; arden dentro y revienta un 50 % más fuerte, pero dura dos segundos y no cuatro |
| Hielo | Agua: la nieve se hiela; una pista donde resbalan, como en la trampa de hielo | Viento: ventisca; la nieve cubre el doble de ancho |
| Arena | Fuego: si la paras, queda de cristal; ellos resbalan y no suben | Agua: mojada aguanta; quieta, doce segundos en vez de seis |
| Vapor | Hielo: niebla helada; dentro van lentos | Viento: se abre; el doble de ancha |
| Luz | Oscuridad: la borra a su paso | |
| Oscuridad | Luz: se la traga | |

- **La pista de hielo** quita lo de la nieve (andar a un tercio, y el hielo el doble de rápido) y lo cambia por resbalar.
- **Cada mejora, una vez por ola,** aunque recoja varias bolas. Una de cada elemento sí se suman.
- **La ola enemiga contra tu bola:** si los elementos reaccionan, gana la ola y sigue. Sin ganar nada.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras](terceras-olas.jpg)

| Tu ola | Con | Qué pasa |
|---|---|---|
| Fuego | Planta | Prende como un matorral; arde el pasillo entero, no solo los bordes, los mismos tres segundos (40 por segundo) |
| Agua | Planta | Trae algas; al romper, los deja enredados un segundo |
| Tierra | Acero | Le salen cuernos; a los que derriba, todo les hace un 20 % más de daño tres segundos |
| Viento | Vapor | Se lleva la nube por delante; los estampa y los deja dentro, dos segundos, escaldándose |
| Rayo | Arena | Donde cae un rayo queda una vara de cristal, seis segundos, seis varas como mucho; quien choque con una se corta (30) |
| Acero | Planta | Tiempo de siega; cada uno que remate te cura un 5 % |
| Planta | Acero | Alambre de espino; los de dentro sufren la mitad más |
| Hielo | Vapor | Cae más nieve; aguanta ocho segundos en vez de cinco |
| Arena | Planta | Si la paras, brota un oasis arriba; te curas un 1 % por segundo mientras estés en lo alto |
| Vapor | Rayo | Una centella suelta por la niebla; rebota de uno a otro cada medio segundo, cinco veces (25 cada una), y conservas el escondite *(aprobada por el dueño en el repaso, 2 de enero)* |

## Tu órbita contra sus bolas (aprobada por el dueño el 2 de enero de 2027)

![Órbita contra bola](cruce-orbitas.jpg)

Se dibuja con `python tools/planos/cruce_orbitas.py`. **La órbita atrapa la bola:** la coge al tocar el círculo y la pone a girar contigo cuatro segundos, o hasta que sueltes. Dos elementos; las demás pasan.

| Tu órbita | Primera | Segunda |
|---|---|---|
| Fuego | Viento: la aviva; dos bolas más de golpe, con su tope de ocho | Tierra: se pone al rojo y gira con las demás, pegando el doble; no se pierde por no dar |
| Agua | Fuego: la marea hierve y escalda a los que toca (25 % más) | Hielo: deja el suelo helado; al subir la marea los manda lejos resbalando, el doble que sin hielo, y al bajar no los trae (el dueño prefiere que se alejen del mago) |
| Tierra | Hielo: bola de nieve; crece en cada vuelta, hasta la mitad más, y frena | Fuego: meteoro; deja un aro de brasas en el suelo (40 por segundo) |
| Viento | Fuego: viento de fuego; corriendo, dejas un rastro en llamas | Tierra: la hace grava, que gira contigo, y al soltar sale en todas direcciones (45) |
| Rayo | Agua: cada chispa da a dos antes de volver | Hielo: el cristal se carga, 20 por segundo hasta 80, y al soltar descarga en todos los que estén a cuatro casillas |
| Acero | Fuego: al rojo; cuando sueltas las espadas, atraviesan a todos | Tierra: hace de piedra de afilar; cortan un 25 % más, girando y al soltarlas |
| Planta | Agua: la riega; da frutos el doble de deprisa | Fuego: frutos ardientes; a ti te curan igual, y si los pisan ellos les revientan (40) |
| Hielo | Agua: las bolas se llenan de golpe | Viento: nieva a tu alrededor; los de cerca, lentos |
| Arena | Fuego: reloj de cristal; dentro, el tiempo va a la mitad en vez de un tercio más despacio (a los fuertes, la mitad de eso) | Agua: mojada, cae despacio; al soltar, el círculo sigue tres segundos donde estabas |
| Vapor | Fuego: hierve; pega lejos lo mismo que cerca, 55 | Hielo: gotea; deja un charco en espiral |
| Luz | Oscuridad: una llama la quema | |
| Oscuridad | Luz: tu sombra la apaga de un zarpazo | |

- **Una de cada elemento a la vez.** Otra igual se atrapa también, y solo vuelve a empezar los cuatro segundos.
- **La arena** sigue frenando todo lo que entra en su círculo, como ya hace.
- **La órbita enemiga contra tu bola:** si los elementos reaccionan, se la come. Sin ganar nada.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras](terceras-orbitas.jpg)

| Tu órbita | Con | Qué pasa |
|---|---|---|
| Fuego | Planta | Leña; cuatro segundos sin que se apague ninguna bola |
| Agua | Vapor | Bruma en la orilla; desde fuera no te ven y atacan a ciegas. A los jefes, no |
| Tierra | Planta | Echa enredaderas; se lleva pegado al que golpea, una vuelta entera, y al soltarlo choca con quien pille. A los jefes, no |
| Viento | Arena | Corriendo levantas polvareda; los que te persiguen no ven, dos segundos |
| Rayo | Acero | La hoja gira con las chispas y las recarga al volver; saltan el doble de seguido |
| Acero | Rayo | Espadas imantadas; al soltarlas, cada una busca a alguien en vez de ir todas donde apuntas |
| Planta | Vapor | Invernadero; frutos gordos, que curan un 4 % en vez de un 2 % |
| Hielo | Acero | Nieve con hierro dentro; las que se llenan pegan la mitad más |
| Arena | Rayo | El rayo se queda casi parado dentro del círculo; quien lo toca se lleva un chispazo, uno por segundo como mucho (30) |
| Vapor | Rayo | La corriente recorre la espiral del centro a la punta, tres veces en tres segundos; 30 a cada uno que esté en ella *(aprobada por el dueño en el repaso, 2 de enero)* |

## Tu haz contra sus bolas (aprobado por el dueño el 2 de enero de 2027)

![Haz contra bola](cruce-haces.jpg)

Se dibuja con `python tools/planos/cruce_haces.py`. **La bola se deshace dentro de la línea y la cambia** tres segundos. Dos elementos; las demás pasan.

| Tu haz | Primera | Segunda |
|---|---|---|
| Fuego | Viento: la aviva; la raya estalla dos veces, la segunda a la mitad | Agua: estalla en vapor y los lanza hacia fuera, dos pasos |
| Agua | Fuego: el charco hierve, y al soltar salta por los aires con ellos (40) | Hielo: el charco se hiela y los deja pegados al suelo un segundo |
| Tierra | Agua: barro que fragua; al soltar, de rodillas el doble, hasta dos segundos | Fuego: las piedras pegadas se ponen al rojo; arden mientras las lleven |
| Viento | Fuego: viento de fuego; lo que lances por él, prende | Hielo: lo que lances por él lleva punta de hielo; atraviesa a uno más |
| Rayo | Hielo: el cristal se queda flotando; rebota en él, y tiene dos rebotes más | Agua: cada rebote deja un charco con corriente (40 por segundo) |
| Acero | Viento: tañe el hilo como una cuerda; a quien lo toca lo aturde medio segundo, una vez cada dos | Tierra: ensarta la roca, que corre por el hilo hasta la cuchilla y golpea a los que haya (45) |
| Planta | Agua: florecen en la mitad de tiempo | Viento: lleva el polen; florecen también los que estén a casilla y media |
| Hielo | Agua: la barrera sale más gruesa y dura ocho segundos en vez de cuatro | Viento: al reventarla, las esquirlas llegan a dos casillas en vez de una |
| Arena | Fuego: el arma se les hace cristal; su siguiente golpe la rompe y no hace daño. A los jefes solo les quita la mitad de ese golpe | Viento: lima el doble de deprisa, con el mismo tope del 40 % |
| Vapor | Fuego: la presión sube de golpe un cuarto; más fuerte y más cerca de reventar, y con el reventón que daña (`haces.md`) sirve para explotarles en la cara (dueño) | Hielo: enfría la caldera; dos segundos más a tope sin reventar |
| Luz | Oscuridad: la llena de luz hasta que revienta | |
| Oscuridad | Luz: las manos la cogen y la hunden | |

- **El de viento desvía además todas las bolas,** como ya hace en el juego.
- **El de agua** pasa por encima de todo: la bola tiene que cruzar el chorro o caer en el charco.
- **Lo que pasa al soltar** vale si sueltas antes de que acaben los tres segundos. El hielo es distinto: su haz solo tiene gracia al soltar, así que la mejora se guarda hasta que lo hagas.
- **Un haz enemigo contra tu bola:** si los elementos reaccionan, la deshace. Sin ganar nada.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras](terceras-haces.jpg)

| Tu haz | Con | Qué pasa |
|---|---|---|
| Fuego | Acero | La raya estalla con metralla; llega el doble de lejos, con el daño de siempre |
| Agua | Rayo | El charco lleva corriente; sacude a los que estén dentro (40 por segundo) |
| Tierra | Acero | Grilletes; al levantarse arrastran la bola y van a la mitad, tres segundos. A los jefes, nada |
| Viento | Rayo | Lo que lances por él va cargado; al dar, salta a otros dos (20 cada uno) |
| Rayo | Acero | La hoja lo guía; cada rebote va derecho a un enemigo |
| Acero | Rayo | Calambre; se quedan agarrados al hilo, hasta tres, y al andar te los llevas. Dos segundos, o hasta que sueltes, y entonces la cuchilla los atraviesa a todos. Los fuertes, uno; a los jefes, solo el daño. (Antes los echaba atrás; el dueño vio que así no se podía usar el hilo.) *(aprobada por el dueño en el repaso, 2 de enero)* |
| Planta | Vapor | Sopor de invernadero; duermen cuatro segundos y medio en vez de tres. Los jefes siguen sin dormirse |
| Hielo | Rayo | El rayo se queda dentro del muro; al reventarlo, sale a los tres más cercanos (40) |
| Arena | Acero | Limaduras; les gasta también la coraza, y todo les hace hasta un 20 % más de daño, seis segundos |
| Vapor | Rayo | Saltan rayos a los lados del chorro, como en un volcán en erupción; a los que estén a dos casillas de él (20 por segundo, tres a la vez) *(aprobada por el dueño en el repaso, 2 de enero)* |

- **La hoja y el haz de rayo:** en el juego el metal ya atrae el haz. Aquí la hoja enemiga se gasta al guiarlo.

## Tu trampa contra sus bolas (aprobada por el dueño el 2 de enero de 2027)

![Trampa contra bola](cruce-trampas.jpg)

Se dibuja con `python tools/planos/cruce_trampas.py`. **La trampa se traga la bola que le pasa por encima y se la guarda** para cuando salte. No salta por ella. Dos elementos; las demás pasan.

| Tu trampa | Primera | Segunda |
|---|---|---|
| Fuego | Viento: torbellino de llamas; mete dentro a los que estén a casilla y media | Tierra: erupción; escupe seis rocas ardiendo a los lados (40) |
| Agua | Hielo: la columna se hiela con ellos dentro, un segundo | Tierra: la columna sube la roca, que luego les cae encima (45) |
| Tierra | Viento: los manda el doble de alto; al caer, 45 en vez de 15 | Agua: caen en barro; un segundo pegados |
| Viento | Fuego: tornado de fuego; salen despedidos y ardiendo | Hielo: gira con cuchillos de hielo, que los cortan en la vuelta (30) |
| Rayo | Agua: un charco una casilla más ancho que la jaula; quien lo pise se lleva cada sacudida a la mitad, sin quedar preso | Hielo: barrotes de hielo; al acabar revientan hacia dentro (40) |
| Acero | Fuego: la hoja se queda clavada y al rojo cuatro segundos; quien choque con ella, arde | Viento: sale girando como una sierra; los del borde se llevan 100 en vez de 60 |
| Planta | Agua: crecen; llegan una casilla más lejos | Tierra: agarran hondo; a los fuertes los sujetan el tiempo entero (a los jefes, como siempre) |
| Hielo | Agua: la pista sale la mitad más grande | Viento: una racha los barre a todos, lejos de ti |
| Arena | Fuego: los bordes se hacen cristal; al salir, se cortan (30) | Agua: arenas movedizas; los retiene el doble, con el mismo daño |
| Vapor | Fuego: la nube hierve; escalda el triple, 60 en total | Viento: la nube se va detrás del último que entró |
| Luz | Oscuridad: va a la luz como una polilla y se quema | |
| Oscuridad | Luz: cae dentro y no sale | |

- **Una bola de cada elemento por trampa.** Otra igual pasa: una trampa puesta no es un escudo para siempre.
- **Se ve lo que se ha guardado:** la trampa dormida cambia de aspecto (hielo en el borde, brasas dentro).
- **Las trampas enemigas** no esperan, así que no se tragan nada.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras](terceras-trampas.jpg)

| Tu trampa | Con | Qué pasa |
|---|---|---|
| Fuego | Planta | Leña verde; además de estallar echa un humazo, y los de alrededor no ven durante dos segundos |
| Agua | Vapor | Se hace géiser; la columna sube tres veces, las dos últimas a un tercio del daño |
| Tierra | Acero | El puño sale con guantelete; pega la mitad más fuerte |
| Viento | Arena | Remolino de arena; salen volando, y ciegos dos segundos |
| Rayo | Acero | Jaula con barrotes de hierro; los retiene un segundo más |
| Acero | Rayo | Se imanta; antes de saltar arrastra al centro a los que pisen dentro. A los jefes no los mueve |
| Planta | Vapor | Selva; en el centro brota una planta carnívora que se traga a uno durante un segundo y lo escupe (60). A los jefes solo los muerde |
| Hielo | Acero | Cuchillas bajo el hielo; se cortan al resbalar (20 por segundo) |
| Arena | Rayo | Una vara de cristal en el fondo; se estrellan contra ella (45) |
| Vapor | Rayo | Se vuelve tormenta; dos rayos (40) a los que estén dentro, y deja de escaldar |

- **Arrastrar al centro:** el filo del centro pega 140 y el resto 60, así que con varios juntos hay que probar cuánto sube.

## Tu aura contra sus bolas (aprobada por el dueño el 2 de enero de 2027)

![Aura contra bola](cruce-auras.jpg)

Se dibuja con `python tools/planos/cruce_auras.py`. **En tu terreno mandas tú:** la bola que entra cae al suelo, y el terreno cambia cuatro segundos, o hasta que sueltes. Dos elementos; las demás pasan.

| Tu aura | Primera | Segunda |
|---|---|---|
| Fuego | Viento: la aviva; crece de golpe hasta su tope | Tierra: piedras alrededor de la hoguera; andando ya no se encoge |
| Agua | Fuego: el pez se la traga, y su siguiente bocado escalda, que lleva agua hirviendo en la boca (dueño) | Hielo: el pez se la traga, y su siguiente bocado congela un segundo |
| Tierra | Viento: levanta todos los trozos de golpe, sin esperar los tres segundos | Fuego: al soltar, caen ardiendo como meteoritos y dejan brasas |
| Viento | Fuego: huracán de fuego; los que dan vueltas arden | Rayo (dueño, en vez de agua): tormenta; cada segundo le cae un rayo a uno de los que giran (40) |
| Rayo | Hielo: suelo helado; resbalan, y lo que resbalan también cuenta como casillas | Agua: suelo mojado; cada chispazo salta también al que tenga al lado, a la mitad |
| Acero | Fuego: púas al rojo; atraviesan y dan también al de detrás | Agua: lo templa; al soltar, las púas quedan de pie cuatro segundos, para estampar a quien sea |
| Planta | Agua: setas más gordas; dos dosis por segundo, con el mismo tope de seis | Viento: lleva las esporas; el envenenado contagia dos dosis a quien toque, una vez a cada uno |
| Hielo | Agua: sale una figura más, cuatro | Viento: ventisca cerrada; a ti no te ven, solo a las figuras (a los jefes no les engaña) |
| Arena | Agua: la tierra seca se la bebe, y te da 15 de maná | Fuego: seca más; las grietas llegan una casilla más lejos |
| Vapor | Fuego: más presión; coges ritmo el doble de deprisa | Agua: llena la caldera; el ritmo te dura hasta nueve segundos en vez de seis |
| Luz | Oscuridad: la quema, y deja allí una llama | |
| Oscuridad | Luz: una boca se la come | |

- **Viento y tierra siguen haciendo lo suyo con todas:** el huracán las tuerce y los trozos que flotan las paran, gastando uno cada vez.
- **Una de cada elemento a la vez;** otra igual solo vuelve a empezar los cuatro segundos. El bocado del pez y el maná, uno por bola.
- **Un aura enemiga contra tu bola:** si los elementos reaccionan, cae. Sin ganar nada.

**La tercera reacción (aprobada por el dueño el 2 de enero de 2027):**

![Terceras](terceras-auras.jpg)

| Tu aura | Con | Qué pasa |
|---|---|---|
| Fuego | Planta | La leña chisporrotea; las pavesas saltan cada segundo a cuatro que estén fuera, hasta dos casillas (25) |
| Agua | Rayo | Anguila eléctrica; su bocado sacude también a todos los que estén en el lago (30) |
| Tierra | Planta | Islas flotantes; las lianas que cuelgan sujetan a los de debajo, medio segundo cada dos. A los jefes, nada |
| Viento | Arena | Tormenta de arena; desde fuera no te ven y atacan a ciegas. A los jefes no los engaña |
| Rayo | Acero | Un imán al revés; los empuja hacia fuera, y cada casilla que se mueven son sus 30 de siempre, con el mismo tope |
| Acero | Rayo | Electroimán; las púas llegan una casilla más lejos |
| Planta | Vapor | Si te mueves, el corro de setas se queda donde estaba cuatro segundos y sale otro a tu alrededor. Uno solo atrás cada vez |
| Hielo | Acero | Las figuras llevan espada; quien las ataca, se corta (40) |
| Arena | Planta | La seca y se queda con su vida; te cura un 2 % por bola |
| Vapor | Acero | Locomotora; mientras te dura el ritmo, corriendo atropellas a quien pilles (50) y lo apartas, una vez por segundo cada uno |

- **El aura de rayo** es la que más gana: ya hacía daño por moverse, y ahora los mueve ella. El tope de 130 por segundo se queda.

## Tu escudo contra sus orbes (aprobado por el dueño el 2 de enero de 2027)

![Escudo contra orbe](cruce-escudos.jpg)

Se dibuja con `python tools/planos/cruce_escudos.py`. **El escudo los para todos, como siempre** (`escudos.md`). Con los tres de su ficha, además, hace algo más. Elegidos mirando los doce elementos. Son tres, como en los demás hechizos (dueño, 2 de enero); como solo salta una por escudo levantado, no lo hace más fuerte.

| Tu escudo | Primera | Segunda | Tercera |
|---|---|---|---|
| Fuego | Viento: el estallido sale hacia delante en llamarada, cuatro casillas, con su daño de siempre | Planta: arde delante de ti; una franja de brasas que corta el paso tres segundos (30 a quien la cruce) | Acero: lo funde; salpica gotas de metal a los de delante, dos casillas, que siguen quemando cuatro segundos (15 por segundo) |
| Agua | Fuego: hierve; lo devuelve convertido en orbe de vapor, que deja su nube | Rayo: lo devuelve en una gota con corriente; al caer sacude a otros tres (30) | Planta: lo devuelve hecho algas; a quien le dé, un segundo atado |
| Tierra | Planta: echa raíces; la losa no cae, se queda en pie cuatro segundos y te tapa | Rayo: revienta la losa; cinco pedazos en abanico hacia delante (30 cada uno) | Fuego: la losa cae al rojo y se queda ardiendo en el suelo tres segundos (30 por segundo) |
| Viento | Fuego: da la vuelta a tu alrededor y sale a donde apuntes, con su daño | Hielo: lo hace añicos; cinco esquirlas hacia delante (20 cada una) | Arena: te envuelve en una polvareda; te pierden de vista dos segundos. A los jefes no los engaña |
| Rayo | Acero: cañón magnético; dispara la hoja de vuelta y atraviesa a todos, además de la descarga | Agua: conduce; la descarga da también a todos los que haya entre quien lo lanzó y tú | Arena: lo hace cristal; tres varas clavadas delante de ti seis segundos, y quien choque con una se corta (30) |
| Acero | Fuego: planchas al rojo tres segundos; quien te pegue de cerca se quema (40) | Rayo: te carga; tu siguiente hechizo, en tres segundos, salta a otros dos (30) | Viento: le da un abanicazo; una ráfaga empuja dos pasos a los de delante, hasta cuatro casillas |
| Planta | Agua: florece; te cura el doble, un 4 %, y un 8 % si es perfecto | Vapor: selva; las lianas corren hasta quien lo lanzó y lo agarran un segundo | Viento: se lleva las espinas; dos dosis de veneno a los de delante, hasta cuatro casillas |
| Hielo | Agua: se hiela sobre la placa; te cubre también los lados, y aguanta un segundo más | Viento: ventisca hacia delante, cuatro casillas; los que coja, a la mitad dos segundos | Tierra: la roca sale rodando hecha bola de nieve, que crece; de 40 a 80 cuanto más lejos, y los tira |
| Arena | Agua: arena mojada, más firme; para un golpe más | Rayo: se hace cristal; el golpe que pare lo rompe, y corta a los que estén a casilla y media (40) | Planta: brota un cactus a tu lado, cuatro segundos; pincha a los que se acerquen (30 por segundo) |
| Vapor | Fuego: hierve; la nube sale hacia delante y los escalda (60) | Tierra: tapona la presión; la roca sale de vuelta, a donde apuntes, como un corcho | Planta: vahos de hierbas; te quitan lo malo que lleves encima |
| Luz | Oscuridad: lo deshace, y todos los rayos van a quien lo lanzó | |  |
| Oscuridad | Luz: tu sombra se lo traga y va a por quien lo lanzó | |  |

- **Vale con el normal y con el perfecto.** Lo del perfecto sigue saliendo igual, y esto se suma.
- **Una vez por escudo levantado:** el primer orbe de su ficha que pare.
- **Lo que vuelve** no reacciona con otros orbes: no se encadena.
- **Un escudo enemigo contra tu orbe** lo para. Sin ganar nada.

## Tu barrera contra sus orbes (aprobada por el dueño el 2 de enero de 2027)

![Barrera contra orbe](cruce-barreras.jpg)

Se dibuja con `python tools/planos/cruce_barreras.py`. **La barrera los para todos, como siempre,** y cada uno cuenta como golpe (`barreras.md`). Con los tres de su ficha, además, **la criatura o la cosa cambia** hasta que se abre.

| Tu barrera | Primera | Segunda | Tercera |
|---|---|---|---|
| Fuego, el fénix | Viento: lo aviva; da dos vueltas, la segunda a la mitad | Planta: se hace un nido; al acabar la vuelta se posa donde estabas y arde ahí cuatro segundos (30 por segundo) | Acero: plumas de metal; las va soltando en la vuelta, una a cada uno (25), siete como mucho |
| Agua, la medusa | Rayo: eléctrica; pica hasta a dos casillas, no solo a los pegados | Hielo: el chorro de abrirse los deja congelados un segundo | Fuego: hierve; el chorro de abrirse los escalda (15 por segundo, tres segundos) |
| Tierra, la tortuga | Planta: le crece un bosque en el caparazón; te cura un 2 % por segundo mientras vas en ella | Acero: le salen pinchos; quien le pegue se pincha (40), y quien sea atropellado, 30 más | Fuego: de lava; al andar deja un rastro que arde tres segundos (30 por segundo) |
| Viento, la campana sin aire | Fuego: se queda sin aire, y al volver este de golpe, explota (50 más, y arden) | Agua: en el vacío se hiela; quien entre se va congelando, del todo a los dos segundos | Arena: al volver el aire, tormenta de arena; quedan ciegos dos segundos |
| Rayo, el plasma | Vapor: más gas dentro; una casilla más grande de radio | Acero: la hoja se queda dando vueltas alrededor, imantada (30 a quien pille, una vez por segundo) | Agua: los deja mojados; cada rayo salta también a otro, a la mitad |
| Acero, la campana | Viento: la mece; tañe sola cada segundo y medio, sin abrirse (25, y los aparta un paso) | Rayo: con corriente; a quien le pegue, calambre (30), que salta a otros dos | Tierra: la roca hace de badajo; al abrirse aturde dos segundos en vez de uno |
| Planta, el roble | Agua: crece; las ramas llegan una casilla más lejos, al despertar y plantado | Fuego: ramas ardiendo; pega la mitad más fuerte, pero dura plantado tres segundos en vez de seis | Viento: le caen las bellotas; diez alrededor, y quien pise una se cae, una vez cada uno |
| Hielo, el iglú | Agua: se hiela por fuera; otra pared, y aguanta un golpe más | Viento: ventisca alrededor, a dos casillas; quien se acerque, a la mitad | Fuego: una hoguera dentro; mientras estés, el maná vuelve el doble de deprisa |
| Arena, el castillo | Agua: un foso alrededor; quien se acerque se hunde y va a un tercio | Rayo: torres de cristal; al caer se rompen y cortan a los de al lado (30) | Tierra: una catapulta en la muralla; tira una roca cada segundo al más cercano (40) |
| Vapor, el globo | Fuego: aire caliente; se hincha más, cuatro rebotes más | Acero: lo pincha; revienta en el acto, con toda la fuerza, como con el golpe grande de un jefe | Rayo: electricidad estática; los que estén cerca se le quedan pegados, hasta tres, y al salir zumbando se los lleva |
| Luz, el diamante | Oscuridad: lo parte en colores, y cuenta como dos golpes | | |
| Oscuridad, los murciélagos | Luz: se lo comen; van a doce criaturas en vez de a seis | | |

- **Hasta tres cambios a la vez,** uno de cada elemento, porque aguanta tres golpes. Se pueden juntar: un castillo con foso y catapulta.
- **La tortuga** no cuenta golpes: uno de cada elemento, sin más.
- **A los jefes** no los congela, aturde, tira ni pega al globo más de lo que ya hace hoy la barrera.
- **El iglú y el maná:** la maestría de nivel 14 ya lo acelera dentro; no se multiplican, vale lo mejor de los dos.

## Tus escudos giratorios contra sus orbes (aprobados por el dueño el 2 de enero de 2027)

![Escudos giratorios contra orbe](cruce-giratorios.jpg)

Se dibuja con `python tools/planos/cruce_giratorios.py`. **Paran cualquier orbe, como siempre, y se gastan** (`escudos-giratorios.md`). Con los tres de su ficha, **el que lo para no se gasta: se transforma,** y sigue girando así hasta que lo lanzas o para otro golpe.

| Tus tres | Primera | Segunda | Tercera |
|---|---|---|---|
| Fuego, soles | Planta: girasol; se vuelve hacia ellos, y al lanzarlo persigue al más cercano | Viento: llamarada solar; al lanzarlo, el estallido llega una casilla más lejos | Tierra: le sale un planeta ardiendo; al lanzarlo pega dos veces, la segunda 50 |
| Agua, burbujas | Fuego: hierve; al que meta dentro lo escalda (15 por segundo) | Hielo: bola de nieve de cristal; rueda con él dentro y derriba a los que pille (40) | Viento: pompas; al lanzarla se parte en tres, y coge hasta a tres |
| Tierra, lunas | Arena: un anillo, como Saturno; corta a los que se acerquen (25, una vez por segundo) | Fuego: luna de lava; al lanzarla deja un cráter que arde tres segundos (30 por segundo) | Hielo: cometa; su cola deja hielo que resbala por donde pasa, tres segundos |
| Viento, remolinos | Fuego: al lanzarte, el remolino que dejas es de fuego, y arden | Rayo: sales como un rayo; pasas a través de ellos, con calambre (50) | Agua: dejas una tromba; los atrapa segundo y medio en vez de echarlos |
| Rayo, bobinas | Acero: cables de acero, más gruesos; pegan la mitad más | Agua: donde se clave, un charco con corriente, de casilla y media (30 por segundo) | Arena: se hace bombilla; donde se clave, deslumbra segundo y medio a los de cerca |
| Acero, escudos | Fuego: al rojo; cada rebote les prende fuego | Rayo: imantado; da dos rebotes más | Arena: lo pule como un espejo; el siguiente golpe que pare vuelve el doble de fuerte |
| Planta, frutas | Agua: la riega; madura en el acto | Fuego: castaña asada; al lanzarla revienta y salpica a los de alrededor (60) | Tierra: echa raíces donde caiga, y los sujeta un segundo |
| Hielo, copos | Agua: crece; al partirse da seis esquirlas en vez de tres | Viento: nieva y se amontona, un muñeco de nieve; donde caiga, lo atacan a él tres segundos | Acero: estrella de acero; al lanzarlo atraviesa a todos los que pille |
| Arena, manos | Agua: barro; se hace una manaza y coge a dos | Rayo: uñas de cristal; al agarrar, corta (40 más) | Acero: coge la espada al vuelo, y da tajos a quien se acerque (30, una vez por segundo) |
| Vapor, calderas | Fuego: le sube la presión, como si hubiera parado un golpe más | Acero: revienta con metralla, una casilla y media más lejos | Agua: la rellena; revienta dos veces, la segunda a la mitad |
| Luz, halos | Oscuridad: eclipse; la columna es el doble de ancha | | |
| Oscuridad, máscaras | Luz: se parte en dos, la que ríe y la que llora; al lanzarla, una para cada uno | | |

- **Lo que vio el dueño:** templar un escudo frío no tiene sentido, y el vapor derrite el copo, no hace nieve. El agua y el vapor salen de esas dos fichas.
- **Deslumbrar** ya existe (`Shields.lose`, como en la trampa de luz): te pierden de vista mientras dura y no atacan. Los jefes solo se retrasan un momento, y fallan uno de cada cinco golpes.
- **Cada uno se transforma una sola vez.** Si ya está cambiado, el siguiente orbe lo gasta. Así no hay manera de que no se acaben nunca: seis orbes como mucho entre los tres.
- **El tiempo no cambia:** los doce segundos siguen corriendo.
- **Las calderas** no ganan golpes que parar: el vapor sigue en tres entre todas. El fuego gasta el suyo y suma otro de presión.
- **A los jefes** ni se los mete en burbujas ni los coge la manaza, y el muñeco los engaña la mitad.

## El rayo, con los charcos y las nubes de vapor

![El hilo y los vapores cambiados](terceras-cambios.jpg)

**Los charcos.** Ya estaba aprobado para el haz de rayo (`haces.md`): da a todos los que lo pisan. De Claude: que valga para cualquier hechizo de rayo que toque el charco, y que estos duren cuatro segundos.

**Las nubes de tormenta (idea del dueño, 2 de enero).** **Solo en el orbe, la trampa y la nova,** y en la que deja tu canalización de rayo al coger vapor: el dueño vio que salía en casi todos los vapores (ocho). Las demás hacen lo de su tercera reacción, también con tu propio rayo. La nube se carga, deja de escaldar, suelta unos rayos y se gasta. Cuántos, según el tamaño de la nube.

Detalles de Claude, aprobados con las terceras de la lanza y la nova (2 de enero):

| Nube | De dónde sale | Rayos |
|---|---|---|
| Pequeña | El orbe, y la de agua contra fuego | 1 |
| Mediana | La trampa | 2 |
| Grande | La nova | 3 |

- 40 cada rayo, como la nube de tormenta del muro de viento (`muros.md`), al enemigo más cercano a la nube. A ti no te dan.
- El hechizo de rayo que la carga sigue su camino.
- Sirve para cambiar un daño lento a todos por un golpe seco a unos pocos.

## Cómo está hoy (mirado en el código, v0.214)

Se cruzan sin tocarse, sean del elemento que sean. La magia enemiga solo la paran o la cambian:

- **La paran o la devuelven:** el escudo, las barreras, el muro que deja el haz de hielo, las piedras del aura de tierra (sin terminar) y las órbitas con la mejora Escudo.
- **La desvían:** la nova y el haz de viento, y el aura de viento.
- **La frenan o la dejan quieta:** la órbita de arena y el nudo. Las rachas del Risco cambian su alcance.
- **Árboles, rocas y muros** paran la de todos.

Las naturalezas (`naturalezas.md`) reaccionan al golpear a la criatura, no a su hechizo.

**Qué lanzan los enemigos:** vuelan las bolas, las olas y el rayo que rebota del Soberano. Las lanzas, novas, rayos y auras avisan en el suelo y caen de golpe: ahí no hay nada que interceptar.

## La primera propuesta de Claude (27 de diciembre)

- **Pocas reacciones, que se entiendan solas:** el agua apaga el fuego y deja vapor; el fuego derrite la escarcha y quema la planta; la tierra y el acero rompen lo ligero y siguen; el viento desvía. Lo que no tenga sentido, se cruza como ahora.
- **Cada forma a su manera:** la bola es el golpe de habilidad, porque acertar a otra es difícil (**mal pensado:** en un duelo las dos van por la misma línea y se encuentran a menudo). La nova barre lo que te rodea. La canalización de viento va torciendo lo que llega.
- **También al revés:** un enemigo de agua puede apagarte la bola de fuego.

## Lo que había que decidir

1. La tabla de los diez elementos: quién apaga, rompe, desvía o deja pasar a quién.
2. Qué hace cada una de las once formas.
3. Si pasa también con lo tuyo desde el principio, o solo los enemigos fuertes te apagan hechizos.
4. **Que el escudo no pierda su sitio:** lo para todo, y los elementos, solo lo que les toca. Devolver el hechizo al enemigo, para el escudo o como premio de maestría.
5. Si enseña maestría, como bloquear y esquivar.
6. Cómo se junta con `entorno.md` (el sitio cambia tu magia) y con los combos, sin hacer lo mismo dos veces.
