# El dinero

Diseño acordado con el dueño (25 y 26 de diciembre de 2026). La primera versión (0.1) está hecha; los números viven en `godot/data/purse_data.gd` y cómo funciona, en `godot/core/purse.gd`.

## Reglas

- **Una moneda.** Se llama «corona» de forma **provisional**: el nombre está escrito en un solo sitio (`PurseData.ONE` y `MANY`, y su traducción en `purse.csv`).
- **Cantidades fijas**, nunca al azar. No se pierde nada al morir.
- **Las criaturas no llevan dinero.** Solo puede llevarlo una cuya historia lo explique: duendes, ladrones, quien se lleva lo que brilla. Hoy ninguna; el nido de los halcones de Risco Tormenta es lo más parecido.
- **Los tesoros** (dueño, 28 de diciembre; sin construir; `tesoros.md`): cosas que se venden o se guardan, y que mucho después pueden contar con alguien.
- **Nunca se vende** daño, maestría ni runas. Ni equipo con números al azar.
- **Paga quien puede.** La cantera, poco hasta que vuelve a cortar piedra. A quien sacaste de un apuro le queda poco, te lo ofrece, y puedes decir que no (karma y buen nombre). Las decisiones oscuras pagan más: el trato con Rook son 150.
- **Una misión nueva paga con una línea** en `PurseData.PAY` (la prueba `purse data` falla si falta) y un cofre nuevo es una línea en `CHESTS`.

## Cuánto

| De dónde | Coronas |
|---|---|
| Bolsa perdida | 20 a 30 |
| Nido de los halcones | 50 |
| Cofre del maestro de una mazmorra (aparece al vencerlo) | 60 |
| Ahorros donde acaba el río (Aguaescarcha) | 80 |
| Caja de un campamento de forajidos, una vez | 40 |
| Agradecimiento de un apuro | 10 a 40 |
| Encargo de la capital | 60 |
| Contrato de un gremio de magos | 50 el Orden, 70 el Círculo |
| Misión | 20 a 120 |

## Pociones

Cantidades fijas, no porcentajes: así la de un pueblo se queda corta con el tiempo y hay motivo para buscar otra.

| Poción | Vida | Maná | Precio | Quién |
|---|---|---|---|---|
| Aguada | 25 en 5 s | 20 | 10 | Ysolde (Hollowmere); la del Círculo, Ilsabet |
| De botica | 80 en 3 s | 50 | 30 | Sefa, en el mercado de la capital |
| De alquimista | 180 en 1,5 s | 100 | 80 | **sin hacer**: el viejo alquimista (`maestros.md`) |

- Se llevan 3 de vida y 3 de maná, contando todas las clases, y hay 10 segundos de espera entre trago y trago. El botón usa primero la mejor.
- Q y R, o la cruceta arriba y abajo. Izquierda y derecha quedan libres para los artefactos que se usen.
- Ysolde solo tiene 3 cada vez y repone una vez al día (de juego), cuando pasa Odo: 5 y más baratas si lo salvaste de la niebla, 2 si se perdió.
- Donde te quieren cobran un 20 % menos. Quien te teme no te vende.

## En las tiendas

- **Suelas de fieltro** (Ines, 300): los forajidos no te oyen correr.

## Más adelante

La petaca (una poción más de cada), carros y barcas de pago, obras de tu aldea, materiales de los artífices, libros de conjuros compuestos, el perista de los ladrones, los contratos repetibles de los aventureros. El arte de la moneda, la bolsa, el nido y las pociones es provisional (`world/purse_art.gd`).

**Pendiente de vigilar:** las pociones hacen más fácil un juego que ya lo es; se mira junto con el repaso de la dificultad.
