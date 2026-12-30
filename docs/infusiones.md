# Las infusiones: se aprenden

**Decidido por el dueño, 30 de diciembre de 2026.** Sin montar. Cambia cómo se consiguen; lo que hacen está en `design.md`, «Infusion».

- **No van detrás de un nivel de maestría.** Demasiadas cosas escondidas ahí ya. Te lo tiene que enseñar alguien.
- **Tres o cuatro formas de aprenderlo en el mundo:** una en el Colegio (clase de Elementos, segundo curso, `colegio-clases.md`), otra con los magos oscuros y dos sueltas por ahí, que hay que encontrar.
- **La primera que encuentres te enseña a infundir los elementos básicos; la segunda, los derivados.** Con dos basta para tenerlo entero, así que se consigue en cualquier partida, seas de un gremio de magos o de ninguno.
- **«Básicos» y «derivados» es lo que echas dentro.** El hechizo que lo recibe puede ser de cualquier elemento que ya tengas.
- **Por qué son dos lecciones, y te lo explican así:** un derivado ya son dos elementos. Un derivado dentro de otro es casi juntar cuatro, y eso se desestabiliza muy fácil.
- **Su fuerza sigue creciendo con la maestría de lo que echas dentro,** como hoy.
- **Tiene que sentirse ganado.** Mejorar tu magia lo haces tú solo, usándola; aprender una manera nueva de conjurar sin que nadie te la enseñe no se lo cree nadie. Nada de que un día, porque sí, ya sepas infundir.
- **La tercera da otra cosa,** por decidir.

## Lo que hay hoy en el juego

Una primera versión, desde la v0.50: un hechizo se puede infundir cuando su elemento llega a maestría 10 (`INFUSE_AT` en `core/rules.gd`), con cualquier elemento que conozcas. Al montarlo se quita ese 10 y se pone lo aprendido. **Hasta que exista quien lo enseñe, no quitarlo,** o nadie podría usarlo.

## Propuesta de Claude, por aprobar

- **Da igual el orden, también en el Colegio:** si llegas a segundo sabiendo ya los básicos, la clase te enseña los derivados.
- **La tercera: infundir un elemento consigo mismo,** fuego con fuego. Estaba pensado como algo del final (`design.md`, «Self-infusion»), detrás de unas pruebas; así deja de depender de ellas.
- **La luz y la oscuridad, aparte:** bendecir y maldecir se aprende con ellas (`luz-oscuridad.md`).
- **Una de las dos sueltas, una tintorera:** lleva toda la vida metiendo un color dentro de una tela sin romperla.
- **La misma norma para lo demás que cambia cómo se conjura:** lo de lanzar a dos manos ya va con maestro (`maestros.md`); las huellas de forma (`design.md`, «Form imprints»), que hoy están pensadas por maestría, deberían ir igual.
- **La lección de los derivados se puede ver fallar:** quien te la da mete un derivado en otro mal a propósito y se desestabiliza delante de ti.
