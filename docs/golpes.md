# Dónde aciertan los golpes (aprobado y hecho el 27 de diciembre, v0.153)

La decisión del dueño: a los enemigos se les da en todo lo que se ve; al mago, solo en el cuerpo (el gorro cuenta, la capa no). El dibujo, en `docs/golpes.jpg`.

## Lo que hacen otros juegos

- Dos medidas aparte: una para chocar y andar, y otra para recibir golpes. La segunda son formas sencillas que siguen la postura, no el contorno exacto.
- La del jugador, algo menor que su dibujo, para que un roce no duela. En Enter the Gungeon, medida por jugadores, es una zona por dentro del dibujo.
- La de los enemigos, generosa. Tekken usa cilindros anchos para que un golpe no se cuele entre los brazos.
- Los brazos estirados cuentan (Dhalsim, en Street Fighter V). **Las armas, casi nunca;** Guilty Gear es la excepción, porque allí se pelea contra la espada.
- De Hades, Diablo y Path of Exile no salió nada fiable sobre sus enemigos.

Fuentes: gamedesignskills.com/game-design/hitbox-vs-hurtbox, bugnet.io/blog/how-to-build-a-hitbox-and-hurtbox-system, enterthegungeon.wiki.gg/wiki/Hitbox, game.capcom.com/cfn/sfv/column/131422 (solo por el resumen del buscador).

## Cómo estaba antes de la v0.153

- Un círculo por criatura (`e.r`), que también sirve para andar. Fuera de él queda del 34 al 64 % del dibujo de un forajido, contando el arma.
- El mago es un círculo de 12, que es el gorro justo. A lo que vuela se le suman 4 (`PLAYER_HIT_R`). Los hombros no cuentan.

## Las reglas

1. `e.r` y `P.r` se quedan para andar, paredes y empujones.
2. Cada postura de un enemigo trae su zona: círculos y tramos con grosor, que giran con él. Cuenta lo macizo: cuerpo, cabeza, brazos, cola, alas, y lo que forma parte de su cuerpo (pinzas, puños de piedra). No cuentan humo, luz ni **armas en la mano** (confirmado por el dueño).
3. El mago tiene la misma forma en todas las posturas y razas: gorro y torso, un poco por dentro del borde. Ni brazos, ni capa. Los 4 de más desaparecen. Los compañeros, igual que él.
4. Un hechizo da una vez por criatura, toque lo que toque de ella.
5. El golpe se ve donde toca, no en el centro.
6. Las conchas, corazas y puntos débiles de los jefes mandan sobre su zona, como ahora.
7. Apuntar, buscar al más cercano y los saltos de la cadena siguen yendo al centro.

## Por dónde se construye

1. La regla (una sola función para todos los hechizos), el mago, los compañeros y los forajidos. En F1, un botón que pinta las zonas.
2. Los jefes y guardianes que ya tienen dibujo: gólem, Corazón de Piedra, Madre Forja, Archivista, Coloso, cangrejo, Halla, Ivo y el Guardián; y los sorbos.
3. Las demás criaturas siguen siendo círculos dibujados, así que su zona ya coincide. Cuando llegue su dibujo, el Cartógrafo entrega la zona en `parts().hit`.

Una prueba mide cada zona contra su dibujo: que cubra al menos el 90 % de lo macizo y que no sobre más del 10 %.

## Lo que cambia al jugar

- Se acierta más a los forajidos y a los jefes de brazos largos: el juego será algo más fácil. No se toca la vida de nadie ahora; va con el repaso de la dificultad.
- El mago mide 33 de ancho para lo que vuela, donde hoy mide 32: casi igual. Para las marcas del suelo pasa de 24 a 33 de lado a lado.

## Cómo se hizo

- Las zonas no se dibujan a mano: `tools/carto/hits.py` mide cada dibujo y lo cubre con unos cuantos círculos (`godot/assets/hits.json`). Cubren del 91 al 97 % de lo macizo y sobra como mucho un 6 %. Lo fino (hojas, arcos, cadenas) queda fuera solo; la maza, el farol y el pico se borran a mano antes de medir (`ERASE`).
- Quien dibuja a la criatura dice dónde ha puesto cada pieza (`Hits.lay`), así que la zona no se puede separar del dibujo.
- El Archivero se dibuja por código, y su zona también: cuerpo, capucha y los cuatro brazos. Sumergido, sigue siendo su círculo.
- El gólem de la mina es más pequeño que su círculo de antes: ahora cuesta algo más darle.
- El martillo de la Madre Forja cuenta como arma: no recibe golpes.
- Las embestidas y los golpes propios de algunos jefes (el cangrejo, la cadena de Ivo) y las cosas del mundo (chorros, piedras de la tormenta) siguen con su medida de antes.
