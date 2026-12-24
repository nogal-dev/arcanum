# La ciudad bien hecha

**Decisión del dueño (24 de diciembre):** no va a probar la capital hasta que se vea más o menos bien. No hace falta terminar todos los barrios, pero sí hacer bien las casas y poner lo que falta del Cartógrafo. Probarla ahora obligaría a probarla dos veces. **Esto va antes que la cloaca** (`capital-cloaca.md`) y que los demás barrios. El orden de abajo es la propuesta.

![Una manzana junto a la avenida del norte: hoy, y con las piezas que ya están hechas](capital/block.jpg)

La manzana de la derecha está montada a mano para enseñarla; no está en el juego.

## Las casas miran a su calle

**Lo vio el dueño (24 de diciembre) en la manzana de arriba:** las calles giran y las casas no. Las puertas quedan cruzadas y las esquinas se salen de su trozo. Con la ciudad entera se vería peor. Dio como referencia una ciudad redonda dibujada a mano, con las casas en manzanas que siguen la curva.

No es de las piezas. Nuestra herramienta coloca las casas a escuadra con el mapa y las va retranqueando.

![La misma manzana, a escuadra y girada](capital/turned-block.jpg)
![La capital entera, a escuadra y girada](capital/turned-city.jpg)

**Aprobado por el dueño (24 de diciembre)** para los dos primeros barrios, después de ver la calle de prueba:
- Cada casa mira a su calle, y la fila dobla con la curva.
- **Manda la fachada** (dueño): todas a la misma distancia del centro, para que juntas hagan el círculo. Lo que no cuadre se va hacia atrás.
- **Una fila, casi un mismo fondo** (dueño): ninguna casa se sale mucho por detrás de sus vecinas, y detrás hay patios y jardines, no césped suelto.
- **Ninguna casa se monta sobre otra** (dueño). La cuña que queda entre dos casas se cierra con un muro de piedra, a ras de fachada. La herramienta se niega a sacar el mapa si dos se pisan.
- En las filas que miran hacia fuera la cuña da a la calle, así que esas casas son menos profundas.
- Cada manzana tiene casas hacia fuera, también hacia las avenidas, y jardín o patio dentro.
- Un color de tejado que manda en cada barrio, y uno o dos edificios que se reconocen de lejos. Cómo se sale uno de ese color está en «Los tejados cuentan cosas».
- Los edificios con mapa propio giran solo por fuera. Por dentro siguen rectos.

**Hecho en los dos barrios (v0.112).** Paredes, muebles, puertas, tejados y magia siguen a la casa a cualquier ángulo, y cada casa se ha llevado a su gente, su misión y su encargo. Antes hubo una calle de prueba, que ya no está en el juego:

![La calle de prueba, dentro del juego](capital/turned-game.jpg)

El plano de toda la colina está en `tools/carto/city.py`: la herramienta reparte las casas por la curva, rellena las cuñas con muro y se niega a sacar el mapa si dos se pisan.

**Qué se pediría al Cartógrafo:** solo el color de la teja.

## Los tejados cuentan cosas

**Idea del dueño (24 de diciembre):** que en cada barrio mande un color, pero que haya tejados distintos. Unos porque su dueño tiene algo menos de dinero, o algo más. Y alguno porque ahí hay algo, y que de verdad lo haya. El mapa se ve desde arriba, así que un tejado es lo primero que se mira.

Para que las dos cosas no se confundan, cada una cambia algo distinto:

| Tejado | Qué cambia | Qué significa |
|---|---|---|
| El normal | El color del barrio, con tonos algo distintos de casa a casa | Nada |
| De menos dinero | El mismo color, gastado; o tablilla y paja | Vive ahí alguien con menos |
| De más dinero | El mismo color, más vivo; pizarra, buhardillas, terraza | Vive ahí alguien con más |
| **De otro color** | **Un color que no es de ese barrio** | **Hay algo, siempre** |

- **El que es de otro color nunca miente**, como los rumores. Si uno falla, se deja de mirar.
- **Pocos:** uno o dos por barrio. No se marcan ni se cuentan en ningún sitio.
- **Tiene su porqué.** Quien vive ahí vino de otro barrio, o lo pintó por algo.
- **El primero,** el taller del fontanero, que da la pista del cuarto escondido de la cloaca. Y un rumor puede nombrarlo por su tejado.

**Puesto en la v0.112:** el oeste es rojo y su casa violeta es la que da al patio escondido; los talleres son pardos y de pizarra, y el tejado verde azulado es el de la Rueda.

El Cartógrafo ya tiene paja, tablilla y pizarra. **La teja solo le sale roja:** hay que pedirle que admita color. De momento la tiñe nuestra herramienta.

## Lo que se ve mal hoy

| Qué | Cómo se arregla | Piezas |
|---|---|---|
| Los escalones de la colina son trozos de risco sueltos, y en unos 165 tramos la caída no se ve | Muro de piedra que sigue la curva | Hechas |
| Las escaleras parecen chapa ondulada y van rectas en calles en diagonal | Escalera que sigue la calle | Hechas |
| Entre las casas y la calle quedan triángulos de tierra | Jardines, huertos, patios con losas y porches | Hechas |
| Casi todas las casas son un rectángulo con su tejado | Azoteas, buhardillas, tragaluces, porches y entradas de piedra | Hechas |
| Las casas pegadas se cortan a cuchillo | Casas en hilera: juntas, cortafuegos y alturas distintas | Hechas (v1027); falta el chaflán de las esquinas |
| Suelos que se repiten, farolas de lado, barcas y grúa viejas | Volver a sacar los mapas | Hechas |
| Los edificios grandes son mucho mayores por dentro que por fuera | Más solar: la fundición, la Rueda, el soplador y la casa de pruebas | Es cosa nuestra |
| Ninguna casa tiene piso de arriba | Pisos y escaleras por los que se anda (`pisos.md`) | **Pedidas, después de las hileras** |
| Los sorbos, las llaves del agua, la bomba del sótano, el barro, el vidrio y los arietes los dibuja el código | Pedirlos, pieza a pieza | **Sin pedir** |
| El libro del cinturón y las vistas de frente son provisionales | Cambiarlos cuando lleguen | **Pedidos** |

## Orden

Antes decía que la capital se volvía a dibujar una sola vez. **Lo cambio:** los mapas los saca una herramienta, así que repetirlos es barato. Se puede empezar por lo que ya está sin esperar a las hileras.

1. **El terreno, con las casas ya giradas** (v0.112, **hecho en los dos barrios**). El juego aprende muros en curva, escaleras en cualquier dirección y la regla del pretil: donde lo hay, no se salta. Los dos barrios salen con muros, escaleras, suelos, farolas y barcas nuevos. **Queda** volver a sacar Hollowmere, la cantera, la Subida y las catacumbas, que usan los mismos suelos. Las casas de hoy sirven para esto; no depende de nadie.
2. **Las casas** (v0.113). Hileras, porches, esquinas, azoteas, jardines y patios, manzana a manzana. Los edificios grandes, con más solar.
3. **Los pisos** (v0.114). Unas diez de las casas que se abren tendrán planta de arriba, y alguna, terraza a la que se sale. Las primeras: la posada, con su cama arriba; la casa que atraviesas para subir, que saldría a la calle alta por el primer piso; y las de Linnet y Sorrel, para que vivan encima de su taller.
4. **Las piezas de las misiones** (v0.115). Lo que hoy dibuja el código, con el arte del Cartógrafo donde gane. Lo que cambia sin parar, como el vidrio blando o los sorbos, seguirá moviéndolo el código sobre su dibujo.
5. **La versión para jugar.** Te doy una sola lista: qué mirar, en qué orden y qué dudas tengo.

**Mientras tanto se piden las piezas de la cloaca**, y así nace ya con su arte, sin pasar por dibujos provisionales.

## Con cuidado

- **Las casas con nombre no se mueven.** Misiones, encargos y gente están puestos por casillas. Solo cambian de sitio los edificios que crecen, y eso obliga a recolocar a sus vecinos y repasar esas misiones.
- **Entre casa y calle seguirá quedando algún hueco,** aunque giren. Que no todos sean un jardín: también leña, tendederos, gallinas, mesas de taberna o el trastero de un taller, según el barrio.
- **Más pretil es menos atajos.** Solo en miradores y zonas ricas, como ya se decidió.
- **El rendimiento.** Con las casas giradas (v0.112) el barrio oeste va a 180 imágenes por segundo y los talleres a 104, con el ordenador ocupado; antes los talleres iban a 60. Hay que volver a medir con las hileras.
