# El tiempo y el día y la noche

27 de diciembre. **El día y la noche están en el juego (v0.172); el tiempo, sin construir.**

**Tiendas (dueño, 28 de diciembre):** de día las hay en todas partes. De noche cierran casi todas. En un pueblo, si vende alguien, es alguien de mala fama en una esquina. En la capital quedan varias abiertas, solo donde tiene sentido, y en las ciudades grandes que vengan, según su tamaño y cómo sean. Nunca todas abiertas: para comprar siempre puedes esperar a la mañana.

**Queda por hacer de la noche:** las criaturas que solo salen de noche (se proponen aparte), un secreto que solo se vea a oscuras y sombras que giren con el sol (medir antes en una zona).

## Lo que quiere el dueño

- **Un plan del tiempo zona por zona,** sin que cada zona tenga uno solo. En cada sitio puede pasar todo lo que tenga sentido, y un mismo tiempo puede darse en muchos sitios.
- **Lo único que no pasa es lo que no tiene sentido:** nieve en el desierto, una tormenta de arena en un glaciar.
- **Un ciclo de día y noche.** Las misiones que son de noche se hacen de noche, y puedes **esperar unas horas** en una hoguera o en ciertos sitios hasta que llegue.
- **De noche y de día no salen las mismas criaturas,** y cambian más cosas por el estilo.
- **La noche dura casi lo mismo que el día,** igual un poco menos. Y 20 minutos el ciclo entero es poco: parecería que cambia demasiado rápido. Tampoco una hora.
- **De noche se ve, pero no como de día:** menos lejos, y algunas cosas peor. Si se viera igual, conjurar luces no serviría de nada.

## Lo que ya hay en el juego

- **La oscuridad de las misiones de noche** ya funciona: luces que alumbran de verdad y sombras que te esconden (`world/night.gd`). Hoy la enciende cada misión por su cuenta.
- **Un día son 40 minutos de juego** (`KarmaData.DAY`; hasta la v0.171 eran 20). Con eso va lo que se sabe de ti, lo que pasa «días después», las tiendas y la sopa de La Calma.
- **Lluvia y tormenta,** hechas para la misión del Risco del Vendaval, y su niebla y sus rachas. La niebla y la marea de la marisma.

## Propuesta de Claude, por hablar

### El día

- **Un ciclo de 40 minutos** (aprobado por el dueño, 27 de diciembre): 18 de día, 3 de atardecer, 16 de noche y 3 de amanecer. Se cambia probando.

| Juego | Ciclo entero |
|---|---|
| Minecraft | 20 minutos (10 de día, 7 de noche) |
| Terraria | 24 (15 de día, 9 de noche) |
| Zelda: Tears of the Kingdom | 24 |
| Red Dead Redemption 2 | 48 |
| Skyrim | 72 |
| The Witcher 3 | 96 |

  Los de 20 a 24 son de construir o de ir a saltos; los de mundo grande con misiones, como este, van de 48 para arriba. Con 40 da tiempo a hacer algo entero de día o de noche, y en una tarde de juego ves varios. (Buscado el 27 de diciembre, en guías y wikis.)
- **«Días después» no se alarga solo.** El juego cuenta un día cada 20 minutos (`KarmaData.DAY`). Si pasara a 40, todo lo que tarda días tardaría el doble: se repasa cada caso, aunque ahora se podrá esperar.
- **Cuánto se ve de noche:** cerca de ti, bien; a media pantalla, los bultos y el terreno, sin detalle; más lejos, solo lo que tenga luz. Los caminos y las paredes se distinguen siempre. Una luz tuya te devuelve casi la vista del día a su alrededor, y también hace que te vean.
- **La noche de las misiones,** más negra, se queda para ellas y para las mazmorras.
- **Esperar:** junto a una hoguera encendida, en una cama o en una posada. Eliges amanecer, mediodía, atardecer o noche, y ves pasar el cielo. No con enemigos cerca ni en mitad de una misión. **Los claros de viajeros,** que ya van en todas las zonas, son el sitio natural: así no hace falta saber fuego.
- **Esperar cuenta como tiempo de verdad:** lo que se sabe de ti sigue viajando, las tiendas se llenan y lo de «días después» llega.
- **En una misión de noche, la noche espera** (dueño, 27 de diciembre): el reloj sigue, y si llega la hora de amanecer y no has terminado, la noche se alarga hasta que acabes. Con noches largas casi nunca hará falta, y cuando pase se notará poco: de 20 minutos a 30, no de 7 a 30.
- **Las que ya están hechas** ponen el reloj de noche al empezar. Las que ahora hacen que se haga de noche porque sí pasan a pedirte que vuelvas de noche o a dejarte esperar allí mismo, si encaja con lo que cuentan.
- **Dentro de una mazmorra no se nota,** pero al salir ha pasado.

**Qué cambia de noche:**

| | De día | De noche |
|---|---|---|
| **Criaturas** | Las de siempre | Unas duermen y otras salen. Un par por zona que solo se ven de noche, y no por eso más fuertes |
| **Gente** | En la calle y trabajando | En casa o en la taberna. Pocos paseantes y luz en las ventanas |
| **Lo que necesitas** | Tiendas y encargos abiertos | Casi todas cerradas; unas pocas abiertas en la capital |
| **Forajidos** | Ven lo que tienen delante | Solo lo que ilumina una luz, como ya hacen en las misiones |
| **Tu magia** | | La luz que conjuras sirve para algo fuera de las mazmorras |
| **Secretos** | | Alguno que solo se ve a oscuras: algo que brilla, una luz donde no vive nadie |

### El tiempo

- **Cada zona tiene su lista,** con lo que pasa a menudo, lo que pasa a veces y lo que no pasa nunca. Lo que toca cambia una o dos veces al día, y a menudo no hay nada: si siempre pasa algo, deja de notarse.
- **Viene de algún sitio:** el tiempo se mueve de una zona a la de al lado. Si llueve en la marisma, puede que luego llueva en Hollowmere, y desde un mirador se ve venir.
- **Avisa antes de cambiar:** se nubla, se levanta aire, la gente mira arriba y recoge.
- **Cambia la magia un poco,** con la regla de `entorno.md`: con lluvia, el fuego dura menos en el suelo y el rayo salta más entre los mojados.
- **Nunca te hace esperar para algo obligatorio.** Si hace falta lluvia, vale otra cosa, como echar tú el agua. Un secreto sí puede pedirla.
- **Lo que tú cambias manda.** Mientras el ave siga atada, en su camino hacia el este no llueve y en el resto del interior llueve poco (`mundo.md`).

| Zona | A menudo | A veces | Nunca |
|---|---|---|---|
| **Hollowmere, la campiña y los llanos** | Sol, nubes, lluvia | Niebla al amanecer, tormenta, viento; nieve, muy rara | Tormenta de arena |
| **La cantera y el camino de la piedra** | Sol, nubes, viento con polvo | Lluvia, que llena el foso; niebla | |
| **La marisma** | Niebla, lluvia | Sol, tormenta con mar brava, viento | Tormenta de arena |
| **El camino de ceniza** | Ceniza cayendo, calima | Sol. Lluvia y tormenta, solo si sueltas al ave | Nieve |
| **El Risco del Vendaval** | Nube, viento, sol arriba | Nieve en lo alto, granizo. Lluvia y tormenta, con el ave suelta | Tormenta de arena |
| **Rimewater y el glaciar** | Nieve, sol frío, viento | Ventisca, niebla helada, luces en el cielo de noche. Lluvia, solo al pie | Tormenta de arena |
| **El salar del rayo** | Tormenta | Lluvia, nubes; un claro raro, con el cielo en el espejo | Nieve |
| **El bosque de la planta** | Lluvia, sol entre las copas | Niebla, tormenta, viento que tira hojas | Tormenta de arena |
| **El desierto** | Sol fuerte, viento con arena | Tormenta de arena, noches muy frías. Lluvia, rarísima, y solo con el ave suelta | Nieve |
| **La costa del norte, el golfo y la de los pozos** | Viento, sol, nubes | Lluvia, tormenta, bruma. En los pozos, arena que llega del desierto | |
| **El anillo de la tierra** | Nubes, sol | Lluvia, nieve en las cumbres | |
| **Las tierras del acero** | Nubes, humo cuando la ciudad está cerca | Lluvia, que oxida; viento con óxido | |
| **La costa del vapor** | Vapor, lluvia caliente | Ceniza, tormenta | Nieve |
| **El bosque de la horca** | Niebla, nubes | Lluvia, tormenta; sol, poco | Tormenta de arena |
| **La Estrella Hueca** | Quieto, sin viento | Por pensar: que no se parezca a nada de lo demás | |

La capital tiene el tiempo de su campiña. Las ciudades que tienen techo o no lo necesitan (la del agua, la parte enterrada de la tierra) no tienen, y la isla del viento tiene el de la zona por la que pasa.

### Lo que hay que vigilar

- **Las sombras sí pueden moverse con el sol** (lo vio el dueño, 27 de diciembre; prueba en `tiempo-sombras.jpg`). El Cartógrafo ya las calcula, con ocho direcciones y tres alturas del sol, y cambia también el lado iluminado de los tejados. Hoy no se mueven porque de cada mapa se saca **una sola imagen, ya con sus sombras pegadas.** Habría que sacarlas aparte:
  - **El mapa sin sombras,** y encima una capa de sombras por cada momento: mañana, mediodía y tarde, como mínimo. El juego pasa de una a otra poco a poco. Nublado o de noche, se apagan.
  - **Hollowmere** sale directamente del Cartógrafo. **La cantera, la marisma, la ceniza, el Risco y la capital** los montan herramientas nuestras, que ponen ellas mismas la sombra de casas y paredes, siempre hacia el mismo lado: hay que enseñarles a hacerlo en cada dirección.
  - **Por medir:** cuánto ocupan esas capas y cuánto cuesta dibujarlas. La prueba en una zona lo dirá.
- **Las misiones ya hechas** cuentan con que siempre es de día. Habría que repasarlas todas: quién está en la calle, qué se ve, qué dicen.
- **El rendimiento:** no se ha probado la oscuridad con luces en un sitio lleno de gente, como la capital.
- **Las tiendas y los premios de una vez al día** se podrían sacar esperando una y otra vez. Los que importan tendrían que contar de otra manera.

### En qué orden

1. **La prueba en Hollowmere** (aprobada, 27 de diciembre; cuando se termine el Risco del Vendaval):
   - el reloj de 40 minutos y el color de cada hora;
   - las sombras que giran con el sol, en capas aparte del mapa, y se apagan de noche;
   - la noche, con lo que se ve cerca y lejos, las ventanas y las farolas encendidas, y que una luz conjurada sirva;
   - esperar unas horas en una hoguera;
   - en F1, saltar a cualquier hora y acelerar el reloj;
   - medir cuánto ocupan las capas y cuánto cuesta dibujarlas, también en un mapa grande.

   Las misiones y los demás mapas no se tocan hasta ver si convence.
2. **El ciclo en todas,** con la gente y las criaturas de noche, y el repaso de las misiones.
3. **El tiempo,** empezando por lluvia y niebla, que ya están medio hechas.
4. **Lo que depende de ello:** secretos, criaturas de noche y cambios en la magia, con cada zona.

**Cuanto antes se haga la prueba, mejor:** cada zona nueva que se construya sin contar con la noche es otra que repasar luego.
