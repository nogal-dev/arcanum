# La ciudad bien hecha

**Decisión del dueño (24 de diciembre):** no va a probar la capital hasta que se vea más o menos bien. No hace falta terminar todos los barrios, pero sí hacer bien las casas y poner lo que falta del Cartógrafo. Probarla ahora obligaría a probarla dos veces. **Esto va antes que la cloaca** (`capital-cloaca.md`) y que los demás barrios. El orden de abajo es la propuesta.

![Una manzana junto a la avenida del norte: hoy, y con las piezas que ya están hechas](capital/block.jpg)

La manzana de la derecha está montada a mano para enseñarla; no está en el juego.

## Las casas miran a su calle

**Lo vio el dueño (24 de diciembre) en la manzana de arriba:** las calles giran y las casas no. Las puertas quedan cruzadas y las esquinas se salen de su trozo. Con la ciudad entera se vería peor. Dio como referencia una ciudad redonda dibujada a mano, con las casas en manzanas que siguen la curva.

No es de las piezas. Nuestra herramienta coloca las casas a escuadra con el mapa y las va retranqueando.

![La misma manzana, a escuadra y girada](capital/turned-block.jpg)
![La capital entera, a escuadra y girada](capital/turned-city.jpg)

**Aprobado por el dueño (24 de diciembre)** para los dos primeros barrios, después de ver la calle de prueba:
- Cada casa mira a su calle, y la fila dobla con la curva.
- **Manda la fachada** (dueño): todas a la misma distancia del centro, para que juntas hagan el círculo. Lo que no cuadre se va hacia atrás.
- **Una fila, casi un mismo fondo** (dueño): ninguna casa se sale mucho por detrás de sus vecinas, y detrás hay patios y jardines, no césped suelto.
- **Ninguna casa se monta sobre otra** (dueño). La cuña que queda entre dos casas se cierra con un muro de piedra, a ras de fachada. La herramienta se niega a sacar el mapa si dos se pisan.
- En las filas que miran hacia fuera la cuña da a la calle, así que esas casas son menos profundas.
- Cada manzana tiene casas hacia fuera, también hacia las avenidas, y jardín o patio dentro.
- Un color de tejado que manda en cada barrio, y uno o dos edificios que se reconocen de lejos. Cómo se sale uno de ese color está en «Los tejados cuentan cosas».
- Los edificios con mapa propio giran solo por fuera. Por dentro siguen rectos.

**Hecho en los dos barrios (v0.112).** Paredes, muebles, puertas, tejados y magia siguen a la casa a cualquier ángulo, y cada casa se ha llevado a su gente, su misión y su encargo. Antes hubo una calle de prueba, que ya no está en el juego:

![La calle de prueba, dentro del juego](capital/turned-game.jpg)

El plano de toda la colina está en `tools/carto/city.py`: la herramienta reparte las casas por la curva, rellena las cuñas con muro y se niega a sacar el mapa si dos se pisan.

**Qué se pediría al Cartógrafo:** solo el color de la teja.

## Los tejados cuentan cosas

**Idea del dueño (24 de diciembre):** que en cada barrio mande un color, pero que haya tejados distintos. Unos porque su dueño tiene algo menos de dinero, o algo más. Y alguno porque ahí hay algo, y que de verdad lo haya. El mapa se ve desde arriba, así que un tejado es lo primero que se mira.

Para que las dos cosas no se confundan, cada una cambia algo distinto:

| Tejado | Qué cambia | Qué significa |
|---|---|---|
| El normal | El color del barrio, con tonos algo distintos de casa a casa | Nada |
| De menos dinero | El mismo color, gastado; o tablilla y paja | Vive ahí alguien con menos |
| De más dinero | El mismo color, más vivo; pizarra, buhardillas, terraza | Vive ahí alguien con más |
| **De otro color** | **Un color que no es de ese barrio** | **Hay algo, siempre** |

- **El que es de otro color nunca miente**, como los rumores. Si uno falla, se deja de mirar.
- **Pocos:** uno o dos por barrio. No se marcan ni se cuentan en ningún sitio.
- **Tiene su porqué.** Quien vive ahí vino de otro barrio, o lo pintó por algo.
- **El primero,** el taller del fontanero, que da la pista del cuarto escondido de la cloaca. Y un rumor puede nombrarlo por su tejado.

**Puesto en la v0.112:** el oeste es rojo y su casa violeta es la que da al patio escondido; los talleres son pardos y de pizarra, y el tejado verde azulado es el de la Rueda.

El Cartógrafo ya tiene paja, tablilla y pizarra. **La teja solo le sale roja:** hay que pedirle que admita color. De momento la tiñe nuestra herramienta. **Hecho en el Cartógrafo v1036** (`col` en `roofPoly`: un color libre, o `nat`, `red`, `violet`, `blue`, `green`). Probado con nuestros nueve colores: los fríos ganan, los cálidos mezclan demasiado el tono y parecen de retales. Corregido, y vale; sale en la versión siguiente a la v1036. Hasta entonces se queda nuestro tinte (`dye` en `town.py`), y al cambiar se quita.

## Lo que se ve mal hoy

| Qué | Cómo se arregla | Piezas |
|---|---|---|
| Los escalones de la colina son trozos de risco sueltos, y en unos 165 tramos la caída no se ve | Muro de piedra que sigue la curva | Hechas |
| Las escaleras parecen chapa ondulada y van rectas en calles en diagonal | Escalera que sigue la calle | Hechas |
| Entre las casas y la calle quedan triángulos de tierra | Jardines, huertos, patios con losas y porches | Hechas |
| Casi todas las casas son un rectángulo con su tejado | Azoteas, buhardillas, tragaluces, porches y entradas de piedra | Hechas |
| Las casas pegadas se cortan a cuchillo | Casas en hilera: juntas, cortafuegos y alturas distintas | Hechas (v1027), y el chaflán de las esquinas (v1029: `rcnw`, `rcne`, `rcse`, `rcsw`, de 1 o 2 casillas) |
| Suelos que se repiten, farolas de lado, barcas y grúa viejas | Volver a sacar los mapas | Hechas |
| Los edificios grandes son mucho mayores por dentro que por fuera | Más solar: la fundición, la Rueda, el soplador y la casa de pruebas | Es cosa nuestra |
| Ninguna casa tiene piso de arriba | Pisos y escaleras por los que se anda (`pisos.md`) | **Pedidas, después de las hileras** |
| Los sorbos, las llaves del agua, la bomba del sótano, el barro, el vidrio y los arietes los dibuja el código | Pedirlos, pieza a pieza | **Pedidos** (24 de diciembre); la lista, al final («Plan de las piezas de las misiones»). Los arietes se quedan |
| El libro del cinturón y las vistas de frente son provisionales | Cambiarlos cuando lleguen | **Pedidos** |

## Orden

**Antes que lo que queda de esta lista van las zonas de fuera** (dueño, 24 de diciembre): `zonas.md`.

Antes decía que la capital se volvía a dibujar una sola vez. **Lo cambio:** los mapas los saca una herramienta, así que repetirlos es barato. Se puede empezar por lo que ya está sin esperar a las hileras.

1. **El terreno, con las casas ya giradas** (v0.112, **hecho en los dos barrios**). El juego aprende muros en curva, escaleras en cualquier dirección y la regla del pretil: donde lo hay, no se salta. Los dos barrios salen con muros, escaleras, suelos, farolas y barcas nuevos. **Queda** volver a sacar Hollowmere, la cantera, la Subida y las catacumbas, que usan los mismos suelos. Las casas de hoy sirven para esto; no depende de nadie.
2. **Las casas** (v0.113, **hecho en los dos barrios**; plan y resultado al final). Hileras, porches, esquinas, azoteas, jardines y patios, manzana a manzana. Los edificios grandes, con más solar.
3. **Los pisos** (v0.114). Unas diez de las casas que se abren tendrán planta de arriba, y alguna, terraza a la que se sale. Las primeras: la posada, con su cama arriba; la casa que atraviesas para subir, que saldría a la calle alta por el primer piso; y las de Linnet y Sorrel, para que vivan encima de su taller.
4. **Las piezas de las misiones** (v0.116, **hecho**). Lo que hoy dibuja el código, con el arte del Cartógrafo donde gane. Lo que cambia sin parar, como el vidrio blando o los sorbos, seguirá moviéndolo el código sobre su dibujo.
5. **La versión para jugar.** Te doy una sola lista: qué mirar, en qué orden y qué dudas tengo.

**Mientras tanto se piden las piezas de la cloaca**, y así nace ya con su arte, sin pasar por dibujos provisionales.

## Con cuidado

- **Las casas con nombre no se mueven.** Misiones, encargos y gente están puestos por casillas. Solo cambian de sitio los edificios que crecen, y eso obliga a recolocar a sus vecinos y repasar esas misiones.
- **Entre casa y calle seguirá quedando algún hueco,** aunque giren. Que no todos sean un jardín: también leña, tendederos, gallinas, mesas de taberna o el trastero de un taller, según el barrio.
- **Más pretil es menos atajos.** Solo en miradores y zonas ricas, como ya se decidió.
- **Las personas también (Cartógrafo v1035, 24 de diciembre):** lo que llevan va cogido en la mano, de frente y desde arriba. Cambian 82 de nuestras 84 y sus retratos (no los magos). **Dentro desde la v0.113** (`people.cjs`: las listas de siempre, más `foes`, `guild`, `ash` y `town`). **Antes hace falta** que tres puedan ir con las manos vacías (Tam, Nit trabajando y la niña del vidrio): el código les dibuja los brazos encima, y el recorte que les quitaba la pelota (`wipe`) ya no sirve. **Ya está, en el Cartógrafo v1037:** `held: 'none'` en `person`, en vez de `wipe` en `people.cjs`. En esa misma cambian de dibujo, con las mismas medidas y sólidos, el cofre de runa, la palanca, la barra y el apoyo de los conjuros, el farol de la niebla, los faroles de mano y colgado, tiendas, hoguera, sacos, huesos, pinchos y los objetos de los campamentos y del castillo en ruinas: **dentro desde la v0.113.1**, menos el campo de Wenna y el camino de la niebla (sus grietas nuevas siguen ahí con la tierra regada) y la granja de Pell (sus muros nuevos no pegan con la aldea). El único sólido que cambia es el carro volcado de los campamentos: de 1,8 × 2,7 a 1,6 × 2,4 casillas.
- **Los muros han cambiado de dibujo (Cartógrafo v1030):** las mismas medidas, sólidos y nombres, pero cada muro enseña su parte de arriba con su material. **Hecho en la v0.113:** los dos barrios y los edificios con mapa propio (`halls.py`), por dentro y por fuera los mismos muros.
- **El rendimiento.** Con las casas giradas (v0.112) el barrio oeste va a 180 imágenes por segundo y los talleres a 104, con el ordenador ocupado; antes los talleres iban a 60. Con las casas nuevas (v0.113): 236 el oeste y 126 los talleres, con el ordenador tranquilo, así que no se comparan del todo.

## Plan de las casas (v0.113)

Propuesto y aprobado el 24 de diciembre. **Construido en los dos barrios** (`tools/carto/homes.py`). La prueba con dos manzanas: `capital/houses-west.jpg` y `capital/houses-works.jpg`.

**En qué cambió al construirlo.** El soplador no se movió, solo creció hacia atrás. Los toldos no se pisan tampoco en las casas que se abren: van al lado de la puerta, con su género debajo. Las tejas de color son ya las del Cartógrafo (v1038), sin teñir por nuestra cuenta.

1. **Ninguna casa es una caja.** Seis formas que se reparten: entera, en L con patio, con la parte de atrás más baja y terraza encima, con un lado en azotea, toda azotea, y de esquina (cuatro aguas y chaflán). De una a tres alturas; las altas dan sombra a los tejados de al lado.
2. **La entrada se ve.** Escalones de piedra, porche de madera o toldo de tienda, y alguna solo con su puerta. Salen una casilla a la calle. En las cerradas el porche y el toldo no se pisan; en las que se abren, sí, y su tejadillo se quita como el tejado.
3. **Cada casa tiene su trozo de atrás:** huerto, jardín, patio, taller o corral, según el barrio y el dinero.
4. **Adiós a las tiras de tierra** en los cabos de las manzanas: acera de losas, con macetas, cajas y bancos.
5. **El dinero se lee.** Cuesta arriba, más pisos, piedra y azoteas con mesa; abajo, madera, leña y gallinas.
6. **Un patio de vecinos por barrio,** al que se entra por un pasadizo, con pozo, ropa tendida y gente que habla (rumores).
7. **La avenida de los árboles** es un paseo, con su camino en medio.
8. **Los edificios grandes:** la fundición pasa de 13×9 a 13×14, con nave, taller de modelos, horno y patio de carga; el soplador, de 10×8 a 10×14, de calle a calle, con patio. La casa de pruebas crece hacia arriba, porque a los lados tiene la cantina y detrás el muro de la terraza. La Rueda crece cuando se haga por dentro.
9. **Las casas con nombre no se mueven.** Las diez que tendrán planta de arriba salen ya con su altura y su terraza, para no rehacerlas en la v0.114.

La avenida de la muralla de fuego, el patio de los hornos y los tejados que avisan (la casa violeta y la Rueda verde) siguen igual.

## Plan de los pisos (v0.114)

**Aprobado por el dueño y construido (v0.114, 24 de diciembre).** El código está en `world/homes.gd` y las palabras en `data/home_data.gd`; las plantas las dibuja `tools/carto/upper.py`. Muestra de cinco casas, con piezas que el Cartógrafo ya tiene: `capital/upstairs.jpg`. Cómo funcionan los pisos en un mismo mapa: `pisos.md`.

**La idea.** Subes andando por la escalera, sin cargar nada. Arriba se ve cómo vive cada uno, y lo que hiciste en las misiones se nota también ahí. No hay que subir a todas: cada casa tiene una cosa que ver, y nada se marca.

**Once casas, doce plantas de arriba, cinco azoteas.**

| Casa | Arriba | Por qué subir |
|---|---|---|
| Posada | Pasillo, cuarto de huéspedes, el de Berta (cerrado), despensa y el tuyo, sobre la chimenea; azotea con mesa | Tu cama pasa a estar en tu cuarto, y se duerme en ella. Antes de las farolas está cerrado. Una balda guarda un recuerdo de cada encargo. En la azotea se sientan dos a hablar (rumores) |
| Casa de la cuesta | Un cuarto con puerta a la calle alta | Es el paso. Abajo, su fondo es el muro de la terraza; se sale por el piso de arriba, a ras de la calle alta |
| Ines, sastre | Su cuarto, con la rueca; azotea con telas tendidas | Su azotea toca la de al lado: se salta de una a otra |
| Wick, farolero (la casa abierta de al lado, hoy sin dueño) | Dos camas; azotea desde la que mira sus farolas | La cama pequeña es la de Nit. Si lo acusaste, está hecha y vacía: duerme en la fundición |
| Campanario (tres plantas) | El cuarto de Aum y, encima, las campanas, abierto a los lados | Tocar la campana tú (abajo) |
| Lorne, libros | Sala de lectura con un sillón | Dos papeles nuevos; uno, medio plano de la ciudad de antes de construirla |
| Hanna, panadera | La masa, que sube al calor del tiro del horno; azotea | Oficio, y otra azotea |
| Sefa, herbolaria | Desván con hierbas colgadas | Tarros de agua de la fuente con su fecha, cada uno más turbio: pista de la cloaca |
| Linnet, tejedora | Su cuarto, encima del telar | Dos sillas: la otra es la de Osanna, que venía los domingos a oírla tejer. Si el telar calló, la de Linnet mira a la pared |
| Sorrel, cuchillera | Su casa y una azotea sobre la muralla | Si cerró, los muebles están tapados con sábanas |
| Corm, carpintero | Medio altillo con la madera a secar, abierto sobre el taller | La primera galería: desde arriba se ve lo de abajo. Sirve de prueba para la Rueda y los aventureros |

**Se quedan altas y sin planta:** la lonja y los baños (techo alto), el cuartel (hasta que los guardias actúen en la capital) y la Rueda (tendrá mapa propio).

**La campana.** Aum ya lo dice: una para la puerta, dos para el mercado, tres para fuego, y cuatro no se han tocado nunca. Tocas las que quieras.
- **Una o dos:** la gente comenta. Suena con la voz de tu elemento en los dos barrios.
- **Tres:** salen con cubos. Si no hay fuego, bajan tu fama y la paciencia de Aum, que te cierra la escalera un buen rato.
- **Cuatro:** todos callan, y las farolas de los dos barrios se encienden con el color de tu campana, un anillo de la colina tras otro (no por calles: es lo que el maestro de la Orden prefiere que no cuentes). El color dura un día. Nadie sabe por qué; los dos maestros de gremio, algo más de lo que dicen. Es la primera señal del círculo de la ciudad (`capital.md`), sin explicarlo. Una vez.
- Antes del encargo de Ottar cuelga la campana vieja, rajada: suena mal y no hace nada de esto.

**Entrar en casa ajena** no baja el karma ni hay nada que robar: quien vive ahí te suelta una frase la primera vez. Con el barrio en contra, las escaleras están cerradas.

**Lo que hay que enseñarle al juego:**
- Pisos en casas giradas a cualquier ángulo (la de prueba está recta). Es lo más gordo.
- Una puerta de arriba que da a la calle sin caída (la casa de la cuesta).
- Saltar de una azotea a otra.
- Tres plantas, y la galería.
- Que lo que conjuras y las marcas del suelo tengan piso. Hoy una hoguera hecha arriba saldría abajo.
- Repasar las dos misiones que pasan por estas casas: los rastros de las farolas y el barrio que se calla.

**Orden:** primero el motor con la casa de la cuesta y Sorrel; después la posada, Ines, Wick y el campanario; al final las otras cinco y las consecuencias.

**Al Cartógrafo no hace falta pedirle nada.**

## Plan de las piezas de las misiones (v0.116)

**Montadas el 24 de diciembre** (Cartógrafo v1045; `tools/carto/quests.cjs` las saca y `godot/world/quest_art.gd` las coloca). El grupo 6, el libro de cuentas de frente, llegó el último y también está.

Lo que ha salido distinto del plan:
- **Lo que bebe un sorbo se le ve por dentro** y va cambiando de color según lo que bebe. El Gran Trago sale por la reja más despacio, para que se vea.
- **El barro** cae en los doce trozos de verdad. Las grietas siguen la línea que trae cada trozo.
- **Lo que sujeta** la rueda y la grieta tiene silueta propia, con la textura del Cartógrafo. Puestas en rectángulos parecían alfombras.
- **El dueño de cada grifo** se dice con chapas de latón, y ya no con las marcas del libro de cuentas.
- **La noria** va lisa y con su caja, su eje y una tapa de hierro por donde el giro se va bajo la calle, hasta el taller. En el molino, el eje atraviesa el muro.
- **El último soplo de Ilvo** acaba en la silueta exacta del cristal terminado.
- **El libro de cuentas** pasa las hojas de verdad, con lo escrito en las dos caras, y su luz es la de la vela de la mesa.

**Aprobado por el dueño y pedido el 24 de diciembre** (`para-cartografo-misiones-capital.md`, en la carpeta del Cartógrafo). Del sorbo llegaron antes tres bocetos (`capital/sip-sketches.jpg`) y el dueño eligió el **A, el charco que se alza**; se le ha pedido con la luz por todo el cuerpo, el borde más claro, la boca azul muy oscura y las gotas sueltas aparte. Cómo se ven hoy: `capital/quest-pieces.jpg`. Medidas en casillas. Todo visto desde arriba, con el suelo transparente, cada parte que se mueve en su imagen y sin brillos pintados.

![Lo que hoy dibuja el código](capital/quest-pieces.jpg)

### Se pide

| | Pieza | Medida | Partes y estados | Cómo tiene que verse |
|---|---|---|---|---|
| 1 | **Sorbo** | 0,8 | Cuerpo, y aparte lo que ha bebido (en gris: el color lo pone el juego). Boca cerrada, abierta y bebiendo. Congelado. Tres cuerpos distintos | Agua oscura que se ha puesto en pie, con una boca redonda en medio, de lamprea. La luz bebida se le ve por dentro. **Primero dos o tres bocetos, para que elija el dueño** |
| 1 | **Gran Trago** | 2 | Las mismas, y a medio pasar por la reja | El mismo bicho de muchos bebidos: se le ven otras bocas dentro. No un sorbo ampliado |
| 1 | Lengua | Tira de 0,2 | Se repite a lo largo | Va del bicho a la luz |
| 2 | **Barro de la campana** | Redondo, 3,4 | Doce trozos, cada uno en su imagen y ocupando su doceavo por el borde; la línea de su grieta en los datos; cascotes | Un molde de barro cocido con flejes, con el hueco del cuello en medio. Los trozos, desiguales: hoy parece una chapa de botella. Donde falta uno se ve lo grueso que es |
| 2 | Foso de la fundición y su viga | 6; viga de 7 | Foso; viga con polea aparte; mesa de hierro aparte | Brocal de piedra, pared que baja a oscuras y escala |
| 3 | **Cristal del farol** | 1,4 × 1 | Vidrio claro sin color; lo que deja cada elemento, aparte (diez) | Tumbado, con cuello de latón, panza y boca. Hoy parece un caramelo envuelto |
| 3 | Bandeja de cenizas, dos caballetes y la cuna de la ventana | 1,8 × 2,4 (era 1,8 × 1,4 y los dos cristales no cabían: **cambiar su sólido en `glass`**); 0,6 × 0,9; 1,4 | — | Hierro y madera de taller |
| 4 | **Llave del agua** | 1,7; el brazo sale 1,6 del centro | Aro de piedra con su canal vacío; brazo aparte; eje aparte | El agua del canal la pone el juego. El brazo, de madera gastada por las manos |
| 4 | Cerrojo de la llave de en medio | 0,8 | Palanca aparte, varilla aparte | De hierro, en la pared |
| 4 | **Lo que sujeta** | 1 a 1,5 | Tierra, hielo, planta, acero y arena, tres variantes de cada | Trozos que se encajan. Sirven para la rueda y para la grieta del sótano |
| 4 | Molino | Boquete, 2,4 × 2; tablas para una puerta de 1 y de 2 | Boquete reventado desde abajo; suelo nuevo encima; tablas cruzadas; sello de plomo con una torre; papel clavado | |
| 5 | **Bomba del sótano** | 1,7; palanca de 3 | Palanca aparte | Grande y vieja. La de achique que ya tiene es de una casilla |
| 5 | Tubería con su grifo | Tira de 0,3; grifo de 0,6 | Por un camino, con codos y juntas; rueda del grifo aparte | Cobre viejo, dentro de un surco del suelo |
| 5 | Pila | 2,4 × 1,1 | Vacía | El agua la pone el juego |
| 5 | Grieta | Tira de 0,8 | Por un camino | Losas levantadas y negro debajo |
| 5 | Chapas de los seis talleres | 0,5 | Campana, copa, teja, telar, alambre y cuchillo | Para saber de quién es cada grifo |
| 6 | Libro de cuentas de Osanna, de frente | Pantalla completa | Mesa, libro abierto y hoja que pasa | De la misma mano que el espejo y la estantería del Archivo. **Va el último** |

### Se queda como está

- **Los arietes:** pasaron tres revisiones y se ven bien.
- **Los hornos de Madda y la casa del alambre:** sus piezas ya están dibujadas a su manera, y encajan.
- **Lo que no para quieto:** el vidrio blando, el bronce fundido, los rastros de las farolas, los tintes, los chorros de la fuente y el humo.

### Es cosa nuestra

- La noria: bordes sin dientes de sierra, y una caja para el engranaje, que hoy no mueve nada.
- El último soplo de Ilvo acaba en la forma exacta del cristal terminado. Hoy cambia de golpe.

**Orden:** el Cartógrafo está con la roca de la cantera. Cuando la acabe, esto, y luego el resto de la cantera. Mientras lo dibuja, aquí se monta el mapa de la cantera, que con la roca ya se puede.
