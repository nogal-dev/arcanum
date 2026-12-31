# Las canalizaciones, elemento por elemento (28 de diciembre)

**Diseñadas con el dueño y aprobadas; montadas las doce en la v0.181** (`world/channels.gd`, `channel_fx.gd`, cifras en `data/channel_data.gd`). Las cifras son para empezar y se ajustan jugando.

**Lo que se decidió al montarlas (Claude):** los muros paran todas menos la de tierra. Un toque cada 0,15 segundos. La punta del viento va adonde apuntas, entre 1,5 y 4,5 casillas. El taladro llega a 2,7 casillas. La planta, mientras la mantienes, no enraíza: eso es al soltar. El chorro de vapor no hace daño contra muros en sitios seguros. A los jefes no se les engancha, entierra ni congela.

![Boceto](canalizaciones.png)

**En qué se distingue de las demás formas:** la mantienes. Cada una premia algo que solo se puede hacer aguantando: seguir un rato, mover el chorro o elegir cuándo soltar.

Daño por segundo, sobre el de hoy (100). El gasto de maná no cambia.

| Elemento | Qué hace | Daño por segundo |
|---|---|---|
| **Fuego** | Lanzallamas que **se concentra** (dueño): empieza ancho y coge a todos los de delante, y en dos segundos y medio se cierra en una llama estrecha que hace mucho más daño, pero solo al primero que toca, y hay que apuntarla | De 65 a cada uno a 150 a uno solo |
| **Agua** | Un chorro que **se abre** (dueño): empieza estrecho y empuja fuerte a uno, que se lleva por delante a los de detrás; en dos segundos y medio se abre y aparta a todos los de delante, más despacio | De 90 a uno, más choques medios, a 60 a cada uno, sin choques |
| **Tierra** | **Va por debajo del suelo** y le sale a los pies, sin parar, al que eliges. Pasa bajo rocas, muros y otros enemigos, y **quien pise el surco tropieza** (dueño) | 95 al que eliges; el surco no hace daño |
| **Viento** | Un remolino tumbado, que gira a lo largo. **A quien toca la punta se queda enganchado en ella** y se mueve con ella; pasándola por otros, los enganchas también. Al soltar en movimiento, salen lanzados todos (dueño) | 45 a cada enganchado, y un choque fuerte al lanzarlos |
| **Relámpago** | **La corriente se reparte** (dueño): a uno solo lo deja clavado; si se le acerca otro, salta también a él, y entre más se reparte, menos los para. Hasta cuatro en total | De 100 a uno solo a 140 entre cuatro |
| **Acero** | **Un taladro gigante** (dueño, por *Tengen Toppa*) que crece y gira cada vez más deprisa, y le resquebraja la coraza: recibe cada vez más daño de todo, hasta un 30 % | De 70 a 115, a uno; 150 de golpe al perforar |
| **Planta** | **Raíces que crecen por el suelo** (dueño, 29 de diciembre), cada una a su velocidad. Rodean al primero que alcanzan y, sin soltarlo, siguen creciendo hacia el siguiente. Al soltar, revientan en zarzas todos los enredados | 60 al primero y 25 a cada uno de los demás; al soltar, 55 a cada uno por cada segundo que lleve enredado |
| **Escarcha** | Aliento helado. **Se va helando** y a los dos segundos queda congelado; entonces **el frío rebota en él y sale por detrás en abanico**, helando a los que tenga a la espalda | 75, y 35 a cada uno de detrás |
| **Arena** | Se vierte en el suelo y **dibujas una franja** que los frena. **Si cierras el dibujo, la arena los entierra, y al soltar los aplasta** (dueño, guiño a Gaara, de *Naruto*) | 60 a quien le caiga; de 100 a 200 a cada uno al aplastarlos |
| **Vapor** | **Te propulsa hacia atrás,** cada vez más deprisa, como un cohete. Girando la puntería, giras tú. **A bocajarro es un cañonazo** (dueño): el enemigo sale despedido hacia un lado y tú hacia el otro | De 110 pegado a 50 en la punta; 130 el cañonazo |

## Mientras sigues apretando

Una canalización es constante (dueño, 28 de diciembre): todas tienen que tener algo que hacer también a los diez segundos.

- **Tierra:** un surco de tierra levantada, como el de un topo, va de tus pies a los suyos y se queda ahí. Debajo de él no paran de subir y hundirse piedras romas, unas seis por segundo, cada una por un lado: el suelo le hierve. Si anda, el surco lo sigue. No son pinchos, que son de la lanza. Al soltar, el surco se hunde.
  - **Quien pise el surco tropieza** (dueño): por todo él asoman también piedras, pequeñas. Al pisarlo, medio segundo aturdido; después va un 40 % más lento mientras siga encima. Es para que el que viene de frente, o el que llega de lado y se te planta delante, te deje cerca de un segundo para soltar y apartarte. Quien viene por otro lado sin pisarlo no nota nada.
  - Cada enemigo tropieza como mucho una vez cada dos segundos: frena, no los deja clavados. Los élites lo resisten como todo control; a los jefes solo los frena un poco, y a lo que vuela, nada.
- **Viento** (dueño): los tienes enganchados mientras te quede maná, sin otro límite de tiempo.
  - Dan vueltas en la punta y no atacan. Entre ellos no se golpean. Al que solo le pasa por encima el resto del remolino no lo engancha.
  - **Soltar moviendo** los lanza hacia donde iba la punta, más lejos cuanto más deprisa. **Soltar quieto** los empuja un poco, unos dos pasos, alejándolos de ti (dueño: que no castigue a quien no haga el gesto, sobre todo con mando). Contra algo, un choque fuerte (7 %) si los lanzas y uno medio (5 %) si solo los empujas; los que salen juntos no chocan entre sí, pero sí con los que hubiera delante (la mitad cada uno).
  - **Con mando:** cuenta el movimiento del último cuarto de segundo, no el del instante justo de soltar. Así vale aunque la palanca ya esté volviendo al centro.
  - **Pesan** (aprobado): cada uno después del primero gasta un tercio más de maná, y la punta se mueve algo más despacio.
  - Los élites se sueltan solos al segundo y medio. A las criaturas muy grandes solo les hace daño. A los jefes, según cuál (`choques.md`).
  - Las paredes paran la punta: no los pasas a través ni los aplastas contra ellas sin soltar.
- **Escarcha** (aprobada):
  - Llega algo más lejos que las demás (dueño, 29 de diciembre): cinco casillas y media en vez de cuatro y media (la cifra, propuesta).
  - Congelado sigue mientras aprietes, hasta tres segundos. Mientras tanto hace de prisma: tres chorros más flojos salen por detrás de él. A quien den se va helando también, a la mitad de ritmo.
  - Al deshelarse sigue muy lento, y no se vuelve a congelar hasta tres segundos después. Los élites, la mitad de tiempo; los jefes no se congelan, así que con ellos no hay abanico.
- **Planta** (la idea de las raíces es del dueño, 29 de diciembre: las semillas parecían una ráfaga de orbes, y una canalización tiene que ser algo constante; aprobada así, y las cifras se ajustan jugando):
  - Salen de tus pies hacia donde apuntas, hasta cuatro casillas y media, unas más deprisa que otras. A la primera que toca a alguien se le suman las demás y lo van rodeando.
  - **Hace algo desde el primer momento:** cada segundo rodeado, un 10 % más lento, hasta la mitad a los cinco.
  - **Desde él siguen creciendo** hacia el más cercano que esté a tres casillas, más o menos una por segundo; luego, al otro. Hasta cuatro. A diferencia del relámpago, tarda en llegar y no pierde fuerza por repartirse.
  - **Quien pisa una raíz queda enganchado** y cuenta entre los cuatro. Si ya hay cuatro, no le pasa nada: tropezar es de la tierra.
  - Si apuntas a otro lado, las de tus pies van hacia allí; los enredados siguen enredados. Uno que se aleja más de cinco casillas del anterior las arranca.
  - **Al soltar, toda la red se vuelve zarza a la vez,** desde tus pies hasta el último, y deja enraizado a cada uno, hasta dos segundos si llevaba cinco. **Luego se recoge hacia ti,** mucho más deprisa de lo que creció, para no desaparecer en la nada (dueño, 29 de diciembre). El tirón, lo más fluido que se pueda: que se vea correr cada raíz por su camino hasta los pies.
    - **Se recoge de la punta a los pies, soltando a cada uno al pasar** (aprobado). Sale solo: el último enganchado es el que menos tiempo lleva, así que se suelta antes, y el primero, el último. Entre uno y otro hay menos de medio segundo, y se ve como un solo tirón seguido.
    - **Si te mueves mientras duran,** se quedan clavadas donde soltaste y al recogerse van hacia donde estés (aprobado). Si estás a más de cinco casillas, se hunden en el suelo donde nacieron.
    - **Los tramos entre uno y otro son solo dibujo** (aprobado): el daño es para los enredados. Las zarzas que hacen daño al pisarlas son de la lanza.
  - **Si uno muere antes, sus raíces revientan ahí mismo** y le dan a quien tenga al lado. La red no se corta.
  - A los jefes los frena la mitad y no los enraíza.
- **Acero** (el taladro es del dueño; aprobado entero). Se llama **Perforacielos** (*Skypiercer*):
  - Sale de tu mano por transmutación **ya largo y fino, y engorda girando** (dueño, 29 de diciembre), sin barra. En cinco segundos es más grueso que tú. Cuanto más gordo, más deprisa gira y más pega. **Solo se alarga en el golpe final.**
  - Cada segundo, un 6 % más de daño de todo; a los cinco, el 30 %. Le dura cuatro segundos al soltar. Si cambias de enemigo, el taladro vuelve a ser pequeño.
  - **A los cinco segundos lo perfora,** una vez: 150 de golpe, y la punta asoma por detrás. Desde ahí alcanza también al que tenga pegado a la espalda, con la mitad de daño.
  - No frena ni empuja: el acero no controla.
  - El último nivel de maestría lo hace descomunal, de media pantalla (aprobado).
- **Fuego:** se queda en un lanzallamas fino, nunca en un láser (dueño, 29 de diciembre: el rayo se confundía con el Haz, y cambiaba demasiado de principio a fin). Cerrada mide media casilla de ancho, con lenguas de fuego hasta la punta, y se corta en el primero que toca: si toca a dos a la vez, el más cercano a ti. El centro pasa de naranja a amarillo y a blanco; el borde sigue naranja. Si sueltas y vuelves a apretar, empieza ancho otra vez: a toques es para grupos, y aguantando, para uno.
- **Agua:** se queda abierta y los tiene a raya. A toques es para estrellar a uno.
- **Relámpago** (dueño): el principal es al que apuntas; los demás se suman cuando están a unos dos pasos y medio de alguien ya enganchado, y se sueltan si se alejan. Cifras propuestas:

  | Enganchados | El principal | Los demás | Daño por segundo |
  |---|---|---|---|
  | 1 | Clavado: no anda | | 100 |
  | 2 | 60 % más lento | Un parón de 0,3 s cada 1,5 s | 75 y 40 |
  | 3 | 40 % más lento | Un parón cada 2 s | 60 y 35 a cada uno |
  | 4 | 25 % más lento | Un parón cada 3 s | 50 y 30 a cada uno |

  - Clavado no anda, pero si ataca de lejos puede seguir haciéndolo. Los élites no se quedan clavados, solo muy lentos; los jefes, apenas frenados.
  - Si muere el principal, pasa a serlo el más cercano de los enganchados.
  - Contra cuatro no te salva: hay que haberlos frenado antes con otra cosa (dueño). Saltar a más de cuatro queda para la maestría.
- **Arena** (aprobada; el final y el visto bueno al nombre son del dueño; las cifras, propuesta). **Réquiem del desierto** (*Desert Requiem*): guiño al «Funeral del desierto» sin usar su nombre.
  - La franja dura cinco segundos y los deja a la mitad de velocidad.
  - **Cerrar el dibujo:** da igual la figura, basta con que el final toque el principio, con margen. El suelo de dentro se hunde, la arena les sube por el cuerpo y los cubre. Hay que cerrarlo antes de que se borre el principio, así que no puede ser enorme.
  - **Mientras aprietas** siguen enterrados, sin moverse ni atacar, hasta dos segundos y medio. **Soltar es cerrar el puño:** la arena se aprieta de golpe y los aplasta a todos, 100 si sueltas enseguida y 200 si aguantas hasta el final, cuando se cierra sola. Quien sobrevive sale andando a la mitad de velocidad.
  - Es el premio más alto contra un grupo porque es lo más difícil de hacer. Sin sangre: quien muere ahí deja la arena lisa.
  - **Con mando, más generosa** (dueño): cierra aunque falte un buen trozo, y la punta se desliza despacio y sin temblar. Propuesta: si llevas tres cuartas partes de la vuelta, la completa sola. El margen se ajusta probando con un mando de verdad.
  - A los élites los entierra un segundo y luego se aplasta sola. A los jefes no los cubre: los frena y se llevan 100. No funciona sobre agua, lava ni donde no hay suelo.
- **Vapor** (el cañonazo es del dueño; las cifras, propuesta):
  - **Cañonazo al empezar,** según lo cerca que esté: pegado a ti, 130 y sale despedido unos cuatro pasos, con choque fuerte si da contra algo; a dos pasos, la mitad de todo; más lejos, solo el chorro. Tú también sales disparado hacia atrás de golpe.
  - Necesita presión: se recarga en tres segundos, o en dos si vas propulsado, justo al llegar a toda velocidad. Así dar toques sin parar no compensa. Entre medias el chorro sale normal.
  - Al primer segundo vas como andando; a los dos, más deprisa que corriendo. Puedes girar mientras vas.
  - **Si chocas tú con un enemigo, os duele a los dos** (dueño): yendo ya más deprisa que andando, 5 % de la vida máxima de cada uno, y se corta la propulsión. Él sale apartado y tú rebotas un paso. Contra una pared, lo mismo para ti (aprobado). Con una criatura enorme o un jefe, él ni se mueve. Como mucho una vez por segundo.
  - **Girar a tiempo** (dueño): si justo antes de chocar vuelves la puntería hacia él, sale otro cañonazo a bocajarro, no te haces daño y sales disparado hacia el otro lado. Cifras propuestas:
    - La puntería gira al instante, pero tu cuerpo sigue un momento con la inercia: por eso se puede hacer.
    - Vale desde un paso y medio antes hasta una décima después de tocarlo, para no ser injustos. A toda velocidad es cosa de un cuarto de segundo.
    - Pega más que el normal, por la velocidad que llevas: 160 y unos cinco pasos.
    - A toda velocidad siempre está cargado, así que quien lo haga bien puede ir rebotando de uno a otro.
  - El chorro llega poco, unos tres pasos: si te alejas ya no les das. O escapas o quemas.
  - Tras la nube los enemigos tardan un segundo en volver a encontrarte.

## El libro se cierra de golpe (idea del dueño, 28 de diciembre)

En las que hacen algo fuerte al soltar, **el libro se cierra de golpe y eso es lo que dispara el efecto.** En las demás, el hechizo se apaga y el libro sigue abierto, como hoy.

| Con cierre | Cuándo |
|---|---|
| **Arena** | Al aplastar, solo si habías cerrado el dibujo. Con la otra mano cierras el puño a la vez |
| **Viento** | Al soltar, solo si tenías a alguien enganchado |
| **Planta** | Al soltar, si hay alguien enredado |

- **Solo si pasa algo.** Así el cierre también te dice que ha salido bien: si no había nadie, no suena.
- **No retrasa nada.** El efecto sale en el mismo instante en que se juntan las tapas, una décima después de soltar como mucho, y puedes lanzar otro hechizo en el acto: el libro se abre otra vez solo.
- **Qué se nota:** un golpe seco de tapas, un soplo de polvo de las páginas del color del elemento, y un toque de vibración en el mando. El efecto, más fuerte cuanto más aguantaste, y el golpe también.
- **No hacen falta dibujos nuevos:** el libro ya sabe abrirse y cerrarse en la mano (`HeldBook.draw`, `open`). Falta el sonido.
- **El taladro no,** porque su momento llega mientras aprietas. Si alguna otra forma tiene un final así, también lo usa.

## El brillo del libro (idea del dueño, 28 de diciembre)

**La página brilla según lo fuerte que esté el hechizo en ese momento.** Poco al principio y más cuanto más cerca del punto álgido; cada una a su manera. Fuego y acero son del dueño; el resto, propuesta.

| Elemento | Cómo brilla |
|---|---|
| Fuego | Sube en dos segundos y medio, y se queda en lo más alto hasta que sueltas o se acaba el maná |
| Acero | Sube en cinco segundos; al perforar, un destello, y después se queda fuerte y fijo |
| Escarcha | Sube en dos segundos; destello al congelarlo, fuerte mientras el frío sale por detrás, y baja al deshelarse |
| Agua | Al revés: empieza pequeño e intenso, y se va extendiendo por la página y suavizando |
| Tierra | Late con cada piedra que sale |
| Relámpago | Chispea; con uno clavado, fuerte y seguido, y con más, repartido en parpadeos suaves |
| Vapor | Destello con el cañonazo, y luego sube hasta que vas a toda velocidad; arriba del todo, el cañonazo vuelve a estar listo |
| Viento | Un escalón más por cada uno que enganchas, y se cierra de golpe |
| Planta | Sube mientras las raíces aprietan, y da un salto con cada uno que alcanzan; lleno del todo quiere decir «suelta ya» |
| Arena | Tenue mientras dibujas; al cerrar la figura salta, y sube hasta que se cierra de golpe |

- **Sirve para jugar:** se sabe en qué punto vas sin ninguna barra.
- **El último segundo de maná,** el brillo tiembla, en todas: avisa de que se acaba.
- Los destellos son uno solo y suaves, nunca luces que parpadeen deprisa.
- El libro ya admite el brillo (`glow` en `HeldBook.draw`): solo hay que decirle cuánto en cada momento.

## Que no repitan

| Elemento | Orbe y lanza | Trampa y nova | Canalización |
|---|---|---|---|
| Fuego | Explota; deja fuego | Llamarada; cobra lo que ardía | Se cierra en una llama estrecha |
| Agua | Salpica; los junta en la punta | Al centro; giran | Se abre y los aparta |
| Tierra | Golpe; pinchos en fila | Los lanza; corta ataques | Por debajo; tropiezan al venir |
| Viento | Empuja; atrae | Tornado; barre | Los enganchas y los lanzas |
| Relámpago | Salta; se divide | Retiene; más cuantos más | Clava a uno; se reparte entre varios |
| Acero | Atraviesa; hojas en fila | Centro; vuelve al más cercano | Taladra la coraza |
| Planta | Enraíza; zarzas | Raíces; los ata | Raíces que pasan de uno a otro |
| Escarcha | Enfría; clava | Resbalan; hielo que revienta | Congela y el frío sale por detrás |
| Arena | Polvo; frena doble | Los traga; muro | Dibujas, los entierras y aprietas |
| Vapor | Bocanada; pared | Nube; anillo que avanza | Te propulsa |

## Lo que hay que vigilar

- **Viento sobre un barranco:** lanzarlos por el borde los tira. Está bien: te cuesta maná y tiempo a tiro de los demás.
- **Escarcha:** la mejora «Congelación profunda» ya congela al tercer enfriamiento. Que con ella tarde menos, no otra cosa. A un jefe solo lo frena.
- **Vapor:** se para en los bordes, como al andar, y no sirve para cruzar huecos. En el encargo de Ilvo no te mueve.
- **Tierra y los muros:** lo que está en otra altura o tras una puerta cerrada no se alcanza.
- **Fuego:** cerrado es el que más pega de los diez, y solo a uno, como el acero. Se distinguen en que el acero sirve para lo que venga después y el fuego paga por apuntar. No atraviesa: atravesar es del rayo, que es otra forma.
- **Agua y viento** usan `choques.md`: un choque cada dos segundos.
- **Mejoras que ya existen:** «Split stream», «Penetrate» y «Torrent» encajan regular con la planta, la arena o la tierra. Para el repaso de las maestrías.
- **Generar espadas y lanzarlas** (idea del dueño): será la **órbita de acero**; las espadas giran a tu alrededor y salen disparadas.
- **Falta:** qué hacen las de los enemigos.

## Los dibujos

Los doce, con luz y oscuridad, aprobados por el dueño el 29 de diciembre, con sus iconos (también el de planta, rehecho). Están en `encargos/arcanum-hechizos/entrega/canales/`, en la carpeta del Cartógrafo; se empieza por `LEEME.md`, y los GIF son la referencia del movimiento. Si un tiempo no cuadra, manda este documento.

## Nombres

Los diez, aprobados, en `nombres-hechizos.md`.

## Con Búsqueda, cada una a su manera

**Aprobado por el dueño el 31 de diciembre y montado (v0.194)**, con dibujos en `encargos/arcanum-hechizos/entrega/canales-busqueda/`, en la carpeta del Cartógrafo. El chorro se engancha al más cercano a la puntería y lo sigue aunque te muevas, rodeando esquinas. El daño por segundo es el de siempre. Cifras en `ChannelData.SEEK`.

- **Engancha** a 25° de la puntería y 4,5 casillas de recorrido; los demás, a 45°. Entre dos casi igual de centrados, el de delante.
- **Suelta** a más de 60°, a 5,5 casillas o tras 0,4 s sin camino. Apuntar justo a otro lo cambia.
- **Dos esquinas** como mucho. Solo la tierra pasa bajo los muros.

| Elemento | Con varios | Con uno solo | Lo segundo (de 100 por segundo) |
|---|---|---|---|
| Fuego | Abierto, tres lenguas; al cerrarse se juntan en uno | La llama se le enrosca | nada |
| Agua | Al abrirse, hasta tres brazos, cada uno empuja al suyo | Le entra de lado y lo aparta de ti | nada |
| Tierra | El surco se divide hasta en tres | Le da la vuelta | nada |
| Viento | La punta va sola de uno a otro; se lanzan hacia donde apuntas | Lo engancha sola | el lanzamiento |
| Rayo | Un circuito por hasta cuatro que vuelve a ti | Va por un lado y vuelve por el otro | arco de vuelta: 40 a quien lo cruce, cada medio segundo |
| Acero | Tras perforar a uno sigue al siguiente; no mengua hasta 0,7 s sin tocar | Sale por detrás, da la vuelta y repite | 1,5 s entre perforaciones; desde la segunda, la mitad |
| Planta | Raíces a cuatro a la vez | Se trenzan, y al recogerse lo acercan media casilla | el estallido de siempre |
| Hielo | Cada chorro de detrás busca a uno | Van a ráfagas, giran y le dan por detrás | a otros, 35 cada uno; al mismo, 50 entre los tres |
| Arena | Media vuelta basta: los cabos corren solos 0,45 s hasta cerrarse | Igual | el aplastamiento de siempre |
| Vapor | Va a por quien te persigue; tú sales en contra de tu puntería | Igual | el cañonazo de siempre |
| Luz | Tramos rectos que giran en puntos de luz | Un punto detrás de él se lo devuelve | la luz devuelta: 40 |
| Oscuridad | Arrancada una sombra, la mano pasa al siguiente | Sigue con él | las sombras de siempre |

A los maestros y a los muy grandes no los lanza, ni los aparta, ni los acerca.
