# Las novas, elemento por elemento (propuesta de Claude, 28 de diciembre)

**Aprobadas por el dueño (28 de diciembre) y montadas en la v0.175;** las cifras, por probar jugando. Regla del dueño: no pueden hacer lo mismo que las trampas (`trampas.md`).

![Boceto](novas.png)

**En qué se distinguen:** la trampa pasa en un sitio, lejos de ti, y espera. La nova sale de ti, al momento, y **tú estás en medio.** Cada una responde a «me han rodeado, ¿y ahora qué?».

| Elemento | Qué hace | Daño (hoy, 100) |
|---|---|---|
| **Fuego** | Una llamarada que prende a todos. **A los que ya ardían, todo lo que les quedaba por quemar les da de golpe** | 80, más lo que ardiera |
| **Agua** | Un remolino contigo en el centro. Giran a tu alrededor segundo y medio, sin llegar a ti, y **los suelta a todos juntos donde apuntas** | 30 girando y 40 al chocar entre ellos: 70. Contra una pared, además un choque medio |
| **Tierra** | Un pisotón. **Corta lo que estuvieran haciendo,** y pega más cuanto más cerca estén | De 60 en el borde a 130 pegados a ti |
| **Viento** | **Barre:** se lleva los hechizos que vuelan hacia ti, sus nubes y el fuego del suelo, y los aparta unos dos pasos | 70, y un choque fuerte si dan contra algo |
| **Relámpago** | Una descarga que pasa por todos los que alcance. **Cuantos más haya, más fuerte da a cada uno** | 70 con uno, 10 más por cada otro, hasta 120 |
| **Acero** | Un círculo de alquimia y doce cuchillas alrededor. **Las que no dan a nadie se vuelven a por el más cercano** | 60 a cada uno; 150 si está solo |
| **Planta** | Lianas que **los atan unos a otros** cuatro segundos: si empujas a uno, tira de los demás. Si está solo, queda atado al suelo | 75 |
| **Escarcha** | Los encierra en hielo un segundo, y **el hielo revienta y da a los de al lado.** Si lo golpeas, revienta antes | 40, y 45 al reventar |
| **Arena** | Un muro de arena que gira tres segundos en el borde. **No pueden cruzarlo, y tú sí:** sales y los dejas dentro. Los hechizos pasan en los dos sentidos | 40, y 15 cada vez que tocan el muro |
| **Vapor** | Un anillo lento, a paso de andar, que **sigue abriéndose hasta el doble de lejos.** Quien venga hacia ti tiene que cruzarlo | 50 al cruzarlo; hasta 100 si se quedan dentro |

## Comparadas con las trampas

| Elemento | Trampa | Nova |
|---|---|---|
| Fuego | Llamarada y brasas | Cobra de golpe lo que ya ardía |
| Agua | Los hunde al centro, y columna | Los hace girar y los lleva donde quieras |
| Tierra | Los lanza por los aires | Les corta el ataque |
| Viento | Tornado que los reparte | Limpia el aire y el suelo |
| Relámpago | Los retiene a sacudidas | Pega más si son muchos |
| Acero | Fuerte en el centro | Fuerte si está solo |
| Planta | Raíces: no andan | Lianas: andan, pero juntos |
| Escarcha | Resbalan | Se quedan dentro del hielo, y revienta |
| Arena | Los traga al centro | Los deja encerrados |
| Vapor | Nube quieta | Anillo que avanza |

**El combo del dueño sale entero con tres hechizos:** nova de agua para juntarlos, nova de arena para encerrarlos y salir, y bola ígnea dentro.

**De lo que ya quería el dueño:** el remolino de agua y la prisión de arena se mantienen, cambiados para no repetir la trampa.

## Con Búsqueda, cada una a su manera

**Aprobado por el dueño el 1 de enero de 2027 y montado (v0.198)**, con dibujos en `encargos/arcanum-hechizos/entrega/novas-busqueda/`, en la carpeta del Cartógrafo. Lo que va a por los de fuera es un trozo de la propia nova, que sale en el sentido en que gira. Alcanza hasta la mitad más que ella, y cada uno recibe lo mismo que si estuviera dentro, nunca dos veces. Cifras en `NovaData.SEEK`.

| Elemento | Qué va a por él | Daño (de 100) | Segundo daño |
|---|---|---|---|
| Fuego | Un trozo del anillo se suelta, se curva y lo prende | 80 | Lo que le quedara por arder |
| Agua | Un brazo lo engancha y lo mete en el remolino | 30 | 40 al chocar |
| Tierra | Una grieta y una losa bajo los pies; le corta el ataque | 60 | No |
| Viento | Una racha lo recoge y se lo lleva | 70 | El choque, si da contra algo |
| Rayo | Salta desde el enemigo alcanzado más cercano, y él cuenta en el total | 70, y 10 más por cada otro, hasta 120 | No |
| Acero | La cuchilla libre más cercana gira en el aire y va | 60 | 90 si está solo: las doce |
| Planta | Una liana lo ata con los demás 4 s; si está solo, al suelo | 75 | No |
| Hielo | Corre por el suelo y lo encierra 1 s | 40 | 45 a cada vecino al reventar |
| Arena | El muro se abomba, pasa por encima y lo deja dentro | 40 | 15 cada vez que lo toca |
| Vapor | Una voluta se adelanta y lo envuelve | 50 | Hasta 100 en total si se queda |
| Luz | El haz se alarga. Si están todos a un lado, va y vuelve | 45 y 45 | 20 y 20 a la vuelta |
| Oscuridad | Un dedo de noche llega a sus pies y su sombra lo araña; oscurece dos veces | 75 | No |

- **Tierra y planta** van bajo los muros. **Rayo y luz** tienen que verlo. El resto dobla una esquina como mucho.
- **A los maestros,** todo el daño, pero ni se mueven ni se quedan encerrados.

## Lo que hay que vigilar

- **Chocar contra algo** tiene su propia regla, igual para todas las formas: `choques.md`.
- **Élites y jefes** resisten el control como siempre (`CONTROL`): el agua apenas los mueve, un jefe rompe el muro de arena, y la escarcha los frena en vez de encerrarlos.
- **El viento y los hechizos enemigos** es lo mismo que `cruce-hechizos.md`, por hablar. Solo los desvía: devolvérselos es cosa del escudo.
- **Descartado el fuego que se contagia:** ya es una mejora de maestría (Wildfire).
- **Mejoras de la nova que ya existen:** Recoil (apartar) e Implode (atraer) chocan con el agua y la arena. Para el repaso de las maestrías.
- **Madda** no cambia: lo que cuenta en los hornos es el aire que empuja la nova.
- **Lo que se ve,** con efectos y no con dibujos, como las trampas. Las cuchillas pueden ser piezas.
- **Las novas de los enemigos** son suyas, una por enemigo (`formas.md`).

## Nombres

En `nombres-hechizos.md`. El del acero cambió para no usar un número en dos (dueño): «Cuatro vientos» se queda.
