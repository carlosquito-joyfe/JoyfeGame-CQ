# Datos del Despliegue y Evidencias — JoyfeGame (CQ)

- **Alumno:** Carlos Quito (CQ)
- **Red de pruebas (Testnet):** Ethereum Sepolia (`Chain ID: 11155111`)
- **EOA del despliegue (Owner):** `0x45dB30abAAeDA661a83501122Ab28D9be4e4cCBA`
- **Cuenta jugador de pruebas:** `0xa12F254F9Ff59AB26a09dB1D7f2c1c7c63d6B881`

---

## 1. Contratos desplegados y verificados en Sepolia

| Contrato | Dirección (`0x...`) | Enlace Etherscan Sepolia (Verificado) |
| :--- | :--- | :--- |
| `JoyfeToken` | `0x404fc25D1a533442FF4D8B42cb64Bd350523B95C` | https://sepolia.etherscan.io/address/0x404fc25D1a533442FF4D8B42cb64Bd350523B95C#code |
| `JoyfeWhitelist` | `0xe7b656b44B5D5fff06D55a1e82d7aad677C96C60` | https://sepolia.etherscan.io/address/0xe7b656b44B5D5fff06D55a1e82d7aad677C96C60#code |
| `JoyfeGame` | `0x37AA7fE486b21997459B11A9fd6CE5e6C066B96B` | https://sepolia.etherscan.io/address/0x37AA7fE486b21997459B11A9fd6CE5e6C066B96B#code |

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
| **F-1** | Intento de `mint` desde cuenta no autorizada (TX revertida) | `0xdef802a358bfaf7b92fd87396d429f1544c972f94d90e3aaf5b656caa4ac0e0e` | `Evidencias/F-01_mint_no_autorizado.png` |
| **F-2** | Permitir, banear, desbanear y consultar estado en `JoyfeWhitelist` | `allowAddress`: `0x3ddd9adfb5aac0f315165b8c3606f69eb822f4a1b493cefdbafa16745074658b`<br>`banAddress`: `0x48fbaaaab742191b42e8121bb44ecf90184b1b278bf8bf04d5198fef6be29ad6`<br>`unbanAddress`: `0xa60fa9b07fc058bf0c67b112f716deb72a83f475de2553c8f6bde098db3e55d5` | `Evidencias/F-02_whitelist_estados.png` |
| **F-3** | Dar de alta (`allowPlayer`) y banear (`banPlayer`) desde `JoyfeGame` | `allowPlayer`: `0x3068c4c03747575e5aa309324dcc2e851ff8b48aff5628c7b2f99afead591b6d`<br>`banPlayer`: `0x794265c54f18e78272b0462a8de36ebcff44e5f0003e1379085978a17be895a2` | `Evidencias/F-03_alta_baneo_game.png` |
| **F-4** | Registro de jugador con alias (`cq_player`) y rechazo si no está permitido | Rechazo: `0x9704b8bc4c932b63336453ac39b280ddef8c10af5e4f41d95a6d8922282e1efb`<br>Registro: `0x55215a95f6ac710140ae614a382acf542b4f28b34b98c4242c3b730b218627ec` | `Evidencias/F-04_rechazo_no_permitido.png`, `Evidencias/F-04_registro_jugador.png` |
| **F-5** | Swap de `0.0006 ETH` por `0.6 JOY` (`swapEthToJoy`) | `0xeee27be10b628e17762b7c2cc56328731e8010486803f4fd2b33584d19771d6e` | `Evidencias/F-05_swap_eth_joy.png` |
| **F-6** | Creación de ítem (`Espada CQ`) y desactivación/reactivación | `createItem`: `0x3ab367df62f86cc6d36c6229bcf55f8ff5fd2ec491c633a364f863234eec534b`<br>`setItemActive(1, false)`: `0x3e5fa793821e3bf696a6ebbd87a44599a171779fc57fdf7c23dd124762bf1aab`<br>`setItemActive(1, true)`: `0x3139f0e32407eb7089225374ed127238dff220a66b27638b822d8fa01e8aff9b` | `Evidencias/F-06_catalogo_items.png` |
| **F-7** | Aprobación (`approve` de `0.5 JOY`) y compra de ítem (`buyItem(1)`) | `approve`: `0x1120ad2a80ea1e3df066781d017153eb3067f6c1011efebaa687857cf56c068a`<br>`buyItem`: `0x635fd5b0d6ace6eee97f613cfe3f7990e1c7a58faeebf9a9ceb94cf278c1e943` | `Evidencias/F-07_compra_item.png` |
| **F-8** | Consulta de perfil (`getPlayerProfile`) e inventario (`getPlayerInventory`) | `N/A (view)` | `Evidencias/F-08_perfil_inventario.png` |
| **F-9** | Retirada automática on-chain de `0.0011 ETH` al superar umbral (`0.001 ETH`) | `0x6e76f3b7d1a6cc7c94cfc02bf0ea816a649859d7657257b87f7e55792aa694c3` | `Evidencias/F-09_retirada_automatica.png` |
| **F-10** | Funcionalidad libre: recompensa de `1 JOY` (`rewardPlayer`) | `0x42c71c3595514bccbb7fdfc4b4af63a3e2dc3f3fa41f5a428c9e2827c281eb7c` | `Evidencias/F-10_recompensa_joy.png` |
