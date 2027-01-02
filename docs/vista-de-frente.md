# La vista de frente

Idea del dueño, 23 de diciembre. **Hecha en la v0.104 con arte provisional:** la maqueta de `docs/vista-de-frente/`, sacada en capas por `tools/front/export.cjs`. Cuando llegue el arte final se cambian los archivos de `godot/assets/front/` y sus sitios en `front.json`.

## Qué es

El juego se ve desde arriba, y hay cosas que solo se entienden de frente: un espejo, los lomos de unos libros. En la sala se ven desde arriba. Al acercarte sale el aviso, pulsas interactuar y pasas a una escena **a pantalla completa**, dibujada para verse así de grande. B te saca.

- **Conjurar:** si allí se puede, sale su aviso. Al pulsarlo sube tu libro desde abajo, con tus manos, y los elementos en arco encima.
- **Cuándo usarla:** cosas que están de pie, cuyo frente importa, sin combate. Lo que se pueda resolver en la sala, en la sala.
- **Una pieza común:** cada puzle nuevo pone su escena y sus reglas.

## Los baños del Archivo Anegado

**El espejo.** Te ves con tu raza, tu túnica y tu capa (los retratos ya existen). Tu aliento sale solo, abajo en el medio, y descubre **un libro abierto dibujado con el dedo** (idea del dueño): dice que el espejo se empaña y que esto va de libros, sin enseñar ningún trozo de signo. No se puede resolver con él. El vapor lo empaña y salen cuatro, con uno, dos, tres y cuatro puntos debajo, que dicen el orden. **Los puntos nunca van en fila de izquierda a derecha** (en la maqueta: 4, 2, 1, 3): descubrir que marcan el orden es parte del puzle. El vaho dura unos **15 segundos** (`FOG` en `archive_data.gd`) y se va delante de ti; se puede empañar otra vez. No se para mientras miras.

**Los signos.** Fuera el pez, la luna y la llave: eran tan distintos que no había nada que recordar. En su lugar, nueve signos en tres familias que se parecen: cuencos, lunas y tridentes. Salen **cuatro**, distintos en cada partida: siempre dos de una misma familia y uno de cada una de las otras dos (idea del dueño). Así no basta con recordar «dos lunas»: hay que saber cuál iba antes. No más de cuatro: es memoria y orden, no una locura.

**La estantería.** Cuatro baldas llenas, con los nueve libros marcados repartidos entre los lisos. Solo los marcados se sacan. Con los cuatro en su orden, la escena se cierra y ves moverse el mueble en la sala. Los arañazos del suelo cuentan que ya se ha movido antes.

## Por ver jugando

- Si 15 segundos bastan, ahora que hay que recordar cuatro signos parecidos y su orden. Es un solo número.
- Los nueve libros marcados se ven a la primera, por su color. Si tuvieran que buscarse, se apagan un poco.

## El encargo al Cartógrafo

Escrito el 23 de diciembre: `para-cartografo-vista-de-frente.md`, en su carpeta. Pide las dos escenas a pantalla completa, los nueve signos, tu libro con tus manos y, para la sala, el espejo y la estantería vistos desde arriba.

De los baños que ya hizo (v1007) sirven la bañera, las tuberías y el suelo. El espejo y el mueble de siete libros se pidieron para verse pequeños en la sala, y no valen para esto.

**Cómo va (23 de diciembre):** el espejo (6,4 × 0,9) y la estantería (8 × 1,2) de la sala ya se ven desde arriba, en el Cartógrafo v1007. Las escenas de frente no entran en el Cartógrafo: su sesión las hará aparte, como imágenes sueltas de 2880×1800 con cada parte que cambia por separado y un JSON con los sitios. Lo mismo los nueve signos, el libro abierto y el libro del mago con sus manos.

## Dónde más usarla (26 de diciembre)

**Lo que quiere el dueño:** que no sea un recurso que sale dos veces y desaparece. Ponerla donde ahora no hay y tenga sentido, no porque sí. Y **miradores:** desde un sitio alto ves la zona de frente, con las cosas a lo lejos, y quizá algún secreto que desde abajo no se vería.

**Las que ya hay en el juego: ocho, y seis son de la marisma.** El espejo y la estantería del Archivo; el plano, el estante y los pilotes de «La que lo hiela»; la lámpara del faro; el libro de cuentas de Osanna (capital); y la puerta de Signe por dentro (cantera). En el camino de ceniza y en Hollowmere no hay ninguna.

**Ya previstas en otros documentos:** la pintura del refugio en el Risco del Vendaval, el farol de Orsola con sus piezas (`capital-cloaca.md`) y el plano de tu pueblo (`asentamiento.md`).

**Lo que sigue es de Claude, aprobado por el dueño el 26 de diciembre** como primera versión: ya se irán sumando más.

**Una herramienta más al pensar un puzle (dueño):** antes de complicar algo para que se entienda desde arriba, preguntarse si no sería más claro y mejor visto de frente. Vale para cualquier puzle, secreto o misión, y sigue la regla de siempre: donde tenga sentido, no porque sí.

### El árbol gigante, al fondo (dueño, 1 de enero)

El árbol de la ciudad de la planta (`ciudades.md`) se ve desde todo el continente. **En cada vista de frente que mire hacia él a cielo abierto, sale a lo lejos,** más pálido cuanto más lejos. Falta en la del Risco, que ya está hecha.

### Los miradores (boceto en `vista-de-frente-mirador.png`)

- **Se ve el mundo como está en tu partida:** la lava corriendo o apagada, el faro encendido de tu color, la casa de Halla con humo o quemada. Por eso vale la pena volver a subir.
- **Enseñan y nunca marcan.** Nada brilla ni sale una flecha: ves algo raro, lo reconoces y vas tú.
- **Miras a los lados.** Con el catalejo del vigía, que ya está pensado para el Risco, ves de cerca. Sin él también se ve todo lo que hace falta.
- **Uno en algunas zonas, no en todas,** y siempre en un sitio al que cuesta algo llegar.

| Dónde | Qué se ve que desde abajo no |
|---|---|
| **El Risco del Vendaval,** el puesto del vigía | Las cuatro zonas del principio a la vez, con lo que has hecho en ellas. Muy de vez en cuando, una forma dentro de una nube: la isla del viento |
| **La colina de Halla,** en la marisma. Ya era un mirador al que la gente dejó de subir | Con la marea baja, la calzada vieja dibujada bajo el agua, que sigue hacia donde ya no va nadie. Y el ermitaño pasando por el mar, si lo mudaste |
| **Lo alto del camino de ceniza** | Los dos cauces secos, enteros: se entiende por dónde bajará la lava antes de la gran noche |
| **El último molino,** en los llanos | El campo de batalla. De noche se ve que todos los hechizos van al mismo sitio, en medio, y que ese sitio tiene una forma rara (`zona-batalla.md`) |
| **El sueño del pan,** en Los molinos (2 de enero) | La batalla con los ojos de un soldado: solo se puede mirar a los lados, y eso dice dónde estaba (`zona-molinos.md`) |
| **La capilla del redondel,** en el campo de batalla (2 de enero) | Una vela que arde sola, diez piedras que se apagan con sus hechizos y una losa negra debajo (`zona-batalla.md`) |
| **La pared de una zanja,** en el campo de batalla (2 de enero) | Una pared de tierra mucho más alta que tú, con surcos como los anillos de una lombriz (`zona-batalla.md`) |
| **Lo alto de la torre del Cénit** | La capital entera. Sus calles y canales dibujan un círculo: ya estaba decidido que se descubriera desde un sitio así (`capital.md`). Tras la misión final, la misma vista con la ciudad cambiada |
| **El hueco del centro de la isla del viento** | El suelo pasando por debajo: la zona que toque ese día |
| **La loma de la campana,** en el valle del río (28 de diciembre; `zona-valle.md`) | La raya roja de Kettil en las tres casas, y detrás, en la roca, la marca de otra riada a la misma altura |

### De cerca, en lo que ya está hecho

| Qué | Por qué de frente |
|---|---|
| **El poste de Aldous,** en Vegahonda | Hay que contar los anillos secos, y así los cuentas tú de verdad |
| **El tablón de las chapas,** en la cantera | Cuatro ganchos con su nombre quemado y tres chapas. Hoy lo dice una frase |
| **La repisa de tu cuarto,** en la posada de la capital | Los recuerdos de tus encargos, juntos. Sin puzle. Es un cuarto prestado, no una casa (dueño: se queda así de momento; una casa propia, ya se verá) |

### De cerca, en lo que está por hacer

| Qué | Dónde | Qué haces |
|---|---|---|
| **El tablón de misiones** (dueño, 27 de diciembre) | Cada gremio de aventureros y cada sucursal | Lees los papeles clavados, ves lo que piden y arrancas el que te llevas. Un modelo distinto por sitio; primero, capital y Hollowmere. Está en `gremios.md` |
| **Los retratos** | El castillo del acantilado | Vas de uno a otro y te das cuenta tú de que es siempre la misma cara |
| **El teatro** | Donde acampe El Último Acto | Te sientas y ves la función sobre ti, con telones y decorados. Lo que más partido le saca |
| **Alguien dentro del hielo** | Rimewater, al rehacerlo | Un muro turbio que tu magia aclara, funde o rompe, y no da igual cuál uses |
| **El mural borrado** | El templo de los dioses | Lo limpias a trozos. Faltan las caras, y no por el tiempo |
| **La vidriera** | La catedral de la Vela | Según la luz que le das, cuenta una cosa u otra |
| **El libro de huéspedes** | La posada vieja | Los últimos nombres antes de que se cortara el camino. Alguno lo conoces |
| **Las cartas de los gremios** | Tu casa, en tu pueblo | Idea del dueño (29 de diciembre): cómo llega cada una, el águila de viento, la hoja que se quema al revés y la clavada en la cabecera (`pueblos-primer-nivel.md`) |
| **Por los ojos de la calavera** (2 de enero de 2027) | El valle escondido (`zona-valle-escondido.md`) | Miras el valle desde una cueva rara. Al volver con la Andariega entiendes que es una calavera |
| **La mesa del centenario** | Los cartógrafos | Juntas los trozos, pones el de tu pueblo y ves los huecos de quienes no has encontrado |

### Cuánto se ve: tres anchuras (idea del dueño, 1 de enero de 2027; el reparto, de Claude, aprobado)

Estar en medio del sitio y girar la cabeza, como una foto de 180 grados, en vez de dibujarlo todo desde lejos y amontonado. Cada vista lleva la anchura que necesite:

| Anchura | Para qué |
|---|---|
| **Una pantalla** | Lo que cabe de frente: un espejo, un tablón, una carta |
| **Dos pantallas** | Algo largo: un muro, un valle a lo lejos. Así son ya el mirador del Risco y el muro de hielo de Rimewater |
| **Media vuelta,** tres o cuatro | Cuando estás dentro del sitio: una cuesta, una ciudad, un puerto |

Para la media vuelta:

- **Cada lado cuenta algo suyo.** Si en uno no hay nada, bastan dos pantallas.
- **Algo te dice que hay más:** medio carro en el borde, una campana a un lado, humo que viene de allí. Sin flechas.
- **Lo cercano se mueve más que lo lejano** al girar, como en el mirador del Risco.
- **Pueden pasar cosas donde no miras.** Lo oyes, giras, y llegas a verlo o no.
- **Si importa para una misión, se nota** que está a un lado: nadie debe irse sin verlo por no saberlo.
- **Es tres o cuatro veces más dibujo:** para los sitios que lo merezcan. Candidatos: la torre del banderero (la primera, `zona-bajada.md`), la capital desde lo alto del Cénit, las ciudades de los elementos y los miradores de la cordillera del oeste.

### Las reglas

- **Lo que ves de cerca se puede dibujar en el cuaderno** (dueño, 30 de diciembre): `cuaderno-dibujos.md`.
- **Al menos una por zona,** de cerca o de lejos, y nunca dos zonas seguidas con lo mismo.
- **Siempre haces, descubres o cambia algo.** Si basta una frase, se queda en frase.
- **Cada puzle, una vez.** No habrá un segundo espejo con signos.

### Por dónde empezar

1. ~~El mirador del Risco del Vendaval.~~ **Hecho en la v0.150,** con arte provisional. Además de lo aprobado, se ven los hoyos de la gran bestia a los lados del camino de la piedra, sin que nadie diga nada, y sobre qué zona está lloviendo.
2. ~~El poste de Aldous y el tablón de las chapas.~~ **Hechos en la v0.151,** con arte provisional. En el poste, la lava sube y baja: lo que asoma y se vuelve a hundir no está seco, y si cuentas mal Aldous te hace volver.
3. Lo demás, con su zona.
