# Rumores

**Hecho en la v0.109.** Los textos y los números están en `godot/data/rumour_data.gd`, las reglas en `godot/core/rumours.gd`, las parejas, la posada y los papeles en `godot/world/gossip.gd`, y el lector de papeles en `godot/ui/paper_view.gd`. Los dibujos de los papeles son provisionales. La idea es del dueño: enterarte por la calle, por un papel o por alguien de que hay algo que merece la pena ir a mirar. No es una misión: es saber por dónde empezar.

![Cómo se vería, montado dentro del juego](rumores/muestra.jpg)

## Qué arregla

Hoy las misiones solo se encuentran hablando con todo el mundo. En la capital hay más de treinta personas con nombre y seis tienen misión, sin ninguna señal. Una marca sobre la cabeza lo arreglaría, pero convierte la ciudad en una lista de recados. Un rumor hace lo mismo desde dentro del mundo, y sirve además para lo que nunca sería una misión: un escondite, un secreto, un camino.

## Cómo te enteras

| De dónde | Cómo es |
|---|---|
| **La calle** | Dos vecinos sin nombre parados, hablando entre ellos. Dos o tres frases. Te enteras al oír la que importa: si te vas antes, no, y ya lo volverán a contar |
| **La gente con nombre** | Algo que te dice en una conversación normal, como ya pasa con lo que va a las Relaciones |
| **Lo escrito** | Una carta en el suelo, la hoja suelta de un diario, un aviso clavado en una puerta. Se lee con el botón de interactuar |
| **La posada** | El sitio al que ir cuando no sabes qué hacer. Te sientas junto al fuego y escuchas las mesas |
| **Un forajido perdonado** | Te lo cuenta a cambio de que lo sueltes |

Las tres primeras son del dueño. Las otras dos las añado yo: la posada hace de red para quien se pierde, y el forajido le da a perdonar otra razón de ser.

## Cómo se guarda

- **Un aviso corto,** con una frase. Se va solo y se guarda en tu libro del cinturón.
- **En la pestaña de Misiones, con su propia lista:** dos títulos arriba, Misiones y Rumores, y pasas de una a otra. Ya hay ocho pestañas en el Diario y una novena sobraría.
- **Cada rumor dice** la frase tal como la oíste, dónde, a quién y qué sitio nombra.
- **Si lo oyes en dos sitios, es un solo rumor** con dos voces, y a veces la segunda da el detalle que falta.
- **Cuando lo compruebas** pasa a «Ya lo sé», y tu mago apunta en qué quedó. Si era una misión, enlaza con ella.

## Las reglas que propongo

1. **Nunca marca nada.** Ni flecha, ni punto en el mapa, ni progreso. El rumor nombra un sitio y tú vas a mirar. Es la regla de los secretos: insinúan, no brillan.
2. **Todos llevan a algo que ya existe en el juego.** Si no hay nada detrás, es una frase de vecino y no se apunta.
3. **Pueden exagerar, no mentir.** «Las paredes de la mina respiran» no es exacto, pero hay algo. Un rumor falso te haría desconfiar de todos.
4. **Si llegas antes que el rumor, no te lo cuentan.** Comentan lo que ha pasado: la fundición ya no busca manos, habla de la campana.
5. **Sin contador.** Un «12 de 30» lo convertiría en una colección.
6. **Lo que piensen de ti cuenta.** Donde te temen, bajan la voz al verte y no te enteras. Si te aprecian, a veces te lo cuentan a ti directamente.

**No repite Relaciones:** allí va lo que se dice de una persona, y aquí lo que hay por hacer o por encontrar.

## Cómo ha quedado

![En el juego: la calle, la posada, un papel y el Diario](rumores/hecho.jpg)

- **Diecisiete rumores:** las farolas, la torre donde enseñan, el invierno tras la marisma, la mina de Harl, el pájaro de Bram, quien lee las piedras, dos cofres con runa, los cinco encargos y el secreto de cada mazmorra.
- **Nueve parejas:** dos en Hollowmere, cuatro en el barrio oeste y tres en los talleres, apartadas de las rutas de los paseantes. Se les oye al pasar andando, sin pararse; corriendo, no siempre.
- **Nueve papeles:** una carta, cuatro hojas (una por mazmorra), dos avisos en los talleres y dos en la sala de lectura de Lorne (v0.114).
- **La posada** cuenta una novedad cada ocho minutos de juego. Luego hablan de sus cosas y vuelven a la sopa.
- **Mudos la noche de las farolas,** y donde te tienen miedo de verdad no hay nadie en la calle.
- **Por ahora no hay parejas en los caminos.** Los forajidos perdonados y los papeles cubren esa parte.
- **Las cuatro marcas junto a una torre** (v0.114) llevan a la campana del mercado: medio plano viejo en la sala de lectura de Lorne, y Lorne, si le hablas. Los dos de la mesa de la azotea de la posada también cuentan lo que haya.
- **La cantera** tiene tres: la barrera de Thora, en Hollowmere (v0.117), y «Una puerta que no se abre» (v0.118), que te cuenta un forajido si lo sueltas. Este sustituye a lo que decían antes de la mina, que ya la cuenta Harl. «Algo que se apoya» (v0.119), en Hollowmere, habla del montón de piedras que se mueve; solo se cuenta cuando ya ha pasado la noche. Con ellos eran veintidós. La v0.120 trae tres más: «Bajaron cuatro», en la posada y en el libro de turnos del islote; «Trébol», que cuenta Gerda; y «Nueve, u ocho», en Hollowmere. Son veinticinco. La v0.121 añade «El umbral partido», que se oye en la propia puerta de la capital: veintiséis. La v0.123 trae «Luces en la marisma», en Hollowmere: veintisiete. La v0.124, «Una mula sin carretero», en la puerta de la capital: veintiocho. Con los dos del dinero (v0.125) y «La casa a la que nadie sube», en Hollowmere (v0.126), son treinta y uno.
- **El molino parado** se cuenta desde la v0.111. **Los ahorros junto al río** están desde que hay dinero (`docs/dinero.md`), en Aguaescarcha.

## Los primeros

Todos llevan a algo que ya está hecho:

| Rumor | Dónde se oye | Qué hay detrás |
|---|---|---|
| Al norte del mercado, las farolas se mueren solas | La puerta del oeste | La misión de Wick |
| En la fundición no dan abasto con una campana | El mercado | El encargo de Ottar |
| Los otros cuatro encargos, uno por taller | El mercado, el canal, la cantina, la posada | Ilvo, Stane, Yorre y Madda |
| Las paredes de la mina respiran | Harl, en Hollowmere (ya lo dice hoy) | Corazón de Piedra |
| En la torre hay uno que lee piedras | Un viajero, en los caminos | Brannoc y las runas |
| Algo hay tras la gran roca | Un papel, en la Loma Solana | Un cofre con una runa |
| Los monjes escondían lo suyo detrás de los libros | Una hoja de diario, en el Archivo | El cofre de la librería |
| Una colina que respira (v0.130) | Hollowmere | La cueva de la marisma |

**El de los ahorros junto al río** me gusta para el primer escondite hecho a propósito, y ya está hecho, donde acaba el río de Aguaescarcha (`docs/dinero.md`). Los siete cofres que existen llevan una runa cada uno. O esperamos a que haya dinero, o decidimos qué más merece la pena encontrar.

## Con la misión del barrio

**Haría los rumores antes.** «El barrio que se calla» va de gente que sabe algo y no lo cuenta, y con esto se nota antes de empezar: en los talleres, los vecinos cambian de tema en cuanto te acercas al molino parado. El rumor que te apuntas es precisamente ese: «Nadie quiere hablar del molino».

## Lo que hay que construir

- Parejas que se paran a charlar. Los paseantes de la capital ya existen, pero son mudos; en Hollowmere y los caminos habría que poner a alguien.
- La lista de rumores, su página y el aviso.
- Papeles que se leen: el dibujo sería provisional, y luego se pide al Cartógrafo.
- Sentarse junto al fuego de la posada a escuchar.
- Los textos, en los dos idiomas.

## Para no pasarse

- **Que no hablen todos a la vez:** una pareja por zona como mucho, y nunca en combate ni en medio de una misión con diálogo.
- **Que no te pare:** se oye andando despacio al lado. Nada de quedarse quieto obligado.
- **Que no canse:** cada conversación se apunta una vez. Luego esas parejas hablan de otras cosas.

## Recuerdos: lo que ve tu mago (idea y nombre del dueño, 2 de enero de 2027; sin construir)

Los rumores son lo que te cuentan. **Los Recuerdos son lo que has visto tú** y has apuntado para no olvidarlo. Van en la misma pestaña, la tercera al lado de Misiones y Rumores.

- **Con dibujo:** un apunte rápido a lápiz y una o dos frases de tu mago. El ejemplo del dueño, el pico del gigante en la cascada de Rimewater, con su signo: «Un pico tan grande como una puerta, arriba de una cascada. Tenía este signo.»
- **Solo si sirve para más adelante.** Lo que se resuelve en el momento no se apunta.
- **Cuando encuentras la otra mitad, tu mago la dibuja al lado** y escribe lo que entiende. Ahí queda cerrado.
- **Nunca dice que algo sea una pista** (Claude): solo lo que se ve. Y alguna página es nada más que una cosa bonita, para que estar apuntado no lo delate.
- **El primero:** la sombra sin dueño (`zona-batalla.md`).
- **No es lo mismo que** las Notas de campo (lo que hace tu magia en el mundo), los Apuntes (dentro de cada misión) ni los Tesoros (lo que llevas encima).

**Otros que ya existen y servirían** (Claude): los hoyos junto al camino de la piedra, la isla dentro de una nube vista desde el mirador del Risco, la segunda sombra sobre las nubes y la huella del campo de batalla.
