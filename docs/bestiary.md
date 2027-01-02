# El bestiario

**Desde la v0.218, comprender una cuesta más** (encargo del dueño, 30 de diciembre): abajo, «Comprender una criatura».

**Versión 0.1, construida** el 23 de diciembre sobre la v0.95, con el visto bueno del dueño y sus cambios. Los números son bases para probar.

![Una criatura comprendida](bestiary/understood.jpg)

Las imágenes son capturas del juego con datos de prueba (41 derrotados, etc.). Los círculos son las criaturas tal como se dibujan hoy.

## La idea

El bestiario lo escribe tu mago. Empieza en blanco y cada página se llena con lo que has vivido: ver una criatura, recibir su magia, esquivarla, vencerla. Es la regla del juego (la magia se aprende al enfrentarte a ella) aplicada a quien la lanza.

El dibujo cuenta cuánto sabes, como el mapa que se aprende:

| Etapa | Cuándo | Dibujo | Qué hay escrito |
|---|---|---|---|
| Sin descubrir | No la has visto | Hueco de puntos con «?» | Nada. Los huecos solo salen en sitios que ya has pisado |
| Vislumbrada | La has tenido a la vista (6 casillas) | Carboncillo, una mancha con su forma | Nombre, dónde estaba, cómo se mueve |
| Enfrentada | Te ha lanzado algo o la has vencido | A tinta | Cada hechizo que te ha lanzado; vida y daño, tras vencerla |
| Comprendida | Todos sus ataques, sus victorias y una sin un rasguño (v0.218) | A color, con sello dorado | Todo, y una última nota de tu puño y letra |

![Una criatura solo vislumbrada](bestiary/glimpsed.jpg)

**Comprender una criatura (v0.218).** Hacen falta tres cosas: las barras de todos sus ataques, unas cuantas victorias y haber vencido a una que te atacó y no llegó a tocarte (pararla con el escudo vale). Cuántas, según las que hay en su zona cada vez que entras:

| Cuántas hay | Victorias | Barra de cada ataque | Alto y ancho | Nota de después de muchas |
|---|---|---|---|---|
| 25 o más | 15 | 30 | con 5 | 100 |
| 15 a 24 | 10 | 30 | con 4 | 60 |
| 8 a 14 | 5 | 20 | con 3 | 30 |
| Menos de 8, y forajidos (cuentan los que se rinden) | 3 | 15 | con 2 | 15 |
| Jefes, bestias de las cacerías y sorbos | 1, sin lo del rasguño | 10 | con 1 | no tienen |

Hasta comprenderla, su retrato es un primer plano a tinta; después, entera y a color. El aviso rojo de un ataque sale al llenar su barra, sin esperar a lo demás.

**Comprender un ataque.** Cada ataque de cada criatura tiene una barra (hasta la v0.217, de 10 puntos para todas). Recibirlo da 1, esquivarlo o pararlo 2, y la esquiva perfecta 3: la misma proporción con la que hoy enseñan maestría. Quien no esquiva bien también llega, más despacio. Junto a la barra, a su misma altura, pone «Visto», «Casi» o «Comprendido».

## Qué hay en una página

- **Arriba:** dibujo, nombre, dónde vive, derrotados (y de élite), vida y daño al nivel más alto que has vencido, paso.
- **Su magia:** cada hechizo con su elemento y forma, cómo avisa y su barra.
- **Cómo es:** solo lo que el juego hace de verdad: a qué distancia te ve, si avisa a los suyos, la distancia que guarda, si vuela, si la lava le hace menos.
- **De élite:** el triple de vida, golpes un 40% más fuertes y resistencia al control. Se escribe al vencer a la primera.
- **De tu puño y letra:** una o dos frases en primera persona, una al conocerla y otra al comprenderla.

## Medidas y comparación (idea del dueño; montado en la v0.159)

- **Las tarjetas y el retrato grande:** cada criatura llena su sitio, sin escala común.
- **Su tamaño,** una sección de su página, en tres pasos (dueño, 28 de diciembre): a ojo; alto y ancho en metros; y al final cuánto varían y el dibujo. Con el dibujo ya se ve el ancho, así que nunca va antes que las medidas.
- **Cuántas hacen falta depende de cuántas hay** (dueño): la tabla de arriba. Los jefes, con una. Un forajido que se rinde también cuenta.
- **El dibujo:** la hoja siguiente. Un lápiz os dibuja deprisa la primera vez; después ya está. La persona eres tú, con tu raza y tu ropa, a tu altura (humano 1,75 m; elfo 1,85; enano 1,35; mediano 1,10; orco 1,95: propuesta de Claude), y debajo una frase tuya que depende de ella.
- Las medidas salen de la tabla de tamaños (`tamanos.md`), que sigue abierta: si cambia, cambian solas. Hasta que se aplique, el libro dice más ancho del que tienen en el mundo.
- **Falta del Cartógrafo:** gente de frente y de cuerpo entero (dueño: «tampoco hace falta currárselo muchísimo, pero sí medio decente»; servirá para todas las escenas de frente; pedido el 28 de diciembre, `para-cartografo-gente-de-frente.md`, con tantas rondas de revisor como hagan falta: no puede quedar raro), y los retratos de las demás criaturas. Tu mitad de abajo es de prestado.

## Las debilidades: hoy no existen

Lo he comprobado: **ninguna criatura común reacciona distinto a un elemento que a otro.** La única diferencia es la lava, que hace la cuarta parte a las que lanzan fuego. Una lista «prueba los diez elementos» como la de las notas de campo diría lo mismo en todas las páginas, así que no la he puesto.

Los señores de las mazmorras sí tienen reacciones: el fuego pone al rojo a la Madre Forja y el agua o la escarcha la agrietan, al Archivero Abisal, bajo el agua, solo le llega el rayo, y el Corazón de Piedra se abre al aturdirlo. Su página lleva por eso un apartado, **Lo que has descubierto**, que se escribe cuando lo haces tú. Mientras falte algo, deja una pregunta, nunca la respuesta.

![Un señor de mazmorra a medio conocer](bestiary/boss.jpg)

**Las naturalezas** ([naturalezas.md](naturalezas.md)) lo cambiaron el mismo día: las criaturas comunes y los guardianes reaccionan según de qué están hechos, y cada reacción se escribe aquí la primera vez que la ves.

## Qué da saber

Nada de daño extra. Son dos cosas:

1. **Ves venir sus ataques.** En cuanto comprendes un ataque, algo más de medio segundo antes de que lo use sale una señal roja cuya forma dice qué viene y hacia dónde. Hoy los orbes y las olas salen sin aviso, así que ahí es donde más sirve. Se puede apagar en las opciones («Avisos que has aprendido»).
2. **Una subida única de maestría** al comprender la criatura entera: para sus elementos, y otro tanto para sus formas, 100 puntos en las que piden 15 victorias, 80 en las de 10, 50 en las de 5 y 40 en las de 3 (dueño, v0.218.1; antes, 20 en todas); 60 en un guardián (el sello de una mazmorra da 150). Los señores no dan más, porque ya dan su sello. La magia derivada sin abrir respeta el tope de hoy.

| Ataque | Señal |
|---|---|
| Nova, aura | Ondas que se abren a su alrededor, hasta donde llegará el golpe |
| Orbe | Una chispa que se junta en el lado por donde saldrá, y una flecha pequeña |
| Lanza, flecha | Una línea que crece hacia ti, con punta |
| Rayo continuo | Dos líneas paralelas |
| Ola | Un frente ancho, tan ancho como la ola |
| Cadena | Un zigzag |
| Trampa | Un anillo que se cierra a tus pies |
| Órbita | Arcos que giran a su alrededor |
| Golpe, embestida | El barrido del arma por delante |

![Las señales](bestiary/signs.jpg)

Aviso: quieres un comienzo más duro más adelante. Las señales tiran un poco hacia el otro lado, pero solo contra lo que ya has aprendido a esquivar.

## Dónde va en el libro

**Pestaña propia en el Diario, entre Notas de campo y Combos.**

A la izquierda, estampas ordenadas por el sitio donde conociste a cada una; las mazmorras cuentan como un solo sitio. Lo prefiero a una lista por elemento porque cuenta tu viaje y los huecos dicen dónde queda algo por ver. A la derecha, la página. Al escribirse algo sale un aviso corto en el mundo, y la pestaña y la estampa se marcan hasta que la lees.

## Quién entra

- **28 criaturas comunes**, contando el gólem de la mina. El gólem de las profundidades queda fuera: su piso ya no se usa.
- **9 jefes:** cinco guardianes y cuatro señores de mazmorra.
- **Forajidos comunes**, en su propio apartado: bandido, matón, arquero, asesino y sectario. Una página por tipo, igual que las criaturas: cómo pelean y un solo número de derrotados. **No se apunta a quién soltaste, entregaste o remataste** (dueño, 23 de diciembre): el juego será muy grande y habrá muchísimos. Los golpes y las flechas se comprenden, pero no dan maestría; la magia del sectario sí.
- **Forajidos con nombre**, cada uno con su página: aquí sí se escribe quién lo buscaba, si lo querían vivo o muerto, y qué hiciste con él, en una sola palabra: asesinado, entregado, perdonado. **Todavía no existen.** Hasta entonces, el jefe bandido de los campamentos es un tipo común más.
- **Fuera:** vecinos, guardias y gente de los gremios. No se pelea con ellos. Si un día se pelea, entran en ese apartado.

![Un forajido común](bestiary/people.jpg)

![Maqueta de un forajido con nombre, sin construir; «Rufo el Tuerto» es un ejemplo inventado](bestiary/named.jpg)

## Partidas guardadas

El juego solo guarda un total de derrotados, sin decir de qué, y ese reparto no se puede recuperar. Las partidas empiezan con el bestiario en blanco, salvo los señores cuyo sello tienes y los guardianes que constan en las misiones de Tobin, que salen como enfrentados y vencidos una vez. El total de Conocimiento se queda como está.

## Qué hace falta del Cartógrafo

- **La capucha del jefe bandido** (`npcBanditChiefFront`) está dibujada plana por arriba, como cortada. No la corta el juego: sale igual en la v995 del Cartógrafo. Hay que cerrarla en redondo, como las de los otros cinco forajidos.
- **Cuando haga las criaturas pequeñas:** a la vez la figura desde arriba, para el mundo, y un retrato de frente, para el libro. Son 28. Hechas las cuatro de piedra (v0.158 y v0.158.1), con los retratos a la misma escala.
- **Los 9 jefes tampoco tienen retrato de frente.** La Madre Forja usa por ahora su figura desde arriba.
- **Retratos de frente: montados 41** (v0.212, `world/dress.gd`, `tools/carto/fronts.py`), de los dos diseños. El libro dibuja el que has visto y luego el que te atacó; si te han atacado los dos, un botón cambia de uno a otro (decidido por Claude). En la tarjeta se ve de cerca y en la página, entero.
- Fondo transparente, a color y con la figura entera dentro del lienzo. El carboncillo y la tinta los saca el juego.

## Cómo está hecho

- `godot/data/bestiary_data.gd`: textos y números. `godot/core/bestiary.gd`: lo que sabes y cómo se aprende. `godot/ui/bestiary_pages.gd`: las páginas. `godot/world/foretell.gd`: las señales.
- En la partida, dos campos opcionales: `beasts` (las páginas) y `been` (sitios pisados).
- Cada ataque enemigo recuerda quién lo lanzó (`who`), y lo pasa a los golpes, las esquivas y los bloqueos.
- Los textos van en su propia tabla, `godot/i18n/bestiary.csv`.
- Prueba: `node tools/godot/test.mjs bestiary`, con partes que se pueden pedir sueltas.

**Los sorbos y el Gran Trago** (la capital) solo salen una noche, así que sus páginas se completan al terminar la misión de las farolas, aunque no hayas comprendido cada ataque (decidido por el dueño, 23 de diciembre). No enseñan magia aparte: ya la da la misión. Una partida que la terminó antes las encuentra completas.

## Más adelante

**Forajidos con nombre** (idea del dueño, 23 de diciembre). Rendirse y decidir (soltar, entregar, rematar) ya existe: quien se rinde y sueltas promete que lo deja. Con el tiempo debería acabar siendo cosa de ciertos jefes con nombre, los que el juego te pida capturar o matar, y no de cada bandido. Es un cambio en los campamentos y los encargos, aparte del bestiario. Por decidir: si los comunes dejan de rendirse del todo, y qué pasa entonces con su karma.

La academia de la capital, si se hace, podría pedirte copias de tus páginas.
