# Las auras, elemento por elemento (propuesta de Claude, 28 de diciembre)

**Montadas en la v0.215** (`world/auras.gd`, `aura_fx.gd`, `data/aura_data.gd`), con sus maestrías y las siete runas. Aprobadas fuego, agua, tierra, viento, rayo, acero, planta y hielo, con los cambios del dueño. Arena y vapor, también. Luz y oscuridad gustan, con los cambios que pidió. Los nombres vienen después de los efectos.

![Boceto](auras.png)

## Lo que se decidió al montarlas (v0.215, por confirmar jugando)

- **Agua:** les frena al 60 %, a los fuertes al 80 %, a los jefes nada. El pez deja a los que vuelan dos segundos en el agua.
- **Tierra:** son 17 trozos, del suelo que haya. Cada proyectil gasta uno. Soltada enseguida, hace 40; el total, a los tres segundos.
- **Rayo:** como mucho 130 por segundo a cada uno.
- **Hielo:** a los fuertes los engaña la mitad de las veces; a los jefes, nunca.
- **Arena:** no sacan maná la piedra, el hierro ni las ascuas.
- **Luz:** deja una llama nueva a los pies de cada uno cada dos segundos.
- **Maestrías:** nivel 3, un 25 % más ancha o más fuerte; 8, lo suyo tarda un 20 % menos o 1 de maná por segundo por enemigo, hasta 5; 14, empuja o atrae; 21, las de antes; 30, cura un 1 % por segundo o da un golpe de 150 al soltarla.
- Lo de que dentro del lago no pueden cargar ni saltar no hace falta: ninguna criatura común salta.

## Cómo era antes

Mientras mantienes el botón, un campo de unas dos casillas a tu alrededor late cada medio segundo y da a todos los de dentro. Gasta 17 de maná por segundo. Todos los elementos hacen lo mismo con otro color.

## La idea

De la nova coge que te rodea; de la canalización, que se mantiene. **La órbita son cosas que giran y dan; el aura cambia el sitio donde estás:** mientras la tengas, tres casillas a tu alrededor siguen tus reglas. Puedes andar con ella puesta; correr la apaga. Lanzar otro hechizo a la vez no se sabe de serie: es lanzar a dos manos, y te lo enseña un maestro (`maestros.md`). Daños sobre un golpe normal de 100, a cada uno que esté dentro.

| Elemento | Cómo se ve | Qué hace | Daño | Cómo se juega |
|---|---|---|---|---|
| **Fuego** | Una sola hoguera, enorme, y tú dentro. Clara en el centro y roja en las puntas, como una vela. | Quieto, crece de dos casillas a cuatro. Si andas, se encoge, y el borde pasa sobre los de dentro. | De 60 a 120 por segundo en el borde, según crece. Dentro, la mitad. | Quieto, quema a los que llegan. Andando, a los de dentro. |
| **Agua** | Un lago oscuro bajo tus pies. Por debajo se ve la sombra de un pez enorme, dando vueltas. | El agua les llega a la cintura: andan a poco más de la mitad. El pez muerde a quien apuntes, uno por segundo, y su chapuzón da a los de al lado. | 90 el mordisco y 30 el chapuzón. | El agua los frena, tú apuntas, y muerde él. |
| **Tierra** | Tiembla el suelo y se arrancan trozos, que suben flotando a tu alrededor. Cada vez más, y más grandes. | Mientras flotan, paran proyectiles. Al soltar, caen todos de golpe sobre los de debajo y les cortan lo que hacían. | 25 por segundo. La caída, de 40 a 180, en tres segundos. | Aguantas, los dejas acercarse, y sueltas. |
| **Viento** | Un huracán, y tú en el ojo. Pegado al ojo gira rapidísimo; hacia fuera, cada vez más despacio. | Los lleva dando vueltas. Si topan con una roca, chocan. Al soltar, cada uno sale disparado hacia donde iba. | 75 por segundo en el muro. Choque medio al girar, y fuerte al soltarlos. | Arrímate a una roca, o pon tú una, y suelta a tiempo. |
| **Rayo** | El aire zumba y saltan chispitas. A todos se les eriza el pelo. | Cada casilla que se mueva un enemigo le cuesta un chispazo. Da igual que ande o que lo empujes tú. | 20 por segundo, y 30 por casilla. | Que tengan que andar hasta ti, o esquívalos y que te sigan. |
| **Acero** | Un charco de hierro líquido, negro y brillante, que se eriza en púas, como un imán con limaduras. | Las púas se estiran todas hacia el que tengas más cerca. Si hay más, se reparten, hasta entre tres. | 120 por segundo a uno solo. Entre tres, 45 a cada uno. | Te pegas al más duro. |
| **Planta** | Un corro de setas moradas brota a tu alrededor y echa un humo verde de esporas. | Veneno. Cada segundo que respiran es una dosis, y les salen manchas verdes. Al salir, el veneno sigue dentro. | 15 por segundo cada dosis, hasta seis: 90. Fuera se les va una por segundo. | Entras, los dejas respirar, y te vas. |
| **Hielo** | Una ventisca espesa, y a tu alrededor tres figuras de hielo iguales que tú, que andan y lanzan a la vez que tú. | Los enemigos no saben cuál eres, y atacan a la más cercana. Al romperla, les estalla. A los tres segundos sale otra. | 45 por segundo, y 80 cada figura al estallar. | Te arrimas, y que se equivoquen. |
| **Arena** | Todo se seca. Se agrietan como barro al sol, y de ellos salen hilos dorados hacia ti. | Les quita el agua y te la da en maná. Y secos arden mejor: tu fuego les dura el doble. | 50 por segundo. Con tres dentro sale gratis; con cinco, ganas maná. | Te metes donde haya más. |
| **Vapor** | Te sale vapor de la piel y los hombros, a bufidos cada vez más seguidos, como una locomotora. | Coges ritmo, hasta tres segundos. Al soltar te lo llevas puesto: tus otros hechizos se recargan el doble de rápido. | 35 por segundo, a los pegados a ti. El ritmo dura seis segundos. | Coges ritmo, sueltas, y no paras de lanzar. |
| **Luz** | Un círculo de luz de día que late. Cada llama que hayas dejado abre el suyo, y donde se cruzan, brilla más. | Cada latido sale de ti y lo repiten tus llamas. Cuantos más coincidan sobre un enemigo, más daño. Y deja llamas nuevas. | Tú solo, 50 por segundo. Con una llama, 80; con dos, 115; con tres, 155; con cuatro, 200. | Te pones donde se crucen todas sobre ellos. |
| **Oscuridad** | Tu sombra se derrama como un charco negro, y en ella se abren bocas. | Muerde a quien la pisa, y te cura. Si no hay nadie dentro, tiene hambre igual: te muerde a ti. | 80 por segundo. Te cura un 2 % por segundo, o te quita un 4 %. | Siempre con alguien cerca. Suéltala a tiempo. |

**Cambiadas el 28 de diciembre:** la de planta eran flores que mordían, y no convencían al dueño, que echaba de menos el veneno; la de hielo congelaba a quien se quedara quieto, que era la canalización de hielo puesta en círculo.

## A los que vuelan

**Les pegan las doce** (pregunta del dueño). Hoy solo vuelan dos criaturas, las de la Aguja (`SpireData.FLYERS`), y van a la altura de la cabeza. Lo que cambia:

| Aura | Con los que vuelan |
|---|---|
| Agua | Ni el lago ni el chapuzón les hacen nada. El pez sí, y los tira al agua dos segundos |
| Viento | Los arrastra el doble: no tienen dónde agarrarse |
| Oscuridad | Las bocas les muerden la sombra que tienen debajo, y les duele igual |
| Las demás | Igual que a cualquiera: las púas se estiran, respiran las esporas, las piedras les caen encima |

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
- **Planta (veneno, lo primero de veneno del juego):** casi no se nota mientras estás, y pega cuando te vas: seis segundos dentro son 90 por segundo al final, y unos 315 más ya fuera. Se ven las dosis en manchas sobre el enemigo. Las setas salen también si te quedas quieto, y van contigo: brotan por delante y se secan por detrás. No se suma con otro veneno: cuenta el que más dosis lleve. **Vale contra todos:** en la carne es veneno, y en la piedra, el hierro o las brasas, moho que se los come. Élites y jefes, igual, porque no les quita el control. La canalización de planta también acumula, pero revienta de golpe al soltar.
- **Hielo (figuras):** van contigo, siempre en el mismo sitio a tu alrededor, a casilla y media; no giran, para no parecer una órbita, y no se quedan atrás al andar (dueño: el aura se mueve contigo, y nada en ella puede depender de moverte por dentro). Son solo imagen: tus hechizos salen de ti, no de ellas. Paran un golpe o un proyectil cada una; al romperse da a una casilla y frena. No congela, que eso ya lo hacen casi todos los de hielo: lanza, nova, canalización, escudo, cadena, órbita y haz. Donde haya una pared, esa figura no sale. **Sirven de pared (dueño):** te quedas quieto y, con otro hechizo (a dos manos), los traes o los lanzas contra una (las manos del haz de oscuridad, el viento, la nova de agua). Es un choque como los demás, medio o fuerte según la velocidad (`choques.md`), y además se rompe y les estalla: 80. Una figura, un choque. A los élites los engañan la mitad de las veces; a los jefes no, pero les estallan si las rompen. Al soltar se deshacen. El escudo de vapor perfecto deja también una silueta, pero una, quieta, y solo si bloqueas a tiempo.
- **Arena:** gasta 17 de maná por segundo y devuelve seis por cada uno que tengas dentro, hasta cinco. Los de piedra o hierro no tienen agua: les hace daño, pero no dan maná. Lo de secos no sube el daño del fuego por golpe, solo lo que dura.
- **Vapor:** no se acelera a sí misma ni acorta esquivas ni pociones. Dos segundos de ritmo por cada uno que la mantengas, hasta seis; así sirve también sin saber lanzar a dos manos. A dos manos, no se acaba mientras la tengas. Por eso hace el daño más bajo de todas.
- **Luz:** la llama nueva, una cada dos segundos por enemigo, como en las que se mantienen. **Los latidos se suman** (idea del dueño), para premiar dónde dejas las llamas y dónde te pones: cuentan todos los círculos que tengan al enemigo dentro. Una llama sola, sin tu círculo, 25; dos, 55; tres, 90; cuatro, 130. Tope, cinco a la vez, porque las llamas salen a los pies de los enemigos y en un grupo apretado se juntan solas. Laten todas en el mismo momento, una vez por segundo, y el enemigo brilla más cuantas le den. Una llama llega a casilla y media. Mientras dura, las llamas no lanzan destellos aparte.
- **Oscuridad:** gasta la mitad de maná. **Cura un 2 % por segundo o quita un 4 %** (dueño), haya uno dentro o haya cinco: la oscuridad cura más deprisa pero con peligro; la luz, un 1 %, despacio y segura. No te mata: por debajo del 20 % de vida se cierra sola. Los de práctica no la alimentan. Los golpes cuentan para su efecto (la sombra que se levanta), uno por segundo.
- **Mejoras que chocan:** «Repel» y «Gravity well» con el viento y la tierra; «Mana well» con la arena; «Sanctum» con la oscuridad; «Release» con la tierra. Para el repaso de las maestrías.

## Maestría superior: el aura que se planta

**Idea del dueño (28 de diciembre), para las doce:** la enciendes, se queda donde está, se canaliza sola y tú te mueves dentro de ella con las manos libres.

**Con la runa de Distancia:** hoy, esa runa ya deja el aura y la órbita donde apuntaste, pero hay que seguir manteniendo el botón. No sobra ninguna: la runa dice dónde, y la maestría la mantiene sola. Juntas, la plantas lejos.

Propuesta de Claude, sin aprobar:

- **Que sea una elección de dos,** como las demás maestrías: o se planta en el sitio, o va contigo sin mantener el botón (la que ya estaba pensada para la órbita: un toque la enciende y otro la apaga). Más adelante, las dos.
- Una a la vez. Gasta la mitad más de maná y se apaga con otro toque, sin maná, o a los tres segundos de salirte.
- Lo que te da a ti (el maná de la arena, la vida de la oscuridad, el ritmo del vapor) solo te llega estando dentro.
- **Cada una cambia un poco por estar plantada:** la hoguera crece aunque andes; el huracán gira alrededor de su ojo, no de ti; las figuras de hielo se quedan repartidas como estatuas y tú andas entre ellas; la tierra cae al apagarla. Con la de oscuridad, si no hay nadie más dentro, el que está dentro eres tú.
