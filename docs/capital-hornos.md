# Los hornos de Madda (quinto encargo de los talleres): la nova

**Hecho en la v0.108.** Es el último de los cinco encargos de `capital-talleres.md`. El código está en `godot/world/kilns.gd`, los números y los textos en `godot/data/kiln_data.gd`, y los dibujos salen de `tools/carto/kilns.py` (provisionales).

![Los tres hornos, primero cada uno a su aire y luego juntos](capital/kilns.webp)

![El soplo que va por el suelo, el fuego grande, y el tejado de la cantina antes y después](capital/kilns.jpg)

**Lo que cambió al construirlo:**

- **Las tres bocas miran al mismo punto, y ese punto es la respuesta** de la segunda ronda. Así las lenguas de la tercera se cruzan de verdad donde estás, y quien se fije en hacia dónde miran los hornos tiene una pista sin que nadie se la dé. El hueco que vale mide algo más de un cuadro.
- **Madda da una pista** cada cinco fallos con los tres hornos: el doble de cerca de la boca del viejo que de las otras dos.
- **El aro de una nova crecida se recorta** en el patio mientras hay trabajo, para que no tape el soplo, que es lo que hay que mirar. Fuera del patio no cambia nada.
- **La hojarasca de la planta arde justo antes de cada boca**, y con agua o escarcha Madda va de horno en horno a encenderlos otra vez.
- **Si sales del patio** a media ronda, la ronda empieza de nuevo al volver.
- **Se puede repetir** cuando quieras, pidiéndoselo a Madda, como en los otros encargos.

Lo que sigue es la propuesta, tal como se aprobó.

![El patio y las tres rondas, a escala sobre el mapa del juego](capital/kilns-plan.jpg)

## La escena

Madda ya lo dice hoy en el juego: «Tres hornos, un solo aliento. Si no arden los tres igual, se me raja la mitad de las tejas». Un horno de leña respira: toma aire por la boca y la llama se mete hacia dentro, lo echa y la llama asoma. Los tres suyos respiran cada uno a su aire. Ella sopla en una boca, corre a la siguiente, y cuando llega a la tercera la primera ya va por su cuenta.

Una nova sopla en todas las bocas de una vez. Eso no lo hace ninguna otra forma: un orbe o una lanza llegan a un solo horno.

## La regla

**Un horno empieza a respirar de nuevo cuando le llega tu soplo.** Si a los tres les llega a la vez, los tres respiran juntos. Lo que decides es dónde ponerte.

La llama de la nova acaba a dos pasos de ti, como siempre. El aire que empuja sigue por el suelo en círculo, más despacio (unos 6 cuadros por segundo) y levantando ceniza, así que se ve a qué horno llega antes. Donde has lanzado queda un redondel sin ceniza: el patio guarda los sitios que ya has probado.

## Tres rondas

1. **Dos hornos.** Vale cualquier sitio que esté igual de lejos de los dos.
2. **Los tres.** El más viejo tiene la garganta larga, un túnel de ladrillo por el que el soplo tarda en pasar, y se le ve pasar por las rejillas. Hay que ponerse más cerca de su boca. Ya solo vale un sitio, y no es el centro.
3. **El fuego grande.** Desde ese sitio, tres soplos más, uno cada vez que toman aire. El fuego sube de naranja a amarillo y a blanco. Al echar el aire, cada boca saca una lengua de fuego hacia el centro, más larga cada vez. Te apartas a un hueco, vuelves y soplas.

Entre bocanada y bocanada pasan unos 4 segundos, más que la recarga de la nova (3,5). El margen para llegar «a la vez» es de unas 15 centésimas, casi un cuadro de diferencia entre un horno y otro: no hay que clavarlo.

**Si fallas,** no se rompe nada. Un horno que recibe el soplo tarde respira tarde, y Madda dice cuál. En la tercera, la llama te chamusca y te echa atrás, sin quitarte vida, y el fuego baja un color.

**Se entiende sin sonido:** las bocas brillan y las tres chimeneas echan su humo a la vez cuando están acompasadas.

## Qué elementos sirven

| Nova | Qué le hace a un horno encendido |
|---|---|
| Fuego | Lo aviva con su calor |
| Relámpago | Lo aviva: el trueno es aire caliente que se abre de golpe |
| Vapor | Lo aviva: sube por la chimenea y tira del aire detrás de él |
| Viento | Lo aviva como un fuelle. En el vidrio enfriaba; en las brasas, no |
| Agua y escarcha | Lo apagan: humo negro, y Madda lo vuelve a encender riñéndote |
| Tierra y arena | Ahogan la boca un momento |
| Planta | Arde antes de llegar |
| Acero | Nada: repica en la puerta |

Es la misma lista que en el vidrio, más el viento. Quien no tenga ninguno de los cuatro, o no sepa la nova, oye de Madda qué le falta.

## Las mejoras de tu nova no estropean el encargo

| Lo que llevas | Qué pasa |
|---|---|
| Más radio, supernova | La llama es mayor; el soplo va igual de rápido |
| Segunda nova, resonancia, pulso | Solo cuenta la primera que lanzas |
| Runa de distancia | Vale: soplas desde donde apuntas, y en la tercera ronda no pisas las llamas. Es su premio |

## Lo que queda después

- **Los tres hornos respiran juntos para siempre**, y se oye en todo el patio. En la misión del barrio que se calla será de lo último en callar.
- **El tejado de la cantina.** Hasta el encargo habrá una lona sobre las goteras, y Hollis se quejará de ellas (hoy no están en el juego). Tus tejas la sustituyen, con el brillo del elemento con que las cociste.
- **La cazoleta de barro de tu farol**, donde vivirá la luz. Con el cristal de Ilvo, el carrete de Yorre y el sello de Stane, el farol queda completo.
- **Un nivel de nova**, una sola vez.

## Dónde

En su patio, sin mapa aparte. Cabe a escala sin mover ninguna casa: los hornos se separan hacia los bordes y el centro queda libre.

**Los hornos de hoy hay que cambiarlos.** Son los de fundir hierro del Cartógrafo, de metal y con la colada saliendo. Los de teja son cúpulas de ladrillo, con un agujero arriba y la boca a un lado. Se dibujan con `tools/carto/kilns.py`, como los carros de la casa del alambre: la boca y el túnel van en ángulo y los estados del fuego por capas.

## Lo que he descartado

- **Repartir el calor según lo cerca que estés de cada horno.** Es mantener algo en su punto otra vez, como el vidrio.
- **Puertas que se abren por turno,** para que el círculo llegue a cada una abierta. Obliga a acertar sitio y momento desde el primer tiro, y al fallar no se sabe cuál de los dos ha sido.
- **Tejas crudas que tu nova rompe.** Encaja con la nova, pero es una segunda regla que no hace falta.

## Riesgos

- **La tercera ronda tiene ritmo,** como el ariete. La diferencia es que aquí te mueves. Si al probarlo cansa, se queda en un solo soplo final.
- **Que se note la respiración.** Si no se ve de lejos, el encargo no se entiende. Es lo primero que hay que construir y enseñar.
