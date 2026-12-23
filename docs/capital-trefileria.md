# La casa del alambre (cuarto encargo de los talleres): la lanza

**Construido en la v0.106 (el cobre que se estira, en la v0.106.3).** La primera propuesta estiraba la magia como si fuera el alambre, y al dueño no le cuadraba qué tenía que ver una lanza de magia con un alambre. La segunda la usaba de aguja para pasar el alambre, y tampoco: a una lanza de fuego o de agua no se le engancha nada. Lo que vale, y vale para los demás encargos, es que **la magia es la herramienta del oficio, nunca el material**. Aquí la lanza taladra.

Los textos y los números están en `godot/data/wire_data.gd`; el juego, en `godot/world/wireworks.gd`; las pruebas, en `godot/tests/wire.gd`; los dibujos, en `tools/carto/wire.py`.

![La casa y el encargo](capital/wire-plan.jpg)

## La escena

Un alambre es una barra que ha pasado por tres agujeros, cada uno más fino que el anterior. Y los tres tienen que mirarse entre sí: si uno se desvía un pelo, el alambre sale torcido. Yorre los hace de uno en uno, y en treinta años no le han cuadrado ni una vez. Si una lanza atraviesa las tres placas de un solo tiro, los tres agujeros quedan en línea por fuerza.

Está en la casa del alambre, en los talleres, sin mapa aparte. La nave mide 20 por 4 cuadros.

## Lo que haces

- **Una tarima y un anillo.** El anillo de latón corre por un raíl, y tu lanza sale siempre por él, sin necesidad de apuntar. El anillo se agarra con el botón de interactuar.
- **Una cuerda** va del anillo a una cuenta de latón, al fondo. Es por donde irá la lanza.
- **Carros con un embudo y una placa.** Se agarran y se mueven como todo en el juego. Si sueltas uno cerca de la cuerda, se coloca solo y se enciende.
- **El embudo aprieta.** La lanza entra ancha, sale más fina y sigue con más fuerza, como un gas por un agujero estrecho (el dueño pidió conservarlo: obliga a separar los carros y a buscar el ángulo). Cada placa le da un tramo nuevo.
- **La ancha, la mediana y la fina.** Las barras de latón del carro dicen cuál es. Una placa demasiado fina para lo que le llega para la lanza.
- **La fragua estorba,** y hay que encontrar un ángulo que la rodee.

No hay tiempo límite ni nada que romper: se piensa, se coloca y se tira. Yorre dice qué ha fallado en cada tiro.

**Tres rondas:**

1. Una placa, hasta una cuenta a media nave.
2. Dos, que están donde han caído y en el orden equivocado.
3. Las tres, de punta a punta. La ancha está atornillada al suelo: es la cuerda la que tiene que ir a buscarla, moviendo el anillo.

![El cobre, de una rueda a la otra](capital/wire-pull.gif)

**El cobre se estira de una rueda a la otra** (dueño, v0.106.3). Al acertar la tercera, la cámara enseña la nave entera, con las dos ruedas. La punta de la barra pasa por los tres agujeros y se engancha en la rueda pequeña; la gorda se vacía y la pequeña se llena de hilo fino. El rabo pasa el último, y una luz de tu elemento da una vuelta al carrete. Dura unos once segundos, y si te vas a medias cuenta igual.

- **No se lija: se estruja.** En una trefilería el agujero aprieta el cobre y lo estira, casi sin perder metal, así que sale más largo. Por eso corre más deprisa después de cada placa y da tanto hilo.
- **Lo que cae es la costra** oscura de la barra, en escamas: muchas en la primera placa, menos en la segunda y casi ninguna en la tercera. El cobre sale cada vez más brillante, y las escamas se quedan en el suelo.

Un botón de Yorre devuelve los carros a su sitio, y también vuelven solos si te vas de la casa.

## Qué elementos sirven

| Lanza | Qué hace | Qué deja en la placa |
|---|---|---|
| Fuego | La funde. El carro queda al rojo 4 segundos y no se puede tocar | Los colores del acero caliente |
| Agua | Corta como un chorro a presión, y llega un cuarto más lejos | Bordes pulidos y mojados |
| Arena | Come el acero. Llega algo menos, pero perdona más si el carro no está bien centrado | Bordes suaves |
| Relámpago | Salta al metal: perdona aún más, y llega menos | El borde quemado |
| Acero | Lo transmuta: el agujero se abre solo, con su círculo | Un borde liso, sin corte |

No atraviesan, y cada una se ve: la **tierra** pasa por debajo, el **viento** solo arrastra el carro, la **escarcha** se rompe contra la placa, la **planta** se agarra al embudo y el **vapor** la deja mojada. Yorre lo comenta. Si no tienes ninguna de las cinco que sirven, te dice cuáles necesita.

## Las mejoras de tu lanza no estropean el encargo

| Lo que llevas | Qué pasa |
|---|---|
| Más alcance | Los carros pueden ir más separados, pero siguen haciendo falta todos |
| Dos o tres lanzas | El anillo las recoge y la primera placa las hace una |
| Barrido | Solo cuenta la del centro |

## Lo que queda después

- **Un cable de tu cobre cruza el canal**, de la casa a la otra orilla, y por él va y viene una cesta con el almuerzo de los barqueros. Recuerda el elemento que abrió los agujeros: gotas, ascuas, granos, chispas o un brillo.
- **Tus tres placas** se quedan en la nave, con sus escamas al lado, y **el carrete lleno** en su rueda.
- **Un carrete** para tu farol, cuando llegue.
- Un nivel de maestría de lanza, una vez, y 220 de experiencia.
- Puedes volver a tirar cuando quieras, sin más maestría.
- La página de Yorre en Relaciones.

## Dudas

1. **La dificultad la dice el dueño.** Es el encargo más tranquilo de los cuatro, y a propósito. Si la tercera ronda sale sosa, la cuenta puede ir y venir, para que también cuente el momento de tirar.
2. Los sonidos no los he podido juzgar.
