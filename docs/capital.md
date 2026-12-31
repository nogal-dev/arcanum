# La capital

Diseño en marcha (23 de diciembre). **Construido (v0.95): el primer barrio, la puerta y el mercado, para recorrerlo.** El nombre está por decidir. Medidas y sitios son bases, no lo definitivo.

![Los seis barrios, a escala con Hollowmere y Stormcrag](capital/size.png)

## Decidido por el dueño

- Es la capital del mundo, al lado de la torre del gremio de la luz. La diseñamos nosotros, como las mazmorras; del Cartógrafo salen piezas, no la ciudad.
- Forma: **la colina en anillos**.
- **Grande de verdad:** un mapa grande en el que también se juega, con muchas casas, misiones y cosas que hacer. Se hace por secciones.
- Misiones, secundarias, secretos y una mazmorra de alcantarillado debajo.

**En el mapa del mundo la capital va en un cuadrado** (dueño, 30 de diciembre), de 288 casillas de lado: la ciudad redonda y, en las esquinas, el río que rodea la muralla, el golfo y campo, para que case con El Alto, el Colegio y el camino de la piedra. Los barrios sin hacer se ven como secciones con su nombre. Lo dibuja `tools/planos/zonas/capital.py`; al construir un barrio, se añade en `BUILT` y sale su mapa. De qué mapa del juego serán esas esquinas está por decidir.

## Cambios del dueño (23 de diciembre, sin construir)

![El plano con los cambios](capital/districts.png)

- **Los barrios se cambian de sitio.** Desde la puerta (oeste), en el sentido de las agujas: barrio de los pueblos (noroeste), barrio viejo (noreste), muelles (este), jardines y academia (sureste), talleres (suroeste). Los pueblos y los talleres quedan junto al mercado, del que viven; los dos barrios de gente van juntos; la academia y los talleres se necesitan.
- **Los canales giran** 30 grados en el sentido de las agujas: uno baja por el centro de los muelles, otro cruza los talleres y otro el barrio de los pueblos. Todos los límites entre barrios pasan a ser avenidas.
- **Los jardines son el barrio noble, de gente de dinero** (dueño, 30 de diciembre): entre el puerto y los talleres. Los magos y sus alumnos tienen ya su zona fuera (`zona-colegio.md`). La academia queda en un solo edificio, sin magia (leyes, medicina, historia). Ideas que le gustan, para repasar al hacer el barrio: el agua limpia es la suya, y el barrio viejo bebe la que los pueblos ya han usado; robos para los ladrones y encargos caros para los artificieros; los nobles mandan a sus hijos a la academia y miran al Colegio por encima del hombro, o con envidia. Aquí caería la bodega del señor que compra a Torvald (`zona-rimewater-misiones.md`).
- **Una casa de modas en los talleres** (idea del dueño, 30 de diciembre; gusta en general, con su encargo, y se repasa al hacer el barrio), donde se visten los nobles.
  - **Hoy:** Vessa tiñe, Linnet teje e Ines vende en el mercado, tres veces más caro. Ines hace túnicas y las suelas de fieltro: ropa de diario y de trabajo.
  - **Cómo sería:** va junto a la avenida del barrio noble, con el taller en los talleres y el escaparate hacia los nobles. Le compra la tela a Linnet; si por tu culpa calló su telar, la trae de fuera y se nota. El encargo es el de la **órbita**: un torno de seda, que es redondo de verdad, con los husos alrededor, y tú en medio haciéndolos girar.
  - **Cabos que ya están en el juego:** el canal baja de colores por los tintes y «los jardines» se quejan; y un señor muy callado encargó las suelas de fieltro y no volvió a por ellas.
- **Un canal alto** sale del de los talleres, cruza los jardines y la academia por la terraza de en medio y se une al de los muelles.
- **Otro canal alto en el norte** (dueño, 23 de diciembre): sale del canal del barrio de los pueblos, por la misma terraza de en medio. Va pegado a las casas, con escalones y pequeños embarcaderos donde los vecinos lavan la ropa. El de los jardines es el bonito y cuidado; este, el que se usa.
- **Los muelles tienen agua:** su terraza más baja es ya puerto, con salida a un río o un lago y tráfico de barcos.
- **Se puede entrar en la ciudad por el puerto** (dueño, 24 de diciembre), en barco desde el faro de la marisma (`zona-marisma.md`). Que haya varias maneras de llegar al mismo sitio, y no solo la puerta del mercado. Los barrios cerrados siguen cerrados, y cada uno se abre como se abra. **Ojo al construirlo:** hoy todo supone que entras por la puerta (la misión de las farolas, y las estacas de los talleres que se quitan con ella), así que los muelles tienen que tener salida al mercado desde el primer día.
- **El agua nace en un manantial** en lo alto de la colina, en la Corona, y de él salen los tres canales. Sin acueducto: visto desde arriba parece un río que cruza por encima de las casas. Los acueductos se guardan para la ciudad del agua.
- **Magos oscuros infiltrados** en el barrio viejo, con una base escondida: una casa, una trampilla y salas debajo. No es una mazmorra.

Propuesto por Claude sobre eso; el dueño dijo «dale caña» después de leerlo:

- Los dos canales laterales no salen de la ciudad: abajo giran y la rodean por dentro hasta el puerto. Así las barcazas llegan a los talleres y a los pueblos.
- Fuera, un río ancho que sale al golfo, donde está la ciudad del agua.
- El manantial tiene magia: la ciudad se fundó alrededor de él y las farolas se encienden con su agua. Lo que las apaga está justo debajo, en el corazón de la cloaca. La fuente del mercado y los baños se llenan por tuberías bajo tierra.
- La base es la casa de la funeraria: a nadie le extraña la ceniza, y los ataúdes llegan en barca sin pasar por la puerta. Es la casa del Círculo de Ceniza en la capital: para sus miembros, refugio y encargos; para el Alba, algo que descubrir y denunciar.
- En la misión de las farolas todos culpan al Círculo, y no es él.

Propuesto por Claude sobre el canal alto del norte (falta su visto bueno):

- Sigue por el barrio viejo, estrecho y entre casas, y se une al de los muelles. El agua que los pueblos usan para lavar llega ya sucia al barrio viejo, que la bebe: un motivo de roce entre los dos barrios y un sitio donde un encargo de agua tiene sentido.
- Con los dos canales altos, el agua dibuja casi un anillo entero. Solo falta el tramo del mercado, y ahí va bajo tierra, por la tubería que llena la fuente. Es la pista más clara del círculo secreto: está cerrado, pero no se ve.

Lo de abajo es el plan anterior; donde choque con esto, vale esto.

## Propuesto (falta su visto bueno)

- **Tamaño:** unas 260 casillas de lado a lado (un minuto andando en línea recta, bastante más por las calles) y unas 75 casas por barrio, más de 400 en total.
- **Seis barrios y la Corona, siete mapas.** El dueño habló de cuartos; en sextos cada mapa cabe entero, y los límites ya existen: tres canales y tres avenidas que salen del centro.
  1. **Puerta y mercado** (oeste): el camino a la torre, los carros de pago, la posada, los encargos.
  2. **Barrio viejo** (noroeste): pobre, un laberinto; el contacto del Círculo de Ceniza.
  3. **Jardines y academia** (noreste): magos y estudiantes.
  4. **Muelles** (este): el lago y las barcas.
  5. **Barrio de los pueblos** (sureste): gente venida de las ciudades de los elementos, cada una con su manera de construir. Anuncia esas ciudades antes de que existan.
  6. **Talleres** (suroeste): la magia como oficio.
  7. **La Corona**: la plaza alta, el concejo y el manantial. Aquí irán también el rey, su castillo y la cámara del tesoro, y por toda la capital harán falta dos o tres sitios donde se le pueda matar (El funeral, `gremios-historias.md`).
- **El agua es la columna de la ciudad.** Nace en el manantial de la Corona y baja por tres canales, terraza a terraza. Abajo lleva los restos de magia de toda la ciudad, y eso acaba en la cloaca.
- **Alturas:** cada mapa usa tres terrazas (0 a 2); la Corona va por encima. Se sube por escaleras, se baja también saltando, y los canales se cruzan por puentes o conjurando.
- **Callejear:** casas de paso (entras por una terraza y sales en la de arriba), pasadizos bajo las casas, patios escondidos. La escalinata nunca está enfrente de la puerta, para que haya que callejear.
- **El secreto:** las calles y los canales dibujan un círculo de transmutación. A pie no se nota; se descubre en una maqueta, en el observatorio de la torre o en el mapa que se aprende. Debe tener historia propia, no la de Full Metal Alchemist.
- **La misión que une todo:** las farolas se apagan una a una, porque algo se bebe su magia desde abajo.
- **La cloaca:** tiene la forma de la ciudad, en anillos y radios, y baja hacia el centro mientras la ciudad sube (`capital/sewer.png`). Se baja desde todos los barrios y sirve de atajo. Cada barrio tira los restos de un elemento; donde se juntan dos corrientes sale el derivado (fuego y agua, vapor que levanta una compuerta). También puedes echar tú el que falta. El reto es qué mezclas, no por dónde va, para no repetir la Forja. El corazón está justo debajo de la Corona; el jefe, una masa de restos que cambia de elemento según de qué charca bebe.
- **Dinero:** hecho antes de tiempo (0.1, `docs/dinero.md`); lo que sigue es lo que se pensó entonces. Se gana con encargos y se gasta en carros, posada y libros de conjuros compuestos. Nunca equipo al azar ni de daño. **Cambio (23 de diciembre):** el dinero entra con el gremio de aventureros (`gremios.md`).
- **En duda:** una licencia para usar magia en la calle (la da el Alba; la falsifica la Ceniza).

## El primer barrio: la puerta y el mercado

![El barrio como está en el juego](capital/market.jpg)

Un mapa de 116 por 134 casillas (12 son el campo de fuera); la parte jugable es un tercio mayor que Stormcrag. Cambio del dueño sobre el primer plano: **el mercado va atravesado**, a lo largo de la terraza, y lo rodea una sola fila de casas.

**Hecho (v0.95):** 72 casas, 17 con interior y puerta (la posada, los establos, el cuartel, la torre de la campana, la lonja, los baños, cinco tiendas, tres viviendas, la casa de paso del mercado al patio escondido y la que sube la terraza por dentro). Muralla con torres, tres terrazas, gente que pasea y 19 vecinos con quienes hablar. Se entra por el camino del este del Alto. **Desde la v0.112 lo dibuja `tools/carto/city.py`**, que tiene el plano de toda la colina: cada barrio es una ventana de ese plano, y las casas miran a su calle (`capital-acabado.md`). Volver a sacar un barrio lleva unos dos minutos. Con las parcelas nuevas son unas 125 casas, las mismas 17 abiertas. **Desde la v0.113** cada una tiene su forma, su altura, su entrada y su trozo de atrás, y hay un patio de vecinos entre la puerta y la posada.

**Falta aquí:** los encargos, los carros de pago, bajar por la reja del patio, y guardias que actúen contra ti como en Hollowmere. Las dos avenidas están cerradas con estacas hasta que haya otro barrio al otro lado.

**Hecho después (v0.96):** la misión de las farolas (`capital-farolas.md`). Además, el lado norte ya no es un canal sino una avenida con árboles, bancos y farolas entre dos calles, y un seto al fondo. El patio de la reja está vallado de verdad: solo se entra por la casa junto a la torre de la campana.

**Pendiente de arte:** Hollowmere sigue con el tablón, el soporte de armas y el cartel de antes; se cambian cuando le toque su repaso (volver a dibujarlo cambia también sombras y árboles).

## Dos gremios más (dueño, 23 de diciembre; sin construir)

Aventureros, en este primer barrio, y artificieros, que son la Rueda de los talleres. Los artificieros aceptan a cualquiera; los aventureros, no a un mago malvado (cambio del dueño, 24 de diciembre), que tiene su propio gremio en el pueblo de los forajidos. Todo está en `gremios.md`.

## Orden

1. Puerta y mercado, con la misión de las farolas (diseño en `capital-farolas.md`).
2. Talleres: **el barrio está hecho (v0.99)**, para recorrerlo. Hechos también los cinco encargos (v0.100 a v0.108) y la misión (v0.111, `capital-silencio.md`). Falta la primera parte de la cloaca (`capital-cloaca.md`).
   - **Antes, dejar bien estos dos barrios** (dueño, 24 de diciembre): `capital-acabado.md`. El terreno y las casas giradas están (v0.112), las casas también (v0.113) y sus plantas de arriba (v0.114).
3. Barrio de los pueblos (plano aprobado: `capital-pueblos.md`). **Al construirlo se cambia también la losa de toda la ciudad** (abajo, «El suelo»).
4. Barrio viejo, con la base escondida.
5. Muelles.
6. Jardines y academia.
7. La Corona y el corazón de la cloaca.

## Pendiente: muros de contención (dueño, 23 de diciembre)

Dentro de la ciudad, los escalones de la colina serán muros de piedra labrada, no riscos. Va en el mismo pedido que las escaleras (comparación en `capital/walls.jpg`). Los edificios grandes, en su propio mapa: `capital-edificios.md`.

**Hoy hay caídas que no se ven:** el Cartógrafo cambia el muro por una cuesta donde pasa una calle, y el juego sigue tratándolo como borde. Son unos 165 tramos de una casilla entre los dos barrios. Se arregla al redibujar, con el muro como trazo que sigue el círculo de la terraza; `world/heights.gd` tendrá que entender bordes en curva.

**Piezas que ya están (Cartógrafo v1012):** el muro de terraza, `CARTO.strip('terraceWall', {path, branches, levels: 1|2, parapet, look: 'neat'|'rough', seed, px, shadow})`. El trazo es el borde de la caída, con el lado alto a la izquierda; devuelve lo que ocupan el remate y la cara, los machones, los contrafuertes y los sólidos (el pretil, bajo; los contrafuertes, altos). Las alturas siguen siendo nuestras. La boca de canal es `CARTO.stamp('terraceSpout', {w: 3.8–5.2, levels, look})`, con el lecho seco. La escalera como trazo ya está (v1013): `CARTO.strip('stairs', {path, w: 1–6, walls, material: 'stone'|'wood', seed})`, en cualquier ángulo y en curva; sube del primer punto al último y devuelve pie, cabeza, bordes y sólidos (los muretes). Para encajarla en un hueco del muro, los dos tramos terminan a `w + 2·murete + 0,12` el uno del otro (murete 0,25, o 0,15·w si es más estrecha), con el último punto sobre la línea del muro. Faltan las azoteas de ciudad (v1015).

**Pretiles** (dueño, 23 de diciembre): donde el muro tenga pretil no se puede saltar; donde no lo tenga, sí. Pretil solo en miradores y zonas ricas, para no quitar atajos. Hoy se salta desde cualquier borde.

## Pendiente: escaleras en diagonal (dueño, 23 de diciembre)

Las escaleras del Cartógrafo solo giran de cuarto en cuarto, y junto a un canal o una avenida en diagonal quedan como una caja recta (`capital/stairs-diagonal.jpg`). Está en el pedido `para-cartografo-capital-escaleras-y-casas.md` (en la carpeta del Cartógrafo, enviado el 23 de diciembre), con la azotea de ciudad. Los jardines y las casas con media terraza ya salen con piezas que existen (`capital/gardens.jpg`). Cuando lleguen, `world/heights.gd` tiene que admitir rampas en cualquier dirección: hoy solo conoce cuatro.

## Pendiente: casas con porche y casas en hilera (dueño, 23 de diciembre)

- **Porche de madera:** algunas casas no tendrán la puerta a ras de la calle, sino sobre una tarima con techo y uno o dos peldaños. En los muelles, el barrio viejo, los pueblos y las aldeas; en los barrios ricos, peldaños y rellano de piedra.
- **Casas que enganchan entre sí:** juntas de tejado, alturas distintas, casa de esquina, pasos por debajo y plantas que vuelan sobre la calle.
- Están en el punto 5 del mismo pedido, añadido el 23 de diciembre. El porche ocupa calle: se deja sitio al redibujar.

## El suelo: una piedra más clara (dueño, 31 de diciembre; sin hacer)

Los dos barrios construidos salen muy grises y oscuros. **Toda la capital pasa a una losa más clara y cálida,** del color de los bocetos: calles `#C2B7A2`, avenidas `#CEC2A6`, plazas `#D6CCB4`. Se busca o se pide la losa cuando se vaya a construir el barrio de los pueblos, y entonces se repintan también la puerta y los talleres. Hoy el suelo sale del adoquín (`cobble`) y de la losa `a` de `tools/carto/city.py`. Los muros de las terrazas tienen que seguir distinguiéndose del suelo.

## Dársenas redondas (dueño, 23 de diciembre)

Donde un canal llega al anillo de fuera hay una **dársena redonda**: los canales entran por su mitad, con un muelle alrededor, bancos, farolas y un puentecito en cada boca para dar la vuelta entera. La de los talleres está hecha (v0.99.1). Propuesto: repetirla en el barrio de los pueblos, simétrica a esta, y que la cloaca tenga un círculo igual debajo de cada una, en su anillo de fuera, como los nudos de un círculo de transmutación. Cada una con lo suyo en el centro: la de los talleres, fuente y barcazas; la de los pueblos, lavaderos.

## Pendiente: tejados, terrazas y jardines (dueño, 23 de diciembre; después de las farolas)

Idea del dueño:

- **Casas con terraza arriba y casas con jardín**, pedidas al Cartógrafo. En los pueblos, alguna terraza suelta o un mini huerto; en la ciudad, bastantes más.
- **Andar por los tejados**, más adelante: cofres en terrazas y partes altas, llegar a las almenas desde algún tejado, tirarse desde un barrio alto a los tejados del de abajo.
- **Robar:** un mago oscuro puede colarse por arriba en algunas casas y llevarse algo.

Propuesto por Claude, sin su visto bueno:

- Un tejado es una altura más: la casa de una terraza queda al nivel de la calle de la terraza siguiente. Desde arriba se pasa a él andando o saltando, con las alturas que ya hay.
- **Se anda por lo plano** (terrazas, azoteas, almenas). Los tejados inclinados resbalan hacia el alero, como el hielo; se cruzan, pero no se está en ellos.
- Se sube por escaleras de mano, por dentro de algunas casas, desde la terraza de arriba o con un conjuro (el géiser). Los huecos entre casas se cruzan con un impulso, un tendedero no: se ve cuáles están a tiro.
- El robo es daño a sabiendas, con karma y reputación solo si alguien te ve. Lo robado no es equipo: dinero, libros, runas.
- Difícil: en las casas que se abren, el tejado y el interior ocupan el mismo sitio, y hay que saber si estás encima o dentro. Las cerradas (56 de 73 en el primer barrio) no tienen ese problema: se empieza por ellas.
- El Cartógrafo ya tiene azotea almenada, pérgola con parra, tendedero, valla y banco de jardín. Falta pedir: azotea habitable sin almenas (con pretil, trampilla y escalera de mano), casa con media planta en terraza, tejado con buhardilla o tragaluz por el que colarse, jardín delantero y patio trasero con tapia, y huerto pequeño de casa. Todo pensado para ir pegado a otras casas y con el tejado aparte.

## Riesgos

- Abrir más de 400 casas amuebladas es mucho trabajo y memoria. Propuesta: en cada barrio se abren las que tienen algo dentro (unas 15 o 20); las demás, con la puerta cerrada, y algunas se podrán forzar cuando exista eso.
- Cada barrio necesita casas que no se repitan: hacen falta bastantes modelos del Cartógrafo, pensados para ir pegados unos a otros.

## Cuando se redibuje la capital

Lo que el Cartógrafo ya tiene hecho para ella, y que solo entra al volver a sacar los mapas (el barrio oeste y los talleres, de una vez; de paso Hollowmere, la cantera, la Subida y el segundo piso de las catacumbas, que usan los mismos suelos):

- **v1012 y v1013:** muros vestidos y escaleras en cualquier dirección. Antes hay que enseñar a `world/heights.gd` bordes curvos y rampas giradas, y la regla del pretil.
- **v1014, v1015, v1017 y v1019:** los suelos de plaza y de ciudad, sin repetirse (nota suya: `para-arcanum-v1019.md`).
- **v1016:** los tejados planos.
- **v1018:** grúa, farola (`fireLampPost`), barcazas y barca. Las nuestras (`work-crane`, `work-barge`, `work-barge-iron`, `work-rowboat`) enseñan aún el dibujo viejo: volver a pasar `tools/carto/workshops.cjs`.
- **v1020:** el porche de madera (`porchWood`: recto o en esquina, de 1 a 3 casillas, con tejadillo, barandilla y adornos) y la entrada de piedra (`stoneStoop`). `CARTO.roof(porche)` da el tejadillo, la tarima, los peldaños y los postes, para que el tejadillo se quite contigo debajo, y `CARTO.solids` ya los cuenta.
- **v1021:** último grupo de suelos y muros macizos redibujados, con los mismos códigos y casillas: roca maciza, muro de hielo, pantano y aguas, maderas y serrín. Entra solo al volver a pintar cada mapa (cinder, crag, gallows, quarry, rise, rime, marsh, capgate, hollowmere y workshops). Detalle en `para-arcanum-v1021.md`, en su carpeta.
- **v1022 y v1023:** las mujeres de frente, con pelo largo, y las enanas sin barba (para las magas). Y el porche con «Terraza» en vez de tejado: suelo de tablas a 2,7 m con barandilla, que es un suelo de nivel 1 al que se sube por una escala al lado. `CARTO.roof(o, doc)` da `roof: 'terrace'` y `terrace: {level, height, floor, squares, rails}`; hay que pasarle el doc para que la barandilla salga con sus huecos, y esa barandilla no va en `CARTO.solids` porque está arriba.
- **v1025:** los bordes irregulares (`blend: 1`): los suelos naturales se meten uno en el otro, entre dos construidos sale un bordillo fino (o un listón, si uno es de madera), y las losas con runa o escudo que quedarían cortadas salen lisas. Mirar ese bordillo donde se juntan calles, muelle y plaza; se quita por casilla con `bf` 2. Detalle en `para-arcanum-v1025.md`, en su carpeta.
- **Por llegar:** una terraza encima del porche y las casas en hilera.
