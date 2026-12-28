# La gente de Hollowmere en el Cartógrafo (v1125)

Para cuando se monte la zona (`docs/zona-hollowmere.md`); sin exportar todavía. Cada uno son dos piezas: `npc<Oficio>Top` para el mapa y `npc<Oficio>Front` (con `face:'on'`) para el retrato.

| Oficio | Quién |
|---|---|
| `HmOldFisher` | Torben |
| `HmSmith`, `HmSmithBoy` | Gudrun, Hamo |
| `HmShopkeeper` | Osbert |
| `HmWidow` | Marta |
| `HmGuildAgent` | Iskra |
| `HmFarmer` | Wilf; con `sex:'f'`, Petra |
| `HmWellKeeper` | Alric |
| `HmStoneBuyer` | El comprador de piedra; su perro es la pieza `dog` |
| `HmRunaway` | Los cinco escapados: `race`, `sex`, `age:'young'` para la chica y `tcol` (red, blue, green, ochre) para la ropa prestada |

- **En la mano** (`hheld`): auto, none, lantern, coveredBasket, bucket, notebook, hammer.
- **Posturas nuevas, para cualquiera** (`wpose`): `stake` (`wvar` 1 mazo en alto, 2 al golpear), `dig` (`wvar` 1 clava la pala, 2 levanta tierra), `paint` (con `npose:'kneel'`).
- **Las demás:** quieto o andando, `wpose` idle o walk; sentado, `npose` sit; la rueda entre dos, `wpose` push; escondido, `npose` kneel y `wpose` cower; dormido, `npose` sleep.
- Tobin, Maren, Ysolde, Pell, Harl y Bram siguen con sus piezas de ahora (`tools/carto/people.cjs`).

## Las piezas de las misiones (Cartógrafo v1127)

- **Compuerta:** `hmSluice` (6×3, el marco; `parts().where` da `leaf`, `wheel` y `pushers`), `hmSluiceLeaf` (4.4×.5) y `hmSluiceWheel` (1.4×1). `stage` open (oxidada, hoja subida) o closed (arreglada, hoja bajada). Los que la giran, `wpose` push.
- **Dique:** `CARTO.strip('hmDike', {path, state})`, de 1,5 de ancho: earth, stakes, half, breached (la tierra sale a la izquierda del trazado), steel, roots, sand.
- **`hmWendelBoat`** (1.7×4): buried u open. **`hmElevenStone`** (.5): `stage` 1 a 11, y `parts().light` dice dónde va `hmStoneLight` (.3). **`hmGroundLantern`** (.3): lit u out.
- Sin agua ni halos pintados.

## Campamento de viajeros (Cartógrafo v1128, para los cinco campos)

- `CARTO.stamp("tcGround", {w, h, stage, tcr})`: suelo pisado, de 2 a 16 por lado; `stage` grass, ash o mud; `tcr` ruts o none.
- `tcBigFire` (2.5): out o laid. `tcLogSeat` (2×.5), con tres plazas en `where().seats`. `tcTrough` (2×.6): water o empty.
- `CARTO.strip("tcHitch", {path})`: postes para los animales, de 0,4 de ancho.

## Vistas de frente (Cartógrafo v1130; final)

En su carpeta `encargos/arcanum-hollowmere-frente/` (`README.md`; `node src/export.mjs out` las vuelve a sacar): capas en webp a ×1,5 y un json de cajas por escena.

- `hollowmere-board` (1920×1200): pared y tablón, cuatro clases de papel con su clavo, sus sitios (`board-slots`), las cajas de texto y la del retrato del «se busca». Debajo de cada papel queda el clavo con un trozo roto.
- `osbert-notebook` (1920×1200): mostrador, libro con dos páginas en blanco, la hoja que pasa, tachones, y un tachón suelto (`strike`) para lo que escriba el juego. Hay que saltarse las líneas de `notebook-taken-lines`.
- `well-stone` (1200×600): piedra limpia y musgo encima; el centro de cada una de las siete cabezas en `well-stone-seats`.
