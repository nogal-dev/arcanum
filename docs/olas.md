# Las olas, elemento por elemento (28 de diciembre)

**Efectos aprobados por el dueño, montados en la v0.211** (`world/waves.gd`, `data/wave_data.gd`). Los nombres, también, abajo.

![Boceto](olas.png)

## Cómo es hoy

Un arco de unas dos casillas de ancho que avanza seis en línea recta y golpea a todos los que cruza. Cuesta 16 de maná y vuelve en algo más de dos segundos. Los diez elementos hacen lo mismo con otro color.

## La idea

En la ola, lo que cambia es **qué pasa con el terreno por donde avanza:** qué deja, a quién se lleva y si vas con ella. Daños sobre un golpe normal de 100.

| Elemento | Qué hace | Daño | Cómo se juega |
|---|---|---|---|
| **Fuego** | Una llamarada ancha que avanza, y sus dos bordes siguen ardiendo: un pasillo del que no pueden salir sin quemarse. | 90, y 40 por cruzar un borde. Tres segundos. | Se quedan en fila para ti: el sitio perfecto para una lanza. |
| **Agua** | Una ola grande que se los lleva por delante hasta el final. Si pulsas otra vez, vas montado en ella. | 70, y un choque medio donde rompe. | Para atacar, para escapar o para cruzar entre ellos. |
| **Tierra** | Un corrimiento de tierras. Empieza pequeño, y va juntando rocas y ensanchándose. | De 50, a tu lado, a 140, al final. Allí los derriba medio segundo. | Al revés que la nova: esta es para los que están lejos. |
| **Viento** | Un golpe de viento que diriges tú: gira hacia donde apuntas mientras avanza, y los empuja hacia allí. | 70, y un choque fuerte si dan contra algo. | La doblas por una esquina, o los barres hacia un barranco. |
| **Relámpago** | No corre por el suelo: caen cuatro filas de rayos, cada una más lejos y más ancha. | 65 por fila. Al que huye en línea recta le dan varias. | Muy rápida. Entre fila y fila hay un hueco. |
| **Acero** | Una hoja de guadaña enorme, y corta. Hace más daño cuanta menos vida les quede. | De 80, enteros, a 160, casi muertos. | Si mata a alguno, vuelve a estar lista al momento. Para rematar. |
| **Planta** | Una bola de zarzas que rueda sola, rebota en las paredes y enrolla a los que pilla, hasta tres. | 25 por segundo dentro, y 60 cuando revienta, a los cuatro segundos. | La lanzas y te olvidas: los tiene fuera de la pelea. |
| **Escarcha** | Una avalancha que deja nieve honda por donde pasa. Andan a un tercio, hundidos hasta la cintura. | 70. | Sobre esa nieve, tu escarcha los congela en la mitad de tiempo. A ti no te frena. |
| **Arena** | Una duna que avanza. Si pulsas otra vez, se para antes. Quieta, dura seis segundos, y subes andando. | 65. | Desde arriba pegas más y llegas más lejos. A ellos les cuesta subir. |
| **Vapor** | Un banco de niebla que avanza a tu paso. Mientras andas dentro no te ven, y atacan a ciegas. | 35 por segundo a quien coja dentro. Dura seis segundos. | Para acercarte sin que te den. Atacar desde dentro no te descubre. |

## Lo que hay que vigilar

- **Agua y arena no son lo mismo:** con el agua, pulsar otra vez es subirte, y dos toques seguidos la lanzan contigo encima. Con la arena, pulsar otra vez solo para la duna; subir es andar, como por una cuesta.
- **Agua, subirse:** solo si estás cerca de ella. No cruza barrancos ni sube escalones: rompe en el borde, contigo a salvo. Encima no se puede lanzar nada. No sustituye a la Caldera desbocada: esta va recta y es corta.
- **Agua y planta se los llevan.** El agua empuja a todos a la vez; la planta enrolla a tres. A élites, la mitad del tiempo o del camino. Los jefes no caben en la bola: les da y revienta. Con el agua, según `choques.md`.
- **Arena:** la duna es una altura de verdad, de un nivel. Solo una a la vez, y no sirve para llegar a sitios altos que el mapa no deja alcanzar. Es lo más difícil de montar de las diez. El muro (escudo + lanza) para golpes; esta no.
- **Escarcha:** el fuego derrite la nieve.
- **Acero:** a jefes, el daño crece igual, pero no se recarga con ellos.
- **Vapor:** a élites y jefes los despista la mitad de tiempo. La Cortina de vapor (escudo) también esconde, pero un segundo.
- **Fuego:** la lanza deja fuego en el centro; esta, en los lados.
- **Mejoras que chocan:** «Momentum» (arrastra) con el agua, «Tsunami» (crece) con la tierra, «Rebound» con el viento y la planta, «Crash» con la planta. Para el repaso de las maestrías.
- **Zarza rodante:** «estepicursor» le hizo gracia al dueño, pero casi nadie lo conoce. Aprobado: sale en la descripción del hechizo, «Una bola de zarzas que rueda sola: un estepicursor.»

## Nombres

Elegidos por el dueño el 28 de diciembre.

| Elemento | Español | Inglés |
|---|---|---|
| Fuego | Desfiladero ardiente | Burning Gorge |
| Agua | Corcel de espuma | Steed of Foam |
| Tierra | Estampida de rocas | Rock Stampede |
| Viento | Galerna | Squall |
| Relámpago | Frente de tormenta | Storm Front |
| Acero | Guadaña del verdugo | Executioner's Scythe |
| Planta | Zarza rodante | Rolling Bramble |
| Escarcha | Alud glacial | Glacial Avalanche |
| Arena | Duna ambulante | Walking Dune |
| Vapor | Banco de niebla | Fog Bank |
