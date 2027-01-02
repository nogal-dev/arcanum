# Naturalezas de las criaturas

Sobre el Bestiario 0.1. **Construidas el 23 de diciembre** con la tabla corregida por el dueño. Los números son bases para probar: están en `godot/data/nature_data.gd`, las reglas en `godot/world/natures.gd` y las pruebas en `node tools/godot/test.mjs natures`.

## La regla que manda ahora (dueño, 2 de enero de 2027; sin montar en el juego)

**Cómo reacciona una criatura depende de su cuerpo, no de su elemento.** Que sea de fuego no quiere decir que el agua la apague: si tiene piel y no lleva fuego encima, no hay nada que apagar.

- **Las que están hechas de su elemento** (una gota de escoria, una piedra que anda, un elemental) siguen con la tabla de abajo.
- **Los animales y monstruos de piel, pelo, pluma o concha** solo tienen las reacciones que les pegan, casi siempre una o dos, pensadas con cada uno. También la de avivarse con su propio elemento: solo si tiene sentido.
- **Pueden compartir** las de un cuerpo parecido: a varios de pelo les puede pasar lo mismo.
- **Resistencias, aparte:** que un elemento haga algo más o algo menos de daño según lo que son podría estar bien en el futuro. Por pensar.

**A quién le toca revisión** (propuesta de Claude; hoy todas usan la tabla entera):

| Cuerpo | Criaturas |
|---|---|
| Hechas de su elemento: se quedan | Gota de escoria, las cinco de piedra, gotita, escarchillo, mole glacial, remolino de polvo, fuego fatuo de niebla, céfiro, centinela de hierro, centinela de la tormenta, gólem de yunque, acechador del pantano |
| Objeto con algo dentro: por su objeto | Olla a presión (ya tiene la suya), rana de papel y serpiente de pergamino (papel: arden), ermitaños de tintero y del depósito (tinta) |
| Animal: una o dos propias | Salamandra, mantis, anguila, medusa, pulpo, pez pluma, halcón, comadreja, chotacabras, gusano de hielo, araña de carámbano |
| Persona o con forma de persona | Arquera de hielo, lancero del cielo, llamavientos |

La salamandra sí lleva brasa en la garganta cuando va a escupir, así que el agua se la apaga: ahí la regla y la tabla dicen lo mismo. Los guardianes se miran uno a uno.

## La idea

Hoy ninguna criatura común reacciona distinto a un elemento que a otro. Con esto, cada una está hecha de algo, y tu magia lo nota: el agua le corta el hechizo a una de brasa, el fuego se contagia entre las de planta.

Reglas:

- **Su propio elemento la aviva** (dueño, 23 de diciembre). Lo mejor es siempre pegarle con otra cosa. Es la única reacción mala, y es la misma para todas.
- **Una reacción es algo que pasa, no más daño ni menos.** Sin porcentajes, sin inmunidades y sin curarlas. Si una casilla está vacía, tu hechizo hace lo de siempre, con su estado y sus combos.
- **Con un solo elemento se puede ganar en cualquier sitio.** En la zona de tu elemento cuesta algo más, y lo lógico es empezar por otro camino.
- **La provoca el golpe que deja estado**, como los combos. La salpicadura de un orbe no la provoca.
- **Una vez cada 6 segundos** por criatura y reacción, para que nadie se quede clavado sin fin. Aviva, una vez cada 10, para que quien empieza con un solo elemento no lo pague en cada golpe.

## Las reacciones: seis buenas y una mala

Son pocas a propósito, para reconocerlas en plena pelea.

| Reacción | Qué hace |
|---|---|
| **Corta** | Si la pillas justo antes de atacar, pierde ese ataque y vuelve a empezar la espera |
| **Encoge** | Su siguiente ataque llega a la mitad de distancia |
| **Frena** | Se mueve un 40% más despacio durante 3 segundos |
| **Agrieta** | Durante 3 segundos, el siguiente golpe que reciba la aturde 0,8 segundos |
| **Contagia** | El estado que le has dejado salta a dos criaturas cercanas |
| **Arrastra** | El empujón la lleva el doble de lejos |
| **Aviva** (la mala) | Su siguiente ataque llega en la mitad de tiempo |

**Corta** es mi favorita, porque da otro uso a las señales rojas del Bestiario: comprendes un ataque, lo ves venir y puedes pararlo. Fuera de ese momento (0,6 segundos) no hace nada especial.

**Aviva** se nota sin ser cruel: una criatura que ataca cada 2 segundos gana un segundo cada 10, más o menos un ataque más de cada diez. No pega más fuerte, y ese ataque se esquiva como cualquier otro.

## La tabla

| | Brasa | Piedra | Agua | Escarcha | Aire | Hierro | Planta |
|---|---|---|---|---|---|---|---|
| **Fuego** | *Aviva* | Agrieta ¹ | Encoge | Corta | Contagia | Encoge | Contagia |
| **Agua** | Corta | Frena | *Aviva* | | Encoge | Agrieta ² | |
| **Tierra** | Encoge | *Aviva* | Frena | Agrieta | Frena | Agrieta | |
| **Viento** | Arrastra | Encoge | Arrastra | Arrastra | *Aviva* | | Encoge |
| **Acero** | | Agrieta | | Agrieta | | *Aviva* | Corta |
| **Planta** | | Frena | Encoge | | | | *Aviva* |
| **Escarcha** | Frena | | Frena | *Aviva* | | Agrieta ² | Frena |
| **Relámpago** | | | Contagia | | | Contagia | |
| **Vapor** | | | | Encoge | | Frena | |
| **Arena** | Encoge | | | | Frena | | |

¹ Con tres cargas de Quemado: calentar la roca hasta que se raja, como hacían los mineros.
² Solo si antes la has calentado con fuego (está Quemada): al rojo y luego al agua, igual que la Madre Forja.

El porqué de cada una:

- **Brasa:** el agua la apaga un momento, la tierra y la arena la cubren, la escarcha la entumece y el viento se la lleva como una chispa.
- **Piedra:** se parte a golpes de acero o si la calientas mucho, el agua la vuelve pesada, el viento la desgasta y las raíces se le meten en las grietas.
- **Agua:** el fuego la hierve y mengua, la tierra la hace barro, el viento la dispersa, la escarcha la espesa, la planta se la bebe y el rayo pasa de una a otra.
- **Escarcha:** el fuego deshace lo que preparaba, los golpes la rajan, el viento la hace resbalar y el vapor la derrite.
- **Aire:** el agua, la tierra y la arena le pesan y la llama viaja con él.
- **Hierro:** el fuego lo ablanda, la tierra lo abolla, el rayo salta de uno a otro y el vapor lo oxida.
- **Planta:** arde y contagia, el viento la deshoja, el acero la poda y la escarcha la adormece.

## Quién es de qué

| Naturaleza | Criaturas comunes |
|---|---|
| Brasa (4) | Salamandra de ascuas, Gota de escoria, Olla a presión, Mantis de atizadores |
| Piedra (5) | Bruto de piedra, Duende de guijarro, Púa de aguja, Montículo temblón, Gólem de la mina |
| Agua (4) | Gotita, Anguila, Medusa del archivo, Guardián ahogado |
| Escarcha (3) | Arquero de escarcha, Escarchillo, Mole glacial |
| Aire (6) | Remolino de polvo, Fuego fatuo de niebla, Halcón del vendaval, Céfiro, Llamavientos, Lancero del cielo |
| Hierro (3) | Centinela de hierro, Gólem de yunque, Centinela de la tormenta |
| Planta (1) | Acechador del pantano |
| De carne y hueso (2) | Llamamareas, Chamán de la tormenta |

- **De carne y hueso:** sin reacciones propias, igual que los forajidos. Son gente que usa magia, no magia que anda.
- **Los cinco guardianes** sí tienen naturaleza: brasa el Guardián de Ceniza, piedra el Coloso, escarcha la Bruja y el Corazón de Escarcha, aire el Señor de la Tempestad. En ellos y en los élites, las reacciones respetan la resistencia al control, y en los guardianes salen cada 12 segundos.
- **Los cuatro señores de mazmorra** se quedan como están: ya tienen sus propias reglas.

## Cuánto sirve cada elemento

| Elemento | Naturalezas | Criaturas comunes, de 28 | Aviva a |
|---|---|---|---|
| Fuego | 6 | 22 | Brasa (4) |
| Agua | 4 | 18 (15 sin ayuda del fuego) | Agua (4) |
| Tierra | 5 | 20 | Piedra (5) |
| Viento | 5 | 17 | Aire (6) |
| Acero | 3 | 9 | Hierro (3) |
| Planta | 2 | 9 | Planta (1) |
| Escarcha | 4 | 12 (9 sin ayuda del fuego) | Escarcha (3) |
| Relámpago | 2 | 7 | — |
| Vapor | 2 | 6 | — |
| Arena | 2 | 10 | — |

Con un solo elemento base, no tienes ninguna reacción buena aquí:

- **Fuego:** la Forja de Ascuas, menos contra sus gólems.
- **Agua:** el Archivo Anegado. En la Marisma Salada sí tiene, y allí nada se aviva con agua.
- **Tierra:** la Cantera Piedragrís y las profundidades del Corazón de Piedra.
- **Viento:** el Risco Tormenta, la Loma Solana, el Risco de la Horca y la Aguja del Cielo. Es el más perjudicado, porque hay muchas criaturas de aire.

El resto de caminos y mazmorras tiene algo para los cuatro. En la Loma y en la Horca (niveles 4 a 7) ya puedes llevar otro elemento.

**Quién te avisa.** El dueño no quiere que te lo diga Tobin: da misiones, no es mago. De momento, si le preguntas a Maren por su primer hechizo, te cuenta que era del mismo elemento que el tuyo y lo mal que le fue contra una criatura hecha de él. No te da la regla: la sacas tú. Con el tiempo se aprenderá en el principio del juego (`docs/design-notes.md`, «The beginning of the game»).

## Cómo se aprende

- La primera vez que pasa, sale la palabra sobre la criatura («Agrieta») y se escribe en su página, en **Lo que has descubierto**, como ya se hace con los señores.
- Aviva se ve distinta: la criatura se enciende en su color y su página lo escribe como aviso.
- Mientras falte alguna, la página deja una sola pregunta («¿Qué le hará el agua?»), nunca la respuesta.
- Lo que descubres vale para toda la naturaleza: si sabes que el agua corta a una salamandra, lo sabes también de una gota de escoria.
- **No hace falta para comprender la criatura.** Si no, habría que probar elementos que aún no tienes.
- Se tiene que ver, no solo leer: una grieta clara, vapor, la llama saltando de una a otra.

## Lo que me preocupa

1. **El juego se hace más fácil.** Casi todas las reacciones te ayudan, y ya es fácil. Aviva empuja un poco hacia el otro lado. Las buenas duran poco y Corta exige acertar el momento. Lo compensaría en el arreglo de la dificultad que tienes pendiente, no aquí.
2. **Puede ser mucho a la vez:** estados, combos, firmas y ahora reacciones. Siete palabras es lo máximo que metería.
3. **Agrieta es control.** Con tierra, que ya aturde, puede ser demasiado contra escarcha y hierro. Es lo primero que probaría.

## Decidido por mí, a falta de que lo juegues

- **Corta** solo funciona en el momento justo, no siempre que toque.
- **El Halcón es de aire**, no de carne.
- **Las de carne y hueso no tienen nada:** hacen de descanso y separan a la gente de los elementales.
- **Planta** solo tiene una criatura, por ahora. Servirá cuando haya un bosque.
