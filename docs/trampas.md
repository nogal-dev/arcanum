# Las trampas, elemento por elemento

Hablado con el dueño el 28 de diciembre. **Nada está montado.** Hoy las diez son un círculo de color que revienta y deja el estado de su elemento. Aquí está lo que hará cada una; de ahí saldrán los dibujos y, al final, los nombres.

Decidido por el dueño: que ninguna sea «una explosión de un color», y que la de planta del mago no sea una boca (el cepo es solo del Acechador del pantano, y cuenta como trampa de planta).

| Elemento | Esperando | Al saltar | Estado |
|---|---|---|---|
| Fuego | Grieta con brasas dentro | Llamarada, y caen brasas alrededor que queman también a los que estaban cerca | aprobada |
| Agua | Charco quieto, con alguna onda | Como una gota en un vaso (dueño): el centro se hunde, el agua vuelve arrastrando a los enemigos, choca y sale una columna hacia arriba, que es la que hace daño. Medio segundo en total | aprobada |
| Tierra | Suelo abombado y agrietado | Sale piedra del suelo de golpe y los lanza por los aires (dueño). Caen casi donde estaban y quedan aturdidos un momento | del dueño; dónde caen, propuesta |
| Viento | Hojas y polvo en remolino | Un tornado pequeño (dueño): los levanta, les da una vuelta y suelta a cada uno en una dirección, lejos | del dueño |
| Relámpago | Aire con electricidad estática, chispas sueltas | Una cárcel de chispas (dueño): electrochoque a todos los que estén dentro, y los retiene un tiempo a base de sacudidas | del dueño; un segundo, propuesta |
| Acero | Círculo de alquimia | Cuchillas: golpe muy fuerte al del centro, flojo al resto | aprobada |
| Planta | Semilla medio enterrada | Revienta en raíces que sujetan a todos | aprobada |
| Escarcha | por decidir | por decidir | al dueño no le convence el hielo roto: con puntas se parecería al acero |
| Arena | Embudo de arena | Los traga despacio hacia el centro y los retiene un poco | aprobada |
| Vapor | Rendija que humea | Escape de vapor y una nube que debilita a quien esté dentro | aprobada |

**Escarcha, propuesta de Claude:** una pista de hielo. La escarcha se extiende por el suelo desde el centro, plana, sin puntas. Los enemigos se enfrían y resbalan: siguen de largo hacia donde iban, sin poder frenar ni girar. Dura unos tres segundos.

**Que las que retienen no hagan lo mismo:**
- Planta: la que más dura; no pueden andar, pero sí atacar.
- Relámpago: la más corta; ni andan ni atacan.
- Arena: los junta en el centro y los frena; pueden salir, despacio.
- Tierra: solo el momento de levantarse del suelo.

A élites y jefes les afecta menos, como todo control (`CONTROL`). El daño total no sube: si una pega varias veces, se reparte.

**Medidas y momentos** (del código): radio 70 (1,46 casillas), más con mejoras; se arma en 0,9 s; con «Lie in wait» espera 8 s y con «Minefield» 60 s, hasta cinco a la vez, y salta a los 0,15 s de que entren. Las de los jefes llevan el dibujo de su elemento, y tiene que verse de quién es cada una.
