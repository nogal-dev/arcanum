# Las auras, elemento por elemento (propuesta de Claude, 28 de diciembre)

**Sin montar.** Aprobada la de tierra; la de fuego gusta, con el dibujo cambiado; agua y viento, corregidas con lo que dijo el dueño; las demás, por ver. Los nombres vienen después de los efectos.

![Boceto](auras.png)

## Cómo es hoy

Mientras mantienes el botón, un campo de unas dos casillas a tu alrededor late cada medio segundo y da a todos los de dentro. Gasta 17 de maná por segundo. Todos los elementos hacen lo mismo con otro color.

## La idea

De la nova coge que te rodea; de la canalización, que se mantiene. **La órbita son cosas que giran y dan; el aura cambia el sitio donde estás:** mientras la tengas, tres casillas a tu alrededor siguen tus reglas. Puedes andar y lanzar los otros hechizos con ella puesta; correr la apaga. Daños sobre un golpe normal de 100, a cada uno que esté dentro.

| Elemento | Cómo se ve | Qué hace | Daño | Cómo se juega |
|---|---|---|---|---|
| **Fuego** | Una sola hoguera, enorme, y tú dentro. Clara en el centro y roja en las puntas, como una vela. | Quieto, crece de dos casillas a cuatro. Si andas, se encoge, y el borde pasa sobre los de dentro. | De 60 a 120 por segundo en el borde, según crece. Dentro, la mitad. | Quieto, quema a los que llegan. Andando, a los de dentro. |
| **Agua** | Un lago oscuro bajo tus pies. Por debajo se ve la sombra de un pez enorme, dando vueltas. | El agua les llega a la cintura: andan a poco más de la mitad. El pez muerde a quien apuntes, uno por segundo, y su chapuzón da a los de al lado. | 90 el mordisco y 30 el chapuzón. | El agua los frena, tú apuntas, y muerde él. |
| **Tierra** | Tiembla el suelo y se arrancan trozos, que suben flotando a tu alrededor. Cada vez más, y más grandes. | Mientras flotan, paran proyectiles. Al soltar, caen todos de golpe sobre los de debajo y les cortan lo que hacían. | 25 por segundo. La caída, de 40 a 180, en tres segundos. | Aguantas, los dejas acercarse, y sueltas. |
| **Viento** | Un huracán, y tú en el ojo. Pegado al ojo gira rapidísimo; hacia fuera, cada vez más despacio. | Los lleva dando vueltas. Si topan con una roca, chocan. Al soltar, cada uno sale disparado hacia donde iba. | 75 por segundo en el muro. Choque medio al girar, y fuerte al soltarlos. | Arrímate a una roca, o pon tú una, y suelta a tiempo. |
| **Rayo** | El aire zumba y saltan chispitas. A todos se les eriza el pelo. | Cada casilla que se mueva un enemigo le cuesta un chispazo. Da igual que ande o que lo empujes tú. | 20 por segundo, y 30 por casilla. | Mantienes el aura, y con otro hechizo los empujas. |
| **Acero** | Un charco de hierro líquido, negro y brillante, que se eriza en púas, como un imán con limaduras. | Las púas se estiran todas hacia el que tengas más cerca. Si hay más, se reparten, hasta entre tres. | 120 por segundo a uno solo. Entre tres, 45 a cada uno. | Te pegas al más duro. |
| **Planta** | Crece hierba por donde pisas, y detrás de ti se abren flores con dientes. | Cada segundo brota una flor que muerde a quien pase cerca. Se quedan seis segundos donde nacen, hasta cinco. | 30 por segundo a tu lado, y 30 por segundo cada flor. | Andas alrededor de ellos y los dejas rodeados. |
| **Hielo** | Una ventisca pequeña que va contigo. El suelo se pone blanco. | Quien se quede quieto un segundo y medio dentro, se congela. Y para pegarte, tienen que pararse. | 45 por segundo. Congelado, un segundo y medio. | Los dejas venir, y los rematas helados. |
| **Arena** | Todo se seca. Se agrietan como barro al sol, y de ellos salen hilos dorados hacia ti. | Les quita el agua y te la da en maná. Y secos arden mejor: tu fuego les dura el doble. | 50 por segundo. Con tres dentro sale gratis; con cinco, ganas maná. | Te metes donde haya más. |
| **Vapor** | Te sale vapor de la piel y los hombros, a bufidos cada vez más seguidos, como una locomotora. | Te acelera a ti: tus otros hechizos se recargan hasta el doble de rápido. Tarda tres segundos en coger ritmo. | 35 por segundo, solo a los pegados a ti. | La mantienes, y no paras de lanzar lo demás. |
| **Luz** | Un círculo de luz de día que late. Cada llama que hayas dejado abre el suyo, más pequeño. | Cada latido sale de ti y lo repiten tus llamas, estén donde estén. Y va dejando llamas nuevas. | 50 por segundo en el tuyo, y 25 en el de cada llama. | Llenas el sitio de llamas, y es todo tuyo. |
| **Oscuridad** | Tu sombra se derrama como un charco negro, y en ella se abren bocas. | Muerde a quien la pisa, y te cura. Si no hay nadie dentro, tiene hambre igual: te muerde a ti. | 80 por segundo. Te cura un 1 % por segundo, o te quita un 3 %. | Siempre con alguien cerca. Suéltala a tiempo. |

**Hielo y rayo son opuestos a propósito:** con el rayo, a quien se mueve le va mal; con el hielo, a quien se para.

## A los que vuelan

**Les pegan las doce** (pregunta del dueño). Hoy solo vuelan dos criaturas, las de la Aguja (`SpireData.FLYERS`), y van a la altura de la cabeza. Lo que cambia:

| Aura | Con los que vuelan |
|---|---|
| Agua | Ni el lago ni el chapuzón les hacen nada. El pez sí, y los tira al agua dos segundos |
| Viento | Los arrastra el doble: no tienen dónde agarrarse |
| Hielo | Si se congelan, caen al suelo |
| Oscuridad | Las bocas les muerden la sombra que tienen debajo, y les duele igual |
| Las demás | Igual que a cualquiera: las púas se estiran, las flores saltan, las piedras les caen encima |

**Cómo se avisa:** la descripción del hechizo dice solo la excepción («A los que vuelan solo les da el pez»), el bestiario ya dice quién vuela, y en el suelo se ve su sombra separada del cuerpo. Hay que mirarlo igual en las demás formas que van por el suelo.

## Lo que hay que vigilar

- **Fuego:** se tiene que ver como una masa de fuego seguida, sin llamas sueltas, para no confundirla con la órbita ni con las llamas de la luz (dueño). **Quema más en la punta, como una llama de verdad** (dueño): el borde es la última casilla. Los colores, como en una vela: lo claro va en el centro y no es lo que más quema (dueño). Que el borde quema más se nota en quien lo pisa: prende con más llama y saltan más chispas. Tarda tres segundos en crecer del todo. Andando se encoge en uno; no se apaga nunca, se queda en dos casillas. Esquivar no la encoge.
- **Agua:** el pez es agua, no una criatura: no se le puede pegar. Si apuntas donde no hay nadie, muerde al más cercano. **Los frena** (dueño): dentro andan al 60 %, y no pueden embestir ni dar saltos; a los que vuelan no los moja ni los frena, pero **si el pez les acierta, los tira al agua** (dueño): dos segundos abajo, frenados como los demás; un élite, uno. Los élites, al 80 %; los jefes, nada. El lago no moja puzles ni cuenta como charco para cruzar nada, pero sí para el haz de rayo. A élites y jefes los muerde, sin moverlos.
- **Tierra:** las piedras flotan a la altura de la cabeza; paran proyectiles y se rompen al hacerlo, y esa ya no cae. A un jefe no le cortan los ataques grandes. Se distingue de la trampa en que nadie sale por los aires.
- **Viento:** el muro va de casilla y media a tres y media. **No gira todo igual** (pregunta del dueño): una vuelta en segundo y medio pegado al ojo, y en cuatro por fuera. Tardan media vuelta en coger velocidad, y mientras andan pueden acabar saliendo por fuera o colándose en el ojo: no es una jaula.
  - **Chocar girando:** roca, pared, árbol o algo que hayas puesto tú: choque medio (5 %). **Se quedan apretados contra la roca** (dueño): el viento no los pasa al otro lado. Siguen llevándose el daño del viento, pero no otro choque, y solo vuelve a cogerlos cuando ellos andan y se quitan de la roca. Si la rozan de refilón, resbalan por el borde y siguen, sin choque. Justo detrás de una roca no hay viento, como con las rachas del Risco.
  - **Al soltar,** cada uno sale recto hacia donde iba en ese momento, de dos casillas (los de fuera) a cinco (los del ojo): choque fuerte (7 %) contra lo que haya, y por un borde, caen. En eso se distingue de la nova de agua, que los suelta a todos juntos donde apuntas.
  - Élites, la mitad; a jefes no los mueve. Los proyectiles se tuercen, no vuelven: devolverlos es del escudo.
- **Rayo:** como mucho 130 por segundo a cada uno, para que un empujón largo no lo sea todo. Los empujones de otros hechizos cuentan, los de tus compañeros también. Las esquivas y los saltos de los enemigos, también.
- **Acero:** llega a dos casillas y media. No para golpes ni guarda nada para soltarlo: eso es de la órbita.
- **Planta:** las flores nacen donde estabas hace un segundo; si no andas, nacen a tu alrededor. A cada enemigo le muerden tres como mucho.
- **Hielo:** el tiempo parado se les acumula y se les va al moverse. Después de helarse, tres segundos sin poder helarse otra vez. Élites, la mitad de tiempo; a los jefes solo los frena.
- **Arena:** gasta 17 de maná por segundo y devuelve seis por cada uno que tengas dentro, hasta cinco. Los de piedra o hierro no tienen agua: les hace daño, pero no dan maná. Lo de secos no sube el daño del fuego por golpe, solo lo que dura.
- **Vapor:** no se acelera a sí misma ni acorta esquivas ni pociones. Al soltarla, el ritmo se pierde en dos segundos. Por eso hace el daño más bajo de todas.
- **Luz:** la llama nueva, una cada dos segundos por enemigo, como en las que se mantienen. A un enemigo le dan como mucho tu círculo y dos llamas. Mientras dura, las llamas no lanzan destellos aparte.
- **Oscuridad:** gasta la mitad de maná. Cura hasta un 1 % por segundo, haya uno o haya cinco. No te mata: por debajo del 20 % de vida se cierra sola. Los de práctica no la alimentan. Los golpes cuentan para su efecto (la sombra que se levanta), uno por segundo.
- **Mejoras que chocan:** «Repel» y «Gravity well» con el viento y la tierra; «Mana well» con la arena; «Sanctum» con la oscuridad; «Release» con la tierra. Para el repaso de las maestrías.
- **Sin mantener el botón:** la mejora pensada para la órbita (un toque la enciende y otro la apaga, y gasta la mitad más) vale también aquí.
