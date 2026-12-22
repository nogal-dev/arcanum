# La capital

Diseño en marcha (23 de diciembre). **Construido (v0.95): el primer barrio, la puerta y el mercado, para recorrerlo.** El nombre está por decidir. Medidas y sitios son bases, no lo definitivo.

![Los seis barrios, a escala con Hollowmere y Stormcrag](capital/size.png)

## Decidido por el dueño

- Es la capital del mundo, al lado de la torre del gremio de la luz. La diseñamos nosotros, como las mazmorras; del Cartógrafo salen piezas, no la ciudad.
- Forma: **la colina en anillos**.
- **Grande de verdad:** un mapa grande en el que también se juega, con muchas casas, misiones y cosas que hacer. Se hace por secciones.
- Misiones, secundarias, secretos y una mazmorra de alcantarillado debajo.

## Propuesto (falta su visto bueno)

- **Tamaño:** unas 260 casillas de lado a lado (un minuto andando en línea recta, bastante más por las calles) y unas 75 casas por barrio, más de 400 en total.
- **Seis barrios y la Corona, siete mapas.** El dueño habló de cuartos; en sextos cada mapa cabe entero, y los límites ya existen: tres canales y tres avenidas que salen del centro.
  1. **Puerta y mercado** (oeste): el camino a la torre, los carros de pago, la posada, los encargos.
  2. **Barrio viejo** (noroeste): pobre, un laberinto; el contacto del Círculo de Ceniza.
  3. **Jardines y academia** (noreste): magos y estudiantes.
  4. **Muelles** (este): el lago y las barcas.
  5. **Barrio de los pueblos** (sureste): gente venida de las ciudades de los elementos, cada una con su manera de construir. Anuncia esas ciudades antes de que existan.
  6. **Talleres** (suroeste): la magia como oficio.
  7. **La Corona**: la plaza alta, el concejo y el gran depósito de agua.
- **El agua es la columna de la ciudad.** Viene de la montaña de la torre por un acueducto, llega a la Corona y baja por tres canales, terraza a terraza. Abajo lleva los restos de magia de toda la ciudad, y eso acaba en la cloaca.
- **Alturas:** cada mapa usa tres terrazas (0 a 2); la Corona va por encima. Se sube por escaleras, se baja también saltando, y los canales se cruzan por puentes o conjurando.
- **Callejear:** casas de paso (entras por una terraza y sales en la de arriba), pasadizos bajo las casas, patios escondidos. La escalinata nunca está enfrente de la puerta, para que haya que callejear.
- **El secreto:** las calles y los canales dibujan un círculo de transmutación. A pie no se nota; se descubre en una maqueta, en el observatorio de la torre o en el mapa que se aprende. Debe tener historia propia, no la de Full Metal Alchemist.
- **La misión que une todo:** las farolas se apagan una a una, porque algo se bebe su magia desde abajo.
- **La cloaca:** se baja desde todos los barrios y sirve de atajo. Cada barrio tira los restos de un elemento; donde se juntan dos corrientes sale el derivado (fuego y agua, vapor que levanta una compuerta). También puedes echar tú el que falta. El reto es qué mezclas, no por dónde va, para no repetir la Forja. El corazón está justo debajo de la Corona; el jefe, una masa de restos que cambia de elemento según de qué charca bebe.
- **Dinero:** entra con los carros. Se gana con encargos y se gasta en carros, posada y libros de conjuros compuestos. Nunca equipo.
- **En duda:** una licencia para usar magia en la calle (la da el Alba; la falsifica la Ceniza).

## El primer barrio: la puerta y el mercado

![El barrio como está en el juego](capital/market.jpg)

Un mapa de 116 por 134 casillas (12 son el campo de fuera); la parte jugable es un tercio mayor que Stormcrag. Cambio del dueño sobre el primer plano: **el mercado va atravesado**, a lo largo de la terraza, y lo rodea una sola fila de casas.

**Hecho (v0.95):** 72 casas, 17 con interior y puerta (la posada, los establos, el cuartel, la torre de la campana, la lonja, los baños, cinco tiendas, tres viviendas, la casa de paso del mercado al patio escondido y la que sube la terraza por dentro). Muralla con torres, tres terrazas, gente que pasea y 19 vecinos con quienes hablar. Se entra por el camino del este del Alto. Lo dibuja `tools/carto/capital.py`, y el plano entero está en ese archivo: cambiarlo y volver a sacarlo lleva un minuto.

**Falta aquí:** la misión de las farolas (las del norte ya están apagadas y el farolero lo cuenta), los encargos, los carros de pago, el acueducto por encima de las calles, bajar por la reja del patio, y guardias que actúen contra ti como en Hollowmere. Los puentes y la avenida están cerrados con estacas hasta que haya otro barrio al otro lado.

## Orden

1. Puerta y mercado, con el principio de las farolas.
2. Talleres y la primera parte de la cloaca.
3. Barrio viejo.
4. Muelles y barrio de los pueblos.
5. Jardines y academia.
6. La Corona y el corazón de la cloaca.

## Riesgos

- Abrir más de 400 casas amuebladas es mucho trabajo y memoria. Propuesta: en cada barrio se abren las que tienen algo dentro (unas 15 o 20); las demás, con la puerta cerrada, y algunas se podrán forzar cuando exista eso.
- Cada barrio necesita casas que no se repitan: hacen falta bastantes modelos del Cartógrafo, pensados para ir pegados unos a otros.
