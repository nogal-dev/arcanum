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
