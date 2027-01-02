# Las rodadas (aprobada, 29 de diciembre)

**Del dueño:** entre la cantera, Las peñas, el último bosque y la ceniza había un hueco en el mapa del mundo. Quiere que haya algo, porque por ahí pasa la ciudad de acero y no puede ser todo montaña. Solo el diseño: no se construye todavía. El dueño ha repasado los once sitios y le valen, con dos cambios suyos: la ciudad es una fortaleza ancha, no un tren, y el sitio 9. Las dos misiones, aprobadas también. Cómo queda después, aprobado también. El nombre es provisional.

![El plano](zonas/rodadas-nueva.jpg)

**Dibujada de nuevo el 2 de enero de 2027,** para cerrar los huecos del mapa agrandado (`tools/planos/zonas/rodadas_nueva.py`; **aprobada, con sus sitios nuevos, el mismo día**). 272 × 339 casillas. Todo lo de antes sigue igual, **50 casillas más a la derecha**; lo nuevo son 50 por la izquierda, 59 por abajo y 12 de roca por la derecha. Las medidas de abajo y los dibujos de los finales (`rodadas.py`, `rodadas-despues.jpg`) son los del plano viejo: súmales 50. Toca la cantera, Las peñas, el último bosque, la ceniza, Tierra y la carretera vieja. Los sitios nuevos:

- **La piedra sin comprador,** en (42, 61) (del dueño, que hubiera un sitio donde apilaron piedra para la ciudad; el detalle, de Claude). Cinco filas de bloques cortados que se quedaron allí cuando la mina cerró, hace veinte años, y nadie volvió a vender. Con musgo y arbolillos. **De las filas de la derecha faltan bloques** y la hierba de debajo sigue pálida: hasta ahí llega el brazo de la ciudad, y se los fue llevando. El resto no lo alcanza, y por eso muerde el monte. En «Piedra a bordo», la primera carga puede salir de aquí, sobre los rodillos que quedan camino del muelle.
- **El hueco entre los bloques** (el secreto; propuesta de Claude). La pila más grande está hueca y la cierra un bloque sobre rodillos, que se aparta con las manos. Dentro, una mesa, un taburete alto y otro bajo, y una partida a medias con tuercas y monedas. No hay polvo y una taza está templada. **Son los dos guardas del túnel viejo,** la orca y el gnomo: delante de la gente no se hablan, y de noche vienen aquí por turnos de ronda a jugar. Si vas de noche, los pillas riéndose. Si no lo cuentas, te dejan pasar al túnel cuando quieras (una quinta manera). Si lo cuentas en la ciudad, los cambian de puesto y dejan de verse. Explica los finales de abajo: por qué luego comparten caseta, y por qué entraron juntos.
- **El apeadero,** en (101, 137) (propuesta de Claude). Un tejadillo, un banco y una campana junto a donde se para: aquí subía la gente de Hollowmere y de la cantera cuando la ciudad aún trataba con ellos. En el poste, nombres rayados de los que se fueron con ella; algunos tienen una segunda raya, la del día que volvieron.

**Qué es:** el trozo oeste de las tierras del acero (`mundo.md`): el valle por donde la ciudad de acero y vapor sale de un túnel, se para junto a la cantera y entra en el otro. 210 × 280 casillas, esquina (180, -280) en las cuentas de `costuras.md`; sus diez últimas filas solo existen al este, encima de la ceniza. Altura 3, como la cantera; baja a 2 en la vaguada. La mazmorra del acero no está aquí, sino en la parte grande, al otro lado del anillo.

## Cómo casa

| Lado | Qué hay |
|---|---|
| Cantera | Abierto. El sendero que ya sale por su borde este, en y 85, sigue aquí, y sus cuatro lomas se completan a este lado |
| Las peñas | La misma montaña a los dos lados; abajo del todo, arbolado |
| El último bosque | Su bosque sube por la vaguada. El sendero entra por x 20 de su mapa y se junta con el de Las peñas |
| Ceniza | Montaña que no se sube. No hay paso, como está decidido |
| Camino de la piedra | Montaña, con el segundo túnel por dentro |
| Tierra | El anillo, cerrado, con el primer túnel |

La «vía de mineral abandonada» que iba a salir de la cantera hacia el este (`zona-cantera.md`) pasa a ser este sendero.

## Los sitios

1. **Las rodadas.** Una franja de 48 casillas de ancho, con los surcos de las orugas a los dos lados y charcos. En esa franja no queda nada en pie.
2. **Donde se para.** Un día de cada cuatro está aquí, y ocupa medio valle: es una fortaleza de 52 casillas de ancho y 80 de largo, no un tren (dueño, 29 de diciembre; `ciudades.md`). **Se oye venir:** campana en el túnel, el suelo tiembla y las criaturas se apartan. Hay un minuto para salir de los surcos: lo que se quede, tú o una criatura, lo aplasta. Al principio del juego solo la ves desde abajo: no se sube sin que te llamen.
3. **El muelle de carga.** Lo hicieron los canteros a la altura de la cubierta. Lleva veinte años vacío. Cuando la cantera vuelve a trabajar, se usa.
4. **Los bocados.** Como nadie le vendía piedra, la arrancaba ella del monte: huecos cuadrados. Si le vuelven a vender, no hay más.
5. **El túnel nuevo,** de hace veinte años, con puerta de hierro. Se abre solo para ella. Los dos túneles son tan anchos como ella.
6. **El túnel viejo,** de hace sesenta. **Dos guardas,** una orca de los hornos y un gnomo de las calderas, cada uno en su caseta a un lado de la boca. No se hablan. Valen las tres maneras de pasar que ya estaban (`ciudades.md`), y una cuarta, la chapa de la cuadrilla (`zona-carretera.md`); a escondidas es entrar pegado a ella antes de que cierren.
   - **Se mira de frente** (la vista de frente de esta zona): arriba, la fecha tallada, la misma noche de Vegahonda. En el túnel nuevo, la del derrumbe del camino de la piedra.
7. **El agujero ciego.** El segundo túnel lo empezaron aquí, y se les vino encima. Dentro, un diente del taladro roto y **tres nombres rayados en él,** los de quienes murieron. La ciudad nunca los contó, y es otra prueba para la misión grande.
8. **La chatarra.** Lo que suelta: ruedas altas como una casa, planchas. Viven criaturas. El sitio del erizo de roca que lleva chatarra entre las púas (`gremios-historias.md`).
9. **El apartadero viejo** (cambio del dueño, 29 de diciembre: una fortaleza no cabe girando). Durante cuarenta años entraba y salía por el mismo túnel, y nunca giraba: **pasaban el motor de una punta a la otra** y salía por donde había venido. Costaba días y mucha gente, y por eso hizo el segundo túnel. De Claude: lo llevaban en cuatro trozos, un horno cada vez, por este ramal, y quedan los dos tornos que tiraban. Hace veinte años que no se usa, y ha vuelto una hierba rala y descolorida, del mismo tono que el resto del valle: **así se ve lo que pasaría si se parase.** Dentro acampa el chatarrero. Es donde un día se hace la casa con tu dinero (`asentamiento.md`).
10. **La granja aplastada.** Lo que pisó la primera noche, hace sesenta años. Las paredes y hasta una sartén, planas en el suelo. Los de dentro se habían ido, asustados por los golpes en la montaña. Eran los abuelos de Gerda, la pastora de la cantera.
11. **La vaguada.** La bajada al bosque, entre árboles.

## Quién sabe qué

Los canteros conocen la ciudad de siempre: la oían pasar y le vendían piedra. Lo que no supieron es que los golpes de hace veinte años eran un túnel, porque creían que seguía saliendo por el viejo. Así sigue valiendo lo aprobado en `ciudades.md`. **Al construirla,** que Thora o Dunstan hablen de ella: hoy no la nombra nadie.

## Misiones

Secundarias; la grande es la de la ciudad.

- **«Lo que se cae».** El chatarrero tiene el carro atascado en un surco y suena la campana. Él no lo suelta: lleva dentro lo de todo el año. Lo sacas a tiempo con las manos o con magia; o lo sacas a él a rastras, y pierde el carro y te lo echa en cara; o muere. Si vive, es quien te vende hierro para tu pueblo.
- **«Piedra a bordo».** Con la cantera trabajando, Thora quiere volver a venderle a la ciudad, y Berit no, por lo del monte. Llevas la primera carga al muelle y hablas con quien compra. Si hay trato, se acaban los bocados y la cantera gana dinero, pero tiembla más, porque la ciudad para más rato. Si no lo hay, **la ciudad se come el muelle** (dueño, 29 de diciembre): es todo de piedra ya cortada y nadie va a traerle más, así que se para al lado como siempre y lo recicla entero. Vuelves otro día y quedan el hueco y la grúa tirada, y ya no hay dónde volver a venderle. Berit: «¿Ves? Se lo iba a llevar igual».

## Criaturas (aprobadas por el dueño, 29 de diciembre, y enviadas al Cartógrafo: `zonas/pedido-rodadas-criaturas.md`)

**Cambios del dueño, 30 de diciembre** (por el Cartógrafo; mandan sobre el pedido):

- **Dos dibujos por criatura, para no cansar, salvo en los jefes.** Hacen exactamente lo mismo. Si lo que lanza es una pieza, lleva el material de su dueño (tuercas de acero o de bronce), pero cuenta como el mismo ataque y da la misma maestría. Es la misma criatura en el bestiario.
- **Elegidos:** urraca, coraza de chapa o coleccionista; tejón, plancha doblada o chapa ondulada; hormiga león, hierro o bronce; caracol, bola de cobre verdoso o caldera tumbada.
- **Las trampas de los enemigos normales siguen las reglas de las tuyas:** dan si estás dentro, y no te persiguen.

Algo más duras que las de la cantera. En el lado oeste, las de piedra de la cantera, y algún erizo de roca con chatarra entre las púas. Lo nuevo es de acero y vapor, y **todas viven de lo que la ciudad tira.** Los dibujos los hace el Cartógrafo a partir de esto. Tamaños en casillas; vida y daño, para empezar (el bruto de piedra tiene 70 y 14). Todas se ven desde arriba, sin sombra ni brillos: la luz del farol, el vapor y el polvo los pone el juego.

**Dibujos aprobados** (dueño con el Cartógrafo, 30 de diciembre): urraca, tejón, hormiga león y caracol, dos diseños de cada una. **Ya se pueden exportar** (Cartógrafo v1174): `rutMagpie`, `rutBadger`, `rutAntlion` con su foso `rutPit`, `rutSnail` y las piezas sueltas `rutScraps`. Los clips, sus tiempos y qué da `parts()` están en `rut-creatures.md`, en la carpeta `instructions` del Cartógrafo. También los trozos que sueltan el tejón y el gólem yunque (v1175): con `chipped: true` se pintan sin ellos; las piezas sueltas son `cornerRust` y `cornerRibbed` de `rutScraps`, y `shoulder`, `corner` y `horn` de `forgeCastings`; `parts().shed` dice de dónde salen y dónde caen. **Lo que suelta no le vuelve a salir:** se queda con el dibujo roto hasta que muere.

**Las tres que faltaban, también aprobadas y listas** (dueño con el Cartógrafo; v1176, `para-arcanum-v1176.md` y `instructions/rut-beasts.md` de su carpeta), dos diseños de cada una: `rutClearer` con su autómata `rutDriver` y su ola `rutWave`, `rutRam`, y `rutWorm` con `rutHole` y los siete `rutRings`. Al volcar, el quitapiedras cae una casilla a su derecha (en espejo, a la izquierda): el juego elige el lado libre. El vapor, el polvo, las chispas y el agua los hace el juego.

| Criatura | Enseña | Tamaño | Vida | Daño | Dónde |
|---|---|---|---|---|---|
| Urraca de tuercas | Acero y orbe | 1 de largo, 1,6 con las alas abiertas | 45 | 11 | La chatarra, en grupos de tres o cuatro |
| Tejón de plancha | Acero y escudo | 1,4 | 100 | 16 | Madrigueras bajo las planchas, de uno en uno o en pareja |
| Hormiga león de virutas | Acero y trampa | 1,2 ella; el embudo, 4 de ancho | 80 | 18 | Montones de virutas al borde de la chatarra |
| Caracol de caldera | Vapor y canalización | 1,3 | 70 | 9 cada medio segundo | Los charcos calientes de los surcos |
| Quitapiedras | Acero y ola | 2 de ancho, 2,4 de largo | 150 | 20 | Dentro de la franja, uno por cada surco |
| **Carnero de vaho** | Vapor y aura | 1,6 de largo | 90 | 14 la embestida, 4 cada medio segundo la nube | Tumbados en los surcos calientes, de dos en dos o de tres en tres |
| **Lombriz de aros** (la pesada) | Acero y órbita; vapor y trampa | 9 de largo y 1,2 de grueso; asoma 4 | 260 | 16 los aros, 20 el chorro | Bajo los surcos, sola; cuatro en el valle |

**Ninguna es única (dueño, 29 de diciembre):** un bicho que ves por ahí no puede salir en un solo sitio ni acabarse con un final. Eso se queda para los jefes. Salen aquí por primera vez, y viven allí donde haya lo que necesitan:

| Criatura | Dónde más |
|---|---|
| Urraca de tuercas | Todas las tierras del acero; sueltas, en el camino de la piedra |
| Tejón de plancha | Las tierras del acero y el camino de la piedra, donde haya chapa tirada |
| Hormiga león de virutas | Las tierras del acero, que es lo más grande que hay de chatarra |
| Caracol de caldera | Las fuentes calientes de la ceniza (allí, con cascos de caldera de la Forja), las tierras del acero y la costa del vapor |
| Quitapiedras | Todos los surcos de las tierras del acero, y el camino de los convoyes |
| Carnero de vaho | Las tierras del acero y la costa del vapor: el rebaño se ha ido repartiendo por los surcos en sesenta años |
| Lombriz de aros | Bajo todos los surcos de las tierras del acero, los túneles y la costa del vapor |

**Los finales las mueven de sitio, nunca las quitan del juego** (cada una lo dice abajo). Si la ciudad se instala en la costa del vapor, es allí donde hay más de todas.

### Urraca de tuercas
- **Aspecto:** una urraca del tamaño de un perro mediano, negra y blanca, con brillo azul en la cola. Algunas plumas de las alas son tiras de chapa, metidas entre las suyas. En el pico, asomando por delante para que se vea desde arriba, una tuerca del tamaño de un puño.
- **Ataque:** coge una tuerca del suelo, sube, la aguanta 0,7 segundos con las alas abiertas y la suelta de una sacudida hacia ti. La tuerca se queda en el suelo.
- **Cómo se pelea:** sin tuerca no hace nada, y tiene que bajar a por ella. Ese es tu momento.
- **Si le pegas con la tuerca en el pico, se muerde la lengua** (dueño, 30 de diciembre): se le cae y se queda aturdida un rato.
- **La avispada** (dueño, 30 de diciembre; `enemigos-que-aprenden.md`): si la tuerca te da, rebota y le vuelve al pico. Propuesto: si la esquivas, cae detrás de ti y tiene que ir a por ella; si la paras con el escudo, cae a tus pies.
- **Al pegarle suelta tres trozos de chapa** que conducen el rayo (dueño, 30 de diciembre; la regla, en `entorno.md`): uno gris y uno marrón de las alas y uno azul de la cola. Caen a una o dos casillas, y desde entonces se le ve el hueco.
- **Posturas:** andando a saltitos, picoteando, volando con tuerca y sin ella, el lanzamiento. La tuerca, aparte. Dos o tres versiones, con las chapas en sitios distintos, porque van en grupo.

### Tejón de plancha
- **Aspecto:** un tejón ancho y bajo, con su cara de rayas blancas y negras. Lleva a la espalda una plancha curva y oxidada, con remaches y un borde doblado, sujeta por los años que lleva durmiendo debajo. Uñas largas, llenas de tierra.
- **Ataque:** se pone de pie, coge la plancha con las dos patas y la planta delante. Aguanta así dos segundos: lo que le tires de frente no le hace nada. Luego rasca el suelo 0,6 segundos y carga con ella: tres casillas en línea recta, y te empuja.
- **Cómo se pelea:** por los lados o por detrás. El rayo pasa por el hierro y le da igual. Si le esquivas la carga, cae de espaldas con la plancha en la cara, la empuja, rueda hasta quedar a cuatro patas, se mete debajo y se gira (aprobado por el dueño con el Cartógrafo, 30 de diciembre; sustituye al segundo y medio sin ver).
- **Cuánto dura:** en el dibujo, unos 6 segundos desde que falla hasta que vuelve a encararte; la velocidad se ajusta al montarlo. Propuesta de Claude: unos 4, porque tiene poca vida y en 6 muere siempre a la primera. Se aceleran tramos enteros, sin saltarse fotogramas del giro.
- **Posturas:** a cuatro patas, de pie con la plancha delante, cargando, y la caída entera hasta ponerse otra vez debajo. La plancha, en pieza aparte.

### Hormiga león de virutas
- **Cambiada por el dueño el 30 de diciembre** (nos lo pasó el Cartógrafo; los números son de ejemplo y se ajustan al construirla).
- **Aspecto:** enterrada, el suelo no cambia: solo un círculo irregular de virutas sueltas y dos puntas en el centro. Fuera es un bicho rechoncho y peludo, pardo, de patas cortas, y sus pinzas son dos dientes de sierra.
- **Ataque:** al pisar el círculo, de 4 casillas de ancho, el suelo se hunde, en cualquier terreno; te frena y te arrastra al centro. El freno crece: flojo al entrar (al 92 % de tu velocidad) y fuerte al final (al 25 %), con un arrastre de 0,1 a 0,5 casillas por segundo. A los 1,6 segundos avisa: asoma la cabeza y cierra las pinzas dos veces. A los 2,2 salta hacia arriba, en su sitio, y daña a todo el que esté a 1,5 casillas del centro; la media de fuera solo frena.
- **Cómo se pelea:** salir enseguida es fácil; esperar, no. Después del salto queda fuera y aturdida algo más de un segundo, luego se entierra hacia atrás y la trampa vuelve a estar lista. La tierra, el agua o el viento le deshacen el hoyo, y entonces sale y es torpe.
- **Posturas:** enterrada, asomando con las pinzas abiertas y cerradas, saltando, aturdida fuera, andando hacia atrás (como las de verdad). El suelo, quieto y hundiéndose.

### Caracol de caldera
- **Aspecto:** un caracol gris rosado y húmedo que vive en un trozo de caldera: una bola de cobre verdoso con remaches, una válvula arriba y un tubo doblado que asoma por encima de la cabeza. Deja un rastro mojado que humea.
- **Ataque:** se para, la válvula tiembla y silba durante un segundo, y por el tubo sale un chorro de vapor de tres segundos que gira detrás de ti. **Gira solo el tubo,** sobre la caldera; el caracol no se mueve del sitio.
- **Cómo apunta** (dueño, 30 de diciembre; vale para cualquier enemigo que canalice): quieto te da, andando te da, corriendo no. Ni apunta al instante ni basta con ponerse a su espalda. Propuesto: el chorro barre a 4,7 casillas por segundo medidas donde tú estás (andando vas a 4; corriendo, a 5,5), así funciona igual de cerca que de lejos. A dos casillas son unos 135 grados por segundo.
- **Cómo se pelea:** corriendo a su alrededor, sin poder lanzar hechizos, o cortando el chorro. Cada chorro lo deja vacío, y tiene que volver a beber a un charco. Si le hielas el charco, no hay más.
- **Avisa de la ciudad:** nota el temblor antes que nadie y, como es lento, sale antes. **Si ves a los caracoles irse de los surcos, viene la ciudad,** y aún no ha sonado la campana.
- **Posturas:** andando, metido en la caldera, silbando, echando el chorro, bebiendo. La válvula y el tubo, cada uno aparte. Dos calderas distintas.

### Quitapiedras
- **Cambiado por el dueño el 30 de diciembre** (nos lo pasó el Cartógrafo): lo lleva un autómata. Elegidos los dibujos 1 y 3, con cambios.
- **Aspecto:** una máquina de la ciudad, no un animal. Delante, una **cuña de quitanieves:** a ras de suelo, curvada, levanta lo que pilla y lo echa a los lados. Dos orugas pequeñas y un cuerpo de barril con remaches, abollado y con barro. **Arriba, el farol es un pequeño autómata metido en un hueco del tanque.**
- **Qué hace ahí:** le limpia los surcos a la ciudad. Empuja fuera todo lo que encuentra: chatarra, criaturas y a ti. **Si sales de la franja, te deja en paz** y sigue con lo suyo.
- **La carga** (dueño): va contra ti muy rápido. Si la esquivas en el último momento y tienes algo sólido detrás, choca y **el autómata sale volando.** Tiene que volver corriendo al tanque para poder cargar otra vez, y mientras está en el suelo le puedes pegar o aturdir. Es la manera fácil de ganarle.

- **Volcarla** (dueño, con el Cartógrafo): lo mejor contra ella es algo que la golpee **desde debajo,** bien centrado, porque tira el tanque entero. Es la versión fácil, pero hay que darle perfecto.

**Aprobado por el dueño con el Cartógrafo, 30 de diciembre** (los dos ataques en todos, contra qué choca, la vida compartida, el daño de más fuera, salir despedido y los trozos; los números son para empezar):

- **Todos hacen las dos cosas:** de cerca (menos de cuatro casillas), clava la cuña un segundo y empuja la ola de tierra; de lejos, carga. Si la carga fuera solo de algunos, la mitad no tendría manera fácil.
- **Contra qué choca, si en la franja no queda nada en pie: contra lo que él mismo ha ido apartando.** A los dos bordes hay cordones de chatarra y piedra, altos hasta la cintura, a trozos y con huecos para pasar. También valen las puertas de los túneles, la ciudad parada y lo tuyo: un muro, una roca, el espadón clavado, un bloque de hielo.
- **La carga en números:** avisa 0,7 segundos con el farol fijo en ti y la línea en el suelo; ya no gira. Nueve casillas por segundo, hasta diez casillas. Si te da, 20 y te echa dos casillas a un lado. Si no choca con nada, derrapa y tarda un segundo en girarse.
- **Qué más lo tira:** un aturdimiento completo, o un golpe muy fuerte por un lado (40 o más, para empezar). El rayo no: le agarrota las orugas un segundo.
- **El vuelco, en detalle** (propuesta de Claude, por aprobar):
  - **Qué cuenta:** lo que brota del suelo y levanta. Hoy, las trampas de tierra, agua, viento, acero (la hoja del centro) y vapor, y la lanza de tierra; cuando estén, los muros que salen debajo de alguien. La canalización de tierra no: le sale siempre debajo y sería apretar un botón.
  - **Perfecto:** que brote a menos de media casilla del centro de la máquina. Si le coge un borde, se levanta de un lado, se tambalea medio segundo y cae bien. Lo más cómodo es ponerle la trampa en medio de la carga.
  - **Panza arriba, el autómata cae fuera** a una casilla, aturdido 1,8 segundos. Luego vuelve, empuja 1,2 segundos con las orugas girando para ayudarle, y la pone derecha. Unos cinco segundos en total. **No se endereza sola:** si a él lo mandas lejos, ella se queda así.
  - **La panza recibe un 50 % más,** igual que el autómata: le des a quien le des, cuenta. Es lo que la hace mejor que el choque, donde la máquina vacía no pierde vida.
- **Una sola vida,** 150, para los dos. Dentro, la cuña lo tapa por delante, y por detrás tiene la caldera a la vista, así que se le puede ganar sin tirarlo. Fuera, el autómata recibe un 50 % más. Si cae él, se acabó la máquina.
- **Fuera, en números:** vuela medio segundo y cae a dos o tres casillas del tanque; 1,8 segundos aturdido; vuelve a 3 casillas por segundo (tú andando vas a 4) y tarda 0,7 en meterse. Unos cuatro segundos en total.
- **Vuelve por el camino más corto** y no te esquiva: rodea lo que haya, tú incluido. Pesa poco, así que el viento o el agua lo mandan lejos. Si le cierras el paso del todo, se queda dando golpecitos a tu muro.
- **La máquina vacía:** parada, a oscuras y echando humo. Se choca con ella, tapa hechizos, conduce el rayo como un trozo de metal y no se le quita vida, salvo volcada.
- **Lo que suelta** (`entorno.md`), una vez, en el primer choque: dos planchas de la cuña y una tapa de la caldera.
- **Se distingue de las otras dos cargas de la zona:** el tejón va corto y tapado, el carnero deja la nube atrás, y esta es la larga y la que se estrella.

- **Posturas:** andando, cuña clavada, el empujón, cargando, el choque, vacía a oscuras, y la máquina sin lo que ha soltado; tambaleándose, volcándose, panza arriba con las orugas girando y enderezándose. Del autómata: empujándola, asomado en su hueco girando, volando, aturdido en el suelo, corriendo, trepando al hueco, y dando golpes a un muro. Unas 0,7 casillas, con el farol encendido por cabeza: va con él, y de noche se ve correr la lucecita.

### Carnero de vaho
- **De dónde sale:** son los del rebaño de la granja aplastada. Los abuelos de Gerda huyeron aquella noche y las ovejas se quedaron. Llevan sesenta años durmiendo en los surcos, que guardan el calor de la ciudad, y bebiendo el agua caliente que suelta. La lana ya no se les seca nunca.
- **Aspecto:** un carnero grande y pesado, de cuernos en espiral, grises y con cal pegada. La lana, larga y chorreando, en mechones apelmazados de color blanco sucio con manchas de óxido. Hocico y patas rosados, sin pelo, del calor. Desde arriba: un óvalo de lana revuelta y dos espirales. Seco parece otro, más flaco, con la lana caída.
- **La nube (el aura):** una nube de vapor de casilla y media a su alrededor, que va con él. Dentro te quemas, y a él casi no se le ve: solo los cuernos. Si van varios, las nubes se juntan y no sabes dónde está cada uno.
- **El ataque:** golpea el suelo dos veces con la pata (0,8 segundos) y embiste cinco casillas en línea recta. **Sale tan deprisa que deja la nube atrás.**
- **Cómo se pelea:** después de embestir va sin nube, seco y mareado, y tarda tres segundos en volver a echarla. Ese es el momento. El viento se la quita antes. El hielo le hiela la lana: anda despacio y no hay nube hasta que se le deshace. El fuego la hace más grande.
- **Posturas:** tumbado, andando, rascando el suelo, embistiendo, mareado y seco (quieto y andando a tumbos), con la lana helada. Los cuernos, aparte, para que se vean por encima de la nube. Dos o tres versiones, con distinta cornamenta. La nube la hace el juego.
- **El avispado, por turnos** (idea llegada con el Cartógrafo, aprobado por el dueño con sus números, 31 de diciembre; `enemigos-que-aprenden.md`). El primero embiste y deja su nube atrás; el segundo se mete en ella y embiste desde dentro.
  - **Desde cuándo:** cuando entiendes la embestida en el bestiario, y solo si van dos o más. Uno por grupo, y no más de una vez cada diez segundos.
  - **La nube que queda** aguanta tres segundos donde estaba, lo mismo que el primero tarda en recuperarse, y también quema.
  - **El aviso:** ves una nube meterse en otra. Dentro suenan los dos golpes de pata y asoman los cuernos, 0,8 segundos, apuntando ya hacia donde va a salir.
  - **La embestida** es la misma: 14 de daño y cinco casillas. No pega más; lo que cambia es que te pilla yendo a por el mareado.
  - **Cómo se le gana:** el viento se lleva las dos nubes y lo deja a la vista y seco, sin embestir. El hielo lo coge dentro. Y si te pones de modo que el mareado quede en medio, chocan los dos: el 7 % de su vida cada uno, y cinco segundos mareados en vez de tres.
  - **Cómo se reconoce:** por una señal en los cuernos, que se ven por encima de la nube, y en cualquiera de los dos diseños: los corrientes salen con los dos (dueño con el Cartógrafo, 31 de diciembre). **Los cuernos, negros de grasa,** la que la ciudad gotea en los surcos, sin nada que brille (dueño, 31 de diciembre; `zonas/carnero-senales.jpg`). Un aro encajado en el cuerno gustaba, pero al tamaño del juego no se distingue. Dibujado: `rutRam` con `greased: true` (Cartógrafo v1179), en los dos diseños y también en `over`.
- **Qué se cuenta de ellos:** Gerda sabe que su abuela perdió el rebaño y no sabe que sigue ahí. Si se lo dices, tiene algo que decir. **Si la ciudad se instala lejos,** los surcos se enfrían, la lana se les seca y vuelven a ser ovejas corrientes: son las que trae Gerda. Solo les pasa a los de este valle.

### Lombriz de aros
- **De dónde sale:** una lombriz de tierra que se alimenta de la grasa que la ciudad gotea en los surcos. De pequeña se metía por los tubos tirados; creció, y se le quedaron puestos los aros. Por dentro está llena del agua caliente que traga.
- **Aspecto:** cuerpo de lombriz, rosa oscuro, húmedo y con brillo de grasa negra, con sus anillos marcados. Encajados en las cuatro casillas que asoman, siete aros de hierro distintos: uno con remaches, uno de tubería de cobre, uno dentado, uno oxidado, un fleje de tonel, una llanta de rueda con medio radio roto y uno con un trozo de cadena colgando. Lo que queda bajo tierra no lleva ninguno, y no se ve nunca. Entre aro y aro la carne abulta. Cabeza sin ojos, en punta roma, con una boca redonda que echa un hilo de vapor. Desde arriba se ve media lombriz en arco saliendo de un agujero de tierra removida.
- **Ataque de acero, los aros:** se retuerce (un segundo; chirrían) y los aros se le sueltan y giran tumbados a su alrededor, a tres casillas, durante tres segundos. Luego vuelven y se le encajan.
- **Ataque de vapor, los agujeros:** se hunde y va dejando tres agujeros, el último debajo de ti. Cada uno silba, y a los 1,2 segundos revienta en un chorro que te lanza hacia arriba. Después sale por uno de ellos.
- **Cómo se pelea:**
  - Con los aros puestos, casi todo le resbala. **Mientras giran está desnuda,** y entre ellos y su cuerpo hay un hueco donde no te dan: o esperas fuera, o te cuelas dentro y le das de cerca.
  - Un aro que choca con una pared, una roca o un muro tuyo se cae y ya no vuelve. Así la vas dejando sin armadura.
  - Si tapas un agujero mientras silba (tierra, hielo, acero o una roca llevada en brazos), la presión se le queda dentro, y sale hinchada y mareada cuatro segundos.
  - El rayo salta de aro en aro y le da en todos.
- **Posturas:** asomada quieta, retorciéndose, desnuda, hundiéndose, saliendo, hinchada y mareada. El cuerpo, en trozos que se doblen. Los siete aros, aparte, de canto y tumbados. El agujero: abierto, silbando con la tierra temblando y tapado.
- **Según el final:** si la ciudad se instala lejos, aquí queda una, detrás de los convoyes, y las demás se van a la costa del vapor, donde hay grasa de sobra. Si se hunde en el túnel, siguen aquí las cuatro y salen más cerca de la boca: la grasa se escapa por debajo.

**Cuando suena la campana:** la lombriz baja a lo hondo, los carneros se suben al borde, las urracas vuelan, el tejón se mete en la madriguera, la hormiga león se hunde, los caracoles ya se han ido y el quitapiedras se aparta y espera con el farol apagado. Cuando la ciudad se va hay chatarra nueva, y todos vuelven.

**Según el final:** si la ciudad se instala lejos, ya no cae nada: quedan pocas urracas, los caracoles se van con la ciudad, y un solo quitapiedras limpia el camino estrecho de los convoyes. Si el túnel se hunde con ella dentro, **los quitapiedras siguen limpiando los surcos para una ciudad que no va a volver.**

## Cómo queda después (aprobado por el dueño, 29 de diciembre, con el convoy de viaje)

Los tres finales de la misión grande de la ciudad (`ciudades.md`), vistos desde aquí. Lo dibuja `tools/planos/zonas/rodadas_despues.py`.

![Los tres finales](zonas/rodadas-despues.jpg)

### Se instala lejos
- **Pasa por última vez,** de un túnel al otro, y no vuelve. Primero queda el barro; a los pocos días asoma la hierba, y al tiempo los surcos son dos cunetas verdes con charcas.
- **Los convoyes** van por un camino estrecho en medio de la franja. Te puedes subir.
- **Su campamento** (idea del dueño: que se instale unos días y sea una versión mini de la ciudad, sin pasarse; el cómo, de Claude; `tools/planos/zonas/convoy.py`). Se monta donde paraba ella, junto al muelle o junto a su hueco, y está **tres días sí y tres no.** Son dos convoyes que dan la vuelta, con gente distinta.

![El campamento](zonas/rodadas-convoy.jpg)

  - **Tiene la forma de la ciudad:** cuatro carros y dos más largos, todos sobre orugas, que hacen de muralla, la calle mayor en medio, los del acero delante, los del vapor detrás y la plaza en el centro. Quien estuvo en la ciudad reconoce por dónde anda.
  - **La taberna** son dos tiendas cosidas por la mitad, una de cada color. En la ciudad hay una por barrio; aquí solo cabe una, y los dos taberneros comparten la mesa y no el barril.
  - **Lo demás:** la herrería en el carro del horno, el baño con el agua de la caldera, la curandera, dos mostradores que son el costado de un carro abatido, y una lámpara encendida con la llama de la iglesia, que velan por turnos.
  - **De viaje** (el dueño quiere poder encontrárselo por el camino; el cómo, de Claude, aprobado). Son los mismos carros en fila, unas 80 casillas de largo, como era la ciudad.

![De viaje](zonas/rodadas-convoy-viaje.jpg)

    - **Cada cosa tiene su sitio:** los mostradores son el costado del carro, y al subirlos se cierra; las tiendas van enrolladas en el techo con la mesa; las tinas, boca abajo; la lámpara cuelga entre los dos dormitorios, sin apagarse.
    - **Delante va un quitapiedras** pequeño apartando lo que haya en el camino. Quien lo conoció como enemigo lo ve trabajar para ellos.
    - **Va un poco más despacio que tú andando.** Algunos van a pie al lado, y se habla con ellos en marcha. No se entra en los carros; se sube por el escalón de atrás y se va en el techo hasta la parada siguiente.
    - **Dónde te lo encuentras:** en el valle, al llegar y al irse; dentro del túnel, a oscuras, con todos los faroles encendidos; y en cualquier zona de su ruta.
    - **A veces está parado a medio camino:** una oruga salida, un derrumbe, criaturas encima. Si ayudas, ese viaje te llevan gratis y en la taberna invitan los dos.
    - **Montar y recoger se ve:** los carros se colocan, bajan los costados y levantan las tiendas en medio minuto. La gente de la cantera viene a mirar.
  - **Para ti:** el baño te cura y te deja algo bueno un rato, como la olla de La Calma; se vende cada vez algo de las otras paradas; y es donde te enteras de lo que ha pasado lejos, porque vienen de allí.
  - **De noche** encienden los faroles de la calle y viene gente de la cantera.
  - **Duermen en los dos carros largos** de los lados, uno por barrio, llenos de hamacas (idea del dueño). **El motor no se apaga nunca,** y ese vaivén las mece: a los nacidos en la ciudad les marea estar quietos y no pegan ojo sin él. De noche, el campamento zumba. Si pides hamaca, puedes dormir allí.
  - **Los tres días que no están** quedan el fuego frío, la paja y los cuadros pálidos de las tiendas.
  - **En las otras paradas** (el túnel, junto al desierto y la costa) es el mismo campamento, con lo que se vende al revés.
- **Los túneles se cruzan a pie,** por una puerta pequeña cortada en la grande.
- **Los dos guardas** se quedan. Con tan poco que vigilar comparten una sola caseta, y ya se hablan: discuten todo el día.
- **Gerda** encuentra el rebaño de su abuela y levanta una caseta al lado de la granja. Lo aplastado no lo toca.
- **El chatarrero** ya no recibe nada nuevo. Con lo que hay tiene para muchos años de hierro, así que a tu pueblo le sigue llegando.

### Cambia la ruta a medias
Cambia lo que pidan los que llevaste a la reunión:
- **Si fueron los de tu pueblo o los del camino de la piedra:** deja de usar el túnel nuevo. Entonces vuelve a entrar y salir por el viejo, como antes, y **el apartadero se pone otra vez en marcha:** los tornos tiran de los hornos, de uno en uno, hasta la otra punta. Se queda más días, y se pierde la hierba que había vuelto. Tu pueblo ya no tiembla. A cambio, Tierra la aguanta dos veces por vuelta, y Gerda no vuelve por aquí.
- **Si fueron los de la cantera:** no le da más bocados al monte y paga la piedra. Lo demás sigue igual.
- **Si fueron todos ellos,** las dos cosas. **Si no fue nadie de aquí,** el valle no cambia.
- **El chatarrero** está encantado: con tanta gente parada, vende más que nunca. Lo dice sin mirarte mucho.

### Se hunde con el túnel
- **La boca vieja está tapada,** y del monte sigue saliendo humo por las grietas: dentro quedan hornos encendidos.
- **Los canteros abrieron un agujero** por donde cabe una persona. Saben sacar gente de debajo de una piedra, y vinieron hasta los que la odiaban. Si no quedan canteros, lo abren desde dentro, y salen menos.
- **Los que salieron acampan en la franja,** bajo planchas del casco y toldos del mercado. No se alejan de la boca: esperan a los demás. Al tiempo quedan menos tiendas.
- **La puerta del túnel, caída en el suelo,** tiene rayados los nombres de los que faltan. Si encontraste los tres del agujero ciego, puedes decirlos, y alguien los pone los primeros.
- **En las casetas no hay nadie.** Los dos guardas entraron juntos a sacar gente. Es lo único que hicieron a la vez, y no salieron.
- **El túnel nuevo se queda abierto y vacío.** Por él se llega andando al otro lado del monte, sobre las huellas de una ciudad que no va a volver.
- **El chatarrero** no toca nada de lo que ha salido por ese agujero.
