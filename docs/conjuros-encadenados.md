# Encadenar dos conjuros en un problema

Aprobado por el dueño el 1 de enero de 2027. **Montado en la v0.206** (`data/pair_data.gd`, `world/troubles.gd`, `ui/choice_view.gd`). Nueve parejas tienen ya su dibujo (v0.209); faltan las dos de la niebla y la de la granja.

## Cómo va
- **Si lo empeoras y tiene arreglo,** la persona te habla y eliges: arreglarlo o marcharte. El mundo se para mientras contestas, y el problema también mientras lo arreglas.
- **Marcharte cuenta como hacerlo a propósito:** se pierde, con el karma y la fama de haberlo arrasado. También si cierras el círculo y te alejas (antes te gritan) o sales de la zona. Morir no cuenta.
- **Si no tiene arreglo,** no hay segunda oportunidad.
- **Si ayuda pero no basta,** el círculo vuelve solo, con el problema parado. Cerrarlo no cuesta nada, y sigue como siempre. En mitad de una pelea no vuelve.
- **Si con eso ya está salvado y no es perfecto,** te preguntan si lo dejas así. Probar otra cosa no quita lo que tenías, salvo que lo nuevo lo estropee.
- **Una pareja lo resuelve del todo.** Nadie avisa de que existen; las que encuentras quedan en las notas de campo.
- Un hechizo lanzado corta la espera. Absorber no encadena.

## Las parejas
| Problema | Arregla lo empeorado (bien) | Juntos, perfecto |
|---|---|---|
| Campo | hielo + fuego, hielo + vapor | tierra + planta |
| Carro | agua + hielo | hielo + planta |
| Pozo | rayo + planta | acero + vapor |
| Derrumbe | agua + planta | hielo + fuego, y al revés |
| Niebla | arena + agua | fuego + viento, y al revés |
| Granja | ninguna | vapor + hielo |

Una pareja nueva: su fila en `PairData.PAIRS` y, si arregla, lo que te dicen en `ASK`. Si tiene dibujo propio, su nombre en `look` y dónde cae en `LandData.PAIRS`.

## Dibujos montados (v0.209)
Cada uno empieza donde deja el suelo el primero. Campo, hielo + fuego usa el del fuego sobre la escarcha.

| Pareja | Qué se ve |
|---|---|
| Campo, hielo + vapor | El campo blanco. Una bruma templada entra por un lado, la escarcha se vuelve gotas y el agua corre por los surcos |
| Campo, tierra + planta | Los caballones recién volteados, oscuros. El verde bajo los va tapando surco a surco |
| Carro, agua + hielo | El carro en la charca, con las ruedas bajo el agua. Se hiela de la orilla hacia dentro, el hielo sube el carro al hincharse y sale rodando por encima |
| Carro, hielo + planta | El barro helado. Dos raíces agarran el carro por delante, se tensan y lo sacan de un tirón, resbalando |
| Pozo, rayo + planta | El hielo rajado y el brocal con su grieta. Las raíces se meten por las rajas, las abren y sacan los trozos. La grieta del brocal se queda |
| Pozo, acero + vapor | El agujero redondo de la barrena. Sale vapor por él, el hielo clarea desde el centro y se hunde |
| Derrumbe, agua + planta | El barro con las rocas dentro. Las raíces cosen la ladera y apartan el barro a los lados |
| Derrumbe, hielo + fuego | Las rocas blancas de escarcha. Una llama las recorre, se rajan enteras y quedan en grava a los lados |
| Derrumbe, fuego + hielo | Lo mismo con las rocas al rojo y la escarcha encima. Puede acabar en la misma grava |

## Dibujos que faltan (pedidos al Cartógrafo el 1 de enero de 2027: `Artifacts/DND/para-cartografo-parejas-conjuros.md`)
Mientras tanto se ve el final del segundo elemento.

| Pareja | Qué se ve |
|---|---|
| Niebla, arena + agua | La niebla parda de polvo. Llueve, el polvo cae hecho barro y deja el camino manchado y la vista limpia |
| Niebla, fuego + viento | Las llamas a los lados. La niebla sube con el calor y la brisa se la lleva hacia el precipicio |
| Granja, vapor + hielo | Con los demás dibujos de la granja: la nube sobre el tejado se enfría y cae como lluvia |
