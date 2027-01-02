---
name: sentido-comun
description: Comprobación de sentido común de Arcanum. Úsala siempre que crees o cambies un sitio, una zona, un plano, una misión (principal o secundaria), un secreto, un personaje o una criatura, después de pensarlo y ANTES de enseñárselo al dueño. Busca lo que no tiene lógica con el lugar donde está, con el mundo y con la vida real, y lo arregla.
---

# ¿Esto tiene sentido?

Primero créalo entero, sin frenarte. Luego vuelve al principio y repásalo como si lo hubiera hecho otro y tu trabajo fuera pillarle. Lo que no se sostenga lo arreglas tú; al dueño le llega ya arreglado.

Ejemplos de lo que se coló y tuvo que ver él: una báscula para carros de piedra en lo alto de un monte; la granja de Wenna en mitad de la ceniza; un carretero veinte años sentado junto a su carga; una posadera que sabía lo que habías hecho sin que nadie se lo contara; una misión con el nombre de algo que aún no te han dicho.

## Cómo se hace

1. **Abre el plano y ponte dentro.** Mira la imagen, no la memoria. Recorre cada sitio a pie y cada misión paso a paso, en orden.
2. **Hazle a cada cosa las preguntas de abajo.** Contéstalas con un dato, no con «supongo que sí».
3. **Comprueba lo ya escrito** con `grep` en `docs/`, `godot/data/` y «The game today»: fechas, nombres, quién vive, qué está construido.
   Mira también **qué conecta con ello**: `node tools/conexiones.mjs <nombre>` y `si <identificador>` (`docs/conexiones/LEEME.md`). Lo nuevo se apunta ahí al construirlo; si no, las pruebas no arrancan.
4. **Arregla y repite** con lo que has cambiado: un arreglo puede romper otra cosa (la báscula se bajó del monte y entonces quedó después de los carros que decía haber pesado).
5. **Cuéntalo en una línea o dos:** qué no cuadraba y cómo queda. Si algo solo lo puede decidir él, pregúntalo.

## El sitio

- ¿Quién lo hizo, para qué, y **lo habría puesto ahí** alguien que tiene que usarlo cada día? El trabajo pesado va en llano y junto al camino; una granja, donde crece algo; un pueblo, donde hay agua.
- ¿Cómo se llega? Si tú no puedes subir, ¿cómo suben los que viven ahí, los lobos o quien lo construyó?
- ¿De qué viven: agua, comida, leña, a quién venden?
- **Si hay agua, ¿de dónde sale y adónde va?** Tierra adentro casi no llueve desde hace cuarenta años: una charca, un pozo o un arroyo necesitan un manantial, el deshielo o el mar.
- **¿Por dónde llega cada uno?** Mira el mapa grande: quien viene de la capital, ¿qué ve primero? Nadie que busca un castillo pasa por debajo sin verlo.
- ¿El tamaño pega con su uso? Un puente enorme en una vereda necesita una razón.
- ¿Pega con lo de alrededor: viento, calor, altura, agua, criaturas, la zona vecina?
- ¿El orden en el camino es el orden en que pasaron las cosas?
- Lo que hay en un sitio (una señal, una nota, un objeto), **¿quién lo puso y cómo pudo llegar hasta ahí?** Y en el dibujo, ¿se ve en qué sitio está?

## El tiempo

- Si lleva años así, **¿por qué nadie lo ha visto, cogido, enterrado o arreglado antes?** Cuenta quién pasa por al lado.
- ¿Salen las edades? ¿Y las fechas de las otras zonas (60, 40 y 20 años)?
- ¿Se llamaba ya así entonces? (La Calma cambió de nombre después de lo de Ivo.)

## La gente

- ¿Haría eso una persona de verdad? ¿Qué gana, qué teme, y por qué no hace algo más fácil?
- ¿**Reacciona como reaccionaría alguien?** Un enfado, del tamaño de lo que pasó. Si se entera del porqué, se le pasa **solo si tiene sentido que se le pase:** nadie te retira la palabra para siempre por salvarle la vida a otro, pero hay cosas que no se perdonan, o que tardan mucho.
- Si alguien muere, ¿**de verdad se moriría de eso**, y no lo salvaría quien tiene al lado? Nadie se ahoga en un río pequeño rodeado de compañeros. Muchas veces basta con que salga herido y se enfade. La vara del dueño: un atraco a cuchillo que no paras, o una crecida que arrasa con todo, sí matan; un resbalón al río, no.
- Si hay varios delante, ¿**piensan todos lo mismo**? En un grupo, uno te da las gracias y otro refunfuña, aunque hayas hecho lo correcto. Eso da vida al momento. Vale para todos los sitios (dueño): un barrio de la capital puede tirar más hacia un lado, y aun así tener a su excéntrico que opina lo contrario.
- ¿Hace **algo más en su vida** que lo que te toca a ti? Dos que vienen a vigilar unos hechizos ven también otra cosa por el camino, y avisan. Así el mundo está vivo (dueño); eso sí, cada cosa con su fecha y su motivo, para que no se mezclen.
- ¿Por qué te lo pide a ti, y por qué ahora?
- ¿**Cómo sabe** lo que dice? Alguien se lo tiene que haber contado, o lo ha visto.
- Lo que cree el pueblo, ¿aguanta con lo que el pueblo tiene delante?

## La misión

- **¿Se parece a otra que ya tenemos?** Resúmela en una frase sin nombres propios («vigilas algo mientras alguien duerme, y fuera gritan») y busca esa frase en los documentos y en el juego, también por lo que haces y por cómo acaba. Cambiar el carbón por una llama no la hace otra.
- **¿Qué se hace en ella, además de andar y pelear?** (dueño, 1 de enero de 2027; una guía para el conjunto, con excepciones, no una ley.) No hace falta que haya combate si hay otra cosa interesante: buscar, entender, conjurar para resolver algo, tratar con gente. Lo que es solo matar ya tiene sus cazas y sus contratos. Lo que hay que evitar es que una principal o una secundaria sea solo llevar algo de un sitio a otro: un recado cabe como un paso, y mejor si importa cómo lo entregas o qué haces con ello.
- **¿Se puede conjurar algo que la resuelva?** No solo para cruzar o poner una hoguera: tapar, descubrir, calentar despacio, distraer.
- ¿Lo que cambia según dónde estés o lo que lleves **se avisa antes** de hacerlo?
- ¿Se puede empezar por otro sitio, o con algo ya hecho o roto? ¿Qué pasa entonces?
- ¿El nombre se entiende cuando aparece?
- ¿Cada elemento hace lo que haría de verdad? ¿Y las criaturas y los animales? (Un lobo huye del fuego.)
- Un secreto, ¿**te da algo que llevarte**? Una pista sola que nadie va a asociar parece un secreto sin premio.
- ¿El premio se puede coger sin hacerla? ¿Hay una salida fácil y evidente que no se ha contemplado?
- El final malo, ¿**quién gana con él, y quién te lo propone**? Que se pueda descubrir solo está bien, pero nadie prueba a quemar un campo porque sí.
- ¿**Se entiende con lo que se ve ahí,** sin haber pasado por otra zona y sin que nadie lo explique? La causa y el efecto tienen que pegar: unos hechizos no sujetan el suelo, pero una masa negra que llega al agua y se extiende por la orilla se entiende con mirarla.
- Cada final, ¿es consecuencia de lo que haces? ¿Qué cambia en las zonas vecinas?

## Al terminar

Si el dueño encuentra algo que se te pasó, arréglalo y añade aquí la pregunta que lo habría pillado.
