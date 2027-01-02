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
