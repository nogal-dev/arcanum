# Para el Cartógrafo: piezas para la marisma salada (de Arcanum, 24 de diciembre)

La segunda zona de fuera que se hace de nuevo, detrás de la cantera. Una marisma junto al mar por la que sube y baja la marea: con el agua baja se anda por el barro, con la alta se va en barca. Un pueblo sobre pilotes, unas salinas rosas, un bosque ahogado, un faro, unos acantilados con su cueva y una biblioteca hundida al fondo.

**Solo piezas sueltas.** El mapa, las escenas, el agua, la marea, las olas y la niebla se montan en Arcanum. No corre prisa: va después de la cantera.

**Para ver de qué hablo:** el plano, en `C:/Users/Nogal/Documents/ClaudeCode/Arcanum/docs/zonas/marisma-plano.png`.

**Como siempre:** vista recta desde arriba, suelo transparente alrededor de cada pieza, lo que se mueve en su propia imagen y sin su sombra, sin halos pintados (la luz la pone el juego). Medidas en casillas y orientativas. **Reutilizar, adaptar o hacer nuevo lo decidís vosotros, pieza a pieza;** en cada una digo cómo tiene que verse y qué he visto que ya se le parece.

**Una cosa propia de esta zona: el agua sube y baja.** Lo que está siempre en el agua lo dibujo yo encima o debajo de ella, así que **no pintéis agua, espuma ni reflejos** en ninguna pieza. Lo que se moja y se seca lleva una marca oscura y algo de alga hasta donde llega la marea.

**Aspecto general:** no todo marrón. Barro gris violáceo, juncos dorados, sal rosa y blanca, madera gris de años a la intemperie, y el azul del hielo solo donde está la Bruja.

**Ya lo tengo y no hace falta:** `longPier`, `gangplank`, `rowboat`, `btFishing`, `btBarge`, `btSunk`, `ptBoatBeached`, `ptLobsterPots`, `ptNetDry`, `fishingNet`, `ptBarrelsRope`, `ptBuoy`, `anchor`, `lilyPads`, `willowTop`, `hollowLog`, `sandbags`, `sacks`, `ropeCoil`, `churchBell`, `iceFloe`, `iceSpire`, `ckStairs`, `trSunkCart`, `spyglass`, `wheelbarrow`, `runeChest`, y las casas con sus tejados.

## 1. La tierra y el agua

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| Barro de marea | Suelo grande, con semilla | — | El fondo que queda al bajar el agua: ondulado, con surcos finos, agujeritos de gusanos y brillo húmedo. Se ve muchísimo de una vez, así que **no se le puede notar la repetición**. El suelo de barro (`v`) es barro de camino. |
| Pared de acantilado de mar | Tira de 8, caídas de 1 a 3, con semilla | Normal; con la banda de marea al pie | Hermana de la pared de cantera que ya pedí, pero gastada por el mar: roca clara en capas, hierba que cuelga del borde, y abajo la franja oscura con lapas y algas. La doblo yo siguiendo la orilla: **sin costura y sin nada pegado a los extremos**. `wSeaCliffs` es del mapa del mundo. |
| Boca de cueva al pie | 3 a 4 de ancho, en esa pared | — | Un arco bajo y ancho, gastado por el agua, con el suelo de arena entrando. |
| Repisa | 3×3 | — | Donde acaban los escalones: un saliente de roca mojada pegado a la pared. |
| Bufadero | 2×2 | — | Un agujero entre roca y hierba, de borde liso por el agua, muy negro. El soplo lo pongo yo. |
| Paredes de cueva marina | Como las de la mina | Normal; mojada | Más redondas y claras que las de la mina, con la misma franja de marea. |
| Charca de la cueva | 1,5 a 3 | Tres formas | Borde de roca con lapas y anémonas; el agua, vacía. |
| Carrizo | Matas de 1 a 2,5 | Cuatro formas; **las puntas, aparte** (van por encima de la gente); tumbado | Juncos más altos que una persona, dorados, con el penacho arriba. Hay miles y te escondes dentro. Vistas desde arriba, las hojas salen del centro. |
| Pared de juncos | Tira, 2 de fondo | Cerrada; abierta | Tapa un canal. De lejos parece carrizo como el demás. |
| Árboles ahogados | 2 a 4 | Cuatro formas | Muertos, grises, sin hojas, con musgo colgando y raíces al aire. `deadSnag` está dibujado de lado: estos, desde arriba. |

## 2. La calzada y el pueblo

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| Calzada de tablas | Tira curva, 3 de ancho | Entera; vencida (tablas torcidas); rota (con hueco) | Pasa un carro. Madera gris sobre pilotes que asoman por los lados. `longPier` es de 1 y recto. |
| Sus pilotes | Sueltos, 0,5 | Normal; helado; partido | El helado lleva un manguito de hielo azul que lo sujeta: es la pista de toda la misión. |
| Tablas levantadas | 2×1 | — | Un hueco en la calzada por el que se ven los pilotes de debajo. |
| Plataforma sobre pilotes | Cualquier rectángulo, hasta 12×10 | Entera; con una esquina hundida | El suelo sobre el que va cada casa del pueblo, con postes en el borde y escalera al agua. La casa la pongo yo encima con vuestro sistema. |
| Losas de la calzada vieja | Tira, 3 de ancho | Entera; con huecos | Piedra antigua hundida en el barro, con algas, cada losa a su altura. |
| Campana del pueblo | 1,5×1 | Marco y campana, aparte | Avisa de la marea. Quizá `archiveBell` en madera. |
| Muelle con norays | 2×4 | — | Donde se ata la barca. |

## 3. Las barcas

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| La barca del jugador | 1,7×3,6 | **Casco vacío, pértiga y farol, por separado;** a flote y varada | Fondo plano, como las de verdad de marisma. Dentro va una persona de pie, y a veces dos: sitio despejado en el centro. |
| Barco de la costa | 4×10 | Vela recogida; vela puesta, aparte | El que hace de viaje rápido. Mirad si vale `btSloop` más grande. |
| Barco de los contrabandistas | 3×8 | Vela recogida | Oscuro, sin nombre. Puede ser el anterior con otro color. |
| El naufragio | 5×12 | **Casco sin proa,** varado; el mismo, a flote | Costillas a la vista por un lado. Le falta justo la proa, con el corte irregular: la lleva puesta el cangrejo (apartado 8). |

## 4. Las salinas

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| Borde de balsa | Tira, 0,8 de ancho, con cruces | Entero | Caminito de barro pisado con tablas a los lados. Forma una cuadrícula. |
| Compuerta de balsa | 1×0,8 | Cerrada; abierta | Una tabla que se levanta. |
| Costra de sal | Suelo, con semilla | Blanca; rosa; rosa fuerte | Lo que queda al secarse el agua. Va con el nivel que yo ponga: sin bordes propios. |
| Montones de sal | 1×1 y 2×2 | Tres formas; a medias | Conos blancos. Tienen que verse desde lejos. |
| Carro de sal | 2×3 | Cargado; vacío | Quizá `quarryCart` con otra carga. |
| Rastrillo de salinero | 0,3×1,6 | — | Largo, con la pala ancha de madera. Se lleva en la mano. |
| Dique | Tira, 2 de ancho | Entero; **roto** (hueco de 3) | Tierra, piedra y estacas contra el mar. |
| Tapón del dique | 3×2 | Con sacos; de tierra, arena, hielo, acero y raíces | Lo que cierra el hueco, según el elemento del jugador. Quizá salgan de los puentes y arreglos que ya hicisteis. |

## 5. El faro y los contrabandistas

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| El faro | 6×6 | Torre y cúpula; **la lente, aparte** | `ptLighthouse`, más grande y sin el halo pintado. La lente, apagada y encendida, porque gira. |
| Cajas de contrabando | 1×1 | Cerrada; abierta con botellas; **abierta con cadenas y argollas** | Las tres iguales por fuera. La última es la que delata a esa gente. |
| Lona sobre bultos | 3×2 | Puesta; apartada | — |
| Pértiga con farol | 0,4×2,5 | Encendida; apagada; clavada en el barro | La luz amarilla con la que engañan a los carros. |

## 6. La iglesia hundida y la ermita

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| Campanario | 4×4 | Con la campana dentro; vacío | Lo que asoma del agua: el tejado reventado y las vigas. |
| Muros de la nave | Tramos de 3 | Tres, y un arco caído | Muñones de piedra con alga hasta media altura. Quizá alguno de `ru…`. |
| La campana hundida | 1,6 | Con algas; con cuerdas y toneles atados; limpia | Se saca flotando: los toneles, aparte. Quizá `churchBell` como base. |
| Espadaña de la ermita | 3×1,5 | Vacía; con la campana | Donde se cuelga al final. |
| Orilla de roca | Tira | — | El borde del islote de la ermita. |

## 7. El Archivo, desde fuera

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| Tejados que asoman | 10×6 y 6×4 | Dos | Pizarra azulada, hundida a trozos, con algas en la parte baja. El mismo sitio que ya hicisteis por dentro. |
| La torre redonda | 7×7 | — | La parte más alta, con el tejado redondo entero. |
| La ventana | 2×2 | Cerrada; abierta | Por ahí se entra a la mazmorra: un alero con su ventana, y sitio para una persona delante. |

## 8. El cangrejo de la cueva

Un cangrejo ermitaño enorme que lleva de concha **la proa que le falta al naufragio**.

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| Cuerpo | Unas 3,5 de ancho | **Cuerpo, cada pinza y cada pata, aparte;** entero y magullado | Lo mueve el juego. Una pinza, mucho más grande que la otra. |
| Concha: la proa | 4×5 | Puesta; vacía | Se reconoce la proa: tablas, ancla y medio nombre. |
| Concha: el casco | Es el naufragio | — | Si el jugador se lo lleva, se muda a él. Que el cuerpo encaje en las dos. |
| Cangrejos pequeños | 0,8 | Tres: con un farol, con un cubo, con un casco | Enseñan la costumbre antes de ver al grande. Dos posturas al andar. |

## 9. La Bruja y su casa

| Pieza | Tamaño | Partes y estados | Cómo tiene que verse |
|---|---|---|---|
| **La Bruja** | Persona | Abajo, con las posturas | No es la bruja de cuento de `npcWitchTop` (sombrero de pico, morado, bola verde): ropa de viaje azul y blanca, gastada, y el pelo recogido. |
| Su farol | 0,4 | Encendido (azul); apagado | Lo lleva en la mano. |
| Pinchos del cerco | 1×2 y 1,5×3 | Tres; romos y rotos | Hielo tumbado que apunta hacia fuera. `iceSpikes` está de frente. |
| Su casa, quemada | 8×7 | — | La entera la monto yo. La quema ella con fuego azul y frío: vigas negras con escarcha encima. |
| El plano de la calzada | 2×1,5 | — | Sobre la mesa: el trazado, con fechas y tramos tachados. |
| Cosas de los perdidos | Estante de 3×0,8, y sueltas | Lleno; con huecos | Botas, un sombrero, una pipa, cada una con su etiqueta. Secas y bien puestas. |

## 10. La gente

Con el sistema nuevo de cosas en la mano, que nos ha gustado mucho.

- **Salineros,** cuatro distintos: descalzos, sombrero de paja ancho y rastrillo.
- **Barqueros,** tres, con pértiga. Uno sale mucho: **perdió a su hermano y odia a la Bruja, hasta que es él quien la saca del mar.**
- **El farero,** mayor, con chaquetón.
- **Monjes,** tres: quizá `npcMonkTop`, con el hábito azul gastado y sin el rosario.
- **El jefe de los contrabandistas:** bien vestido, amable, sin pinta de bandido. Sus hombres pueden ser `npcSailorTop` sin la camiseta de rayas, o los bandidos que ya hay con ropa de mar. `npcPirateTop` es demasiado de cuento.

**De frente (retrato):** la Bruja, el barquero, el farero, el jefe y un monje.

**Posturas, desde arriba:**

- quieto y andando (tres);
- remando con la pértiga, de pie (dos), sin barca debajo;
- rastrillando (dos);
- con un saco a cuestas;
- **la Bruja:** lanzando con los dos brazos, cayendo, flotando y sentada sin fuerzas;
- **el barquero sacándola del agua,** los dos juntos;
- **el farero** sujeto por dos hombres, y con las manos atadas.

## 11. Los artefactos, para lo último

Objetos que el jugador se lleva de esta zona y verá de cerca, a unos 200 px: una campanilla de mano, un farol negro que se traga la luz, un trozo de lente de faro, un amuleto de escarcha, una cuerda con un nudo helado y una caracola.

## Orden que me viene bien

1. La tierra y el agua, y la calzada y el pueblo: con eso se monta el mapa.
2. Las barcas y las salinas.
3. La gente, la Bruja y su casa.
4. El faro, la iglesia y el Archivo desde fuera.
5. El cangrejo.
6. Los artefactos.

Lo que veáis de otra manera, decidlo antes de dibujarlo.
