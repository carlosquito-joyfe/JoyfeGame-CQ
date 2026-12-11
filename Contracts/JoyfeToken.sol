// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/// @title JoyfeToken
/// @author Carlos Quito (CQ)
/// @notice Token ERC-20 oficial de JoyfeGame con acuñación restringida al contrato del juego.
/// @dev Solo la dirección autorizada como minter (JoyfeGame) puede ejecutar mint().
contract JoyfeToken is ERC20, Ownable {
    // --- Variables de estado ---

    /// @notice Dirección del contrato autorizado para acuñar tokens JOY.
    address public minter;

    // --- Eventos ---

    /// @notice Se emite cuando el propietario actualiza la dirección del minter autorizado.
    /// @param newMinter Nueva dirección autorizada para acuñar tokens.
    event MinterUpdated(address indexed newMinter);

    /// @notice Se emite cuando se acuñan nuevos tokens JOY.
    /// @param to Dirección destinataria de los tokens.
    /// @param amount Cantidad de tokens acuñados (en wei de JOY, 18 decimales).
    event TokensMinted(address indexed to, uint256 amount);

    // --- Errores personalizados ---

    /// @notice Error lanzado si quien intenta acuñar no es el minter autorizado.
    /// @param caller Dirección que intentó llamar a mint().
    error NotAuthorizedMinter(address caller);

    /// @notice Error lanzado cuando se recibe la dirección cero.
    error ZeroAddress();

    // --- Modificadores ---

    /// @notice Restringe la ejecución únicamente al contrato minter autorizado.
    modifier onlyMinter() {
        if (msg.sender != minter) revert NotAuthorizedMinter(msg.sender);
        _;
    }

    // --- Funciones ---

    /// @notice Despliega el token ERC-20 "Joyfe Token CQ" (JOY) asignando al desplegador como owner.
    constructor() ERC20("Joyfe Token CQ", "JOY") Ownable(msg.sender) {}

    /// @notice Establece o actualiza el contrato autorizado para acuñar tokens JOY.
    /// @dev Solo puede ser llamada por el owner del contrato.
    /// @param newMinter Dirección del contrato JoyfeGame.
    function setMinter(address newMinter) external onlyOwner {
        if (newMinter == address(0)) revert ZeroAddress();
        minter = newMinter;
        emit MinterUpdated(newMinter);
    }

    /// @notice Acuña una cantidad de tokens JOY a favor de una dirección.
    /// @dev Solo puede ser llamada por la dirección configurada en `minter`.
    /// @param to Dirección que recibirá los tokens.
    /// @param amount Cantidad de tokens a acuñar.
    function mint(address to, uint256 amount) external onlyMinter {
        if (to == address(0)) revert ZeroAddress();
        _mint(to, amount);
        emit TokensMinted(to, amount);
    }
}
