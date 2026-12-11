// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./JoyfeToken.sol";
import "./JoyfeWhitelist.sol";

/// @title JoyfeGame
/// @author Carlos Quito (CQ)
/// @notice Contrato principal de JoyfeGame: registro de jugadores, swap ETH/JOY, tienda, retirada automática y recompensas.
/// @dev Coordina JoyfeWhitelist para control de acceso y JoyfeToken para acuñación y pagos en JOY.
contract JoyfeGame is Ownable {
    // --- Declaraciones de tipos ---

    /// @notice Perfil on-chain de un jugador registrado (sin datos personales).
    struct Player {
        string aliasName;
        uint256 registeredAt;
        uint256 itemsBought;
        bool exists;
    }

    /// @notice Artículo disponible en el catálogo de la tienda.
    struct Item {
        string name;
        uint256 price;
        uint256 stock;
        bool active;
    }

    // --- Variables de estado ---

    /// @notice Tipo de cambio fijo: 1 ETH equivale a 1000 JOY.
    uint256 public constant EXCHANGE_RATE = 1000;

    /// @notice Referencia al contrato ERC-20 JoyfeToken.
    JoyfeToken public immutable token;

    /// @notice Referencia al contrato de lista blanca JoyfeWhitelist.
    JoyfeWhitelist public immutable whitelist;

    /// @notice Saldo mínimo en wei para disparar la retirada automática de ETH al owner.
    uint256 public immutable withdrawThreshold;

    /// @notice Identificador incremental del siguiente ítem a crear.
    uint256 public nextItemId = 1;

    /// @notice Catálogo de ítems indexado por su identificador.
    mapping(uint256 => Item) public items;

    /// @notice Datos de perfil de cada jugador registrado.
    mapping(address => Player) private _players;

    /// @notice Lista de IDs de ítems comprados por cada jugador.
    mapping(address => uint256[]) private _inventories;

    // --- Eventos ---

    /// @notice Se emite cuando un jugador completa su registro con un alias.
    /// @param player Dirección del jugador.
    /// @param aliasName Alias elegido por el jugador.
    event PlayerRegistered(address indexed player, string aliasName);

    /// @notice Se emite cuando un jugador intercambia ETH por tokens JOY.
    /// @param player Dirección del jugador.
    /// @param ethAmount Cantidad de ETH enviada en wei.
    /// @param joyAmount Cantidad de tokens JOY acuñados.
    event EthSwapped(address indexed player, uint256 ethAmount, uint256 joyAmount);

    /// @notice Se emite al añadir un nuevo ítem al catálogo.
    /// @param itemId Identificador único del ítem.
    /// @param name Nombre del ítem.
    /// @param price Precio en tokens JOY (18 decimales).
    /// @param stock Unidades disponibles inicialmente.
    event ItemCreated(uint256 indexed itemId, string name, uint256 price, uint256 stock);

    /// @notice Se emite cuando un ítem se activa o desactiva.
    /// @param itemId Identificador del ítem.
    /// @param active Nuevo estado de disponibilidad.
    event ItemStatusChanged(uint256 indexed itemId, bool active);

    /// @notice Se emite cuando un jugador compra un ítem del catálogo.
    /// @param player Dirección del comprador.
    /// @param itemId Identificador del ítem comprado.
    /// @param price Precio pagado en tokens JOY.
    event ItemPurchased(address indexed player, uint256 indexed itemId, uint256 price);

    /// @notice Se emite cuando el contrato transfiere automáticamente su saldo de ETH al owner.
    /// @param to Dirección receptora (owner).
    /// @param amount Cantidad de ETH transferida en wei.
    event EthWithdrawn(address indexed to, uint256 amount);

    /// @notice Se emite cuando el owner recompensa a un jugador con tokens JOY.
    /// @param player Dirección del jugador premiado.
    /// @param amount Cantidad de tokens JOY otorgados.
    event PlayerRewarded(address indexed player, uint256 amount);

    // --- Errores personalizados ---

    /// @notice Error lanzado si se pasa la dirección cero.
    error ZeroAddress();

    /// @notice Error lanzado si el umbral de retirada es cero.
    error InvalidThreshold();

    /// @notice Error lanzado si la cuenta no está permitida o ha sido baneada.
    /// @param account Dirección rechazada.
    error NotAllowedOrBanned(address account);

    /// @notice Error lanzado si el jugador ya estaba registrado.
    /// @param player Dirección del jugador.
    error AlreadyRegistered(address player);

    /// @notice Error lanzado si la cuenta no está registrada como jugador.
    /// @param player Dirección no registrada.
    error NotRegistered(address player);

    /// @notice Error lanzado si se intenta registrar un alias vacío.
    error EmptyAlias();

    /// @notice Error lanzado si un importe, precio o stock es igual a cero.
    error InvalidAmount();

    /// @notice Error lanzado si el ID del ítem no existe en el catálogo.
    /// @param itemId Identificador inexistente.
    error ItemNotFound(uint256 itemId);

    /// @notice Error lanzado si el ítem no está activo para la venta.
    /// @param itemId Identificador del ítem.
    error ItemNotActive(uint256 itemId);

    /// @notice Error lanzado si no queda stock disponible del ítem.
    /// @param itemId Identificador del ítem.
    error OutOfStock(uint256 itemId);

    /// @notice Error lanzado si falla una transferencia de ETH o de tokens JOY.
    error TransferFailed();

    // --- Modificadores ---

    /// @notice Comprueba que el remitente esté registrado y siga permitido en la whitelist.
    modifier onlyRegisteredPlayer() {
        if (!_players[msg.sender].exists) revert NotRegistered(msg.sender);
        if (!whitelist.isAllowed(msg.sender)) revert NotAllowedOrBanned(msg.sender);
        _;
    }

    // --- Funciones ---

    /// @notice Inicializa JoyfeGame enlazando el token, la whitelist y el umbral de retirada.
    /// @param tokenAddr Dirección del contrato JoyfeToken desplegado.
    /// @param whitelistAddr Dirección del contrato JoyfeWhitelist desplegado.
    /// @param threshold Umbral en wei a partir del cual se retira el ETH al owner.
    constructor(
        address tokenAddr,
        address whitelistAddr,
        uint256 threshold
    ) Ownable(msg.sender) {
        if (tokenAddr == address(0) || whitelistAddr == address(0)) revert ZeroAddress();
        if (threshold == 0) revert InvalidThreshold();
        token = JoyfeToken(tokenAddr);
        whitelist = JoyfeWhitelist(whitelistAddr);
        withdrawThreshold = threshold;
    }

    /// @notice Permite recibir ETH directamente y evalúa si procede la retirada automática.
    receive() external payable {
        _checkAndWithdrawEth();
    }

    /// @notice Da de alta a una dirección en la whitelist desde JoyfeGame.
    /// @dev Solo puede ser llamada por el owner.
    /// @param player Dirección a permitir.
    function allowPlayer(address player) external onlyOwner {
        whitelist.allowAddress(player);
    }

    /// @notice Banea a una dirección en la whitelist desde JoyfeGame.
    /// @dev Solo puede ser llamada por el owner.
    /// @param player Dirección a banear.
    function banPlayer(address player) external onlyOwner {
        whitelist.banAddress(player);
    }

    /// @notice Registra al remitente como jugador con un alias ficticio.
    /// @dev Requiere estar permitido en JoyfeWhitelist, no estar registrado y usar un alias no vacío.
    /// @param aliasName Nick o alias del jugador (sin datos personales).
    function registerPlayer(string calldata aliasName) external {
        if (!whitelist.isAllowed(msg.sender)) revert NotAllowedOrBanned(msg.sender);
        if (_players[msg.sender].exists) revert AlreadyRegistered(msg.sender);
        if (bytes(aliasName).length == 0) revert EmptyAlias();

        _players[msg.sender] = Player({
            aliasName: aliasName,
            registeredAt: block.timestamp,
            itemsBought: 0,
            exists: true
        });

        emit PlayerRegistered(msg.sender, aliasName);
    }

    /// @notice Intercambia el ETH enviado por tokens JOY según EXCHANGE_RATE.
    /// @dev Acuña JOY al jugador y comprueba automáticamente el umbral de retirada on-chain.
    function swapEthToJoy() external payable onlyRegisteredPlayer {
        if (msg.value == 0) revert InvalidAmount();

        uint256 joyAmount = msg.value * EXCHANGE_RATE;
        token.mint(msg.sender, joyAmount);

        emit EthSwapped(msg.sender, msg.value, joyAmount);
        _checkAndWithdrawEth();
    }

    /// @notice Crea un nuevo ítem activo en el catálogo de la tienda.
    /// @dev Solo puede ser llamada por el owner.
    /// @param name Nombre del ítem.
    /// @param price Precio del ítem en wei de JOY (debe ser mayor que 0).
    /// @param stock Stock inicial disponible (debe ser mayor que 0).
    /// @return itemId Identificador asignado al nuevo ítem.
    function createItem(
        string calldata name,
        uint256 price,
        uint256 stock
    ) external onlyOwner returns (uint256 itemId) {
        if (price == 0 || stock == 0) revert InvalidAmount();

        itemId = nextItemId;
        nextItemId += 1;

        items[itemId] = Item({
            name: name,
            price: price,
            stock: stock,
            active: true
        });

        emit ItemCreated(itemId, name, price, stock);
    }

    /// @notice Activa o desactiva un ítem existente del catálogo.
    /// @dev Solo puede ser llamada por el owner.
    /// @param itemId Identificador del ítem.
    /// @param active true para activar, false para desactivar.
    function setItemActive(uint256 itemId, bool active) external onlyOwner {
        if (itemId == 0 || itemId >= nextItemId) revert ItemNotFound(itemId);
        items[itemId].active = active;
        emit ItemStatusChanged(itemId, active);
    }

    /// @notice Permite a un jugador registrado comprar un ítem pagando con tokens JOY.
    /// @dev Requiere aprobación previa (`approve`) del jugador hacia JoyfeGame. Aplica patrón CEI.
    /// @param itemId Identificador del ítem a comprar.
    function buyItem(uint256 itemId) external onlyRegisteredPlayer {
        if (itemId == 0 || itemId >= nextItemId) revert ItemNotFound(itemId);

        Item storage item = items[itemId];
        if (!item.active) revert ItemNotActive(itemId);
        if (item.stock == 0) revert OutOfStock(itemId);

        item.stock -= 1;
        _players[msg.sender].itemsBought += 1;
        _inventories[msg.sender].push(itemId);

        bool ok = token.transferFrom(msg.sender, address(this), item.price);
        if (!ok) revert TransferFailed();

        emit ItemPurchased(msg.sender, itemId, item.price);
    }

    /// @notice Recompensa a un jugador registrado y permitido acuñándole tokens JOY.
    /// @dev Funcionalidad libre [F-10]. Solo puede ser llamada por el owner.
    /// @param player Dirección del jugador que recibe la recompensa.
    /// @param amount Cantidad de tokens JOY a otorgar (mayor que 0).
    function rewardPlayer(address player, uint256 amount) external onlyOwner {
        if (!_players[player].exists) revert NotRegistered(player);
        if (!whitelist.isAllowed(player)) revert NotAllowedOrBanned(player);
        if (amount == 0) revert InvalidAmount();

        token.mint(player, amount);
        emit PlayerRewarded(player, amount);
    }

    /// @notice Devuelve los datos del perfil de un jugador.
    /// @param player Dirección del jugador a consultar.
    /// @return Estructura Player con alias, fecha de registro, compras y estado de existencia.
    function getPlayerProfile(address player) external view returns (Player memory) {
        return _players[player];
    }

    /// @notice Devuelve la lista de IDs de ítems comprados por un jugador.
    /// @param player Dirección del jugador a consultar.
    /// @return Array con los identificadores de los ítems en el inventario.
    function getPlayerInventory(address player) external view returns (uint256[] memory) {
        return _inventories[player];
    }

    /// @notice Transfiere automáticamente todo el saldo ETH al owner si se alcanza el umbral.
    /// @dev Ejecución 100% on-chain sin oráculos ni scripts externos [F-9].
    function _checkAndWithdrawEth() private {
        uint256 balance = address(this).balance;
        if (balance >= withdrawThreshold) {
            address recipient = owner();
            (bool success, ) = payable(recipient).call{value: balance}("");
            if (!success) revert TransferFailed();
            emit EthWithdrawn(recipient, balance);
        }
    }
}
