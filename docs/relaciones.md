# Relaciones: las personas del Diario

**Hecho en la v0.101**, a partir de la idea del dueño (23 de diciembre). Los textos están en `godot/data/people_data.gd`, cómo se apunta en `core/people.gd` y las páginas en `ui/people_pages.gd`. Lo que sigue es la propuesta, con lo que cambió al construirla:

- **Son 21 personas y no 18.** La regla metió a tres más: Osric, que te abre la Orden y te quita la capa; Ilsabet, que te enseña las runas en el Círculo; y Ottar, el de la campana (v0.100). Con el soplador son 22: Ilvo (v0.102). Con la casa de pruebas, 23: Stane (v0.103). Con la casa del alambre, 24: Yorre (v0.106). Con los hornos, 25: Madda (v0.108). Con la misión del barrio, 27: Orsola y Osanna (v0.111). Con la cantera, 29: Thora y Jory (v0.117). Con la noche, 30: Rook, que no tiene página en el bestiario porque con él se trata (v0.118). Con el umbral, 33: Berit, Ansel y Rusk (v0.121). Con el camino que se hunde, 39: Sanna, Tilde, Marl, Perkin, Wystan y Abel (v0.123). Con la noche en los juncos, 41: Gil y Nessa (v0.124). Con la Bruja, 42: Halla (v0.126), que solo tiene página si te dice su nombre. Con el faro, 43: Lisle (v0.127). Con la campana, 45: Cuthbert y Odell (v0.128). A Nit se le apunta dónde trabaja, cuando lo ves.
- **El Contacto** sale bajo «Gente desconocida» hasta que entras en el Círculo, para no descubrirlo antes de tiempo.
- **«Nos conocemos desde»** dice la hora de viaje. En lo que viene de una partida anterior no se dice, porque no se sabe.
- **Lo que cuentan** se apunta cuando lo oyes de verdad, aunque esa persona aún no tenga página. Lo que alguien te dice de sí mismo va en «Quién es».

![Guardián Tobin, con una misión pendiente (en el juego)](relaciones/tobin.jpg)

## La idea

Una pestaña nueva en el Diario, **Relaciones**, al lado de Misiones. Cada persona con peso en la partida tiene su página: quién es, qué habéis hecho y qué tenéis entre manos. El juego será largo, y si alguien te manda con Wick dentro de diez horas, aquí recuerdas quién era.

## El Diario, por dentro

El Diario ya existe: es la cinta verde del libro (tecla J), con Misiones, Hazañas, Notas de campo, Bestiario, Combos, Sellos y Conocimiento. Hace de contenedor, así que Relaciones es una sección más. Con ella son ocho, y caben.

Las ordenaría así: primero lo que te pasa (Misiones, Relaciones, Hazañas) y después lo que sabes (Notas de campo, Bestiario, Combos, Sellos, Conocimiento). Es casi el orden de hoy.

Lo que no existe es un diario en el sentido de contar tu historia por orden. Podría ser otra sección más adelante, hecha con lo mismo que aquí se guarda.

## Quién tiene página

Una regla sencilla: **alguien entra cuando hay algo entre vosotros**. Te da una misión, te enseña, le ayudas (o le fallas) o te juzga. Hablar no basta, y pelear tampoco.

| Dónde | Hoy tendrían página | Por qué |
|---|---|---|
| Hollowmere | Tobin, Maren, Pell | misiones; te enseña; su granja en llamas |
| Los caminos | Corbin, Wenna, Odo, Dunstan, Ilse | el apuro de cada uno (y Odo, los espejos: v0.143) |
| Los caminos | Wren | la cometa (v0.144) |
| Los caminos | Hesper y Corin | el nido (v0.145) |
| Los caminos | La vieja Dagny | la tormenta (v0.146) |
| La Orden Solana | Edric, Brannoc, Thessaly, Solenne | encargos; runas; la página perdida; la Gran maestra |
| El Círculo de Ceniza | el Contacto, Morrow, Noctis | te lleva allí; encargos; el Archimago |
| La capital | Wick, Nit, Aldith | las farolas |

- Son 18. Panaderos, sastres y guardias se quedan fuera hasta que tengan algo contigo. Entonces entran solos.
- **Sin huecos con «?» ni contador**, al revés que en el Bestiario. La gente no es una colección, y un hueco te diría que falta alguien por conocer.
- **Los forajidos con nombre van en el Bestiario** (dueño, 23 de diciembre): si solo los atrapas, los entregas o acabas con ellos, son enemigos. Uno entra en Relaciones el día que haya trato con él: lo sueltan, te lo encuentras y te pide algo, por ejemplo. Entonces su página empieza por lo que pasó entre vosotros, y la del Bestiario se queda como está.

## Qué dice una página

![La vieja Maren, con lo que ya hay en el juego](relaciones/maren.jpg)

- **Arriba:** su retrato, su oficio, dónde encontrarle y desde cuándo os conocéis. Los retratos ya existen.
- **Quién es:** lo que tu mago sabe, escrito de su mano. Empieza con una frase y crece con lo que vivís.
- **Lo que cuentan:** lo que otros dicen de esa persona. Ysolde ya te cuenta que Maren fue maga de batalla, y hoy esa frase se pierde. Así hablar con la gente sirve de algo.
- **Entre nosotros:** el hilo de todo lo que habéis hecho, por orden: misiones, apuros, lo que te enseñó. Lo que tienes pendiente va marcado, con un botón a la misión.

En la lista, un «!» señala a quien tiene algo pendiente contigo. Y desde Misiones, el nombre de quien te la dio abre su página.

## Cadenas de misiones

Cada misión de una cadena es un punto más del hilo. No diría cuántas quedan: solo lo hecho y lo que te pide ahora. Tobin ya tiene una cadena de cuatro, así que se puede ver desde el primer día.

## La relación, cuando llegue

![Cómo podría verse más adelante: las misiones marcadas como EJEMPLO son inventadas](relaciones/futuro.jpg)

- **Con palabras y no con una barra:** por ejemplo, *os conocéis*, *hay confianza*, *amistad*, y hacia el otro lado *distancia* y *no quiere verte*. Una barra convierte a las personas en un número que rellenar; pocos pasos grandes encajan mejor con el resto del juego.
- **Sube por lo que hacéis juntos**, no por hablar muchas veces ni por regalos.
- **Es distinta de la reputación**, que es lo que piensa un sitio entero. Un pueblo puede temerte y Wick seguir de tu lado.
- **Cada paso debería traer algo:** una confidencia, una misión, un favor. Sin eso no la pondría, y por eso no saldría en la página hasta que exista.

## Qué prepararía ya

Lo importante es **empezar a apuntar desde ahora** lo que pasa con cada persona: cuándo la conociste, qué hicisteis y cómo acabó. Cuando llegue la relación, saldrá de ese historial, y las partidas de hoy no empezarán de cero.

- **Primera versión:** la pestaña, las 18 páginas, el hilo, lo que cuentan los demás y los enlaces con Misiones.
- **Partidas guardadas:** casi todo se puede reconstruir (misiones, apuros, lo que te enseñaron, el gremio, las farolas). Lo que no se sabe es cuándo pasó; en esos casos no se diría.
- **Más adelante:** la relación, algún forajido que vuelva y el diario por orden.

## Lo que me preocupa

1. **Son textos que hay que mantener.** Cada personaje nuevo con peso necesita los suyos. Haría que el juego avise en las pruebas si falta alguno.
2. **No debe repetir Misiones.** Allí está qué hacer ahora; aquí, quién te lo pidió y qué hicisteis. El hilo se queda en una línea por misión.
3. **Los secretos.** Una página nunca puede contar algo que no hayas visto u oído.

## Lo que tienes que decidir tú

- **El nombre: «Relaciones»** (decidido). «Vínculos» se descartó: un vínculo puede ser con cualquier cosa, no solo con personas.
- **¿La relación con palabras o con un nivel que se vea subir?** Recomiendo palabras. No hace falta decidirlo todavía.
