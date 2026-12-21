# Punto 1: Qué es JoyfeGame y que hace cada contrato

JoyfeGame es un sistema de videojuego on-chain desplegado en Ethereum Sepolia. Esta compuesto por 3 contratos en Solidity, que son los siguientes:
- JoyfeToken.sol: Es la moneda que se usa dentro del juego, para que nadie pueda inventarse monedas, y solo el contrato del juego (JoyfeGame) tiene permisos para crearla
- JoyfeWhiteList.sol: es una especie de lista de acceso. Controla quien puede jugar y quien está expulsado. Cada cuenta puede estar sin registrar, baneada o permitida. Si hay alguien baneado, el dueño le tiene que quitar el baneo para poder darle permisos otra vez
- JoyfeGame.sol: Es el juego principal, el que lo junta todo. Permite a los jugadores registrarse con un alias, cambiar ETH por monedas, comprar objetos de la tienda y ver su perfil de inventario.

# Punto 2: Cómo se comunican los contratos entre si

El jugador juega casi siempre con JoyfeGame, la única vez que toca JoyfeToken es justo antes de comprar un objeto, para darle permiso al juego de cobrar las monedas. JoyfeGame habla con JoyfeWhiteList para ver si ese usuario está permitido o si hay algún tipo de restriccion o baneo. Y JoyfeGame hbala con JoyfeToken para dar o cobrar monedas, dependiendo de la accion que realices al jugar.

# Punto 3: Orden de despliegue y autorizaciones obligatorias

Orden en que los desplegamos en Sepolia:
- JoyfeToken
- JoyfeWhiteList
- JoyfeGame

Cuando desplegamos JoyfeGame, hay que autorizar un permiso en JoyfeToken (setMinter) para poder crear los tokens, y otro en JoyfeWhiteList (setGameContract) para poder permitir y banear jugadores

# Punto 4: Cómo funciona la retirada automatica de ETH 100%

Un contrato no puede activarse solo cada cierto tiempo, por ello cada vez que entra ETH al juego, el contrato revisa cuanto dinero tiene acumulado. Si el saldo llega o supera el tope, manda todo el ETH al dueño de esa misma transacción (con el .call) y deja constancia de ello con EthWithdrawn. El límite lo pusimos al desplegar el contarto. En Sepolia el umbral es 0.001 ETH y en producción sería 10 ETH

# Punto 5: Funcionalidad libre

Su función es premiar al dueño con monedas JOY, por ejemplo, al ganar un premio o un torneo. Comprueba que solo lo ejecute el dueño, que el jugador esté registrado, que siga permitido y no baneado, y que la cantidad sea mayor que 0. Si cumple todo eso, le entrega la JOY y emite PlayerRewarded
