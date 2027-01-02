# Cuánto maná hay (medido en la v0.224, para el balanceo)

**Desde la v0.224.1 la armadura gasta un 6 % de tu maná máximo por segundo,** con un tercio menos como mucho: dura 17 segundos sin golpes, y 25 con todo a favor, a cualquier nivel. En la tabla está lo que gastaba antes. La de fuego devuelve un 2 % por cada enemigo que arde, hasta cuatro.

Se vuelve a medir con `node tools/godot/test.mjs mana`. Sin pociones, pozos ni nada que dependa de dar un golpe.

**De dónde sale:**

- **Maná máximo:** 60, más 4 por nivel, más 30 (Concentración) y 20 (Determinación) del árbol. No hay nivel máximo, así que tampoco un tope fijo.
- **Regeneración por segundo:** 3 más el 4 % del maná máximo, todo por 1 + 40 % (Flujo, del árbol) + 8 % por cada cuatro niveles de perspicacia. Con todas las maestrías al máximo son 172 niveles: +344 %.
- **Coste:** Eficiencia (−15 %) y las elecciones de maná del elemento y de la forma se suman. Nunca baja de una quinta parte.

| Momento | Nivel | Maestría de todo | Maná máximo | Vuelve por segundo | Haz, por segundo | Canalización | Armadura | Una armadura dura, sin golpes |
|---|---|---|---|---|---|---|---|---|
| Partida nueva | 1 | 0 | 60 | 5,4 | 20 | 15 | 8 | 8 s |
| Unas horas | 8 | 8 | 138 | 18,7 | 14,6 | 10,9 | 5,8 | 24 s |
| Todas las misiones montadas | 17 | 15 | 174 | 28,3 | 12,2 | 9,2 | 4,9 | 36 s |
| Contando criaturas | 22 | 20 | 194 | 35,7 | 9,8 | 7,3 | 3,9 | 49 s |
| **Todo lo diseñado, al máximo** | 32 | el tope | **234** | **59,8** | 7,4 | 5,5 | 3,0 | 79 s (105 con Poco peso) |

El nivel y la maestría de cada fila son supuestos, con las seis mejoras del árbol que tocan el maná ya puestas desde la segunda y el hechizo abaratado todo lo posible. Solo son exactas la primera y lo que se puede alcanzar en la última.

**No cuentan, por depender de la situación:** la armadura de fuego (hasta 12 por segundo con cuatro ardiendo cerca), el aura de arena (hasta 30 con cinco dentro), Refugio, Pozo de maná, Reflejos.

## Lo que se ve (Claude)

1. **El maná deja de contar muy pronto.** Cuando vuelve más deprisa de lo que gasta el hechizo más caro que se mantiene, ya no es un límite, y eso pasa hacia el nivel 8 si subes todas las maestrías a la vez. Casi todo viene de la perspicacia.
2. **La armadura es lo único que corta la regeneración,** y por eso es donde más se nota que 8 se queda corto.

## Lo que ha decidido el dueño (2 de enero de 2027)

- **Estos números no son definitivos.** Muchos vienen de cuando el juego iba a ser un incremental, y las maestrías se van a repasar enteras.
- **Cuándo:** con todas las formas ya metidas en el juego, para ver lo fuerte que es cada cosa. Hasta entonces no se toca nada más que lo que gasta la armadura, ya cambiado.
- **La regla para ese repaso:** que lanzar cueste menos o se aguante más es un premio de los últimos niveles (hacia el 28 de 32), no del 8. Si llega pronto, todo lo demás es trivial y habría que hacer enemigos exageradamente fuertes para compensarlo.

## Para ese repaso (aprobado por el dueño)

- **Perspicacia:** +2 % de regeneración en vez de +8 %. Con todo al máximo volverían unos 28 por segundo en vez de 60.
- **Mirar lo que cuesta cada forma** (dueño, 2 de enero de 2027): no todo tiene que ser recuperar menos maná; también se puede subir un poco lo que cuestan. Está por ver, forma a forma.

| Forma | Maná | Recarga | Por segundo, lanzándola sin parar |
|---|---|---|---|
| Haz | 20 por segundo | | 20 |
| Aura | 17 por segundo | | 17 |
| Canalización | 15 por segundo | | 15 |
| Órbita | 12 por segundo | | 12 |
| Orbe | 9 | 0,8 s | 11,3 |
| Lanza | 16 | 1,6 s | 10 |
| Cadena | 12 | 1,2 s | 10 |
| Ola | 16 | 2,2 s | 7,3 |
| Trampa | 24 | 4 s | 6 |
| Nova | 20 | 3,5 s | 5,7 |
| Escudo | 10 | 2 s | 5 |
| Escudos giratorios | 24 | 8 s, desde que se gastan | 3 o menos |
| Barrera | 26 | 12 s | 2,2 |
| Armadura | 6 % del total por segundo | | 3,6 al empezar |

  Son los costes de partida, sin mejoras. **Ojo** (Claude): al empezar tienes 60 de maná y vuelven 5,4 por segundo, así que con el orbe sin parar te quedas seco en unos 10 segundos. Subirlos todos por igual aprieta sobre todo el principio, que ya va justo, y casi no se nota al final. Donde más margen hay es en las que salen baratas por segundo (barrera, escudos giratorios, nova, trampa) y en lo que las maestrías descuentan, que hoy llega al 63 %.
- **Cada forma, contra el maná del momento en que la consigues** (dueño, 2 de enero de 2027): nada de una subida general. En Hollowmere llevas el orbe, la lanza cuando la consigues y probablemente la nova; las demás llegan después, la mayoría antes de la mitad del juego. Una que llega tarde no se compara con los 60 de maná del principio. Para el repaso hace falta, al lado de la tabla, en qué nivel y en qué zona se suele abrir cada una.
- **Cuánto se tarda en conseguir cada elemento y cada forma** (dueño, 2 de enero de 2027): hoy se abren demasiado pronto (las formas básicas con maestría 3; las derivadas, con 5 en sus dos padres y 3 en la propia). Ni lentísimo ni todo de golpe: conseguir una tiene que ser un logro y llegar poco a poco, con tiempo de probarla antes de la siguiente. Una forma nueva son tantos hechizos como elementos tengas; con diez elementos y catorce formas, 140.
  - Ideas (Claude, sin aprobar): subir solo el nivel que piden no basta, porque las maestrías suben a la vez y se abrirían igualmente varias juntas. Que persigas una cada vez: la eliges en el libro, tu aprendizaje va hacia ella, y las demás esperan. Y que al menos algunas lleguen por algo que pasa (alguien que te la enseña, un sitio, una misión) y no solo por una barra que se llena.
