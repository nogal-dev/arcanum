# La cordillera, de la ciudad del hielo a Rimewater

**Aprobada por el dueño** (2 de enero de 2027). Láminas: `docs/zonas/cordillera.jpg` (desde arriba) y `docs/zonas/cordillera-lado.jpg` (de lado). Las hace `python tools/planos/cordillera.py <lámina.jpg>`; con `CLEAN=1`, solo el dibujo.

Es una sola montaña con sus alturas de verdad, y las zonas que se apoyan en ella toman de ahí su roca: así sigue de una a otra. Las alturas son los niveles del juego, con el mar a 0.

| Sitio | Altura | ¿Se sube? |
|---|---|---|
| La cresta de fuera, al oeste | 20 a 30 | Nunca. Es el final del mapa |
| El valle de la riada | de 12 (ciudad del hielo) a 9 (cascada) | Se anda por el fondo |
| La espalda del Risco | 20 a 30 | Nunca. Es lo que se ve a la izquierda del Risco |
| El Risco | 3 el prado, 9 La Calma, 12 la nieve | Como ahora |
| La ladera del trineo | de 9 arriba a 0 en el prado | Nunca a pie. Se baja en trineo |
| El monte del este | 15 a 20 | No. Es el mismo del puerto y de Las cuestas |
| El monte de la cueva | 13 a 23 | Solo por dentro (`sierra.md`) |
| El paso del Risco a Rimewater | 3 | Por él va el camino |

## El valle de la riada

Por aquí bajó el agua del glaciar hasta Rimewater: sale del lago de la ciudad del hielo por el canal del sur, pasa por detrás del Risco y cae por la cascada parada. Se entra por tres sitios: la ciudad, los escalones de Rimewater junto a la cascada y la boca de la cordillera, una cueva que sale del Risco más allá de La Calma.

De punta a punta son unas 810 casillas, tres minutos largos andando: **es una zona propia, o dos seguidas** (dueño, 2 de enero), sin diseñar: nada de un valle larguísimo y vacío. Idea de Claude para cuando toque: los restos de lo que arrastró la riada, atrapados en el hielo.

## Los pasos entre montañas no son rectos

Del dueño (2 de enero): una montaña no baja como una pared recta, baja en cuesta, así que un paso se ensancha y se estrecha y queda desigual. Le gustó el valle del camino del Risco por eso. Vale para La bajada cuando se haga en el juego, para cualquier zona entre montañas y para las que haya que rehacer.

## Lo que cambia en las zonas

- **El Risco:** se alarga 33 casillas por abajo, para que el paso a Rimewater quepa entre los dos montes. Su pared de en medio desaparece: es la ladera de la propia montaña.
- **Rimewater:** se alarga 50 casillas. En el continente crece hacia la izquierda, debajo de la cordillera, hasta la cascada; en su propio mapa crece por la derecha, y lo construido no se mueve. El lago queda entero en la nieve. Dibujada abajo.

## El Risco nuevo

Lámina: `zonas/risco-nuevo.jpg` (`python tools/planos/zonas/risco.py`). 210 × 257 casillas. **Al dueño le gusta el plano** (2 de enero); falta que vea el trineo por la ladera. Dibujado de cero, no estirado; sustituye al ancho de `zona-puerto.md`. Cuando se rehaga en el juego:

- **Se sube en el mismo orden:** prado, dos escalones de pinar con la sima en el segundo, dos de roca dentro de la nube, la repisa, La Calma y la nieve alta. Cada escalón es más claro que el de abajo y se le ve la pared. La nube es blanca, nunca un hueco oscuro.
- **El nido pasa a la izquierda** (dueño): en (76, 18), pegado a la montaña. La Aguja queda a su derecha, en (116, 16), porque le quitaba el sitio. Las dos siguen en la nieve alta, así que las misiones no cambian.
- **La Calma entera** se corre 12 casillas a la izquierda respecto a lo demás, con las mismas peñas y los mismos puentes, para dejar sitio a la ladera del trineo.
- **El trineo baja por la ladera** (idea del dueño, 2 de enero): no hay monte suelto ni cresta. El Risco es una sola montaña, y su costado este baja al valle del camino. De abajo arriba: el valle, la ladera, una repisa por la que va el trineo (del borde de la nieve al prado), más ladera, y encima los escalones. Junto a La Calma, la ladera acaba arriba en un borde de roca con la nube detrás. Es empinada y no se sube a pie.
- **Las rachas de la carrera se quedan** como están en el juego (dueño, 2 de enero): son parte de la carrera. Propuesta de Claude, para que cuadre con ir pegado a la ladera: que entren por dos o tres cortes del borde de arriba, que se vean venir.
- **Extra: nieve suelta en la carrera** (al dueño le convence, 2 de enero): en algún sitio cae nieve de la ladera de arriba a la pista, avisada, y hay que esquivarla. Además de las rachas, no en su lugar.
- **Las salidas:** a Las cuestas por el este (y 196), a La bajada por arriba (x 169,6), al puerto por el derrumbe (y 24), a Rimewater por abajo (x 40).
- **Los montes de los lados no se suben.**

## La Rimewater nueva

Lámina: `zonas/rimewater-nueva.jpg` (`python tools/planos/zonas/rimewater.py`). 250 × 146 casillas. **Propuesta, pendiente del sí del dueño.** Lo que ya está en el juego sale de `tools/carto/rime.py` y queda en su casilla; lo nuevo son 50 casillas por la derecha y la subida. Altura 3.

- **La nieve acaba poco a poco:** entera hasta pasado el lago (x 150), a trozos hasta x 215, y de ahí a la linde, hierba. El campo de los viajeros, que hoy está en lo verde, queda en la última nieve. El río corre desde el mismo sitio que ahora (x 170).
- **La subida al valle de la riada** sigue desde el mirador, hacia el oeste, entre la montaña y el hielo: tres escaleras más, de altura 6 a 9. Cerrada hasta que exista el valle. El camino del sur, por la grieta, sigue llevando al pie de la cascada y al pico del gigante.
- **La majada** (propuesta de Claude), en (218, 48): el corral de piedra de los pastores que metían las ovejas por la boca helada (`sierra.md`). Vacío desde la riada. Al reabrir el paso podrían volver las ovejas.
- **El tejado varado** (propuesta de Claude), en (224, 121), en la orilla sur: el agua que iba por delante no llegó a helarse y dejó aquí un tejado de la aldea. Solo se llega cruzando el lago helado. Lo que hay debajo, sin decidir.
- **La boca helada,** en (205, 33), con una senda desde el camino. Se ajusta con el monte de la cueva.
- **Las salidas:** al Risco por arriba (x 133), al valle del río por la derecha (camino y 60, río y 100).
- **Por retocar en el juego:** las dos manadas de la esquina de arriba a la derecha de hoy, (151, 22) y (177, 22): la segunda queda al pie del monte.

## El monte de la cueva

Láminas: `zonas/monte-fuera.jpg` y `zonas/monte-dentro.jpg`; lo de dentro, en `sierra.md`. **Propuesta, pendiente del sí del dueño.** Una sola montaña de unas 187 × 90 casillas entre el Risco, Rimewater, Las cuestas y el valle del río. Se dibuja una vez (`base/monte.png`) y `grande.py` la pone encima de las cuatro, así que no queda costura. Ya no hay hueco sin dibujar entre ellas. Al construir cada zona, su trozo de pared sale de este dibujo.

## Las rodadas

El quinto y último arreglo: 272 × 339 casillas, `zonas/rodadas-nueva.jpg`; está en `zona-rodadas.md`. **Propuesta, pendiente del sí del dueño.** Con ella no queda hueco entre la cantera, Las peñas, el último bosque, la ceniza y Tierra. Sin dibujar, por ahí, solo queda la montaña entre Tierra y la ceniza.
