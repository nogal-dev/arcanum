# Las órbitas, elemento por elemento (28 de diciembre)

**Efectos aprobados por el dueño, montados en la v0.186** (`world/orbits.gd`, `data/orbit_data.gd`). La del acero es idea suya. Los nombres, también, abajo.

![Boceto](orbitas.png)

## Cómo era

Mientras mantienes el botón, tres orbes giran a algo más de una casilla de ti y golpean a quien tocan. Gasta 12 de maná por segundo. Mientras tanto puedes andar, pero no correr, como con cualquier hechizo. Los diez elementos hacen lo mismo con otro color.

## La idea

En la órbita, **tu arma es dónde te pones.** Cada elemento gira a su manera y te pide moverte de otra forma. El daño es por segundo sobre un golpe normal de 100, a cada uno que tengas cerca.

| Elemento | Qué hace | Daño | Cómo se juega |
|---|---|---|---|
| **Fuego** | Se alimenta: empiezas con tres bolas, y cada golpe añade otra. Con ocho, el círculo está lleno, sin huecos. | De 45 a 100 por segundo. | No te despegues: sin dar a nadie, pierde una por segundo. |
| **Agua** | Sube y baja como la marea. Al abrirse los aparta, y al volver los arrastra hacia ti. | 60 por segundo. | Acércate o aléjate siguiendo el ritmo: dos segundos cada marea. |
| **Tierra** | Una sola roca, enorme y lenta, que aparta de un golpe a quien pille y le corta el ataque. | 90 por golpe. Una vuelta, segundo y medio. | Muévete para que la roca llegue cuando te van a pegar. |
| **Viento** | La única que puedes mantener corriendo. Cuanto más deprisa vas, más deprisa giran las rachas. | De 30, parado, a 85 por segundo, corriendo. | Corre entre ellos: los vas apartando a tu paso. |
| **Relámpago** | Cinco chispas que no esperan a que te acerques: saltan solas al que tengan a cuatro casillas, y vuelven. | 75 por segundo, a repartir entre los que haya. | La única que ataca de lejos. Tú, a esquivar. |
| **Acero** | Se forjan espadas a tu alrededor, hasta ocho, y cortan al girar. Al soltar, salen disparadas a donde apuntas. | 35 por segundo girando, y 35 por espada al soltar. | Una cada medio segundo: tú decides cuándo disparar. |
| **Planta** | Flores que, al golpear, dejan caer frutos. Los coges al pasar, y te curan. | 50 por segundo. Cada fruto cura un 2 %. | Un fruto cada segundo y medio, como mucho. Si los pisan ellos, los aplastan. |
| **Escarcha** | Bolas de nieve que engordan en cada vuelta sin dar a nadie. Al golpear, sueltan todo lo que llevan. | De 30, pequeña, a 140. Llena, congela segundo y medio. | Aguanta lejos tres segundos, y entra de golpe. |
| **Arena** | Un reloj de arena: dentro del círculo, el tiempo les va despacio. Andan y pegan más lentos. | 50 por segundo a los que toque la arena. | Todo te llega con más margen para esquivar o bloquear. |
| **Vapor** | No se quedan a tu lado: se abren en espiral, creciendo, hasta deshacerse a cuatro casillas. | 55 por segundo cerca, y 35 lejos. | Llena todo lo que te rodea: para cuando son muchos. |

## Lo que hay que vigilar

- **Fuego:** el círculo no encoge. Mide lo mismo con tres bolas que con ocho; solo se llenan los huecos.
- **Fuego y escarcha son opuestos** a propósito: el fuego crece dando, la nieve crece sin dar.
- **Arena:** frena también sus ataques y los hechizos que entren en el círculo, un tercio; a élites y jefes, la mitad de eso. La escarcha solo frena el paso. A ti no te afecta.
- **Agua:** a élites los mueve la mitad; a jefes, según `choques.md`. No junta como la nova: los acerca y los aleja.
- **Tierra:** a un jefe no le corta los ataques grandes.
- **Planta:** cura solo si vas a por los frutos; duran cinco segundos. Nada de curarse quieto.
- **Acero:** el libro se cierra de golpe al soltar. Con menos de tres espadas, no: salen sin más. Al dispararse, las espadas se quedan clavadas en el suelo cuatro segundos (dueño, 28 de diciembre): es metal para el haz de rayo (`haces.md`).
- **Viento:** no se puede lanzar nada corriendo. Esta es la única excepción, y solo ella: corriendo sigues sin poder lanzar lo demás.
- **Relámpago:** no elige a quien no te haya visto, para no despertar a nadie sin querer.
- **Aura:** será la otra que te rodea. La órbita son cosas que giran y dan; el aura tendrá que ser algo que cambie el sitio donde estás.
- **Mejoras que chocan:** «Fling» (soltar los orbes) ya lo hace el acero; «Gravity» con el agua; «Planetary» con la tierra; «Satellite» con el fuego, el acero y la tierra. Para el repaso de las maestrías.

## Más adelante: sin mantener el botón (idea del dueño)

Una mejora de maestría de la órbita: un toque la enciende y otro la apaga (el acero dispara con el segundo). Mientras, lanzas lo demás con las manos libres, y a cambio gasta la mitad más de maná. Sirve también para el aura, y se parece a la barrera mantenida.

- **Viento + Caldera desbocada** (dueño): las rachas toman la velocidad que lleves, la que sea, también la del cohete. Se puede con dos botones a la vez, porque el juego ya deja mantener dos hechizos; la mejora lo hace cómodo, sobre todo con mando. El daño, con un tope: 130 por segundo a toda velocidad.
- Correr la apaga, como a todo, menos la de viento.

## Nombres

Elegidos por el dueño el 28 de diciembre.

| Elemento | Español | Inglés |
|---|---|---|
| Fuego | Danza fatua | Will-o'-the-Wisp Dance |
| Agua | Flujo y reflujo | Ebb and Flow |
| Tierra | Mole errante | Wandering Boulder |
| Viento | Viento en popa | Full Sail |
| Relámpago | Enjambre eléctrico | Electric Swarm |
| Acero | Vals de espadas | Waltz of Swords |
| Planta | Corona floral | Flower Crown |
| Escarcha | Carrusel de nieve | Snow Carousel |
| Arena | Arenas del tiempo | Sands of Time |
| Vapor | Nebulosa | Nebula |

## Los dibujos del Cartógrafo (29 de diciembre)

Los doce, con luz y oscuridad, y sus iconos, están en `C:\Users\Nogal\Documents\ClaudeCode\Artifacts\DND\encargos\arcanum-hechizos\entrega\orbitas\`, empezando por `LEEME.md`; los GIF son la referencia del movimiento. Aprobados los doce por el dueño, según el Cartógrafo. En los GIF los tiempos están acortados: cuántas bolas o espadas hay y cuándo, lo manda este documento. Lo que añaden:

- **Fuego:** bola y cola son una sola llama, con cola corta para que quepan las ocho.
- **Agua:** un río en círculo cerrado, con las olas por dentro, para que no se confunda con la cadena.
- **Tierra:** tres rocas distintas, al azar en cada lanzamiento. Cambia la forma, no el área de golpe.
- **Viento:** corrientes que nacen y se deshacen, nada de piezas fijas dando vueltas. Al correr, el anillo se llena.
- **Acero:** las espadas se crean con un destello, y ya no salen al rojo. **Posible maestría:** calentarlas, y que sigan calientes también clavadas en el suelo.
- **Planta:** completa no se queda quieta: los dos tallos se deslizan en direcciones contrarias y los pétalos laten.
- **Arena:** los dos chorros salen de ti, crecen en espiral y luego giran en el mismo sentido en que se abren.
- **Luz:** cada bola flota a su ritmo y los hilos se doblan; no gira como una pieza rígida.

## Con la runa de Búsqueda (v0.188, dibujos aprobados por el dueño el 31 de diciembre)

El anillo se queda contigo y lo que gira sale a por quien ya te haya visto, a tres casillas (arena, cuatro; rayo y vapor, seis), en tu piso y sin muro en medio. El daño por segundo es el de la órbita. Ya no se abre hasta el doble. Agua, arena, vapor y oscuridad van a por uno cada vez; los demás se reparten.

| Órbita | Cómo va a por él | Al soltar |
|---|---|---|
| Fuego | La bola que pasa a su lado sale, le da la vuelta al revés y vuelve: un ocho. Cada golpe suma una bola, hasta ocho | Se apagan donde estén |
| Agua | El río se estira y se cierra detrás de él; al bajar la marea lo trae. La siguiente, a por otro | Se rompe en trozos que acaban en charcos |
| Tierra | La vuelta se alarga hacia él: lejos va lenta, a tu lado muy deprisa. Sigue siendo de segundo y medio | Se parte donde esté |
| Viento | Una racha sale, lo rodea por detrás y lo tira a un lado (30, 85 corriendo). Una cada 1,3 s al mismo | Como siempre |
| Rayo | Una chispa va a uno, a otro y a otro, y vuelve. Los 75 se reparten entre los que toca | Vuelven a ti |
| Acero | La espada que le pasa por delante gira la punta, pincha y vuelve a su sitio | Se reparten entre todos (35 cada una) y quedan clavadas a su lado |
| Planta | Una flor sale en su tallo cada segundo y medio, le da y te trae el fruto | Se recoge |
| Hielo | La bola llena sale recta y lo congela (140 y 1,5 s). Nunca dos en menos de dos segundos | La que va en camino llega |
| Arena | Se abre un segundo círculo debajo de él, unido al tuyo por un cuello | Se vacía el cuello, se cierra el pequeño y luego el tuyo |
| Vapor | Los dos brazos se trenzan hacia él y lo rodean, uno por cada lado, sin taparlo | Se deshace desde ti hacia él |
| Luz | Una llama va a dar vueltas alrededor de cada uno sin soltar el hilo; siempre queda una contigo | Se quedan en el suelo donde estén |
| Oscuridad | Tu sombra se estira hasta él y le da zarpazos de lado a lado. Repite tu hechizo tres décimas después | Vuelve a ti |
