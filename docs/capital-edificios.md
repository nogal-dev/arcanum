# Los edificios grandes, en su propio mapa

**Idea del dueño (23 de diciembre):** los gremios y los edificios importantes van aparte, como la Torre del Alba, con varias plantas, habitaciones, sótanos grandes y arriba la sala del maestre. En la puerta, el juego te ofrece entrar. El dueño dio el visto bueno para empezar por la fundición, que está **hecha (v0.100)**. El soplador, también (v0.102, `capital-soplador.md`), y la casa de pruebas (v0.103, `capital-pruebas.md`). Los demás, por hacer.

![La fundición por dentro](capital/foundry.jpg)

## Cuáles van aparte

Regla: tiene mapa propio el edificio que tiene plantas, el que tiene algo que jugar dentro o el que se visita muchas veces. Las casas y tiendas pequeñas siguen como están, con el tejado que se quita: entrar en ellas sin corte es lo que hace que el barrio parezca vivo.

| Edificio | Plantas |
|---|---|
| **La Rueda** (artificieros) | Sótano: la sala de forja. Baja: mostrador y taller abierto. Primera: bancos, recetas y aprendices. Arriba: la sala de Orsola, con vistas al canal |
| **Aventureros** | Sótano: el foso de los exámenes. Baja: tablón, mostrador y mesas. Primera: trofeos y rangos altos. Arriba: la sala del maestre |
| **Fundición** | Una nave alta: hornos, foso de colada y pasarela |
| **Soplador** | El taller y, arriba, el almacén de piezas |
| **Casa de pruebas** | El patio cubierto del ariete |

La trefilería y los hornos de barro se quedan en el barrio: la nave de los hilos ya es larga y los hornos están en su patio. Más adelante: cuartel, lonja, baños y academia.

## La puerta

- Al acercarte sale «Entrar en el gremio de artificieros» con el botón de interactuar (X en el mando; la A es el impulso). Una sola pulsación, sin otra pregunta detrás.
- Desde fuera se tienen que distinguir de una casa normal: portón, letrero o emblema, y más tamaño.
- El tejado no se quita. Dentro se oye la calle apagada, y fuera se oye el taller.

## La carga

Medido el 23 de diciembre (`godot/tests/zone_times.gd`): una planta de la Torre del Alba entra en unas 20 milésimas de segundo, y un barrio entero, en unas 150. Con el fundido que ya existe no se nota. Para interiores más grandes, el mapa del edificio se carga de fondo al acercarte a la puerta, y el del barrio se guarda mientras estás dentro, para que salir también sea inmediato.

## Con cuidado

- El interior puede ser algo mayor que el exterior, pero no una mansión dentro de una caseta. La Rueda ocupa hoy 12 por 8 casillas: hay que darle más solar cuando se vuelva a dibujar el barrio con los muros y las escaleras nuevas.
- Lo que pasa en la calle tiene que notarse dentro: si se cierra el agua o el barrio se calla, también allí.
- Quien trabaja en algo lo toca: `Commission.arms` le dibuja los brazos hasta lo que agarra, porque los dibujos del Cartógrafo no los tienen. Al hacer un encargo nuevo con alguien trabajando, usarlo.
