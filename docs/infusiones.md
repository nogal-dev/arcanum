# Las infusiones: se aprenden

**Decidido por el dueño, 30 de diciembre de 2026.** Sin montar. Cambia cómo se consiguen; lo que hacen está en `design.md`, «Infusion».

- **No van detrás de un nivel de maestría.** Demasiadas cosas escondidas ahí ya. Te lo tiene que enseñar alguien.
- **Tres o cuatro formas de aprenderlo en el mundo:** una en el Colegio (clase de Elementos, segundo curso, `colegio-clases.md`), otra con los magos oscuros y dos sueltas por ahí, que hay que encontrar.
- **La primera que encuentres te enseña a infundir los elementos básicos; la segunda, los derivados.** Con dos basta para tenerlo entero, así que se consigue en cualquier partida, seas de un gremio de magos o de ninguno.
- **La tercera da otra cosa,** por decidir.

## Lo que hay hoy en el juego

Una primera versión, desde la v0.50: un hechizo se puede infundir cuando su elemento llega a maestría 10 (`INFUSE_AT` en `core/rules.gd`), con cualquier elemento que conozcas. Al montarlo se quita ese 10 y se pone lo aprendido. **Hasta que exista quien lo enseñe, no quitarlo,** o nadie podría usarlo.

## Propuesta de Claude, por aprobar

- **Da igual el orden, también en el Colegio:** si llegas a segundo sabiendo ya los básicos, la clase te enseña los derivados.
- **«Básicos» y «derivados» es lo que echas dentro.** El hechizo que lo recibe puede ser de cualquiera.
- **Que su fuerza siga dependiendo de la maestría de lo que echas dentro,** como hoy. Eso no esconde nada: funciona desde el primer día y crece.
- **La tercera: infundir un elemento consigo mismo,** fuego con fuego. Estaba pensado como algo del final (`design.md`, «Self-infusion»), detrás de unas pruebas; así deja de depender de ellas.
- **La luz y la oscuridad, aparte:** bendecir y maldecir se aprende con ellas (`luz-oscuridad.md`).
- **Una de las dos sueltas, una tintorera:** lleva toda la vida metiendo un color dentro de una tela sin romperla.
