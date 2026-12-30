# Las infusiones: se aprenden

**Decidido por el dueño, 30 de diciembre de 2026.** Sin montar. Cambia cómo se consiguen; lo que hacen está en `design.md`, «Infusion».

- **No van detrás de un nivel de maestría.** Demasiadas cosas escondidas ahí ya. Te lo tiene que enseñar alguien.
- **Tres o cuatro formas de aprenderlo en el mundo:** una en el Colegio (clase de Elementos, segundo curso, `colegio-clases.md`), otra con los magos oscuros y dos sueltas por ahí, que hay que encontrar.
- **La primera que encuentres te enseña a infundir los elementos básicos; la segunda, los derivados.** Con dos basta para tenerlo entero, así que se consigue en cualquier partida, seas de un gremio de magos o de ninguno.
- **«Básicos» y «derivados» es lo que echas dentro.** El hechizo que lo recibe puede ser de cualquier elemento que ya tengas.
- **Por qué son dos lecciones, y te lo explican así:** un derivado ya son dos elementos. Un derivado dentro de otro es casi juntar cuatro, y eso se desestabiliza muy fácil.
- **Su fuerza sigue creciendo con la maestría de lo que echas dentro,** como hoy.
- **Tiene que sentirse ganado.** Mejorar tu magia lo haces tú solo, usándola; aprender una manera nueva de conjurar sin que nadie te la enseñe no se lo cree nadie. Nada de que un día, porque sí, ya sepas infundir.
- **La tercera enseña a infundir un elemento consigo mismo.** Ver abajo.

## La tercera: un elemento consigo mismo (dueño)

**Por qué, si parece lo más fácil, es lo último.** Hasta la mejor gente que sabe infundir se atasca aquí: el maná del primero se alimenta del segundo y sigue siendo el mismo hechizo. No lo potencia. Por eso casi nadie lo hace: lo tienen por gastar el doble de maná en lanzar lo de siempre. **Quien lo domina saca todo lo que ese hechizo puede dar,** y multiplica su poder más allá de lo normal.

**Se puede probar desde la primera lección, y sale mal** (aprobado): el mismo hechizo, por el doble de maná. Así la pregunta la contesta el juego y no un cartel, y el día que sale bien se nota.

**Te lo enseña el tercero** (dueño): no lo descubres tú, porque el jugador no tendría manera de hacerlo.

## Los maestros (dueño)

- **Son cuatro, y en una partida llegas a tres:** el del Colegio o el de los oscuros, y los dos sueltos.
- **Cada uno lo domina entero,** pero solo ellos: por eso son maestros.
- **Te enseñan según lo que ya sepas.** A quien llega sin tener ni idea, lo básico; nadie le explica a un principiante lo que se le cuenta a quien ya lo domina casi todo.
- **Una lección cada uno, y búscate la vida.** Los del mundo la dan como recompensa de una misión: la haces, te enseñan, y ya no necesitan nada más de ti. «Bastante es que te enseñe esto. Si quieres más, busca a otro.»

**Propuesta de Claude, por aprobar:**

- **Que la misión sea la misma llegues cuando llegues,** y solo cambie la lección del final.
- **Al despedirse, sueltan de mala gana por dónde anda otro,** para que buscar tenga un hilo.
- **Qué enseña cada lección, y qué haces tú en ella** (vista de frente, con las manos):
  1. **Meter:** llevas una llama dentro de otra magia sin que se apague.
  2. **Sujetar:** con un derivado dentro, todo tiembla, y lo aguantas hasta que se calma.
  3. **Separar:** dos fuegos iguales se juntan en cuanto se rozan. Te enseña a hacer girar el segundo al revés que el primero, y a mantener los dos girando sin que se toquen hasta que se sostienen solos.
- **Cómo lo cuentan.** En la primera: «¿Fuego con fuego? Pruébalo. El primero se come al segundo, se queda igual de gordo y tú sin maná». En la tercera: «Iguales se comen. Haz que el de dentro gire al revés y se empujarán el uno al otro para siempre».
- **Cómo se ve cuando sale:** el hechizo de siempre con otro igual dentro, girando al revés. Es justo lo que has aprendido a hacer.
- **Qué hace con cada elemento,** por diseñar. Que sea lo suyo llevado al extremo y no solo más daño.

## Lo que hay hoy en el juego

Una primera versión, desde la v0.50: un hechizo se puede infundir cuando su elemento llega a maestría 10 (`INFUSE_AT` en `core/rules.gd`), con cualquier elemento que conozcas. Al montarlo se quita ese 10 y se pone lo aprendido. **Hasta que exista quien lo enseñe, no quitarlo,** o nadie podría usarlo.

## Propuesta de Claude, por aprobar

- **Da igual el orden, también en el Colegio:** si llegas a segundo sabiendo ya los básicos, la clase te enseña los derivados.
- **La luz y la oscuridad, aparte:** bendecir y maldecir se aprende con ellas (`luz-oscuridad.md`).
- **Una de las dos sueltas, una tintorera:** lleva toda la vida metiendo un color dentro de una tela sin romperla.
- **La misma norma para lo demás que cambia cómo se conjura:** lo de lanzar a dos manos ya va con maestro (`maestros.md`); las huellas de forma (`design.md`, «Form imprints»), que hoy están pensadas por maestría, deberían ir igual.
- **La lección de los derivados se puede ver fallar:** quien te la da mete un derivado en otro mal a propósito y se desestabiliza delante de ti.
