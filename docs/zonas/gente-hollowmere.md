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
