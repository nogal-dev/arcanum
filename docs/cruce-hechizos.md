# Cuando dos hechizos se cruzan en el aire

Idea del dueño (27 de diciembre). **Apuntada para repasarla con él esa misma noche.** Nada decidido ni construido.

## La idea (dueño)

Que tus hechizos y los de los enemigos se toquen: tirar una bola de agua a una de fuego y apagarla, o redirigir una de fuego con el viento.

## Cómo está hoy (mirado en el código, v0.150)

Se cruzan sin tocarse, sean del elemento que sean. La magia enemiga solo la paran o la cambian:

- el escudo (con Reflejar, los proyectiles vuelven como tuyos);
- los orbes de Órbita, con la mejora Escudo;
- árboles, rocas y muros;
- las rachas del Risco, que cambian su alcance, y el nudo, que la deja quieta tres segundos.

Las naturalezas (`naturalezas.md`) reaccionan al golpear a la criatura, no a su hechizo.

**Qué lanzan los enemigos:** vuelan las bolas, las olas y el rayo que rebota del Soberano. Las lanzas, novas, rayos y auras avisan en el suelo y caen de golpe: ahí no hay nada que interceptar.

## Propuesta de Claude, por hablar

- **Pocas reacciones, que se entiendan solas:** el agua apaga el fuego y deja vapor; el fuego derrite la escarcha y quema la planta; la tierra y el acero rompen lo ligero y siguen; el viento desvía. Lo que no tenga sentido, se cruza como ahora.
- **Cada forma a su manera:** la bola es el golpe de habilidad, porque acertar a otra es difícil. La nova barre lo que te rodea. La canalización de viento va torciendo lo que llega.
- **También al revés:** un enemigo de agua puede apagarte la bola de fuego.

## Lo que hay que decidir

1. La tabla de los diez elementos: quién apaga, rompe, desvía o deja pasar a quién.
2. Qué hace cada una de las once formas.
3. Si pasa también con lo tuyo desde el principio, o solo los enemigos fuertes te apagan hechizos.
4. **Que el escudo no pierda su sitio:** lo para todo, y los elementos, solo lo que les toca. Devolver el hechizo al enemigo, para el escudo o como premio de maestría.
5. Si enseña maestría, como bloquear y esquivar.
6. Cómo se junta con `entorno.md` (el sitio cambia tu magia) y con los combos, sin hacer lo mismo dos veces.
