# El entorno cambia tu magia

Regla general, idea del dueño (27 de diciembre). No está construida, salvo lo que se dice abajo. Los detalles se piensan con cada zona.

## La regla (dueño)

- **Donde un elemento está muy presente, los hechizos se portan de otra manera.** Se tiene en cuenta en todas las zonas y en cómo golpea cada elemento.
- **Cambia cómo funciona, no el daño.** Hasta dónde llega, a cuántos salta, cuánto dura. Nada de «como estás aquí, haces más daño». Solo en algún caso en que tenga muchísimo sentido se recibe un poco más.
- **Nunca se prohíbe lanzar.** El hechizo sale, y ves lo que le pasa.
- **Es el sitio justo, no la zona entera.** En cualquier punto de la zona del fuego el agua funciona como siempre. Encima de las rocas de un volcán, no.
- **También les pasa a los enemigos.** La salamandra que lanza fuego en un sitio mojado llega igual de poco. Así, llevar a un enemigo al sitio que te conviene es una forma de pelear.
- **Estar dentro pesa más que estar encima.** Debajo del mar, el fuego casi no llega a nada. Sobre la roca ardiendo, al agua le pasa algo parecido, pero más suave.

**Sus ejemplos:**

| Dónde | Qué pasa |
|---|---|
| Debajo del agua | El fuego sale, pero el agua lo apaga enseguida: llega poquísimo |
| | El rayo llega bastante más lejos, y puede saltar a más enemigos |
| Encima de la roca de un volcán | Una bola de agua se va evaporando por el camino: llega menos, no tan poco como el fuego bajo el mar |
| En la zona del rayo, con tormenta constante | Tu rayo se nota potenciado, y los enemigos mojados o con hierro atraen los rayos |

**Va con esto:** que los hechizos reaccionen entre sí al cruzarse (`cruce-hechizos.md`, por repasar).

**Ya hay un caso en el juego:** en el Risco del Vendaval, las rachas llevan tus hechizos más lejos a favor y menos en contra (v0.141).

## Trozos de metal que conducen (dueño, 30 de diciembre; sin construir)

- **De cualquier enemigo hecho de metal saltan trozos al pegarle.** Se quedan en el suelo de 6 a 8 segundos, se pisan sin chocar y **el rayo salta por ellos y llega más lejos.** Había pocos conductores.

**Cómo salta hoy el rayo** (mirado en el código): la cadena, 3,3 casillas entre salto y salto y tres enemigos (hasta seis con maestría), cada uno al 85 % del anterior; el orbe, un solo salto de 4,2 casillas al 60 %; de hierro a hierro por naturaleza, 3,1 casillas y dos enemigos. Nada del suelo conduce todavía. La lanza de rayo ya manda al que queda suelto contra las cuchillas clavadas.

**Propuesta de Claude, por aprobar:**

- **El trozo es un puente, no un blanco:** solo se usa si desde él se llega a un enemigo. No gasta salto ni quita fuerza, y cada uno cuenta una vez por hechizo.
- **Siete segundos,** y parpadean en el último (del Cartógrafo).
- **Cada enemigo suelta los suyos una vez,** no a cada golpe: si no, el suelo se llena y el rayo llega siempre.
- **También le sirven al rayo de los enemigos,** como el resto de esta regla.
- **Lo que ya cae al suelo conduce mientras esté ahí:** la tuerca de la urraca, los aros caídos de la lombriz, las virutas de la hormiga león.
- **Quién suelta trozos:** la urraca (tres), el quitapiedras (dientes y remaches) y el tejón (una esquina de la plancha). De los que ya están en el juego, el centinela de hierro, el de la tormenta y el gólem yunque.

## Propuesta de Claude, por hablar

**Para que se entienda sin explicarlo:**

- **Se ve en el propio hechizo.** La bola de fuego echa burbujas y se encoge hasta apagarse; la de agua deja un rastro de vapor. Ningún aviso ni icono.
- **Tú también puedes crear el sitio, en pequeño.** Un charco tuyo sirve para el rayo como el del mapa. Eso ya se parece a los combos: habría que ver que no hagan lo mismo dos veces.
- **Siempre algo que gana y algo que pierde.** Si un sitio solo quita, sobra.

**Más ideas, para elegir cuando toque cada zona:**

| Dónde | Gana | Pierde |
|---|---|---|
| Debajo del agua | Rayo. La escarcha hace hielo que flota y se va hacia arriba. El vapor sale en burbujas que empujan | Fuego. Arena y viento se paran antes |
| Agua poco profunda (marisma) | El rayo corre por ella y le da a todo el que la pisa, a ti también | El fuego no deja el suelo ardiendo |
| Roca ardiendo | El fuego dura más en el suelo. El agua se vuelve vapor donde cae, y tapa la vista | Agua y escarcha llegan menos |
| Nieve y hielo | La escarcha congela antes. El agua se hiela en el suelo y se resbala | El fuego gasta parte en derretir, y deja charcos |
| Bosque muy cerrado | La planta agarra más lejos | El viento se frena entre los troncos. El fuego se extiende, y eso no siempre lo quieres |
| Desierto con viento | La arena se levanta sola y cubre más | El agua, que el suelo se bebe: no deja charco |
| Túneles de la mina | La tierra, que hace caer piedras | El rayo se va por las vetas de metal |

**Dos avisos:**

- **Con un solo elemento se tiene que poder ganar** (regla de `naturalezas.md`). En un sitio en contra cuesta más, pero ninguna misión obligatoria debería pasar entera allí. Las cacerías bajo el agua son voluntarias, y ahí se puede apretar más.
- **En la zona de tu elemento, las criaturas de ese elemento se avivan** cuando les pegas con él. Que el sitio lo potencie compensa eso: las dos reglas se llevan bien, pero hay que probarlas juntas.
