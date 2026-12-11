// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

/// @title JoyfeWhitelist
/// @author Carlos Quito (CQ)
/// @notice Gestiona la lista de acceso y baneo de jugadores para JoyfeGame.
/// @dev Permite administrar estados al owner o al contrato autorizado JoyfeGame.
contract JoyfeWhitelist is Ownable {
    // --- Declaraciones de tipos ---

    /// @notice Estados posibles de una dirección dentro de la plataforma.
    enum Status {
        Unregistered,
        Allowed,
        Banned
    }

    // --- Variables de estado ---

    /// @notice Dirección del contrato JoyfeGame autorizado para gestionar jugadores.
    address public gameContract;

    /// @notice Estado actual de acceso de cada dirección.
    mapping(address => Status) private _statuses;

    // --- Eventos ---

    /// @notice Se emite cuando el owner actualiza la dirección del contrato JoyfeGame.
    /// @param newGame Nueva dirección del contrato autorizado.
    event GameContractUpdated(address indexed newGame);

    /// @notice Se emite cuando una dirección pasa al estado Allowed.
    /// @param account Dirección permitida.
    event AddressAllowed(address indexed account);

    /// @notice Se emite cuando una dirección pasa al estado Banned.
    /// @param account Dirección baneada.
    event AddressBanned(address indexed account);

    /// @notice Se emite cuando el owner retira el baneo a una dirección (vuelve a Unregistered).
    /// @param account Dirección desbaneada.
    event AddressUnbanned(address indexed account);

    // --- Errores personalizados ---

    /// @notice Error lanzado si quien llama no es ni el owner ni el contrato JoyfeGame.
    /// @param caller Dirección no autorizada.
    error NotAuthorized(address caller);

    /// @notice Error lanzado cuando se recibe la dirección cero.
    error ZeroAddress();

    /// @notice Error lanzado si se intenta permitir una dirección que está baneada.
    /// @param account Dirección baneada.
    error AddressIsBanned(address account);

    /// @notice Error lanzado si se intenta desbanear una dirección que no está baneada.
    /// @param account Dirección consultada.
    error AddressNotBanned(address account);

    // --- Modificadores ---

    /// @notice Permite la ejecución únicamente al owner o al contrato JoyfeGame.
    modifier onlyOwnerOrGame() {
        if (msg.sender != owner() && msg.sender != gameContract) {
            revert NotAuthorized(msg.sender);
        }
        _;
    }

    // --- Funciones ---

    /// @notice Despliega el contrato asignando al desplegador como owner.
    constructor() Ownable(msg.sender) {}

    /// @notice Configura la dirección del contrato JoyfeGame autorizado.
    /// @dev Solo puede ser llamada por el owner.
    /// @param newGame Dirección del contrato JoyfeGame.
    function setGameContract(address newGame) external onlyOwner {
        if (newGame == address(0)) revert ZeroAddress();
        gameContract = newGame;
        emit GameContractUpdated(newGame);
    }

    /// @notice Marca una dirección como permitida para usar JoyfeGame.
    /// @dev Revierte si la dirección se encuentra actualmente baneada.
    /// @param account Dirección a permitir.
    function allowAddress(address account) external onlyOwnerOrGame {
        if (account == address(0)) revert ZeroAddress();
        if (_statuses[account] == Status.Banned) revert AddressIsBanned(account);
        _statuses[account] = Status.Allowed;
        emit AddressAllowed(account);
    }

    /// @notice Banea una dirección impidiendo su acceso a JoyfeGame.
    /// @dev Puede ser llamada por el owner o por el contrato JoyfeGame.
    /// @param account Dirección a banear.
    function banAddress(address account) external onlyOwnerOrGame {
        if (account == address(0)) revert ZeroAddress();
        _statuses[account] = Status.Banned;
        emit AddressBanned(account);
    }

    /// @notice Retira el baneo a una dirección, devolviéndola al estado Unregistered.
    /// @dev Solo el owner puede desbanear una cuenta.
    /// @param account Dirección a desbanear.
    function unbanAddress(address account) external onlyOwner {
        if (account == address(0)) revert ZeroAddress();
        if (_statuses[account] != Status.Banned) revert AddressNotBanned(account);
        _statuses[account] = Status.Unregistered;
        emit AddressUnbanned(account);
    }

    /// @notice Consulta si una dirección tiene acceso permitido.
    /// @param account Dirección a consultar.
    /// @return true si el estado es Allowed, false en caso contrario.
    function isAllowed(address account) external view returns (bool) {
        return _statuses[account] == Status.Allowed;
    }

    /// @notice Consulta si una dirección se encuentra baneada.
    /// @param account Dirección a consultar.
    /// @return true si el estado es Banned, false en caso contrario.
    function isBanned(address account) external view returns (bool) {
        return _statuses[account] == Status.Banned;
    }
}
