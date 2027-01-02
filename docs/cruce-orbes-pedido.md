# Pedido al Cartógrafo: orbe contra orbe en el aire

**Escrito por Claude y aprobado por el dueño el 2 de enero de 2027.** Qué pasa en cada choque ya está aprobado ([cruce-hechizos.md](cruce-hechizos.md)); aquí está cómo se ve.

En Arcanum, el mago y sus enemigos se lanzan orbes: una bola de fuego, una roca, un cristal de hielo... Hasta ahora se cruzaban sin tocarse. Ahora, si dos se encuentran en el aire, reaccionan según de qué son. Son 27 encuentros.

Mi lámina, `docs/cruce-orbes.jpg`, solo sirve para entender la idea. **No hay que copiarla:** está hecha deprisa.

## Para todos

- **Los orbes son los de siempre,** los que ya dibujaste volando (`arcanum-hechizos/entrega` y `entrega/orbes-busqueda`), con su tamaño, sus piezas y sus colores. Visto todo recto desde arriba.
- **Van muy deprisa:** unas nueve casillas por segundo cada uno, y de frente. El choque dura un parpadeo y el juego no se para. Por eso **lo que tiene que leerse de un vistazo es lo que sale de ahí**, no el golpe.
- **Hay tres finales posibles:**
  - **Gana uno y sigue.** No frena ni cambia de camino. El otro se deshace sobre él en 0,15 a 0,25 s, y **el que sigue va cambiado hasta que da a alguien**. Si no se dice nada, al dar estalla como siempre.
  - **Se acaban los dos.** No sigue nada. Queda algo en el sitio, o solo restos que caen.
  - **Se desvía.** Solo con viento y fuego.
- **Vale igual lo tire quien lo tire,** así que basta un dibujo por encuentro. En el GIF, el primero del nombre sale de la izquierda. El borde rojo que llevan los hechizos del enemigo lo pone el juego.
- **No siempre chocan de frente.** Lo que sale hacia delante tiene que poder girarse hacia cualquier lado, y lo que queda en el suelo, verse bien desde todos.
- **Materia, no líneas de color.** Tonos planos y bordes limpios, como el resto. Nada acaba desvaneciéndose sin más.
- **Cada charco y cada nube, con su forma.** Nunca un óvalo liso ni el mismo repetido.
- **Lo pone el juego:** la sombra de lo que vuela, la luz que da, los números de daño y lo que lleva encima el enemigo (llamas, aturdido, helado).

## Esto es solo el principio

Después de los orbes vienen, poco a poco, las otras doce formas contra un orbe: lanza, nova, canalización, cadena, ola, órbita, haz, trampa, aura, escudo, barrera y escudos giratorios. **Lo que hagas aquí tiene que servirte allí, para que lo mismo se vea siempre igual.**

- **El código se guarda y se reutiliza, no solo el dibujo.** Ejemplo: aquí la hoja de acero se pone al rojo con el fuego. Más adelante se pondrán al rojo la lanza, las púas de la nova, el taladro, los eslabones de la cadena, las espadas de la órbita y los escudos. Lo que escribas para ponerla al rojo tiene que poder aplicarse a cualquiera de ellos: mismos colores, chispas y brasas.
- **Hazlo como partes que se aplican a otra cosa,** con la forma, el tamaño y el tiempo por fuera: poner al rojo, escarchar, mojar, cargar de rayos, echar brotes, volver cristal, partir en dos, llenar de polvo.
- **Guárdalas todas juntas en un archivo común,** con una lista que diga qué hace cada una y un dibujo pequeño.
- **Antes de empezar cada forma nueva, mira esa lista.** Si una parte ya existe, se usa; si se queda corta, se amplía en vez de hacer otra parecida.
- **No todo será igual, ni hace falta.** Muchas reacciones de las otras formas son propias y piden algo nuevo. Lo que no puede pasar es que el mismo efecto salga distinto según la forma.

Lo que sale en las demás está en `docs/cruce-hechizos.md`, una tabla por forma: échale un vistazo antes de montar las partes, para saber a qué se van a aplicar. No hay que dibujar nada de eso todavía.

## Piezas que sirven para varios

Salen también en los demás hechizos contra orbes, que se pedirán más adelante. **Conviene hacerlas primero, sueltas.** Dime cuáles tienes ya y te valen.

| Pieza | Cómo es | Tamaño y tiempo |
|---|---|---|
| **Charco** | Agua fina sobre el suelo, que deja ver lo de debajo. Cae a salpicones que se juntan. Tres formas distintas. Aparte, el mismo con corriente: rayos finos que corren por el agua | Casilla y media de ancho. Dura cuatro segundos y se seca encogiendo desde los bordes |
| **Nubecita de vapor** | Blanca y rosada, como la del orbe de vapor, pero pequeña. Se mueve despacio, a bocanadas | Casilla y cuarto. Dos segundos; se deshilacha y sube |
| **Nube de tormenta** | Gris azulada, baja y apretada, con luz por dentro justo antes de soltar el rayo | Casilla y media. Vive un segundo, cae un rayo de arriba y se deshace |
| **Al rojo** | Cómo se pone algo duro cuando pasa por el fuego: la roca y la hoja. En la hoja, el filo casi amarillo y el centro naranja. En la roca, piedra oscura y rojiza, con el amarillo en las grietas y las aristas: toda naranja parecería una bola de fuego. Suelta chispas y deja una estela de brasas finas. No lleva llamas: no está ardiendo, está caliente | Hasta que da |
| **Media roca** | La roca partida por la mitad, dos piezas que encajan, con la cara del corte lisa y más clara | Media casilla cada una. Paran pasos: cada una, con el círculo que ocupa ya quieta. Se quedan seis segundos y se desmenuzan |
| **Esquirlas** | Las de hielo y las de roca, tres o cuatro tamaños. Saltan, caen y se paran | Un segundo |

## Los encuentros

El que gana va en negrita.

### Gana uno y sale cambiado

| Encuentro | Cómo chocan | Cómo sigue el que gana |
|---|---|---|
| **Tierra** y fuego | La roca atraviesa la bola de llamas, que se abre y se queda pegada a ella un instante | Roca **al rojo**, con las grietas encendidas. Al partirse sobre el enemigo, los trozos salen encendidos y humean |
| **Acero** y fuego | La hoja corta el fuego en dos lenguas, que se cierran detrás y se apagan | Hoja **al rojo**. Ahora no se para en nadie: los atraviesa a todos hasta una pared. En cada uno, un corte y chispas |
| **Fuego** y planta | La semilla prende como una cerilla y se la traga | El fuego crece un 15 %, con llamas más altas y briznas ardiendo detrás. Su estallido, un poco más ancho. Detrás cae ceniza |
| **Arena** y fuego | La rosa de arena se pone blanca por dentro, se funde y se parte | Cinco o seis **esquirlas de cristal** juntas, del ancho de la rosa, verdosas y con brillos. Al dar, se clavan y se hacen añicos. No queda nube de polvo |
| **Vapor** y fuego | El fuego se mete en la olla de vapor, que da un tirón | Se hincha hasta vez y media, hierve a borbotones y va a tumbos. Su nube, más espesa y revuelta, dura el doble |
| **Fuego** y hielo | El cristal se encoge y se hace agua en la cara del fuego | El fuego sigue a la mitad de tamaño, chisporroteando. Debajo del choque cae un **charco** |
| **Hielo** y agua | El agua lo envuelve y se hiela encima, de la punta hacia atrás | Un cristal un tercio más grande, con una capa nueva, más clara, y las salpicaduras heladas de punta |
| **Planta** y agua | La semilla se bebe la gota de un trago | Engorda, tensa y brillante, y asoma un brote. Al dar, las raíces salen más gruesas |
| **Planta** y vapor | La semilla cruza el vapor y se abre | Vuela con tres o cuatro tallos ya fuera y un par de flores pequeñas. Al dar, los tallos se lanzan también a los que estén a casilla y media |
| **Rayo** y agua | El agua revienta en gotas hacia los lados, y la corriente pasa de una a otra | Sigue igual, con unas gotas cargadas alrededor. Al dar, salta a uno más que de costumbre |
| **Rayo** y hielo | El cristal lo parte en dos, como un prisma, y se raja | Dos bolas de rayo más pequeñas, que se abren en horquilla, unos 20 grados a cada lado |
| **Acero** y rayo | La hoja se traga el rayo | Gira con chispas que saltan de filo a filo. Al dar a uno, dos rayos salen de la hoja hacia otros dos |

### Gana uno y sigue igual

| Encuentro | Qué se ve |
|---|---|
| **Acero** y tierra | La hoja parte la roca en dos **medias rocas**, que caen una a cada lado, a media casilla del corte, y se quedan. Chispas en el corte |
| **Tierra** y hielo | La roca aplasta el cristal, que estalla en **esquirlas** hacia los lados. La roca sigue con un poco de escarcha |
| **Acero** y hielo | Un corte limpio: el cristal se abre en dos y luego se hace añicos. Que no se confunda con el de la roca: allí se aplasta, aquí se corta |

### Se desvía

**Viento y fuego.** El remolino coge el fuego, le da media vuelta y se deshace al soltarlo. El fuego sale torcido, entre 40 y 60 grados hacia un lado, con la cola de llamas retorcida todavía por el giro, y estalla donde caiga. Se dibuja hacia un lado: el juego lo pone en espejo según por dónde se rocen, y al azar si es de frente.

### Se acaban los dos y queda algo

| Encuentro | Cómo chocan | Qué queda |
|---|---|---|
| Agua y fuego | Se aplastan uno contra otro y el centro se vuelve blanco | Una **nubecita de vapor**, y unas gotas que caen |
| Vapor y hielo | El cristal gotea y el vapor se vuelve agua a su alrededor | Un **charco**, que cae a goterones, no de golpe |
| Viento y agua | El remolino deshace la gota en lluvia, que cae girando | Un **charco** salpicado, en espiral |
| Vapor y rayo | El vapor se traga el rayo y se pone oscuro de dentro afuera | Una **nube de tormenta**, que suelta su rayo sobre el más cercano |
| Arena y viento | El remolino deshace la rosa de arena | Una nube de polvo que gira un momento y luego flota: la del orbe de arena, abierta ahí mismo. Dos casillas y media, tres segundos |
| Arena y agua | La rosa se empapa, se vuelve una pella marrón y cae | Un **charco de barro**, espeso, con grumos y burbujas. Casilla y media, cuatro segundos; se seca agrietándose. Hace falta cómo se ve quien lo pisa: los pies hundidos y el rastro |
| Arena y rayo | El rayo entra en la arena, la funde y cae al suelo | Una **vara de cristal** clavada y torcida, con ramas cortas: la que deja de verdad un rayo en la playa. Verdosa, áspera por fuera, con arena fundida al pie. Una casilla, seis segundos. Si alguien choca con ella, se parte |
| Planta y tierra | La semilla se clava en la roca, asoman raíces por las grietas y la revienta desde dentro | Raíces y trozos de roca hacia todos los lados, a casilla y cuarto. Las raíces se secan y los trozos se desmenuzan |

### Se acaban los dos y ya está

| Encuentro | Qué se ve |
|---|---|
| Tierra y tierra | Dos rocas que se rompen con un golpe seco: polvo y trozos a los lados |
| Hielo y hielo | Dos cristales que se hacen añicos, casi todo brillo. Nada de polvo |
| Luz y oscuridad | Se tragan el uno al otro: la luz se mete en el agujero, el agujero se cierra sobre ella, y queda un punto que se apaga. Sin estallido: un instante de silencio |

## Qué hace falta de cada uno

Lo mismo que en los orbes con Búsqueda, en `arcanum-hechizos/entrega/orbes-choques/`:

- **Un GIF** a 25 fps, con los dos orbes viniendo de los lados, un enemigo al que le da el que gana, y una segunda vez más despacio. Con nombre `fire-frost.gif`.
- **La guía** con los fotogramas y sus ms.
- **Dos capas sin fondo** ni criaturas: lo que va por debajo de ellas y lo que va por encima.
- **Las piezas sueltas** de arriba, aparte, y el código, con el archivo común de las partes y su lista.
- **Un `LEEME.md`** con los tiempos, los colores y lo que haya cambiado.

No hacen falta iconos: no son hechizos nuevos.

## Por dónde empezar

**Primero cuatro, uno de cada clase, para ver el estilo antes de hacer el resto:**

1. Tierra y fuego (sale cambiado: la roca al rojo).
2. Acero y tierra (las medias rocas que se quedan).
3. Arena y rayo (la vara de cristal).
4. Viento y fuego (se desvía).

Cuando estén aprobados, las piezas comunes y los otros 23.

## Lo que ha llegado

**2 de enero de 2027: los cuatro primeros,** aprobados por el dueño en la sesión del Cartógrafo y repasados aquí contra el pedido. Están en `Artifacts/DND/encargos/arcanum-hechizos/entrega/orbes-choques/`, con su `LEEME.md` (tiempos, colores, qué se queda). El archivo común de partes es `codigo/fx.js`, con su dibujo en `piezas/lista-de-partes.png`. Los cuatro están ya en el juego (`cruce-hechizos.md`, «En el juego»).

- **La vara que nadie toca** se rompe igual a los seis segundos, sin empujón.
- **Las sombras** de lo que vuela y de las medias rocas las pone el juego; la vara trae la suya.

Faltan los otros 23.
