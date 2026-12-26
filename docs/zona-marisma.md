# La marisma salada (primer plan, 24 de diciembre)

**Al dueño le gusta** (24 de diciembre). Son ideas suyas: que esté junto al mar, los acantilados, la cueva, la casa de la Bruja en lo alto y toda la misión del farero. Aquí se marca lo que es suyo y lo que propongo yo. Nombres y medidas provisionales. Las reglas comunes están en `zonas.md`.

![El plano, con la marea baja](zonas/marisma-plano.png)

**Las piezas que faltan** están en `zonas/pedido-marisma.md` (mandado el 24 de diciembre).

**El mapa está construido (v0.122),** con la marea, las campanas y las barcas. Faltan las misiones, la gente nueva y los secretos, que van después, de una en una: el plan paso a paso, aprobado, está en `zona-marisma-misiones.md`. La primera, «El camino que se hunde», está en la v0.123, su noche en los juncos, en la v0.124, la Bruja, en la v0.126, el faro, en la v0.127, la campana, en la v0.128, la marea grande, en la v0.129, y la cueva, en la v0.130.

Lo que cambió al construirlo:

- **Entre salinas y faro no hay pasarela,** ni cortada: se llega en barca, o por el barro con la marea baja.
- **Al pie del acantilado no se puede caer:** el agua llega hasta la roca. Se baja solo por los escalones. La boca de la cueva se ve, pero está cerrada, y el bufadero es solo un agujero.
- **Con el sello del Archivo la marea baja para siempre,** como estaba pensado: lo que antes era marea baja es ahora la alta.
- **Provisional hasta que lleguen las piezas del Cartógrafo:** salinas, montones de sal, juncos, tablas, hielo y naufragio. Las casas no se abren.
- **Las pasarelas son una sola obra** (dueño, 25 de diciembre): nada de tablas montadas unas sobre otras. La calzada manda, y lo que llega a ella acaba en su borde, contra una viga (`decking` en `marsh.py`).

## Qué es este sitio

De aquí sale la sal de toda la comarca. La marisma la inundan las mareas, y durante siglos la gobernaron los monjes del Archivo con sus compuertas: el agua entraba y salía cuando ellos querían.

El Archivo empezó a hundirse y los monjes se fueron. Uno se quedó abajo leyendo, y desde entonces llama al agua. Cada temporada la marea sube un poco más y el camino se hunde otro poco.

**Los monjes ayudaron a hacer el hechizo de la cúpula de la ciudad del agua** (aprobado, 26 de diciembre), y el libro que falta para corregirlo está entre los que salvaron en la ermita. Se usa mucho más tarde (`ciudades.md`, «Un mundo que se afecta»). Importa si los monjes siguen allí o se fueron por lo de la campana.

La Bruja lo sujeta. Hiela los pilotes del camino por debajo, y cuanto más empuja el agua, más frío tiene que hacer. Nadie lo sabe: solo ven que cada noche hace más frío y que hay una bruja.

**Encaja con lo que el juego ya cuenta:** Corbin («cada temporada este camino se hunde un poco más»; lleva pescado a los monjes, que pagan tarde), Ysolde (la marisma, más fría cada noche), el bestiario (el frío «tiene cara, y es la suya»), el Archivo que se hunde y el Archivista, que sin su agua es «un viejo con demasiados libros».

## La forma

Unas 210 × 190 casillas. Tierra firme al noroeste, mar abierto al este y al sureste, una colina con acantilados al sur, y todo se va mojando entre medias. Es ancha y sin un solo camino; se sabe por dónde vas por lo que pisas: hierba, sal, juncos, barro, agua.

**La marea.** El agua sube y baja en toda la marisma, con dos estados que se ven de lejos. Baja, salen bancos de barro por los que se anda. Alta, quedan tapados y se va en barca. Es más lenta que la del Archivo, y en cada paso importante hay una campana que la llama, como allí: nunca hay que esperar.

**Tres maneras de ir al fondo:**

- **Por la calzada de tablas:** larga y segura, con faroles.
- **En barca, por los canales:** rápida, pero te lleva por los juncos y por la niebla.
- **A pie por el barro con marea baja:** la más corta, y te puede pillar el agua. Si te pilla, te devuelve a lo último seco, como en el Archivo.

## Los sitios

1. **La última tierra firme** (noroeste). Sauces y prado. Empieza la calzada, y cerca está el carro de Corbin.
2. **Las salinas** (norte). Balsas cuadradas, rosas y blancas, con montones de sal. Abierto y luminoso: se ve de lejos y no se parece a nada del juego.
3. **El pueblo sobre pilotes** (centro). Ocho casas donde la calzada cruza el canal grande. Salineros y barqueros, el muelle con las barcas y la campana de la marea.
4. **El carrizal** (oeste, al sur del canal grande). Juncos más altos que tú y senderos estrechos; son plantas de agua, no un cultivo. Se alarga hacia el norte y deja libre la ladera de los acantilados. Dentro está el campamento de bandidos que ya existe, y al fondo el paso escondido a Gallows Crag.
5. **El bosque ahogado** (este). Árboles muertos en el agua y niebla que no se va. Aquí se ven las luces.
6. **La ermita** (sur). Una roca entre canales, a la que solo se llega en barca, con los tres monjes que quedan y los libros que salvaron. Han tapiado la ventana que da al Archivo.
7. **La calzada vieja** (sureste). Enlosada, hundida, con el campanario de una iglesia saliendo del agua. Solo se pisa con marea baja.
8. **El cerco de hielo.** Al final de la calzada vieja, delante del Archivo. Aquí sale la Bruja a cortarte el paso; vive en lo alto de los acantilados (13).
9. **El Archivo Anegado.** Tejados y una torre que asoman del agua. Se entra por una ventana de arriba, porque la puerta ya está hundida.
10. **El arenal** (la punta del sureste). Un banco de arena en mar abierto y un barco naufragado. Se llega en barca. No hay criaturas.
11. **El faro y la casa del farero** (la punta del este). Tomados por unos contrabandistas (dueño). La pasarela desde las salinas la han cortado ellos: se llega en barca, o andando desde el bosque ahogado con la marea baja.
12. **Los acantilados** (sur). Más abajo.
13. **La casa de la Bruja** (dueño), en lo alto de los acantilados, con la hierba blanca alrededor.

Al oeste, donde el suelo se vuelve blanco, sigue la salida a Rimewater. **Pista a la vista de todos:** la gente cree que el frío viene de allí, pero cuanto más cerca estás de Rimewater menos hielo hay en el agua, y cuanto más cerca del Archivo, más.

## La Bruja y su casa

**Decidido por el dueño:** vive en lo alto de la colina, junto al mirador. Desde ahí ve toda la marisma y tiene vigilado el Archivo. La gente subía al mirador y dejó de hacerlo cuando ella se instaló, porque no se fía. Se puso ahí para estudiar a la criatura que hay justo debajo, en la cueva, por si era un peligro para ella y para el pueblo. Si te ganas su confianza, te avisa de la cueva.

**Propuesta mía:**

- **Vino por la criatura y se quedó por el camino.** Desde arriba fue la primera en ver que la calzada se hundía, y empezó a sujetarla.
- **La luz azul es su farol.** De noche baja y recorre la calzada helando los pilotes.
- **Cruza el agua helándola.** Cuando alguien se acerca al Archivo lo ve desde arriba y baja a cortarle el paso, dejando placas de hielo en el agua hasta el cerco (8). Quien las siga al revés llega a su casa.
- **Su casa cuenta la verdad sin que nadie la explique:** un plano de la calzada con la fecha de cada tramo que ha cedido; las cosas de los que se perdieron, secas y con su nombre, para devolverlas; y en la pared, rayas con fechas, como las de medir a un niño: es lo que ha crecido la criatura de abajo.
- **Su nombre.** En el pueblo ya nadie lo dice. Uno de los monjes sí, y al saberlo cambia también en su página del bestiario. Provisional: Halla.

## Los acantilados y su cueva (idea del dueño, 24 de diciembre)

**Los acantilados** (12, al sur). Una colina de hierba que acaba de golpe sobre la desembocadura y el mar. **La subida empieza en la curva del canal y la pared va siguiendo su orilla** (dueño), sin un trozo de tierra en medio; cuanto más cerca del mar, más alta. Es la primera zona del juego con acantilados, y usa los desniveles que ya hay (tres alturas). Encaja con que Gallows Crag, un risco, esté justo al sur: el paso escondido sale por detrás de la colina, entre los últimos juncos. Arriba están el mirador, desde el que se ve toda la marisma, y la casa de la Bruja.

**La cueva** (secreto E). Decidido por él: una cueva pequeña al pie del acantilado, con criaturas de agua y un secreto al final, probablemente un artefacto. Delante hay un trocito de agua honda que de normal no se cruza. Se entra:

- **con la marea baja,** cuando el agua se retira y queda una playa;
- **o absorbiendo ese agua,** si tienes mucha maestría de agua. Es la idea del lago (`design-notes.md` §4): con poca maestría el agua baja un palmo y vuelve, y así entiendes que vas bien encaminado.

**Propuesta mía:**

- **La escarcha,** con la misma maestría, también debería poder: el oleaje rompe el hielo fino. Los demás elementos, nada.
- **Se baja** por unos escalones cortados en el acantilado hasta una repisa. Desde ahí se ve la boca, al otro lado del agua.
- **La pista es un bufadero:** un agujero en el fondo de una hondonada de la colina. Con la marea alta resopla a cada ola, con un silbido y agua pulverizada. Se ve y se oye de lejos y dice que debajo hay un hueco que da al mar.
- **Cómo funciona** (el dueño corrigió la primera versión: el agua no puede subir más que la marea). Lo que sale es **aire**. Con la marea alta la boca queda tapada y dentro queda aire atrapado; cada ola que entra lo empuja, y solo puede salir por el agujero, que es estrecho. El agua nunca pasa de la línea de la marea, y la sala del fondo queda por encima, seca. Los bufaderos de verdad funcionan así. Desde el arenal, con la marea baja, también se ve la boca.
- **La marea que te encierra es la que te saca.** Si sube contigo dentro, te pones bajo el agujero y el soplo de la siguiente ola te levanta hasta la hondonada, como las corrientes de la Aguja. O esperas a que baje.
- **Por dentro, tres salas:** la boca, de arena mojada; una galería baja con charcas, donde acechan las criaturas y que se inunda con la marea alta; y la del fondo, más alta que cualquier marea. A oscuras, con brillos en las charcas.
- **Al fondo, un cangrejo ermitaño enorme** que lleva de concha la proa del barco del arenal, que es justo lo que le falta al naufragio. En cangrejos más pequeños se ve antes la costumbre: uno lleva un farol, otro un cubo.
- **Por qué es un peligro:** crece, y cada vez que la concha se le queda pequeña busca otra mayor. Ya va por un barco. Lo siguiente de ese tamaño son las casas del pueblo.
- **Dos maneras de resolverlo:** pelear con él, o darle una concha más grande. El casco del arenal (secreto B) flota con la marea más alta: se lleva con la barca hasta la boca, se muda y se va al mar.
- **El artefacto queda en la concha vieja,** de las dos maneras. Dos ideas: **la caracola,** que suena bajito al entrar en un sitio donde te queda un secreto por encontrar, sin decir dónde (mi favorita; si sonara más al acercarte, los encontraría ella por ti); o **la concha,** que si te quedas quieto un momento para el siguiente golpe.

## Las misiones y lo que duran

**El dueño (24 de diciembre):** cada mapa tiene que dar para lo mismo que la cantera, en una misión o en varias, y no hace falta que las dé la misma persona.

Los minutos son a ojo, andando y peleando con calma, **sin contar las mazmorras**. Se miden al montar cada zona.

| Marisma | Quién la da | Dónde | Minutos |
|---|---|---|---|
| El carro (ya existe) | Corbin | 1 | 3 |
| **El camino que se hunde,** la principal | La gente del pueblo; empieza en las salinas | 2, 3, 4 y 5 | 15 |
| **La Bruja,** su segunda parte | El pueblo, que quiere acabar con ella | 7, 8 y 13 | 10 |
| **La marea grande,** su final (al dueño le parece bien) | Llega sola, tras lo de la Bruja | 2 y 3 | 8 |
| **El farero** | El farero, en el pueblo | 3, 5 y 11 | 12 |
| **La campana hundida** | Los monjes | 6 y 7 | 10 |
| **La criatura de la cueva** | La Bruja, si se fía de ti; o la encuentras tú | 12 y 13, y 10 si le llevas el casco | 8 |
| Los secretos que quedan (B, C y D) | Nadie | 4, 5 y 10 | 6 |
| **En total** | | | **unos 72** |

| Cantera | Minutos |
|---|---|
| El derrumbe | 3 |
| Las tres bocas y bajar la barrera | 15 |
| La noche de los bandidos | 12 |
| El Coloso, con los canteros | 8 |
| El encargo de la capital | 10 |
| Los secretos, con la piedra que anda | 19 |
| **En total** | **unos 67** |

- **Sin las dos propuestas** la marisma ya sumaba unos 56, pero la principal se quedaba corta (25, frente a los 35 de la cantera), no tenía un gran momento con la gente, y en las salinas y en la ermita no había nada que hacer.
- **Con ellas,** lo principal más el farero son unos 48, lo mismo que las misiones de la cantera. La campana y la cueva son para quien quiera quedarse.

## La misión: el camino que se hunde

**Se llamaba «las luces»;** el dueño pidió cambiarlo, porque se confundía con las farolas de la capital. En inglés, *The sinking road*.

El verbo es **averiguar**, y cada cosa se averigua haciéndola, no hablando. Varios han perdido el carro o a alguien por seguir una luz, y cada uno cuenta algo que no cuadra con lo de los demás. **Todos dicen la verdad: son tres luces distintas.**

1. **La amarilla.** Un farol en una pértiga. La llevan los del carrizal para que los carros se metan en el barro y los vacían; y sobre todo para que nadie ande por el camino de noche, que es cuando pasa su carga.
2. **La pálida.** Las criaturas de niebla. Van a cualquier luz, y rondan el faro, porque los contrabandistas lo encienden un momento cada noche para avisar a su barco. Si las sigues, lo descubres. Si conjuras un fuego fatuo tuyo, vienen a él.
3. **La azul.** Te saca del camino, y al rato el tramo donde estabas se hunde. Alguien está apartando a la gente. Si la sigues hasta el final, bajo las tablas ves los pilotes helados. Es la Bruja.

**Actos (borrador):**

- **Antes:** el carro de Corbin. Iba detrás de un farol.
- **Primero:** acompañas un carro de sal, de las salinas al pueblo y por la niebla, y ves las luces. A cuál sigues primero lo eliges tú.
- **Segundo:** los del carrizal, de noche y con el mismo sigilo de la cantera; los juncos te esconden. El pueblo lo da por resuelto, pero la calzada se vuelve a hundir.
- **Tercero: la Bruja.** El pueblo te pide que acabes con ella. Puedes ir directo al cerco (8) y pelear, o averiguar antes: seguir la luz azul, ver bajo las tablas los pilotes helados, y subir por sus placas de hielo hasta su casa (13), donde está el plano de la calzada.
- **Cuarto:** llegas a ella sabiendo la verdad o sin saberla. Las tres maneras están abajo. Si se fía de ti, te cuenta lo de la criatura que tiene debajo.
- **Quinto: la marea grande** (más abajo).
- **Último:** el Archivo. Con el Archivista vencido, el agua deja de empujar.

**La Bruja, según cómo llegues.** Las tres dan la misma experiencia y cuentan para los encargos de Tobin. Lo demás cambia. Los dos artefactos le parecen bien al dueño (24 de diciembre), y la caída de la Bruja es idea suya:

| | La vences sin más | Hablas con ella | Llevas a alguien a ver el hielo |
|---|---|---|---|
| **Artefacto** | **El corazón de escarcha:** al que te golpea de cerca se le hiela el brazo y se queda congelado un momento. Tarda en rehacerse | **La cuerda de Halla:** cuando un golpe te iba a matar, te saca de ahí con un hilo de vida. Se rehace al descansar | La cuerda |
| **El pueblo, antes** | Te lo agradece, hasta que la calzada se hunde | Sigue sin fiarse de ella | Dejan de odiarla |
| **La marea grande** | Sin ella: medio pueblo queda bajo el agua hasta que resuelvas el Archivo | Hiela los pilotes a la vista de todos. Una ola la tira al mar y **nadie va**: la rescatas tú, en el Archivo | La misma ola, pero **uno del pueblo corre y la saca** |
| **Cuándo la perdonan** | Nunca | Cuando sales del Archivo con ella | Esa misma noche |
| **La cueva** | La buscas tú | Te avisa | Te avisa |
| **Su casa** | **La destruye ella antes de morir** (dueño): no queda nada que llevarse | Una cama y su mapa | Lo mismo, y se vuelve a subir al mirador |
| **Lo que sabe** | Se pierde con ella | **Un rumor** (dueño): te cuenta de un tesoro en un sitio lejano | El mismo rumor |

- **Hablar no quita la pelea.** No te deja pasar porque cada vez que alguien abre el Archivo sube el agua. Quiere saber si aguantas lo que hay dentro, así que pelea contigo, a prueba.
- **La cuerda** es la que usa para sacar a la gente del barro. Hace contigo lo que hace con todos.
- **Si la matas (dueño).** Antes de morir dice algo como «al menos me aseguraré de que no te quedes con todo mi conocimiento», y lanza un conjuro a su casa, que se destruye. Solo te queda el amuleto que llevaba en la ropa, que es el corazón de escarcha. **Con qué la quema (propuesta):** con la llama azul de su farol, porque toda su magia es de hielo. Es un fuego frío: la luz azul sale del cerco, cruza el agua y la casa arde en azul. Quedan las vigas negras con escarcha encima, que no se derrite nunca y se ve desde media marisma.
- **Cómo se entera el jugador de a quién ha matado:** esa noche el hielo de los pilotes se derrite y la calzada cede. No hace falta que nadie lo explique.
- **El rumor (dueño)** te lo cuenta al salvarla, por cualquiera de los dos caminos. Es de un tesoro que se puede encontrar igual sin él: solo ayuda a llegar antes. Usa el sistema de rumores que ya hay. **Dónde (propuesta):** en Rimewater, bajo el hielo del lago, de donde vino ella; se decide al diseñar esa zona.
- **Vencerla sin saberlo no es una mala acción** y no baja el karma: el juego no te riñe, lo ves. Si ya sabías la verdad y la matas igual, sí.

**La marea grande (al dueño le parece bien, 24 de diciembre).** Es el equivalente al Coloso con los canteros: una noche en la que está todo el mundo. **Empieza cuando te acercas al Archivo por primera vez** (de acuerdo con el dueño): con la Bruja ya resuelta te acercas a la ventana, el agua sube de golpe, tapa el cerco (8) y se ve venir el mar hacia el pueblo. Así nadie se la salta yendo directo a la mazmorra.

1. **Se rompe el dique de las salinas** por tres sitios. Se tapa con lo que sujeta (tierra, arena, escarcha, acero, planta), y los salineros traen sacos mientras les cubres.
2. **La calzada se hunde por tramos** con gente encima, y hay que sacarla. Con cada ola suben criaturas.
3. **Quién acude depende de lo que has hecho.** La Bruja, si vive, hiela los pilotes a la vista de todos, y ahí el pueblo ve quién era. El farero, si lo salvaste, enciende el faro y se ve dónde está cada uno. Los monjes, si tienen su campana, avisan de cada ola. Sin nadie también se aguanta, pero se pierde medio pueblo hasta que resuelvas el Archivo.

4. **La ola (idea del dueño, 24 de diciembre).** Si la Bruja vive, en lo peor de la marea le rompe una ola encima mientras sujeta el pueblo con su hielo. Pierde pie y cae al mar.
   - **Si el pueblo ya no la odia,** alguien sale corriendo, se tira y la saca.
   - **Si aún recelan,** nadie se mueve, aunque los esté salvando. Eres tú quien va a por ella, y para eso te metes en el Archivo.

**La encuentras en la entrada del Archivo** (dueño), donde la ha arrastrado el agua. Dice algo así: nunca quiso tener que entrar en este sitio, y ahora la única salida es llegar al final. Ha gastado toda su magia en poner a salvo al pueblo y no puede ayudarte. Se queda ahí, junto a la puerta.

**Lo que le añadí (al dueño le parece perfecto):**

- **La saca quien más la odiaba.** Es la persona a la que llevaste a ver el hielo: un barquero que perdió a su hermano siguiendo una luz. En casa de la Bruja estaban las cosas del hermano, secas y con su nombre. Es el que se tira al agua.
- **Cómo sabes dónde está:** su farol azul. Se apaga en el agua, y al rato se ve brillar, muy flojo, en la ventana del Archivo. Toda la misión iba de seguir luces, y la última es esta.
- **La única salida es para ella, no para ti.** El agua ha cerrado el camino y ella no tiene fuerzas para nadar. Tú sí puedes salir y volver: encerrar al jugador en una mazmorra que quizá aún no puede acabar sería un problema.
- **No hay prisa.** Espera en lo seco el tiempo que haga falta, y tiene algo que decir cada vez que pasas por la puerta.
- **Al acabar sale contigo,** y el pueblo la ve salir. Ahí la perdonan también en ese camino, solo que más tarde.
- **Si la salvó el pueblo,** o si está muerta, al amanecer se ve de dónde viene el agua y te piden que bajes al Archivo.

**Cómo cambia la gente:** al principio, puertas cerradas y nadie sale con niebla; al final, barcas por los canales de noche y con niebla.

**Cómo cambia el sitio:** al resolver el Archivo, el agua baja para siempre un palmo. La calzada vieja queda seca, sale la iglesia entera y hay más salinas.

## La otra misión: el farero (idea del dueño, 24 de diciembre)

**Lo que ha pasado.** En la isla del faro vivía el farero, en la casa de al lado. Hace unas semanas llegaron unos bandidos, contrabandistas, y lo echaron. Usan el faro de noche para colar cargamentos; de qué, se decide después. Él está en el pueblo pidiendo ayuda.

**Al llegar no hay pelea.** El jefe quiere hablar contigo. Te cuenta lo que hacen y te ofrece una parte si te callas. Para fiarse te pide una prueba: que vuelvas al pueblo y traigas al farero. Es una emboscada, y tú lo sabes. Al estar tan cerca del principio del juego, no tienes que atacarle tú: lo hacen ellos, o se lo llevan para venderlo como esclavo.

| Qué haces | Qué pasa |
|---|---|
| **Los echas** | El farero vuelve a su casa y el faro a encenderse. El faro es un **puerto**: viaje rápido en barco, y a ti te sale mucho más barato porque la gente se acuerda. Aparte, un **artefacto bendito**, el cristal del faro (propuesta) |
| **Lo traicionas** | Te dan un **artefacto maldito**, que solo se consigue así: el farol ciego (propuesta) |

**Lo que añadí yo.** Al dueño le parecen bien la tercera salida, la pista, que el farero no muera y que la traición baje el karma y no la reputación:

- **Una tercera salida: la trampa del revés** (al dueño le parece bien). El jefe quiere que le lleves al farero engañado. Le dices que sí, pero al farero se lo cuentas todo. Reunís a gente del pueblo (idea del dueño: Corbin, si le salvaste el carro; los salineros, si acompañaste el suyo), que se esconde en las barcas. Llegas con el farero como si lo entregaras, los contrabandistas salen confiados a cogerlo, y los emboscados son ellos. Mismo final que echarlos, con la pelea más fácil y el jefe vivo para darte nombres.
- **Te puedes arrepentir hasta el último momento,** cuando ya lo están agarrando.
- **Se puede olfatear antes de hablar.** Dicen que es sal y licor sin pagar impuestos. Si miras las cajas, algunas tienen cadenas y argollas. No es solo licor, y ya sabes con quién tratas.
- **La traición no la ve nadie.** Baja el karma, que es lo que eres, pero no la reputación, que es lo que saben: el juego ya distingue las dos cosas. En el pueblo te preguntan por él.
- **Queda un hilo.** Si se lo llevan, no muere. Puede aparecer más adelante entre la gente a la que liberas en la misión que da pie a tu propio pueblo (`asentamiento.md`), y te reconoce.
- **El maldito: el farol ciego** (al dueño le gusta). Un farol que en vez de dar luz se la traga: a tu alrededor se apagan antorchas y hogueras, y de lejos no te ven. Tú sigues viendo la silueta de quien tengas cerca. Se enciende y se apaga cuando quieras. Es lo contrario del farol de los artificieros, así que no lo deja inútil.
- **El bendito: el cristal del faro.** Un trozo de la lente vieja. Fuera de una pelea te lleva a la última hoguera que encendiste, y desde ella otra vez al sitio de donde te fuiste. Un faro sirve para eso, para volver.
- **No se cobran las dos cosas.** Si después de traicionarlo echas a los contrabandistas, el faro se enciende, pero sin farero no hay puerto barato.
- **Son la misma banda que la del carrizal.** El campamento es su parte de tierra y el faro la de mar. Así las luces amarillas tienen motivo, y a ellos les viene bien que se le eche la culpa a la Bruja.
- **Lo que se nota en la zona:** con el faro encendido la niebla se abre alrededor del camino y hay menos criaturas; a oscuras, sigue igual. Puede encenderse con tu elemento.

**El otro puerto son los muelles de la capital** (dueño), y con ellos otra manera de entrar en la ciudad (`capital.md`). Por la costa y río arriba. **Faltan** los muelles y el dinero; hasta entonces el barco espera. La lista de todos los puertos previstos está en `zonas.md`.

## La campana hundida (propuesta; al dueño le gusta, salvo el premio que tenía)

**La piden los monjes de la ermita.** La campana de su iglesia (secreto A) llamaba a la marea desde antes de que hubiera pueblo. Se hundió con la torre y aún suena bajo el agua.

**La saca la marea, no la magia.** Así se han sacado barcos hundidos de verdad:

1. Con la marea baja vas andando a la iglesia y atas a la campana la barca y unos toneles vacíos.
2. Llamas a la marea. El agua sube y la levanta ella sola.
3. La llevas flotando por los canales hasta la ermita. Suena a cada golpe, y las criaturas del agua la oyen.
4. La cuelgas, y con ella se vuelve a ver la ermita desde lejos: suena con cada marea.

**La recompensa: la campanilla encantada** (idea del dueño, 24 de diciembre; todo este apartado le parece bien), un artefacto que se toca **en combate**. A las criaturas de alrededor las atonta: se desorientan, no saben dónde estás y dejan de atacarte un par de segundos. Se tiene que recargar.

**Cómo:**

- **Se carga con tu magia:** cada golpe de tus hechizos la llena un poco, y se ve en ella, con el color de tu elemento. Mejor que cargarla matando, porque contra un jefe no hay a quién matar y se quedaría vacía justo cuando más falta hace.
- **El sonido se ve:** un aro que se abre desde ti, unas seis casillas. A quien toca se le corta el ataque que estaba preparando y se queda buscándote.
- **Si pegas a uno, ese se espabila,** y los demás no. Sirve para escapar, para curarse o para elegir a cuál pegas.
- **A los jefes, menos rato:** lo que ya hace el juego con todo lo que aturde. **Al Archivista, entero:** fue monje y conoce esa campana. Así, quien ha hecho la misión lo tiene algo más fácil en el jefe, y los puzles quedan como están.
- **El botón:** la cruceta está libre entera, y también apretar el stick derecho. Para algo de combate, mejor el stick, porque con la cruceta sueltas el de andar. En el teclado, la Q. Todo se puede cambiar.

**Descartado:** que llamase a la marea desde cualquier sitio (se cargaba los puzles del Archivo) y que solo avisara de quien te ha visto (al dueño le pareció flojo).

**Se juntan las dos novedades de la zona,** la barca y la marea, así que conviene que venga después de haber usado cada una por separado.

## Criaturas, con motivo

Los que acechan esperan donde se paran los carros. Los de la marea, en los canales. Las nieblas, en el bosque ahogado. Los arqueros de escarcha son de la Bruja y guardan los pilotes: no atacan a quien va por el camino, solo a quien se acerca al hielo.

## Secretos (ideas)

- La iglesia hundida: su campana aún suena bajo el agua. Es la misión de los monjes, y se puede empezar encontrándola.
- El barco del arenal solo flota con la marea más alta.
- El paso del bosque ahogado al faro, con la marea baja: las nieblas lo tapan y se apartan si las llamas con una luz tuya.
- Un canal cegado, detrás de una pared de juncos: se cruza conjurando, como el río.

## Dudas

- **Dos cosas nuevas y grandes:** una barca en la que vas montado y dirigida por ti (hoy solo se remolca), y la marea en un mapa entero (hoy, por salas).
- **Partidas que ya hayan acabado el Archivo:** la marea grande no puede pasar, porque el agua ya bajó. Encuentran la zona como queda al final.
- **Cuatro misiones en una zona.** Se cruzan, pero se hacen en cualquier orden y ninguna espera a otra. La marea grande es la excepción: solo espera a la Bruja, y lo demás que hayas hecho se nota en ella.
- **El tamaño.** Por la calzada, andando sin parar, se tarda unos 50 segundos de punta a punta. Si al montarla sabe a poco, cabe crecer hasta 256 casillas de lado sin partir el mapa.
- **El mar está decidido:** al este y al sureste. Encaja con la costa de la que habla el sastre de la capital y con el extremo «mar» del canal del Archivo.
- **Que averiguar no sea leer.** Pocas palabras por persona, y las pistas en el suelo.
- **Que no sea todo marrón.** Por eso las salinas rosas, el carrizal dorado y el hielo azul.
