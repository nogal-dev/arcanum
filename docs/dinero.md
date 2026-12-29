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

## A quien le entra dinero, se le nota (aprobado por el dueño, 29 de diciembre; sin montar)

Quien cobra de ti a menudo no sigue viviendo igual de mal. Empezó con quienes mandan cosas a tu pueblo (`asentamiento.md`, «Tu dinero les monta el negocio») y vale para toda la gente a la que pagas.

- **Un solo cambio por persona,** a la vista, una vez y para siempre. Ella te lo dice, una vez.
- **Puede beneficiarte un mínimo** (dueño): lo justo para que se vea que es mejor, nunca tanto que haya que buscarlo. Pasa solo, por usar a esa gente. **Nada lo anuncia de antemano,** ni barra ni marca: si a unos les pasa y a otros no, también está bien.
- **A los contratados,** del orden de 5 más de vida o uno más por golpe (dueño: «de 14 a 16 pasa a 15 a 16»). En el juego sus cifras van en proporción, así que es un 5 %.

Quiénes y qué, propuesta:

| Quién | Cuándo | Qué se ve | Qué cambia |
|---|---|---|---|
| **Hobb** | 5 días contigo | Un escudo nuevo | 5 % más de vida |
| **Lisbet** | 5 días | Un arco nuevo | 5 % más de daño |
| **Brida** | 5 días | Un peto sin abolladuras | 5 % más de vida |
| **Gorm** | 5 días | La maza con cabeza nueva | 5 % más de daño |
| **Bastian** | 5 días | Un maletín de cuero | Cura un 19 % en vez de un 18 % |
| **Ysolde** | 10 pociones | El estante lleno | Una poción más cada vez |
| **Sefa** | 10 pociones | Un toldo y una balanza nueva | 2 coronas menos por poción |
| **El perista** | 5 pociones | Una puerta con cerrojo | Tiene una más |
| **Rusk** | 10 viajes | Un coche nuevo, con techo | Te echas la siesta en el viaje, en vez de ir atento al camino: bajas descansado y andas y corres un 5 % más deprisa durante 10 minutos (la siesta es del dueño; el 5 %, propuesta). Otro viaje vuelve a contar los 10, no suma |
| **Ines** | Al comprarle las suelas | Otro maniquí en la tienda | Nada |

- Para quien está en tu grupo cuentan todos los días que venga, también los que no cobra.
- Quien venda o cobre algo nuevo debería traer su línea en esta tabla.

## Más adelante

La petaca (una poción más de cada), carros y barcas de pago, obras de tu aldea, materiales de los artífices, libros de conjuros compuestos, el perista de los ladrones, los contratos repetibles de los aventureros. El arte de la moneda, la bolsa, el nido y las pociones es provisional (`world/purse_art.gd`).

**Pendiente de vigilar:** las pociones hacen más fácil un juego que ya lo es; se mira junto con el repaso de la dificultad.
