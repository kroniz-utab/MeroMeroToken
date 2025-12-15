# MeroMero Token (MERO)

![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)
![Framework: Foundry](https://img.shields.io/badge/Framework-Foundry-orange.svg)
![Solidity](https://img.shields.io/badge/Solidity-%5E0.8.20-363636.svg)
![Status](https://img.shields.io/badge/Network-Sepolia%20Testnet-green)

A robust, secure, and gas-optimized ERC-20 token implementation built using **Foundry** and **OpenZeppelin** standards. This project serves as the core smart contract layer for the MeroMero ecosystem, featuring advanced security modules like Pausability and Access Control.

## 📋 Features

This contract implements the following ERC-20 extensions:

- **Standard ERC-20:** Full compliance with EIP-20 (Transfer, Balance, Approval).
- **Burnable (`ERC20Burnable`):** Token holders can destroy their tokens to reduce total supply (Deflationary mechanic).
- **Pausable (`ERC20Pausable`):** Admin can freeze all token transfers in case of a security breach or emergency.
- **Access Control (`Ownable`):** Strict permission management for minting, pausing, and unpausing functions.

## 🛠 Tech Stack

- **Language:** Solidity (`^0.8.20`)
- **Framework:** Foundry (Forge, Cast, Anvil)
- **Libraries:** OpenZeppelin Contracts v5.0
- **Testing:** Foundry Native Tests (`.t.sol`)

## 🏗 Architecture

The `MeroMero` contract utilizes a multi-inheritance structure to ensure modularity and security.

```mermaid
classDiagram
    class ERC20 {
        +mapping balances
        +mapping allowances
        +transfer()
        +approve()
    }
    class Ownable {
        +address owner
        +onlyOwner()
    }
    class Pausable {
        +bool paused
        +pause()
        +unpause()
    }
    class MeroMero {
        +constructor()
        +mint()
        +burn()
        -_update()
    }

    MeroMero --|> ERC20
    MeroMero --|> Ownable
    MeroMero --|> Pausable
    MeroMero --|> ERC20Burnable
```

## 🚀 Deployed Contracts

| Network             | Contract Address                             | Explorer                                                                                             |
| :------------------ | :------------------------------------------- | :--------------------------------------------------------------------------------------------------- |
| **Sepolia Testnet** | `0x5e05a5b6EfED65DBac8E149333450CeB9306c899` | [View on Etherscan](https://sepolia.etherscan.io/address/0x5e05a5b6EfED65DBac8E149333450CeB9306c899) |

_(Pastikan untuk mengganti alamat di atas dengan alamat kontrak MeroMero yang sudah Anda deploy)_

## 📦 Installation & Setup

Ensure you have [Foundry](https://book.getfoundry.sh/getting-started/installation) installed on your machine.

1.  **Clone the repository**

    ```bash
    git clone [https://github.com/](https://github.com/)[USERNAME_GITHUB_ANDA]/meromero-smart-contract.git
    cd meromero-smart-contract
    ```

2.  **Install Dependencies**
    This project uses `git submodules` for dependency management.

    ```bash
    forge install
    ```

3.  **Compile Contracts**
    ```bash
    forge build
    ```

## 🧪 Testing

This project uses Foundry's advanced testing suite. Tests cover Happy Paths (Success) and Sad Paths (Reverts/Errors).

Run the tests with:

```bash
forge test
```

To see detailed logs (gas usage, events), use:

```bash
forge test -vv
```

**Test Coverage Details:**

The unit tests (`test/MeroMero.t.sol`) verify the following core functionalities:

- ✅ **Metadata Validation:** Ensures Token Name ("MeroMero") and Symbol ("MERO") are initialized correctly.
- ✅ **Initial Distribution:** Verifies the deployer/owner receives the correct initial supply (1,000,000 MERO).
- ✅ **Transfer Mechanism:** Tests standard ERC-20 transfers between users.
- ✅ **Access Control:** Ensures restricted functions (like `mint`, `pause`) revert when called by non-owners.
- ✅ **Pausable Security:** Verifies that token transfers are impossible when the contract is in a paused state.

## 🚀 Deployment (Sepolia)

To deploy this contract to the Sepolia testnet live environment:

1.  **Setup Environment Variables:**
    Create a `.env` file in the root directory (ensure this file is listed in `.gitignore` to prevent leakage):

    ```ini
    SEPOLIA_RPC_URL=[https://rpc.sepolia.org](https://rpc.sepolia.org)
    PRIVATE_KEY=[YOUR_PRIVATE_KEY_WITHOUT_0x]
    ETHERSCAN_API_KEY=[YOUR_ETHERSCAN_API_KEY]
    ```

2.  **Load Variables:**

    ```bash
    source .env
    ```

3.  **Run Deployment Script:**
    This command will deploy the contract and automatically verify the source code on Etherscan.
    ```bash
    forge script script/MeroMero.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast --verify
    ```

## 📱 Future Integration (Mobile dApp)

This Smart Contract is architected to serve as the immutable backend for **MeroWallet**, a mobile application built using **Flutter**.

- **Client Framework:** Flutter (Dart)
- **Web3 Library:** `web3dart` & `http`
- **Key Features:** Real-time balance checking, wallet-to-wallet transfers, and transaction history.

## 📄 License

This project is licensed under the **MIT License**.
