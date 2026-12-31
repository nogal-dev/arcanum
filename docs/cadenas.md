# Las cadenas, elemento por elemento (28 de diciembre)

**Aprobadas por el dueño y montadas las doce en la v0.183** (`world/chains.gd`, `chain_fx.gd`, cifras en `data/chain_data.gd`).

**Lo que se decidió al montarlas (Claude):**
- Las dos piedras de la tierra cortan el paso, pero no los hechizos.
- La ola arrastra la mitad a los fuertes, y a los jefes no los mueve.
- Solo hay una hiedra por enemigo.
- Lo que no es una criatura (un incendio, una cuña, un artilugio) recibe una cadena normal, sin nada de esto.
- Para recoger el viento o arrancar el acero hay que volver a pulsar: dejar el botón apretado no vale.
- Las maestrías que hablan de saltos (Bifurcación, Regreso, Golpe doble) hacen en cada elemento lo más parecido que tiene sentido. Regreso no hace nada en la de viento, que ya vuelve. Quedan por repasar con las demás.

![Boceto](cadenas.png)

## Cómo era

Daba al enemigo más cercano a donde apuntas y salta a otros dos, cada vez un poco más floja (100, 85, 72). Los diez elementos hacen lo mismo con otro color. Cuesta 12 de maná y vuelve en algo más de un segundo.

## La idea

En la cadena, lo que cambia es **qué pasa de un enemigo a otro.** Y como contra uno solo no hay a quién saltar, cada una dice qué hace entonces, para que no sea un hechizo tirado ante un jefe.

Daños sobre un golpe normal de 100. Salvo que se diga otra cosa, toca a tres enemigos; las mejoras dan más.

| Elemento | Qué hace | Daño | Si solo hay uno |
|---|---|---|---|
| **Fuego** | Salta dejando una mecha encendida en el suelo. Donde acaba, estalla. | 45 a cada uno, y el estallido 90, más 20 por salto. | Le da y le estalla encima. |
| **Agua** | Una ola que golpea a uno y lo empuja hasta el siguiente, y a los dos hasta el tercero. Acaban en un montón. | 55 a cada uno, y 30 al chocar juntos. | Lo empuja hacia atrás, y contra una pared se estrella. |
| **Tierra** | Un pedrusco que se parte con cada golpe: uno, dos, cuatro trozos. | 110 el primero, 60 los dos siguientes, 30 los demás. | Se lleva los 110, se parte en dos, y las dos piedras se quedan un rato (dueño, 29 de diciembre; abajo). |
| **Viento** | Un bumerán: vuelve a tu mano. Si lo coges a tiempo, sale otra vez gratis. | 45 a cada uno al pasar. Hasta tres vueltas. | Va y viene: hasta tres golpes. |
| **Relámpago** | El que más salta: ocho veces, y puede volver a uno que ya tocó. | 45 por salto, tres como mucho al mismo. | Una descarga de 100. |
| **Acero** | Una cadena de verdad, que se les clava. Vuelves a pulsar, tiras y se la arrancas. | 40 al clavarse, y 70 al arrancarla. | Se le enrolla entera: 40, y 110 al tirar. |
| **Planta** | Una hiedra que se agarra a uno y lo chupa. Pasa a quien lo roce, y si muere salta a los dos más cercanos. | 30 por segundo, cinco segundos en cada uno. | Lo chupa los cinco segundos. |
| **Escarcha** | El frío va a más con cada salto, y el último se congela. | 60 a cada uno. El último, helado segundo y medio. | Queda muy lento, no helado. |
| **Arena** | Un espejismo: cada uno confunde al siguiente contigo, y su próximo golpe es para él. | 60, más lo que se peguen entre ellos. | Da su próximo golpe al aire. |
| **Vapor** | Los hincha a presión cuatro segundos. Le das a uno, revienta, y hace reventar a los demás. | 40, y 70 al reventar. A cada uno le alcanzan dos como mucho. | Revienta cuando le vuelves a dar. |

## Lo que hay que vigilar

- **Tierra con uno solo** (dueño, 29 de diciembre: que se parta en dos piedras que se queden; no paran hechizos y sirven para lanzar a alguien contra ellas). **Aprobado el mismo día:** una casilla cada una, cortan el paso a pie (a ti también), caen detrás de él y casi juntas, duran seis segundos, dos como mucho en total, y se rompe solo la que recibe el golpe. **Detalles de Claude, aprobados también:** a casilla y media de su borde, con menos de media casilla de hueco; choque de roca (`choques.md`); al caer no hacen daño.
- **Viento, cogerlo a tiempo:** pulsar otra vez cuando llega a ti, con un margen generoso para el mando. Si no lo coges, se deshace y no pierdes nada. Es la misma tecla: no puede salir otra cadena mientras vuela.
- **Acero, tirar:** la cadena aguanta clavada tres segundos; si no tiras, se arranca sola y hace la mitad. El libro se cierra de golpe al tirar. No los mueve ni los sujeta: el acero es daño.
- **Arena y el hierro de marcar** (artefacto) se parecen. El hierro dura ocho segundos con dos criaturas; esto es **un solo golpe** de cada una. A los jefes los hace fallar, no pegar a otro.
- **Agua, hacia dónde va:** sola, siempre hacia el siguiente enemigo (dueño). Tú solo eliges al primero; pulsar otra vez lanza otra ola. Con uno solo, lo aleja de ti unos dos pasos: choque medio (5 %). El golpe entre ellos ya son los 30: no se suma el de `choques.md`. A élites los arrastra la mitad; a jefes, según `choques.md`. Si alguien no se puede mover, la ola sigue sin llevárselo.
- **Planta:** a un mismo enemigo solo se le agarra una hiedra a la vez. No es como las raíces de «Malas hierbas»: aquellas salen de ti, las sujetas tú y revientan al soltar; esta va por su cuenta.
- **Relámpago** ya tiene una canalización que reparte entre varios sujetos: aquella los retiene; esta corre.
- **Vapor:** lo revienta cualquier golpe tuyo, también de otro hechizo.
- **Mejoras que chocan:** «Horquilla» (se divide) con la tierra, «Retorno» con el viento, «Golpe doble» con el acero. Para el repaso de las maestrías.

## Con la runa de Búsqueda

**Aprobado por el dueño el 31 de diciembre y montado (v0.193)**, con dibujos en `entrega/cadenas-busqueda/`. Va primero a los que no ha tocado, doblando la esquina si hace falta (alcance ×1,5 en todo el camino). Cuando no queda nadie nuevo vuelve a uno ya tocado, o al único que haya, hasta gastar sus saltos. El segundo toque al mismo hace el 60 %; del tercero en adelante, el 40 %. Contra uno solo, sobre un golpe normal de 100:

| Elemento | Cómo vuelve | Golpes | Lo segundo |
|---|---|---|---|
| Fuego | La chispa da vueltas por el suelo y la mecha lo rodea | 45, 27, 18 | explota: 130 |
| Agua | Lo lleva, lo pasa, da la vuelta y le da por detrás | 55, 33, 22 | 30 si acaban amontonados |
| Tierra | Las dos mitades botan y vuelven, una por cada lado, y se quedan seis segundos | 110 | 33 cada mitad |
| Viento | Pasa dos veces en cada viaje | 45 y 27 | tres viajes si lo coges |
| Rayo | Rebota en el suelo a su alrededor | 8 de 20 | nada |
| Acero | Lo muerde tres veces | 40, 24, 16 | al tirar, 180; la mitad si se suelta solo |
| Planta | Hasta tres tallos | 30, 48 y 60 por segundo | nada |
| Hielo | Al último toque, el bloque | 60, 36, 24 | congela 1,5 s; a los jefes solo los frena |
| Arena | Cada pasada deja un mago falso | 60, 36, 24 | falla tres golpes; los fuertes dos, los jefes uno |
| Vapor | Se hincha más cada vez | 40, 24, 16 | revienta: 70, 91 o 112 según los toques |
| Luz | Clava sus propias puntas en el suelo | 60 | 45 al cerrar la figura; los hilos, 40 |
| Oscuridad | Su propia sombra se alza y le da un zarpazo cada vez | 45 | zarpazos de 27 y 18, y la sombra lucha cinco segundos |

## Los dibujos

Los doce, con luz y oscuridad, aprobados por el dueño el 29 de diciembre, con sus iconos. Están en `C:\Users\Nogal\Documents\ClaudeCode\Artifacts\DND\encargos\arcanum-hechizos\entrega\cadenas\`, empezando por `LEEME.md`; los GIF son la referencia del movimiento. Si un tiempo no cuadra, manda este documento: en los GIF, la segunda piedra se deshace antes de los seis segundos y el hilo de luz contra uno solo dura menos de tres. Lo que añaden, del dueño:

- **Agua:** en suelo abierto se apaga de atrás hacia delante, sin estrecharse, en medio segundo. Contra una pared se aplasta, corre pegada a ella hacia los dos lados y se escurre.
- **Viento:** tiene que parecer aire, no metal: medio transparente, sin borde negro, tajos ni chispas.
- **Luz:** lo que vuela es una estrella que gira despacio, y tú tienes el mismo círculo que los enemigos, clavado donde lanzaste.
- **Tierra:** las dos piedras son mitades distintas, con la cara del corte plana y más clara.

## Nombres

Elegidos por el dueño el 28 de diciembre.

| Elemento | Español | Inglés |
|---|---|---|
| Fuego | Mecha viva | Live Fuse |
| Agua | Resaca | Undertow |
| Tierra | Roca madre | Mother Rock |
| Viento | Media luna | Half Moon |
| Relámpago | Cadena de relámpagos | Chain Lightning |
| Acero | Eslabones forjados | Forged Links |
| Planta | Hiedra viajera | Travelling Ivy |
| Escarcha | Beso invernal | Wintry Kiss |
| Arena | Espejismo | Mirage |
| Vapor | Punto de ebullición | Boiling Point |

- **Resaca** vale por los dos sentidos (dueño): el mar que arrastra, y cómo acaban ellos, amontonados y dando tumbos.
- La mejora de agua que se llamaba Resaca (los empapados van un 25 % más lentos) se llama **Lastre** (Waterlogged) desde la v0.183.
- **Roca madre** también va con doble sentido: es la roca que hay bajo el suelo, y aquí la piedra grande de la que salen las pequeñas. Va por el aire y se parte al dar; no rueda.
- **Media luna:** el bumerán es una hoja curva de viento que gira.
