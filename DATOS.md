# Datos del Despliegue y Evidencias — JoyfeGame (CQ)

- **Alumno:** Carlos Quito (CQ)
- **Red de pruebas (Testnet):** Ethereum Sepolia (`Chain ID: 11155111`)
- **EOA del despliegue (Owner):** `0x45dB30abAAeDA661a83501122Ab28D9be4e4cCBA`

---

## 1. Contratos desplegados y verificados en Sepolia

| Contrato | Dirección (`0x...`) | Enlace Etherscan Sepolia (Verificado) |
| :--- | :--- | :--- |
| `JoyfeToken` | `0x404fc25D1a533442FF4D8B42cb64Bd350523B95C` | `https://sepolia.etherscan.io/address/0x404fc25D1a533442FF4D8B42cb64Bd350523B95C#code` |
| `JoyfeWhitelist` | `0xe7b656b44B5D5fff06D55a1e82d7aad677C96C60` | `https://sepolia.etherscan.io/address/0xe7b656b44B5D5fff06D55a1e82d7aad677C96C60#code` |
| `JoyfeGame` | `0x37AA7fE486b21997459B11A9fd6CE5e6C066B96B` | `https://sepolia.etherscan.io/address/0x37AA7fE486b21997459B11A9fd6CE5e6C066B96B#code` |

---

## 2. Transacciones de configuración inicial

| Acción | Contrato | TX Hash (`0x...`) |
| :--- | :--- | :--- |
| `setMinter(JoyfeGame)` | `JoyfeToken` | `0x26bf6ae36d518a6f5fd23b881a6124c6a92f44ee786e05e6fc65620e899febcf` |
| `setGameContract(JoyfeGame)` | `JoyfeWhitelist` | `0xcf4aee742e20c06a8c48e9781be50f8c2950465260a018fd5054a5041a2cf0b8` |

---

## 3. Pruebas de requisitos funcionales (`[F-1]` a `[F-10]`)

| Requisito | Descripción de la prueba | TX Hash (`0x...`) | Evidencia (`Evidencias/`) |
| :--- | :--- | :--- | :--- |
| **F-1** | Intento de `mint` desde cuenta no autorizada (TX revertida) | `PENDIENTE` | `Evidencias/F-01_mint_no_autorizado.png` |
| **F-2** | Permitir, banear y consultar estado en `JoyfeWhitelist` | `PENDIENTE` | `Evidencias/F-02_whitelist_estados.png` |
| **F-3** | Dar de alta (`allowPlayer`) y banear (`banPlayer`) desde `JoyfeGame` | `PENDIENTE` | `Evidencias/F-03_alta_baneo_game.png` |
| **F-4** | Registro de jugador con alias (`cq_player`) y rechazo si no está permitido | `PENDIENTE` | `Evidencias/F-04_registro_jugador.png` |
| **F-5** | Swap de ETH por tokens JOY (`swapEthToJoy`) | `PENDIENTE` | `Evidencias/F-05_swap_eth_joy.png` |
| **F-6** | Creación y activación/desactivación de ítem en catálogo | `PENDIENTE` | `Evidencias/F-06_catalogo_items.png` |
| **F-7** | Aprobación (`approve`) y compra de ítem (`buyItem`) | `PENDIENTE` | `Evidencias/F-07_compra_item.png` |
| **F-8** | Consulta de perfil (`getPlayerProfile`) e inventario (`getPlayerInventory`) | `N/A (view)` | `Evidencias/F-08_perfil_inventario.png` |
| **F-9** | Retirada automática de ETH al superar umbral (`0.001 ETH`) | `PENDIENTE` | `Evidencias/F-09_retirada_automatica.png` |
| **F-10** | Funcionalidad libre: recompensa de JOY (`rewardPlayer`) | `PENDIENTE` | `Evidencias/F-10_recompensa_joy.png` |
