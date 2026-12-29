# Qué conecta con qué

Idea del dueño (29 de diciembre): un índice de todo lo que hay en el juego y de cómo una cosa afecta a otra, para no contradecirnos y no tener que buscarlo en el código. **Regla suya: lo nuevo siempre tiene que estar aquí, y si no está, las pruebas fallan.**

Está todo lo que hay en el juego (29 de diciembre). `por-apuntar.txt` era la lista de lo que faltaba, y no puede volver a crecer.

## Usarlo

```
node tools/conexiones.mjs wystan             todo lo que toca a alguien o a algo
node tools/conexiones.mjs si mision:witch    qué se mueve detrás si lo cambias, hasta tres pasos
node tools/conexiones.mjs falta persona      lo que está en el juego y sin ficha
node tools/conexiones.mjs repaso             lo que comprueban las pruebas; si todo va bien, rehace buscador.html
```

`buscador.html` es lo mismo para verlo con el ratón. No se guarda en git: sale del repaso.

**Míralo antes de proponer, cambiar o quitar algo.** Si dice «sin ficha todavía», no sabe nada de eso: mira en el código.

## Escribir una ficha

Un archivo por zona o por gremio. Los identificadores son los del juego (`mision:surge`, `persona:wystan`, `artefacto:rope`, `zona:marsh`, `runa:step`...); `sitio:` es para lo que el juego no nombra.

```
[mision:surge] La marea grande
estado: hecha              (hecha, aprobada o idea)
codigo: Surge              (la clase que la lleva, o «general» si no tiene la suya; obligatorio en misiones hechas)
que: Una frase.
ajeno: mision:door        (si hace falta: misiones que su código mira sin que sea una conexión de la historia)
da: persona:sanna
final lost: nadie se mueve, y Halla queda dentro del Archivo.
> persona:nessa | si no llegas | se ahoga | data/surge_data.gd ~ const PEOPLE := ["nessa"
```

Cada `>` es: a quién afecta, cuándo, qué pasa, y la prueba. La prueba es un archivo de `godot/` y un trozo de código que tiene que estar en él, o un documento de `docs/` si aún no está hecho. **Se escribe una sola vez, desde lo que causa:** la vuelta sale sola.

## Qué hace fallar las pruebas

- Una misión, zona, persona, artefacto, tesoro, problema, rumor, encargo, sello, runa o criatura del juego que no tenga ficha ni esté en `por-apuntar.txt`; o algo añadido a esa lista.
- Una prueba que ya no está en el código: alguien lo cambió y el índice miente.
- Una misión con ficha cuyo código mira a otra, da un artefacto o le apunta algo a una persona, sin que el índice lo diga.
- Una ficha que dice «hecha» y no lo está, o al revés.

**Lo que no ve:** si un trozo sigue ahí pero ahora hace otra cosa; ni los secretos, que no tienen lista propia en el juego (los de ahora están como `sitio:`); ni lo que solo está planeado, que se apunta a mano como `aprobada`.
