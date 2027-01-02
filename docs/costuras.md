# Que las zonas casen unas con otras

**Del dueño, 27 de diciembre:** al ver los mapas juntos (`mundo-con-dibujos.jpg`) no encajan: la nieve, el río, los caminos y las montañas no siguen de una zona a la siguiente. O casan, o hacen falta zonas entre medias. Las pantallas de carga le parecen bien si hacen falta. Lo demás de este documento es **propuesta de Claude, sin aprobar ni hacer**.

## El anillo de Hollowmere (lo último: manda sobre lo demás)

**Idea del dueño, 27 de diciembre:** alrededor de Hollowmere, terreno más neutral, que se va haciendo del elemento según te acercas a cada zona. El principio es más tranquilo: bandidos, algún mago, alguna criatura que baja de su zona, y así te las van presentando. El continente se hace más grande, con zonas de paso en cada conexión, y la altura sube o baja poco a poco.

**El reparto en cinco zonas de paso está aprobado (dueño, 27 de diciembre).** Lo que hay en cada una, los nombres y las medidas son propuesta (dibujos: `zonas/costuras-4.png` y, con las montañas, `zonas/costuras-5.png`):

| Zona de paso | Entre | Qué es | Altura |
|---|---|---|---|
| Las peñas | Hollowmere y la cantera | Pasto seco, y rocas cada vez más grandes | 2 a 3 |
| Las cuestas | Hollowmere y el Risco | Pinar en cuestas, el arroyo seco con sus puentes, cada vez más dorado y con más viento | 2 a 3 |
| El último bosque | Hollowmere y la ceniza | Bosque corriente, verde hasta el final (la ceniza empieza después, pasada la granja de Wenna); solo algo de ceniza en las hojas | 2 a 3 |
| Los prados bajos | Hollowmere y la marisma | Pastos en tres escalones; abajo entra el agua salada con la marea | 2 a 0 |
| El valle del río | Rimewater y la marisma | El río baja del deshielo en tres saltos; verde ya desde Rimewater, de pinos a sauces | 3 a 0 |

- **Las zonas ya hechas no crecen,** salvo las dos que se dibujan de nuevo (`cordillera.md`): el Risco, 210 × 257, y Rimewater, 250 × 146 (propuesta). Más allá de Rimewater, la bajada es el valle del río. A las hechas solo se les retoca el borde.
- **Tres tramos en cada una:** junto al pueblo, bandidos y viajeros; en medio, bandidos y alguna criatura suelta del elemento, sola; al final, su primera manada pequeña.
- **Se pasa de una a otra** por caminos pequeños, sin volver al pueblo.
- **Para que no sean relleno:** un sitio propio, un par de secundarias y un secreto en cada una. **Sin misión principal propia** (dueño): las de las zonas de al lado pueden pasar por aquí, empezar aquí o acabar aquí. Aprobadas: `zona-penas.md`, `zona-cuestas.md`, `zona-bosque.md`, `zona-prados.md` y `zona-valle.md`.
- **Ya existe:** bandido, matón, arquero, asesino y jefe, sin elemento, y el sectario, con uno (`data/bandit_data.gd`). Ven, oyen, dudan y se rinden. **Falta:** animales corrientes; hoy todas las criaturas comunes son de un elemento.
- **Niveles:** las cuatro zonas de alrededor empiezan hoy en nivel 1. Con el anillo delante, el anillo sería el principio y ellas subirían un poco.
- El valle del río no toca Hollowmere: es para más adelante, con enemigos más fuertes.

**Las montañas siguen** (dueño): si una zona tiene montaña en una esquina, la vecina también. El último bosque, en sus dos esquinas de la derecha, por las laderas de la ceniza; Las cuestas, a la izquierda, por el Risco; el valle del río, arriba por la sierra del Risco y abajo por la de Rimewater. Y el arroyo va siempre al lado del camino, nunca por encima.

### Las quince zonas juntas

**Desde el 28 de diciembre son doce:** se añadió el bosque de la horca debajo de la marisma, del mismo ancho y más largo, para que quepa tu ciudad (`zona-horca-misiones.md`). Casan el camino de los juncos (x 17), la colina de Halla (x 29 a 106), el acantilado y el mar. **Regla del dueño:** cada zona nueva se añade a este mapa al proponerla, y se le mandan los dos. **El 29 de diciembre, trece:** Las rodadas, el valle entre la cantera y las montañas de Tierra (`zona-rodadas.md`). **El 31, catorce:** el Risco de la Horca, detrás de la montaña del bosque (`zona-risco-horca.md`). Casan el paso (x 189), la montaña y su espolón, y el río, que sale del bosque por el oeste y desemboca aquí. **El mismo día, quince:** la Punta Verde, el final de la tierra al este del bosque (`zona-punta-verde.md`).

**El continente ha crecido** (1 de enero de 2027, `mundo.md`): al rehacer estas cinco, Las peñas pasan a unas 179 × 169 casillas, Las cuestas a 189 × 158, El último bosque a 191 × 142, Los prados bajos a 224 × 160 y El valle del río a 241 × 251. Las esquinas de abajo y `anillo-junto.jpg` siguen con las de antes, y valen para ver cómo casan los bordes; dónde está ahora cada zona, en `tools/planos/grande.py`.

Dibujo: `zonas/anillo-junto.jpg` (y dentro del continente, `mundo-con-dibujos.jpg`). Mirado borde a borde el 28 de diciembre. **Estas esquinas sustituyen a las de «El plano en casillas»:**

| Zona | Esquina (x, y) | Tamaño |
|---|---|---|
| Hollowmere | 0, 0 | 180 × 128 |
| Las peñas | 0, -110 | 180 × 110 |
| Cantera | 0, -280 | 180 × 170 |
| Las cuestas | -130, -20 | 130 × 148 |
| Risco | -270, -147 | 140 × 224 |
| El último bosque | 180, -10 | 130 × 138 |
| Ceniza | 310, 0 | 250 × 112 |
| Los prados bajos | 0, 128 | 210 × 100 |
| Marisma | 0, 228 | 210 × 190 |
| El valle del río | -182, 128 | 182 × 190 |
| Rimewater | -382, 77 | 200 × 144 |
| Las rodadas (propuesta, 29 de diciembre) | 180, -280 | 210 × 280; las diez últimas filas, solo desde x 130. En el mapa agrandado, 272 × 339 y pegada a la cantera (2 de enero, `zona-rodadas.md`) |
| El bosque de la horca | 0, 418 | 210 × 250 |
| Risco de la Horca | 0, 668 | 240 × 115 |
| La ciudad de la tierra | 390, -290 | 210 × 260; propuesta. El túnel sale de Las rodadas por la misma casilla, y al norte solo la toca el paso del golfo |
| La ciudad del fuego | 620, -36 | 210 × 190; propuesta. Al oeste, la falda del volcán, que no se sube |
| La ciudad de la arena | 1010, -70 | 240 × 180; aprobada (31 de diciembre). Entre ella y la del fuego quedan 180 casillas, las de La travesía (el dueño vio que con 60 parecían vecinas). El río seco entra por arriba (x 22) y sale por la derecha (y 146) |
| La feria | 730, -211 | 200 × 175; propuesta (1 de enero, `zona-feria.md`). Su camino del sur sigue en la ciudad del fuego |
| Los desterrados | 1084, -309 | 200 × 182; aprobada (1 de enero, `zona-desterrados.md`). Su camino del sur (casilla 121) va al del norte de la ciudad de la arena, y el rastro del oeste (casilla 147), a la feria |
| La travesía | 830, -36 | 180 × 150; aprobada (1 de enero, `zona-travesia.md`). Su camino entra por el oeste (casilla 96) desde la ciudad del fuego y sale por el este (70) al de la ciudad de la arena. El del norte (141) se junta con el que sale por el este de la feria. Queda sin plano la franja de desierto entre la feria, los desterrados y la ciudad de la arena |
| Los molinos | -200, -337 | 200 × 190; aprobada (2 de enero, `zona-molinos.md`). Su camino entra por el sur (casilla 47) desde La bajada y sale por el norte (92); otro sale por el este (118) a La carretera vieja (63), bajando un escalón |
| El campo de batalla | -185, -737 | 250 × 400; idea aprobada, plano rehecho y aprobado (2 de enero, `zona-batalla.md`). El Alto le tapa la esquina noreste. Su camino entra por el sur (77) y sale a El Alto (239, a la altura 188); otro sale por el oeste (48) al paso del río. Su arroyo sale por el este (354) al del camino de la piedra, y por arriba lo cruza el río de El Alto. Queda sin plano el hueco entre el Risco, Las peñas y Las cuestas |
| Los llanos altos | -457, -532 | 272 × 385; aprobada (2 de enero, `zona-llanos-altos.md`). Su camino sale por el norte (156) a El paso del río |
| El paso del río | -457, -801 | 272 × 269; aprobada (2 de enero, `zona-paso.md`). Su camino entra por el sur (157) y sale por el norte (156) a la ciudad del rayo; el río (97) y otro camino (112) salen por el este al campo de batalla |
| El tendido | -296, -969 | 334 × 232; aprobada (2 de enero, `zona-tendido.md`). El paso del río le tapa la esquina suroeste. Su camino entra por el oeste (75) desde la ciudad del rayo y sale por el este (74) al Colegio; otro baja por el sur (269) al puente cortado del campo de batalla |
| La costa del norte | 394, -969 | 296 × 308; aprobada (2 de enero, `zona-costa-norte.md`). La capital le tapa la esquina suroeste. Su camino entra por el oeste (37) desde el Colegio y sale por el este (167) hacia los elfos |
| El camino de los elfos | 690, -1014 | 123 × 353; aprobada (2 de enero, `zona-camino-elfos.md`). Su camino entra por el oeste (211,5) desde la costa y sale por el este (237) hacia los leñadores |
| La orilla del golfo | 423, -715 | 292 × 425; idea aprobada, plano propuesto (2 de enero, `zona-golfo.md`). Su camino entra por el oeste (30) desde el camino de la piedra (230) y la costa también (22 y 222). El paso sale por el sur (74) a la ciudad de la tierra, y el camino largo por el este (236), a las tierras del acero; los surcos, por el este (192). Entre ella y La carretera vieja todo es montaña |
| La Cuna | 715, -376 | 296 × 296; idea aprobada, plano propuesto (2 de enero, `zona-cuna.md`). Su camino sale por el norte (150) a Los surcos del mar, por el este (118) a La curva y por el sur (70) a la ciudad del fuego. El canal seco entra por el norte (84). Los surcos entran por el este (233) y salen por el sur (193) |
| Los surcos del mar | 715, -645 | 296 × 269; idea aprobada, plano propuesto (2 de enero, `zona-surcos.md`). Los surcos salen por el este centrados en la casilla 200, a La curva; su camino, en la 241 |
| La Punta Verde | 210, 520 | 140 × 230; la esquina de abajo a la izquierda la tapa el Risco |

**Corregido en los planos:** Hollowmere, con sus cuatro salidas y el arroyo donde los esperan las vecinas (el campo de los viajeros pasa a la izquierda del camino de la marisma); el escalón de los prados sigue por el valle; el cauce de Las cuestas entra más abajo, para no dar contra la roca del Risco.

**Falta en mapas ya hechos:**

1. Marisma: quitar la nieve de su borde oeste.
2. Marisma: alargar el arroyo de las salinas hasta su borde norte, en x 84.
3. Risco: abrir el cauce seco desde el pie del barranco helado hasta su borde este, en y 187 de su mapa, con un puentecito donde cruza el camino empedrado.
4. Risco y Rimewater: la sierra que los une (abajo).

**Queda por ajustar al dibujarlas:** los tonos de hierba, y las paredes altas, que en los planos son una mancha gris. 

**La sierra** (idea del dueño, 28 de diciembre; aprobada). **Dibujada de nuevo el 2 de enero, de una pieza, para el mapa agrandado** (`sierra.md`, `zonas/monte-fuera.jpg`; aprobada): su pie manda sobre las esquinas de las cuatro zonas, y las casillas de abajo son las de antes. Dibujo de antes: `zonas/sierra-risco.jpg`. La pared del sur del Risco subía y en Rimewater no había nada al otro lado. Es una sola montaña repartida entre cuatro mapas: la pared del Risco, la esquina de arriba a la derecha de Rimewater, la roca de Las cuestas y la del valle. El hueco de 52 × 51 casillas que no era de ninguna es su centro.

- **En Rimewater:** al pie, de (149, 0) a (156, 14), (170, 24), (184, 34), (193, 45) y (200, 54). Cae hacia el sur con la cara alta y oscura de los límites. No toca el camino ni el campo de los viajeros. De las dos manadas de esa esquina, la de (177, 22) queda dentro y hay que moverla.
- **En el Risco:** queda el primer escalón, y detrás la pared sube como límite (hoy son tres escalones claros, que parece que se suban).
- **Al otro lado del camino,** la pared del oeste del Risco también acaba de golpe: la roca de arriba de Rimewater se alarga hasta x 122. Entre las dos queda un paso de unas 27 casillas, con el camino en medio, siempre a altura 3.
- **No se sube por fuera:** es límite. Por dentro tendrá cuevas y una salida arriba (idea del dueño, 28 de diciembre): `sierra.md`.

### Las alturas de los lados

**Del dueño, 27 de diciembre:** si algún día podrás subir y saltar, esas alturas hay que aprovecharlas, y no poner solo un límite de árboles. No todas: una pared de muchos metros no se sube.

**Hoy:** las laderas de la ceniza son decorado que no se pisa. Las alturas de verdad están en el Risco, la cantera, la marisma, Rimewater, el Risco de la Horca y la Loma del Alba: se baja de un salto y se sube solo por cuestas y escaleras. Lo de aprender a moverte (planear, subir una pared) ya estaba hablado (`design-notes.md`, 20 de diciembre): se aprende, no todos los elementos lo dan, y casi todo lo que abre es optativo.

**Aprobado (dueño, 27 de diciembre): si se puede llegar, hay algo.** No quiere un continente por el que se pueda ir a todas partes y esté vacío. En unos sitios más y en otros menos: la casa abandonada de alguien, un ermitaño, la ruina de un castillo pequeño, la cueva de unos animales, un atajo. Vale para todo el mapa, no solo para las alturas. Lo de planear y volar está en `volar.md`.

- **Pelear desde arriba** ya da un 15 % más de daño y alcance por nivel. Las criaturas que no llegan a ti tendrán que apartarse o cubrirse, o será un abuso.
- **Las cinco zonas de paso nacen con alturas de verdad.** Las hechas, cuando se les toquen los bordes. La primera, la ladera norte de la ceniza: con cabras arriba, y sin poder cruzar la sierra, que es parte de su historia.

Lo de abajo sigue valiendo para los bordes, los ríos y las montañas. Ya no valen las esquinas de «El plano en casillas» ni ampliar Rimewater.

## La carga

- **Medido en el juego** (27 de diciembre): entrar en cualquiera de las zonas grandes tarda entre una y tres décimas de segundo, y ocupa de 60 a 210 MB de imágenes. Sus mapas ya van en trozos que se cargan al acercarse. No hace falta pantalla de carga: basta el fundido corto que ya hay.
- **Un solo mapa seguido:** Godot puede. Lo caro es nuestro: cada misión, criatura y regla está hecha contando con que solo hay una zona abierta.
- **Propuesta:** zonas aparte, con los bordes casados. Más adelante, y solo si apetece, se dibuja detrás del borde el principio de la vecina y se cambia sin fundido. Sin bordes casados eso no se puede; con ellos, sí.

## La regla

Las últimas 15 o 20 casillas de cada zona son ya de las dos. A un lado y otro del borde, lo mismo: suelo, árboles, paredes, agua, y el camino con su ancho y su dirección. Sales por un sitio y entras por el mismo. Quien pide la zona nueva mira primero los bordes de sus vecinas.

No hacen falta zonas de relleno.

## El plano en casillas

**Del dueño, 27 de diciembre:** si algún día queremos un mapa único, que encaje cuanto antes; prefiere ampliar mapas ahora que cuando haya mil cosas dentro. **Propuesta de Claude, por aprobar:** cada zona tiene su sitio fijo, en casillas. Dibujo: `zonas/costuras-2.png`. Comprobado con los datos del juego: ninguna se solapa y los seis caminos coinciden a los dos lados.

| Zona | Esquina (x, y) | Tamaño | Qué cambia |
|---|---|---|---|
| Hollowmere | 0, 0 | 180 × 128 | Sin hacer: 10 casillas más de ancho que en el plano. Salidas: cantera en x 118, marisma en x 46 (el campo de los viajeros se corre al este), Risco en y 48, ceniza en y 60 |
| Cantera | 0, -170 | 180 × 170 | Solo su borde oeste: la sierra del Risco, que baja |
| Risco | -140, -147 | 140 × 224 | Solo la esquina de abajo a la derecha: el cauce del arroyo |
| Ceniza | 180, 0 | 250 × 112 | Nada |
| Marisma | 0, 128 | 210 × 190 | Solo su borde oeste y el arroyo |
| Rimewater | -252, 77 | de 200 × 144 a 252 × 175 | Crece por el este (el deshielo: río, camino y los primeros juncos) y por el sur |

- **Rimewater crece solo por la derecha y por abajo:** así lo ya hecho no cambia de sitio. Crecer por la izquierda o por arriba movería todas las posiciones de sus misiones.
- Los tamaños exactos los ajusta quien lo dibuje (los trozos del mapa tienen que ser iguales); lo que manda es que coincidan las salidas.
- Quedan pegadas zonas sin camino entre ellas (Risco y cantera, Rimewater y Hollowmere): por ahí, roca o bosque cerrado que se parezca a los dos lados.
- **Toda zona nueva** recibe su esquina y su tamaño en esta tabla antes de dibujarse.

## El agua y las alturas

**Del dueño, 27 de diciembre:** casar los caminos no basta; faltaban los ríos, las montañas y la altura de cada zona (Hollowmere está en el fondo de un valle y el Risco es una montaña). Lo que sigue es **propuesta de Claude, por aprobar**. Dibujo, con tres cortes de lado: `zonas/costuras-3.png`.

**Las alturas,** en escalones del juego, con el mar a 0. Hoy cada zona empieza a contar desde su propio suelo; esto dice cuánto le toca a cada una.

| Sitio | Altura | |
|---|---|---|
| Marisma | 0 | Su colina, hasta 3 |
| Lago de Hollowmere | 1 | |
| Plaza de Hollowmere | 2 | Se baja una cuesta para entrar desde el Risco, la cantera y la ceniza; para ir a la marisma se baja otra vez |
| Prado del Risco | 3 | Es ya el pie de la montaña: se sube dentro de la zona, hasta 12 |
| Cantera, arriba | 3 | El hoyo baja hasta 0 |
| Ceniza | 3 | |
| Rimewater | 3 | En el trozo nuevo el río y el camino bajan hasta 0 |

**El agua:**

- **El arroyo de Hollowmere** nace al pie del barranco helado del Risco. Va por el prado, al norte del camino, pasa bajo un puente al entrar en el pueblo, mueve el molino y llena el lago. Está seco hasta que vuelve la lluvia.
- **Sale por la compuerta** y sigue por el arroyo que ya tiene la marisma al oeste de las salinas, alargado unas 32 casillas hacia el norte.
- **El río de Rimewater** es el canal grande de la marisma. Baja en rápidos por el trozo nuevo.

**Las montañas:**

- La pared del sur del Risco sube. Al otro lado, en Rimewater, tiene que verse bajar: es una sierra baja, que sigue hacia el sur y separa el valle de Rimewater del de Hollowmere.
- La sierra del este del Risco baja en el borde oeste de la cantera.
- Hollowmere tiene roca en las esquinas, que es lo que asoma de sus vecinas; por eso es una hondonada.
- El trozo nuevo del sur de Rimewater es la misma montaña que sigue, sin camino, y a la derecha sitio para que el río baje.

## Borde a borde

Dibujo de los dos primeros: `zonas/costuras-1.png`.

| Borde | Qué falla | Qué se cambia |
|---|---|---|
| Risco – Rimewater | El Risco acaba en escalones de roca y prado dorado; Rimewater empieza llano y verde. El camino sí casa si se pone Rimewater más al oeste | En Rimewater, al este del camino: la otra cara de la sierra, que baja, y el dorado pasa a verde poco a poco. Al oeste, la pared del Risco acaba en un espolón |
| Rimewater – marisma | La marisma tiene nieve al oeste, de cuando Rimewater era toda nieve. El río sale 5 casillas más arriba, de otro azul (de ancho, 10 y 8). Los juncos empiezan de golpe | En la marisma: fuera la nieve; el río entra a la altura del otro, igual de ancho y oscuro. En Rimewater: primeros juncos al sur del río |
| Hollowmere – marisma | El arroyo de la compuerta sale hacia la marisma y allí no llega ninguno | En la marisma, alargar hacia el norte el arroyo que ya hay junto a las salinas: seco al principio, con agua cuando vuelve el lago |
| Hollowmere – cantera | Hierba verde contra hierba seca y peñas | En el plano nuevo de Hollowmere: el norte se va secando y asoman peñas |
| Hollowmere – ceniza | La ceniza va entre montañas, con bosque | En Hollowmere: bosque al este y las dos laderas asomando en las esquinas |
| Hollowmere – Risco | Prado dorado entre dos paredes de roca, contra hierba verde | En Hollowmere: el oeste se dora, con alerces, y la roca empieza a los lados del camino |
| Risco – llanos del oeste | Nada: entre medias va La bajada (`zona-bajada.md`), y los llanos tienen plano (`zona-molinos.md`), sin construir. Hoy el Risco da directamente a la Loma del Alba | La nieve se acaba arriba, en La bajada; los llanos empiezan ya en trigo, entre dos paredes |
| Cantera – camino de la piedra | Nada: sin hacer | Empieza con la hierba seca y las peñas de la cantera |
| Marisma – bosque de la horca | El mapa viejo es tierra parda, sin juncos ni costa | Al rehacerlo: juncos al norte, y mar al este. En el continente, el mar entra más por ahí |
| El Alto – capital | La capital tiene hierba verde fuera de la muralla | Trigo en esa franja |

## Orden

1. Rimewater, ampliada, ahora que se está haciendo, y la franja oeste de la marisma.
2. Hollowmere, en su plano, antes de construirlo.
3. El arroyo de la marisma, cuando se haga Hollowmere.
4. Lo que está sin hacer nace ya con la regla.
5. Colocar mejor las zonas en el dibujo del continente (Rimewater más al oeste, el mar al sur de la marisma, más sitio para la capital).
