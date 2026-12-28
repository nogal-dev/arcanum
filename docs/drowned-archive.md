# El Archivo Anegado (diseño del 22 de diciembre; aprobado por el dueño)

Esquema: `test/archive/plano.png`.

## El lugar

La biblioteca de los monjes del Archivo, al final de Saltmarsh, que se hunde con la marisma. Cada año subían los libros un estante más. Gobernaban el agua con compuertas, y la marea entra y sale por debajo. Un día dejaron de subir libros. Uno se quedó abajo leyendo.

## La mecánica: el nivel del agua

La Aguja va de girar, la Forja de calor, Stoneheart de peso, esta de **nivel**. El suelo tiene alturas (las que ya hay, 0 a 3) y el agua sube sobre ellas: igual o por debajo del suelo, seco; un nivel por encima, vadeas (lento y empapado); dos o más, hondo: no se pasa, pero lo que flota sube.

La marea sube y baja sola. **Una sala con la compuerta abierta la sigue; si la cierras, se queda como está.** Los puzles son atrapar la marea en el momento justo. Con agua es directo: conjurarla llena la sala, absorberla la vacía.

Cada sala lleva en la pared una marca de los tres niveles, y las compuertas dicen siempre qué sala es la suya. El nivel es de cada sala, nunca de todo el edificio.

## El recorrido: una planta partida

| Paso | Qué hay | Sin agua | Con agua |
|---|---|---|---|
| 1. El escritorio | Una balsa de estantes al pie de una galería alta | Cierras la compuerta con la marea alta: la balsa te deja arriba | Llenas la sala |
| 2. Los depósitos | El sótano inundado, única unión entre las dos mitades | Pasas con la marea baja, de estante alto en estante alto; la corriente arrastra a quien pille abajo | Absorbes y vacías un tramo |
| 3. Las esclusas | Una barca de los monjes con el contrapeso del portón, tres salas más abajo de donde hace falta | Como un barco en un canal: igualas el agua de dos salas, abres entre ellas, la barca pasa; cierras y subes la siguiente | Llenas y vacías cada sala tú, y empujas la barca con una ola |
| 4. Los estantes que flotan | Una sala honda; con el agua alta, los estantes se empujan con las manos, también de lado | Los colocas, bajas el agua y se posan como escalones. Botón en el suelo, al entrar, para que vuelvan solos a su sitio | Mueves los estantes con olas y chorros |

Escarcha, en cualquier sala: hiela el agua y se anda por encima (movimiento general, no secreto).

## El secreto: el espejo empañado (vapor; aprobado por el dueño el 22 de diciembre)

En los baños de los monjes hay un espejo grande, una bañera vacía y las tuberías rotas: ya no sale agua caliente. **Vapor** lo empaña y aparece lo que alguien dibujó con el dedo, como en el espejo de un cuarto de baño: cuatro signos, con puntos que dicen el orden. En la estantería de al lado, nueve libros llevan signos así en el lomo. Tirar de los cuatro en ese orden la aparta, y detrás está el cofre que ya tiene esta mazmorra (Resonancia). Los signos y el orden cambian en cada partida. **Desde la v0.104 los dos se miran de frente, a pantalla completa** (`vista-de-frente.md`).

- **Los demás** enseñan algo: el agua resbala, la escarcha lo cubre entero de blanco y no se lee, el fuego lo seca.
- Indicio de siempre: tu aliento empaña un trocito, abajo en el medio, y asoma un libro abierto dibujado con el dedo. Ningún trozo de signo.

Descartado: un libro con las páginas pegadas que el vapor despegaba (el dueño no lo conocía: una solución que hay que saber de antes no sirve).

## El Archivista Abisal

No lleva coraza (ya la llevan la Madre Forja y el Stoneheart): **se esconde en el agua.**

- Con la marea alta va por debajo; solo ves su sombra y las olas que manda. Tú, de estantería en estantería.
- Con la baja sale. Dos compuertas en la sala: si las cierras con el agua baja, se queda varado y recibe mucho más.
- Va a abrirlas. Defiéndelas o cierra la otra.
- Al final rompe las compuertas: la marea va deprisa, las estanterías flotan y son balsas.
- Sigue enseñando la forma ola.

## Lo que se conserva

La página de Thessaly (contrato de la Orden), en los depósitos, junto a lo que dejó el erudito que no volvió. Las criaturas son las suyas desde la v0.166: ermitaños de tintero y de depósito, ranas de papel, serpientes de pergamino, pulpos lectores y peces pluma (`criaturas-nuevas.md`).

Las esclusas del paso 3 las confirmó el dueño el 22 de diciembre.

En reserva: una noria movida por el agua. Se cambió por las esclusas porque se parecía a los molinos de la Aguja, pero el dueño la ve fácil de entender: sirve para otro sitio con agua que corra.

## Construcción

1. La primera mitad: el agua, el escritorio, los depósitos, la nave y el atajo. **Hecho en la v0.91**, con arte provisional.
2. La segunda mitad: las esclusas, los estantes que flotan con su botón, y los baños con el espejo. **Hecho en la v0.93**, con arte provisional.
3. El Archivista y su sala. **Hecho en la v0.94**, con arte provisional.
4. Pedir las piezas al Cartógrafo. **Listas, sin montar en el juego:** suelos, muros y niveles (v1000), estanterías (v1003), mecanismos (v1005), el canal (v1006) y los baños (v1007; el espejo, la estantería y la bañera, desde arriba, **ya puestos en la v0.104**), y el Archivista con su sala (v1010). Las escenas de frente (espejo, estantería, signos y libro) llegarán como archivos sueltos. Su rastrillo (`archivePortcullis`, 4,8 de ancho) quizá sirva también para los atajos de la mina, que esperan una reja en pie. Las instrucciones están en su carpeta, `instructions/drowned-archive.md`.

Decidido al construir, abierto a cambios cuando se juegue:

- La marea dura 21 segundos: 8 baja, 3 subiendo, 7 alta, 3 bajando. La campana la llama.
- El escritorio tiene dos soluciones: con la compuerta abierta la corriente separa las balsas, y al cerrarla se alinean como un puente; o te subes a una con la sala seca y esperas a que el agua te levante.
- En lo hondo el agua te devuelve al último sitio seco y quita un 10 % de la vida. No mata.
- Las criaturas del Archivo nadan: con la marea alta llegan a tu altura, y varadas van despacio.
- La página de Thessaly está en el estante alto del sur, con lo que dejó el erudito.
- El canal: la marea solo llega al primer tramo y sube la barca hasta el segundo; el último lo llena un manantial, un nivel por encima de cualquier marea. Una compuerta entre aguas desiguales no abre: el torno deja pasar el agua hasta que se igualan.
- Si dejas abiertas las esclusas de atrás, el agua del manantial se va al mar y la última nunca se iguala.
- Los estantes, sueltos y a flote, se vuelcan si los pisas (las balsas del escritorio van atadas). Por eso hay que bajar el agua. Solo encajan de una forma: el largo de atrás no pasa por el lado este.
- El Archivista: bajo el agua solo le llega el rayo, y a la mitad. Asoma para mandar cada ola, y ahí se le puede dar. Las olas pasan por encima de todo; se esquivan apartándose o con un impulso.
- Varado recibe un 60 % más. Suelta la rueda si le quitas de golpe una parte de la vida, cada vez mayor, así que acaba abriendo; esa rueda queda atascada 11 segundos.
- Con las dos compuertas cerradas en marea alta el agua se queda, y él debajo. Absorberla lo deja varado con cualquier marea: es la vía directa del agua.
- Con el agua helada, rompe el hielo desde abajo y tarda en volver a esconderse.
- No sube a las estanterías: desde arriba se le ataca con ventaja, pero su magia llega.
- Por debajo del 35 % de la vida rompe las compuertas, y la marea va casi el doble de rápida.
- El espejo no sale en la rueda de conjurar hasta que pruebas algo en él, como el canal roto de la Forja. También vale un hechizo de vapor lanzado al cristal.
