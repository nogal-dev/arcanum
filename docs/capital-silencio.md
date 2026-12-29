# El barrio que se calla (la misión de los talleres)

**Hecha en la v0.111** (23 de diciembre). El código está en `world/hush.gd` (por dónde va y lo que pasa en el barrio), `hush_talk.gd` (quién dice qué), `cellar.gd` (el sótano) y `ui/front_ledger.gd` (el libro); los números, en `data/hush_data.gd` y `cellar_data.gd`, y los textos, en `hush_words.gd`. Desde el panel F1 se empieza en la primera llave, la última vuelta, el sótano o la plaza. Lo que sigue es la propuesta, con lo que cambió al construirla:

- **Orsola te espera en la puerta de la última llave** cuando ya llevas dos, sea cual sea, y habla ella primero: así el aviso de la tercera respuesta no se te puede pasar.
- **Fenn sujeta la rueda de en medio** solo si no tienes ningún elemento que la sujete. Aguanta nueve segundos cada vez, y luego hay que volver a empezar donde estaba.
- **Los que están en la plaza se quedan** mientras los veas, y puedes hablarles uno por uno nada más contestar. Vuelven a lo suyo cuando te vas.
- **Las farolas nuevas** están en la calle del muro del barrio oeste: cuatro.
- **Pendiente:** el arte final del sótano, del libro y de las llaves es provisional; el sonido, el ritmo y la dificultad de los sorbos están sin juzgar por el dueño.

Propuesta del 23 de diciembre. Baja a detalle la misión de `capital-talleres.md` y sigue a la de las farolas (`capital-farolas.md`): una tubería del manantial cortada con herramienta, y un sello de taller.

![La misión, a escala sobre el mapa del juego](capital/hush-plan.jpg)

## El nombre

El barrio se calla tres veces:

1. **La gente.** Todos saben quién roba el agua y nadie te lo dice: lo firmaron.
2. **Los talleres.** Cierras el agua y se van parando, hasta que solo suena un golpe.
3. **Todos, delante de ti.** Al final el barrio entero espera en silencio lo que vas a contar.

Otros nombres posibles: «El golpe que no para» o «Quien no usa las llaves». Me quedaría con el primero.

## La idea

**Quien roba no usa las llaves.** El agua del manantial llega a cada terraza por una casa de llaves. Si las cierras todas, nadie en el barrio debería tener agua. Lo que siga funcionando es el ladrón.

No es una búsqueda con flecha: para encontrar un ruido tienes que quitar todos los demás. Y como cada taller tiene ya su sonido en el juego, el silencio se nota de verdad.

## Paso a paso

**1. Orsola, en la Rueda.** Con dos encargos hechos te hace pasar. «Firmé que no diría el nombre. No firmé que no supieras escuchar.» Te habla de las casas de llaves y de por dónde empezar: el agua entra por arriba, así que se cierra de arriba abajo.

**2. Las tres llaves.** En cada casa hay una rueda grande, tumbada. La agarras y le das tres vueltas andando a su alrededor. A cada vuelta se para una parte de la terraza, y lo ves por la puerta. Cada casa añade una sola cosa:

| Casa | Qué la hace distinta |
|---|---|
| **Arriba** | Lleva el sello de la Corona. Puedes pedir permiso al guardia de la avenida: manda llamar a Aldith y ella lo rompe. O lo rompes tú, y nadie sabe nada hasta que lo vean |
| **En medio** | La rueda se desenrolla si la sueltas, y la tranca está al otro lado. Hace falta otra mano: tierra, escarcha, planta, acero o arena la sujetan, cada una a su manera. Si no tienes ninguna, Fenn, el aprendiz, viene encantado |
| **Abajo** | Toda el agua que queda empuja aquí, y la rueda da un golpe cada pocos segundos. Si empujas contra él, pierdes media vuelta; si te plantas, sigues. **Ese golpe es el del ladrón.** Lo notas en las manos antes de oírlo |

**3. El silencio.** Lo último en callar son los hornos de Madda, que no van con agua: ella les cierra la boca un rato. La música se va, la gente sale a las puertas. Y entonces, un golpe.

A cada golpe las farolas dan un bajón y su luz corre por el suelo hacia el ladrón, igual que en la primera misión: ya sabes leerlo, y vale para quien juegue sin sonido. Si te pierdes, la vieja Linnet sigue tejiendo. Lo dice hoy en el juego: teje al son de las norias. «No he perdido la cuenta. Hay una que no para.»

**4. El molino parado.** Su noria, que nadie ha visto girar en años, se está moviendo: el agua que has cortado busca salida, y sale por ahí. Llamas a la puerta. **El golpe se para.** Tres segundos de nada. Y revienta el suelo, porque sin la bomba toda esa agua ya no tiene por dónde ir.

**5. El sótano.** Osanna está subida a la bomba, y por la grieta suben los sorbos. De la bomba salen seis tuberías, cada una con un grifo y la marca de un taller, y las conoces: la campana, el vidrio, las tejas, el hilo, el telar y los cuchillos.

- Abrir un grifo alivia la grieta y llena su pila. Los sorbos dejan de ir a por ti y van a beber: están indefensos, como con las farolas.
- Con los seis abiertos, la grieta deja de soltar sorbos.
- Lo que puede tapar una grieta la tapa unos segundos: escarcha, tierra, arena, planta o acero.

**6. Osanna.** La Corona subió el precio del agua tres veces en un año. Dos talleres cerraron, y para que no cayera un tercero ella pinchó la tubería de las farolas y repartió el agua desde un molino en el que ya nadie se fijaba. Firmaron todos. Te enseña su libro de cuentas, que se ve de frente: lo que se lleva cada uno, las firmas, y una columna en rojo con el agua que falta cada noche. Creía que eran las tuberías viejas de la Corona. No sabía qué se la bebía.

**7. El patio.** Sales, y todo el barrio está delante de la Rueda, sin decir nada. También Aldith, que ha bajado al dejar de oír los martillos desde el mercado. Te pregunta delante de todos.

## Lo que cuentas se oye después

| Qué dices | Qué pasa | Cómo suena el barrio desde entonces |
|---|---|---|
| **Toda la verdad** | La guardia multa a todos. Aldith te respeta; aquí te hablan con frialdad | El telar de Linnet y la cuchillería de Sorrel cierran. Sus ruidos no vuelven, y Linnet es quien te ayudó |
| **Solo Osanna** | Carga con todo. El molino queda sellado y a oscuras. Pierdes karma: sabes que no fue solo ella | Todo vuelve a sonar, pero los martillos se paran cuando pasas tú |
| **Que lo arreglen ellos** | Dices que era una tubería vieja. Reparan la fuga y hacen farolas para el barrio viejo. Si Aldith rompió el sello por ti, le estás mintiendo a quien se fio | Vuelven todos los ruidos y uno más: el del molino, que gira a la vista |

- **Con toda la verdad, Osanna se muda** (dueño, 29 de diciembre; sin montar: hoy desaparece y nadie lo explica). No la encierran: paga su multa, pero le han cerrado el molino y no quiere cruzarse cada mañana con los que firmaron. **Lo cuenta Linnet,** que era su amiga: se fue en uno de los coches de Rusk y no dejó que nadie bajara a despedirla. El sitio es propuesta: **los molinos de agua del norte de la capital,** al otro lado del río (`zona-alto.md`, la tabla de los cuatro lados), donde el agua no la cobra nadie. Cuando se haga ese lado, está allí y se puede hablar con ella.
- **La tercera pide cuatro encargos:** con dos te hablan, pero no te hacen caso en algo así. Orsola te lo avisa antes de cerrar la última llave, por si quieres esperar.
- **Ninguna te cierra nada:** los encargos, los maestros que enseñan y la Rueda siguen abiertos con las tres.
- **Después, el barrio vuelve a arrancar** de arriba abajo, taller a taller, delante de ti.
- **Tu gremio opina:** el Alba esperaba la verdad; la Ceniza quería saber antes que nadie dónde estaba el pinchazo.
- **Nit** dice algo según lo que contaste, y según lo que contaste de él.

## Un cambio sobre lo aprobado

En `capital-talleres.md` primero bajabas a la cloaca y luego decidías qué contar. **Yo lo pondría al revés.** Al salir del molino ya lo sabes todo, el barrio está callado y es el momento más fuerte. Y así la cloaca, que será la versión siguiente, llega con las consecuencias puestas: con quién bajas, quién te abre y quién no te habla. El sótano queda inundado unos días, y ese es el motivo de que aún no se pueda bajar.

## Lo que hay que construir

- Abrir las tres casas de llaves y el molino, que hoy son tejados cerrados, y el sótano como mapa aparte.
- La rueda que se gira andando. **La cloaca la vuelve a usar:** su llave final son tres vueltas con los sorbos subiendo a cada una. Aquí se aprende con calma.
- El silencio por terrazas está medio hecho desde la v0.99: el juego ya sabe apagar norias, humos y ruidos de una terraza. Faltan los colores del canal, la grúa, los hornos y la gente en las puertas.
- **La terraza de arriba no tiene hoy ruidos propios.** Hay que darle alguno, como la sierra de los maestros, o cerrarla no se notaría.
- Los sorbos y la luz que corre por el suelo son los de las farolas.
- Los saltos del canal no se paran, porque el canal es de la Corona. Al quedarse el barrio en silencio, su ruido tiene que bajar a un fondo.

## Riesgos

- **Que las tres llaves cansen.** Son cortas, de un minuto cada una, y no comparten truco. Si al probarlo sobra una, la de arriba puede quedarse en romper el sello.
- **Que el silencio no impresione.** Depende de los sonidos y no puedo juzgarlos yo: es lo primero que construiría, para que lo oigas antes que el resto.
- **Que se pase volando.** De una llave a la siguiente hay unos veinte segundos andando, y todo el recorrido es algo más de un minuto. El silencio necesita su rato: el camino de la última llave al molino, unos quince segundos, tiene que ir sin música, sin avisos y sin nadie que te hable.
