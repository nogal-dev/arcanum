# Las armaduras, elemento por elemento (escudo + canalización, 28 de diciembre)

**Las doce, aprobadas por el dueño el 28 de diciembre;** los daños y el gasto son propuesta, por ajustar jugando. **Montadas en la v0.224.** Los nombres, en `nombres-hechizos.md`. Es la «barrera mantenida» de `design.md`: se enciende y se apaga, gasta maná mientras dura, y puedes moverte y lanzar con ella.

![Boceto](armaduras.png)

## La idea

Del escudo coge que te protege; de la canalización, que gasta mientras dura y crece cuanto más aguantas. **Te vistes de tu elemento.**

- **La enciendes y la apagas** con el mismo botón. Va contigo: andas, corres, esquivas y lanzas lo demás.
- **Gasta un 6 % de tu maná máximo por segundo** (dueño, 2 de enero de 2027; antes, 8 fijos), como mucho un tercio menos con mejoras, y con ella puesta el maná no se recupera solo.
- **Los golpes te quitan maná en vez de vida:** lo que te iba a quitar una décima parte de la vida, te quita una décima parte del maná.
- **A los seis segundos está completa,** y hace algo más. Al quitártela, vuelve a empezar.
- **Si te quedas sin maná, se rompe,** y no puedes ponértela otra vez en diez segundos. Si te la quitas tú, en dos.

La duda es el maná: el mismo que te protege es el que necesitas para atacar.

Daños sobre un golpe normal de 100.

| Elemento | Cómo se te ve | Puesta | Detalle | Completa | Detalle |
|---|---|---|---|---|---|
| **Fuego** | Capa y melena en llamas | Arde quien te pega. | 40, y arde | Lo que arde te da maná. | Cada enemigo que arda a cinco casillas te da un 2 % de tu maná por segundo, hasta cuatro. Con tres, sale gratis |
| **Agua** | Una serpiente de agua | Se traga los disparos. | Los disparos no te gastan maná; los golpes de cerca, sí | Atrapa a uno y lo aprieta. | Cada tres segundos se enrosca en el que tengas más cerca, hasta tres casillas: 60, y un segundo sin moverse |
| **Tierra** | Te vuelves un gólem | Nada te mueve del sitio. | No te empujan, ni te tiran, ni te aturden, y cada golpe gasta la mitad. Andas una quinta parte más lento | Embistes con el hombro. | Tu esquiva es una embestida: 100, los tira tres casillas, choque fuerte si topan con algo |
| **Viento** | Vas sin tocar el suelo | Más rápido, y no pisas nada. | Una quinta parte más rápido. Ni charcos, ni zarzas, ni fuego de hechizos en el suelo. La lava y el agua del mapa, sí | Los disparos se desvían. | Uno de cada dos disparos se tuerce antes de llegar, y puede dar a otro |
| **Rayo** | El pelo de punta | Esquivas el doble. | La esquiva vuelve en la mitad de tiempo | Tu esquiva es un rayo. | Cruzas seis casillas de golpe, también a través de ellos: 70 a cada uno que atravieses |
| **Acero** | Una armadura de placas | Cada placa para un golpe. | Cuatro placas; la que para un golpe se cae, sin gastar maná. Se forja otra cada tres segundos | Otra, vacía, lucha contigo. | Una armadura vacía sale de un círculo de alquimia y pelea a tu lado: 60 por segundo. También se pone delante: van a por ella |
| **Planta** | Corteza y cuernos en flor | Te vas curando. | Un 1 % de vida por segundo | Nacen zarzas donde pisas. | Un rastro de zarzas detrás de ti, cuatro segundos: 25 por segundo, y las atraviesan a la mitad |
| **Hielo** | Una corona de hielo | Quien se acerca, va lento. | A dos casillas de ti, van a poco más de la mitad | Patinas, y dejas hielo. | El suelo se hiela a tu paso: vas la mitad más rápido, y ellos resbalan por donde has ido, tres segundos |
| **Arena** | Medio demonio de arena | Se les atasca el arma. | Quien te pega de cerca se queda enganchado medio segundo, con el brazo metido | Tu garra golpea contigo. | Cada vez que lanzas algo, un brazo enorme de arena golpea hacia el mismo lado: 50 a tres casillas. Como mucho, uno por segundo |
| **Vapor** | La piel al rojo, silbando | Un bufido echa a quien te da. | 40, y dos casillas atrás | Tus hechizos salen a presión. | Cada cuatro segundos silba, y tu siguiente hechizo sale la mitad más fuerte y más grande |
| **Luz** | Alas de luz | Ciega a quien te pega. | Un segundo ciego: ataca y falla | Cada hechizo lanza una pluma. | 30 al enemigo más cercano, y le deja una llama a los pies. Como mucho, una por segundo |
| **Oscuridad** | Tu sombra, encima de ti | Gasta vida en vez de maná. | Un 2 % de vida por segundo; los golpes, como a todos, del maná | Lo que les quitas, es tuyo. | Te cura una décima parte del daño que hagas, hasta un 4 % por segundo |

## De lo que está hecho

- **Acero:** la armadura vacía es un guiño a *Full Metal Alchemist*. **Arena:** el medio demonio, a Gaara.
- **Oscuridad:** el revés de todas. Encenderla cuesta vida, y completa te la devuelve si atacas sin parar.
- **Viento:** no es volar (`volar.md`): vas a un palmo del suelo y no cruzas ni barrancos, ni agua, ni lava.

## Lo que hay que vigilar

- **Es la forma más fuerte para aguantar,** así que lo que hay que probar es el gasto. Nada de tener tanto maná que se lleve siempre puesta.
- **El golpe grande de un jefe** quita maná como cualquiera, y si no te llega, lo que falte sale de la vida.
- **Tu escudo de siempre** sigue sirviendo, y si bloqueas tú, no gasta nada.
- **Una sola a la vez.** Se puede llevar con los escudos que giran; dentro de una barrera, los golpes los para la barrera.
- **El aspecto** va dibujado encima de tu mago, con todas las razas: pedirá piezas al Cartógrafo cuando toque.

## Montadas (v0.224)

Lo que decidió Claude al montarlas, por ajustar jugando:

- **Ponértela cuesta un 6 % de tu maná,** el primer segundo por adelantado. Al cambiar de zona se pierde, sin espera.
- **Un golpe que paga entero el maná** no te deja quemado, helado ni nada, aunque enseña igual y en el bestiario cuenta como que te han tocado. La lava y el suelo también los paga.
- **Una placa de acero** para entero cualquier golpe, también el grande de un jefe.
- **Viento:** desvía un disparo sí y uno no. No resbala en el hielo.
- **Rayo:** el salto lo paran los muros, los bordes y el agua.
- **El caballero de acero** tiene tu misma vida, pega 30 cada medio segundo y, si cae, vuelve a los 6 segundos.
- **Oscuridad:** se quita sola por debajo de una quinta parte de la vida.
- **Arena y luz:** un hechizo que mantienes cuenta como uno lanzado cada segundo. El silbido de vapor solo sirve para los que se lanzan.

| Maestría | Una | Otra |
|---|---|---|
| 3 | **A medida:** completa a los 4 segundos | **Poco peso:** gasta un 25 % menos |
| 8 | **Templada:** cada golpe quita un 25 % menos de maná | **Rencorosa:** lo que les hace, un 25 % más fuerte |
| 14 | **Trofeos:** 10 de maná por cada enemigo que cae cerca | **Cambio rápido:** sin espera al quitártela, y guarda la mitad de lo crecido |
| 21 | **Segunda piel:** completa, cada golpe quita otro 20 % menos | **De gala:** completa, lo demás se recarga un 15 % antes |
| 30 | **Último aliento:** al romperse estalla, y vuelve en 5 segundos | **Lista para llevar:** con el maná lleno, completa al momento |
