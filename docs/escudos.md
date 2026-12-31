# Los escudos, elemento por elemento (propuesta de Claude, 28 de diciembre)

**Aprobados por el dueño y montados los doce en la v0.182** (`world/shields.gd`, `shield_fx.gd`, cifras en `data/shield_data.gd`). Las cifras son para empezar.

**Lo que se decidió al montarlos (Claude):** la losa de tierra solo te cubre hasta que cae, unas cuatro décimas desde el primer golpe. El rayo perfecto salta a otros dos que estén a tres casillas y media, 55 a cada uno. El agua perfecta empuja más. El hielo mide casi una casilla de radio, y algo más de casi una y media si es perfecto. A los jefes no les da la vuelta el viento, y pierden de vista la mitad de tiempo. La sombra llega a nueve casillas. El crítico del acero lo gasta el siguiente hechizo que no sea otro escudo. Lo que tiran a tu silueta de vapor se pierde en ella. Los nombres, en `nombres-hechizos.md`.

![Boceto](escudos.png)

## Cómo es hoy

Lo levantas delante de ti seis décimas y baja solo; tarda dos segundos en volver y cuesta 10 de maná. Para los proyectiles y los golpes que vengan de frente, y mientras está arriba no puedes lanzar nada. **Si bloqueas en las dos primeras décimas, es perfecto,** y enseña más. Los diez hacen lo mismo: dejan el estado de su elemento a quien lo toca. **Todo eso se queda;** cambia lo que pasa después del golpe.

## La idea

En las demás formas decides cómo atacas. Aquí, **qué le pasa a quien te ataca.** Si nadie te golpea no pasa nada, así que levantarlo por levantarlo no sirve. Y el perfecto se tiene que notar mucho.

Daños sobre un golpe normal de 100.

| Elemento | Cómo se ve | Si te pegan de cerca | Si es un proyectil | Si es perfecto |
|---|---|---|---|---|
| **Fuego** | Una cortina de llamas en arco, desde el suelo hasta por encima de tu cabeza. | Estalla en su cara: 60. | Se quema en las llamas, y el estallido sale igual. | El doble de grande, 120, y los tira hacia atrás. |
| **Agua** | Una ola levantada y quieta. Lo que se traga se ve nadando dentro. | Lo para y lo empuja un paso. | Se lo traga, y al bajar lo suelta donde apuntes. | Vuelven con la mitad más de daño. |
| **Tierra** | Una losa tosca que sale del suelo, tan alta como tú. Se agrieta donde le dan. | Se le desploma encima: 80, y aturdido medio segundo. | Se queda clavado en la losa, que cae igual. | El doble de larga, y tarda un segundo en levantarse. |
| **Viento** | Nada sólido: rachas que giran, con polvo y hojas. | Pasa de largo y te da la espalda medio segundo. | Se tuerce y cae detrás de ti, sin fuerza. Solo da a quien esté pegado. | Da tres cuartos de vuelta a tu alrededor y sale lanzado tres pasos **hacia donde apuntes** (dueño, 29 de diciembre). Un proyectil sale detrás de ti, con fuerza y lejos. Tu esquiva queda lista. |
| **Relámpago** | Una malla de chispas muy junta, que zumba. | Descarga de 70 a quien te pega. | Se deshace, y la descarga va a quien lo tiró, esté donde esté. | 110, le corta lo que hacía y salta a otros dos. |
| **Acero** | Un círculo de alquimia en el suelo y planchas que se cierran como un abanico. | Su arma rebota: medio segundo sin moverse ni atacar. | Rebota con un ¡clang! hacia un lado. Puede dar a otro. | Durante 2 s, tu próximo golpe es crítico, a quien sea. |
| **Planta** | Un seto de zarzas trenzadas, con capullos. | Lo agarra medio segundo, y te cura un 2 %. | Se queda entre las ramas, y te cura igual. | Segundo y medio agarrado, y te cura un 4 %. |
| **Escarcha** | Una placa de hielo transparente: ves a través. | Se le hiela el brazo: la mitad de lento, 2 s. | Se hiela y cae roto. Donde cae queda hielo que resbala, 3 s. | De cerca, congelado 1,5 s. Proyectil: el hielo ocupa el triple. |
| **Arena** | Arena espesa en el aire, que se hunde donde le dan y vuelve a llenarse. | Lo para, y la arena se queda contigo 4 s. | Se lo traga, y lo mismo. | Se queda para dos golpes, no uno. |
| **Vapor** | Una nube blanca muy apretada, que silba. | Estalla en una nube: te pierden de vista 1 s. | Se pierde en la nube, y lo mismo. | Deja tu silueta: atacan a la sombra 3 s. |

**Todos son un arco delante de ti,** a un paso, de la anchura de hoy. No son una pared: duran seis décimas y se mueven contigo. Un choque medio o fuerte por lanzarlos sigue `choques.md` (fuego perfecto, medio; viento perfecto, fuerte).

**El viento perfecto** (dueño, 29 de diciembre, tras ver las dos versiones): antes salía hacia donde iba, detrás de ti. Así lo tiras tú contra otro o contra la pared que elijas. La vuelta dura 0,34 s y el vuelo 0,46. El golpe normal no cambia.

**El proyectil** (dueño, 29 de diciembre): con el normal cae detrás de ti sin fuerza, y solo da a quien esté pegado. Con el perfecto sale **detrás de ti con fuerza y lejos,** y da a quien pille. No es como el agua: se apunta al revés, porque sale siempre justo por el lado contrario **al que entró,** mires donde mires. Se desvía lo justo para rodearte, un cuarto de círculo, sin dar la vuelta entera, y sale solo un poco más rápido (en la guía, de 8 a 10 casillas por segundo). El anillo cerrado es solo del golpe de cerca; aquí, el arco con borde dorado y una estela larga. De Claude, para empezar: el normal cae a dos casillas; el perfecto llega a nueve, con el daño que traía (el agua es la que lo sube).

**De Claude, por aprobar:**
- **A un jefe** solo le da la vuelta en su momento vulnerable, y si es de tu tamaño (`choques.md`). Fuera de él, se lleva el golpe, retrocede un paso arrastrando los pies y te queda la esquiva. Al enorme no lo mueve nunca.
- **Si hay una pared pegada a ti,** gira por el otro lado; si tampoco cabe, sale derecho a donde apuntes.

**La arena, paso a paso:**
1. Levantas el escudo como cualquier otro.
2. **Si no para nada, no te queda nada.** Hay que bloquear un golpe.
3. Si bloquea, la arena se queda girando a tu alrededor cuatro segundos y para sola **uno** más, venga de donde venga. Si fue perfecto, **dos**.
4. Los que para ella sola no la recargan.

**El acero, qué es «rebotar»:** el arma o el brazo le sale despedido hacia arriba y se queda abierto, con los brazos en alto, medio segundo. Es el hueco para pegarle.

La arena vuelve a ser un guiño a Gaara, al que la arena defiende sin que él haga nada.

## Que se sienta (dueño, 28 de diciembre)

**El escudo tiene que reaccionar al golpe donde le dan,** no ser algo aparte que lo borra. Es algo que se hará dos mil veces: que apetezca siempre y no canse nunca. **El bloqueo normal, un mínimo; el perfecto, un premio.** Hoy bloquear es un aro pequeño y un texto, y el perfecto, el mismo aro con el texto dorado.

| | Normal | Perfecto |
|---|---|---|
| **El escudo** | Se hunde o vibra en el punto del golpe | Se enciende entero desde ese punto, con el borde del crítico |
| **Pausa** | Ninguna | Todo se queda quieto unas ocho centésimas, y sigue |
| **Fotograma de impacto** | No | Uno: el escudo y quien golpea, en blanco y el color del elemento |
| **Tu mago** | El brazo cede un poco | Se planta; levanta polvo con los pies |
| **La vista** | Quieta | Un empujón corto hacia donde venía el golpe |
| **Sonido** | El del material, seco | El mismo más hondo, con una nota limpia encima |
| **Mando** | Un toque leve | Un golpe corto y fuerte |

**Cada uno a su manera** (de lo que está hecho):

| Elemento | Cómo recibe el golpe | El perfecto |
|---|---|---|
| Fuego | Las llamas se aplastan y rebotan | Se vuelven blancas antes de estallar |
| Agua | Ondas desde el punto | La ola entera se tensa como un tambor |
| Tierra | Una grieta y polvo | Se parte de arriba abajo con un crujido, y cae |
| Viento | Las rachas se doblan alrededor | Un giro completo que se lo lleva |
| Relámpago | La malla chisporrotea ahí | Toda se enciende, y el rayo sale de ese punto |
| Acero | Chispas y un ¡clang! | Suena como una campana, y brilla el círculo del suelo |
| Planta | Las ramas ceden y saltan hojas | Se abren todas las flores a la vez |
| Escarcha | Se astilla en estrella | La estrella corre por toda la placa y pasa al enemigo |
| Arena | Se hunde y se vuelve a llenar | Se cierra como un puño alrededor del golpe |
| Vapor | Un hueco que se tapa solo | Un silbido y un anillo blanco |

**Para que no canse:**
- Todo dura menos de un tercio de segundo, y nunca te quita el control más que esas ocho centésimas.
- Si paras varios proyectiles seguidos, la pausa solo sale con el primero; los demás, el mínimo.
- El sonido cambia un poco de tono cada vez, para que no se oiga dos veces igual.
- Los perfectos seguidos suben una nota, hasta cuatro. Al fallar uno, vuelve abajo.
- La vista y la vibración se pueden quitar en las opciones, y el fotograma de impacto no es un destello de pantalla entera.
- La ayuda ya existe en parte: la pausa (`Run.hitstop`) y el temblor con su opción. **Falta** la vibración del mando, que no hay ninguna en el juego.

**Vale para más cosas:** la esquiva perfecta, los choques contra paredes y el giro a tiempo de la Caldera desbocada merecen lo mismo. **Decidido por el dueño:** se prueba primero en el escudo, con la vibración del mando, y si queda bien se va llevando a donde toque.

## Los dibujos (Cartógrafo, 29 de diciembre)

Los doce, con sus iconos, aprobados por el dueño: `C:\Users\Nogal\Documents\ClaudeCode\Artifacts\DND\encargos\arcanum-hechizos\entrega\escudos\`, empezando por `LEEME.md`. Lo que cambia sobre la tabla:
- **Tierra perfecta:** la losa se vuelve piedra oscura, con las grietas de oro encendidas.
- **Relámpago:** la malla acaba en punta en los dos extremos.
- **Oscuridad:** la sombra tiene tu forma, con tu gorro y tu capa, y vale también para la órbita.

## Con Búsqueda, cada uno a su manera

**Aprobado por el dueño el 31 de diciembre y montado (v0.195)**, con dibujos en `encargos/arcanum-hechizos/entrega/escudos-busqueda/`, en la carpeta del Cartógrafo. El escudo gira hasta el golpe, y se le ve ir (0,29 s; 0,16 si es perfecto). Lo que hace de cerca no cambia; lo nuevo es lo que le llega a quien te dispara de lejos. Cifras en `ShieldData.SEEK`.

| Elemento | A tiempo (de 100) | Perfecto |
|---|---|---|
| Fuego | El estallido vuelve por donde vino el disparo: 60 | 120, y lo lanza |
| Agua | Su propio disparo, el mismo daño | La mitad más |
| Tierra | Una grieta hasta él y otra losa que le cae encima: 40 y 0,25 s aturdido | 60 y 0,5 s |
| Viento | Su disparo te rodea y vuelve: la mitad | Entero |
| Rayo | 70, a cualquier distancia | 110, y 55 a otros dos |
| Acero | Su disparo rebota recto hacia él, el mismo daño | Igual, y tu siguiente golpe es crítico |
| Planta | Dos tallos lo sujetan 0,5 s; te cura un 2 % | 1,5 s; un 4 % |
| Hielo | Hielo bajo sus pies 3 s, 0,9 casillas | 1,6 casillas |
| Arena | A él nada: una mano caza el siguiente disparo antes de que llegue | Los dos siguientes |
| Vapor | Te pierde 1 s | Ataca tu silueta 3 s |
| Luz | Rayos de 25, cuatro como mucho | Repartidos entre tres, y ciega |
| Oscuridad | Tu sombra va y le da un zarpazo: 40 | 90 |

- **Hasta 9 casillas**, salvo el rayo. Tierra y planta pasan bajo los muros; el resto rodea dos esquinas como mucho.
- **Tres respuestas por escudo**; el agua las devuelve todas. Aturde o sujeta una vez a cada enemigo por escudo.
- **A los maestros,** todo el daño; el vapor los engaña la mitad.

## Lo que hay que vigilar

- **La cura de la planta** es una vez por escudo, no por proyectil. Es la única magia que cura al defenderse: si acaba siendo la mejor siempre, se baja.
- **La arena** no se recarga con el golpe que para ella sola: hay que volver a bloquear.
- **El acero** da un solo crítico, no todos los de esos dos segundos.
- **Élites y jefes** resisten el control como siempre. A un jefe el viento no lo hace pasar de largo, salvo si es de los que se mueven (`choques.md`); la silueta lo engaña la mitad de tiempo.
- **El libro se cierra de golpe** en el agua, al devolverlos (`canalizaciones.md`).
- **El encargo de los arietes** no cambia: allí solo aguantan los cinco que tienen cuerpo.
- **Mejoras que chocan:** «Reflejo» (los proyectiles vuelven) es ya lo del agua; «Estallido» se parece al fuego. Para el repaso de las maestrías.
- **Falta:** qué hacen los escudos de los enemigos.
