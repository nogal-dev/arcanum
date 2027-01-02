---
name: disenar-mapas
description: Cómo diseñar y dibujar en Arcanum un plano de zona, un pueblo, una mazmorra o el mapa del mundo - que cuente una historia, que case con las zonas de al lado (caminos, ríos, montañas, alturas, colores), que tenga el tamaño y el sentido que toca, y cómo se enseña al dueño. Úsala al empezar cualquier plano o mapa, o al cambiar uno. Para criaturas y piezas sueltas, pedir-al-cartografo.
---

# Planos y mapas

Léela una vez, al empezar. Antes de enseñarlo, repasa solo la lista del final.

**Los mapas sí se dibujan aquí,** y el dueño decide mejor viéndolos: un plano con números, con poco texto al lado. Si te pide un sitio nuevo, el plano va ya en la primera propuesta; si la idea es suya, antes va tu opinión.

## Primero, tu opinión

**Cuando el dueño propone o cambia algo, antes de ponerte a trabajar le dices en el chat qué te parece, y esperas su respuesta.** Si no, se hace trabajo que luego no sirve (dueño, 31 de diciembre).

- **Qué está bien y por qué,** en una o dos líneas concretas. «Me gusta» solo no es una opinión.
- **Qué falla o choca** con lo que ya hay. Si nada choca, dilo.
- **Qué harías tú:** la misma idea mejorada u otra, con el motivo. Si no estás de acuerdo, lo dices claro.
- **Una pregunta,** la que decide por dónde se sigue.

Para opinar puedes mirar documentos, pero no dibujas ni escribes nada todavía. Solo vas directo si es un arreglo pequeño que ha pedido tal cual, o si ya te ha dicho que sí.

## Antes de dibujar

**Al empezar a pensar una zona nueva, se le manda el continente** (`docs/mundo-con-dibujos.jpg`) en el mismo mensaje en que se habla de ella, con un recorte de cerca y el sitio señalado (dueño, 2 de enero de 2027).

1. **Dónde cae:** `docs/mundo.md` (zonas, lindes, qué elemento), `docs/zonas/anillo-junto.jpg` y `docs/mundo-con-dibujos.jpg`.
2. **Las vecinas:** sus documentos y sus planos. Apunta por qué casilla de cada borde sale cada camino, río, pared y costa.
3. **Lo que el juego ya cuenta de ese sitio:** diálogos, rumores, bestiario, `node tools/conexiones.mjs <nombre>`.

## Pensar el sitio

1. **La historia primero:** de qué vivía, qué pasó, qué queda. La forma sale de ahí, no de un rectángulo con un camino. Cada zona se recorre de una manera distinta.
2. **Primero la escena, luego el sitio donde va.** Nunca poner algo porque queda un hueco o porque ahí acaba un camino.
3. **Todo ramal lleva a algo con nombre:** un sitio, una persona, un secreto, una vista. Nunca a un claro con criaturas y ya.
4. **Si se puede llegar, hay algo,** también en las alturas. Si no hay nada, se dibuja como límite.
   - **Ninguna montaña grande está vacía** (dueño, 1 de enero de 2027). Si no se cruza, tiene algo arriba, cuevas dentro o un paso con sus cosas, aunque sea con una cueva pequeña al lado. Nunca 200 × 150 casillas de roca negra para tapar un hueco. Eso vale también para los huecos entre zonas: antes de diseñar una, se mira qué hay alrededor. **La excepción es la cordillera del oeste,** la que corta el continente: esa no se cruza nunca (`docs/mundo.md`).
5. **El peligro tiene motivo:** por qué hay criaturas ahí y por qué no llegan al pueblo. Se ponen por manadas, lejos de donde vive o acampa gente.
6. **Hay vuelta:** un atajo. **Se abre desde la zona a la que se llega más tarde** (dueño, 2 de enero de 2027): desde la primera se ve, pero no se puede abrir, y se nota por qué (una piedra en lo alto, una tranca). Así nadie se planta en un secreto a las dos horas. **Entre dos sitios a los que se llega más o menos a la vez, desde los dos lados:** en un mundo abierto cada uno llega por donde quiere. Un derrumbe, un puente caído o una boca tapada se resuelven desde cualquiera de los dos, aunque de distinta manera o con más trabajo desde uno. Abierto, vale siempre en los dos sentidos.
   - **El mismo elemento vale lo mismo desde los dos lados.** Si la tierra es perfecta desde uno, lo es desde el otro. Lo que puede cambiar es que haya un paso de más, y hecho ese paso el resultado es igual de bueno.
   - **Si cambia según dónde estés, el juego lo avisa antes de conjurar.** Desde arriba las dos caras pueden parecer iguales. Primero, que se vea (piedrecitas que caen, polvo, la piedra que se mueve). Si no basta, lo dice alguien que esté al lado, o tu mago: «Si quito las de abajo, se me vienen encima las de arriba».
7. **Dos o tres sitios que se reconocen de lejos,** y tramos tranquilos entre ellos. Más grande no es más criaturas.
8. **Secretos con verbos distintos:** conjurar, saltar, mover, seguir un rastro. El premio no se alcanza sin resolverlos.
9. **El mundo cambia:** cómo queda después de cada final, y qué se nota en las zonas vecinas. Si algo depende de la ciudad que anda (o de otra cosa que puede acabarse), se piensa qué pasa cuando se acabe, **en los dos órdenes:** ningún final de una misión deshace lo que ya arreglaste en otra (dueño).
10. **Al menos una vista de frente** donde tenga sentido, de una pantalla, dos o media vuelta (`docs/vista-de-frente.md`), y un campo para los viajeros junto al camino: una franja larga para unos cinco carros, no un círculo.

**En cada mazmorra, una o dos cosas que se resuelvan conjurando,** sobre todo si es pequeña (dueño, 2 de enero de 2027):

- Es algo real que estorba, y lo quita lo que lo quitaría de verdad. Nunca «la puerta del fuego».
- Con los cuatro elementos básicos siempre se puede pasar; los demás dan otra manera, y cada uno deja algo distinto.
- **Un elemento que lo resuelve no necesita otro detrás.** Juntar dos se guarda para donde el primero no baste y merezca la pena, como en los problemas; en todas partes cansa.
- No en cada puerta: conjurar no puede ser un trámite. Y lo abierto se queda abierto.

**Pasos entre zonas que abre tu magia,** como en los Metroidvania (dueño, 2 de enero de 2027; modelos y lista en `docs/pasos.md`). Uno o dos por zona, más en las montañas:

- **Funciona o no funciona:** lo abren uno, dos o tres elementos, los que tengan sentido. Se queda abierto para siempre y en los dos sentidos. Desde qué lado se abre, en el punto 6 de arriba.
- **Se ve antes de poder abrirlo,** y si se puede, lo que hay detrás.
- **Nunca hace falta para una misión principal,** y siempre hay un camino largo.
- **Ahorra de verdad** (dos minutos de vuelta se quedan en veinte segundos) y de camino hay algo pequeño.
- Los mejores, por dentro de la montaña, donde no se podrá volar.

Una zona de paso no lleva misión principal: un sitio propio, un par de secundarias y un secreto.

## Tamaños

- **Se mide en casillas, y los tiempos, corriendo** (dueño): 5,5 por segundo al empezar y 8,45 con todas las mejoras. Un cuarto más de camino, porque nunca es recto. Entre pueblos, unos 40 segundos con todas las mejoras, y nunca uno a la puerta de una ciudad.
- **Zonas:** entre 130 y 250 de lado. De tamaños distintos, y las que se tocan comparten bien el borde. Las de paso, 100 a 190.
- **Camino,** 2 de ancho; sendero, 1,2 a 1,8. Casa corriente, unas 6 × 5. Lo que tenga que caber (una ciudad que anda, cinco carros) se dibuja a su tamaño dentro del plano, para ver que cabe y que gira.
- **Las mazmorras, lejos del pueblo.** Solo la capital es enorme; las demás ciudades, un tercio o menos.

## Que case con las vecinas

**Lo que toca un borde sigue al otro lado,** en la misma casilla, con la misma altura y el mismo color. **Al aprobarse una zona se retocan en el mismo momento los bordes de sus vecinas** que solo son plano (dueño, 2 de enero de 2027); al proponerla se dice cuáles cambiarían.

- **Caminos:** misma casilla y mismo ancho. Todo camino del borde tiene su continuación. Y dentro de la zona **se cruza con un carro de un borde a otro sin pasar por una casa, un muelle ni un patio:** el camino principal rodea el pueblo, o es su calle, y de él salen los ramales.
  Se comprueba con `python tools/planos/cruces.py tools/planos/zonas/<zona>.py`, que dice qué casa o tabla pisa cada camino.
- **Ríos:** nacen en un sitio alto, bajan, y acaban en un mar, un lago o un pantano. Nunca se cortan. Un río no sube ni pasa por encima de un camino sin puente. La lava puede salir de la tierra, pero se dibuja por dónde sale y dónde acaba.
- **Montañas:** si una zona tiene montaña en una esquina, la vecina también. Entre cuatro mapas no queda un hueco que no sea de nadie: si es pequeño, se cierra ya con montaña.
- **Un paso entre montañas nunca es un pasillo recto** (dueño): la montaña baja en cuesta, así que se ensancha y se estrecha. La roca de la cordillera del oeste sale de `cordillera.py`, para que siga de una zona a otra; ejemplo, `zonas/risco.py`.
- **Alturas:** el mismo nivel a los dos lados. Suben y bajan poco a poco, y se escribe qué nivel es.
- **Suelo:** el elemento se va notando poco a poco cerca de la linde (escarcha en la hierba, ceniza en las hojas). Nada de nieve que se corta en una línea recta.
- **Lo ya construido manda.** La zona nueva se adapta; a la hecha, como mucho se le retoca el borde, y se apunta en `docs/costuras.md` lo que falta.

**Tres clases de pared, que se distingan a la vista:**

| Pared | Cómo se ve | Se sube |
|---|---|---|
| Escalón | Un nivel, borde claro y hierba arriba | Cuando aprendas a subir |
| Pared | Dos o tres niveles | Con mucha maestría, o por un camino que hay que encontrar |
| Límite | Muy alta y oscura, sin escalones | Nunca |

## Dibujarlo

Los programas están en `tools/planos/`, y se lanzan desde la raíz:

- **`zonas/`:** el de cada zona ya dibujada. Para una nueva se copia el más parecido y se guarda ahí, nunca en una carpeta temporal. El más completo es `rodadas.py`: su variable `CLEAN` saca el plano sin números ni marco, y `fort.py` es la ciudad que pone encima.
- **`zonas.json`:** la caja de cada zona, en casillas desde la esquina de Hollowmere. La nueva se añade ahí y en la tabla de `docs/costuras.md`.
- **`anillo.py meter "<zona>" plano.png`:** la mete en el mapa junto. El plano va limpio: sin marco, números ni rótulos.
- **`anillo.py bordes "<zona>"`:** saca sus cuatro bordes de cerca, con las casillas numeradas.
- **`anillo.py rotular`** rehace `anillo-junto.jpg`, y **`mundo.py`**, las zonas del continente tal como se tocaban antes de crecer (`base/continente-junto.jpg`).
- **`grande.py docs/mundo-con-dibujos.jpg`** hace el continente de verdad: toma de ahí cada zona y la pone en su sitio (`Z`). Una zona nueva, también ahí.

**Cómo se ve un plano:** ocho píxeles por casilla; título arriba; círculos rojos numerados y a la derecha su nombre con una línea; en cada borde, un cartelito con adónde va; puntos rojos pequeños para las criaturas. Los números no tapan lo que señalan. Entre sitios que cambian, dos planos al lado: antes y después, o uno por final.

**La cámara mira en vertical.** En el agua, el hielo o la sal solo se refleja el cielo: el reflejo de una casa o de una torre queda justo debajo de ella y no se ve. Los reflejos, para las vistas de frente.

Si hay opciones, todas en una lámina, cada una con su nombre y su dibujo.

## Enseñarlo

Se mandan dos imágenes: **el plano de la zona y el mapa entero con ella puesta.** En el chat, qué es el sitio, lo que se hace en él y lo que hay que decidir. Con el sí: su documento, `mundo.md` si cambia el reparto, y su ficha en las conexiones. Las piezas que falten se piden después.

## Antes de enseñarlo

- [ ] Los cuatro bordes mirados de cerca con `bordes`: caminos, ríos, paredes, alturas y colores siguen.
- [ ] Se llega andando a todo lo que tiene número, y nada importante está detrás de un límite.
- [ ] Cada paso cerrado se puede abrir llegando por cualquiera de sus lados, o se ve por qué no.
- [ ] Un carro que solo va de paso cruza la zona de punta a punta: ninguna casa le corta el camino.
- [ ] Cada camino lleva a algo, y cada sitio tiene algo que hacer.
- [ ] Cada montaña grande tiene algo dentro, encima o a través.
- [ ] Alguien habría puesto cada cosa ahí: agua cerca del pueblo, trabajo pesado en llano, camino para quien vive arriba (`sentido-comun`).
- [ ] Lo grande cabe y pasa por donde dice que pasa.
- [ ] Los números y rótulos se leen en un móvil y no tapan nada.
- [ ] Van las dos imágenes.
- [ ] Le diste tu opinión antes de empezar, y con el plano le dices lo que menos te convence.

Si el dueño corrige algo que valga para más mapas, se cambia aquí, y no se apunta en ningún otro sitio.
