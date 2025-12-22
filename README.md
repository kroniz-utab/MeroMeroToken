# MeroMero Ecosystem

![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)
![Framework: Foundry](https://img.shields.io/badge/Framework-Foundry-orange.svg)
![Solidity](https://img.shields.io/badge/Solidity-%5E0.8.20-363636.svg)
![Status](https://img.shields.io/badge/Network-Sepolia%20Testnet-green)

A comprehensive Web3 ecosystem built on the Sepolia Testnet, featuring a native ERC-20 token, an NFT collection, a decentralized exchange (Swap), and an NFT Marketplace. Built using **Foundry** and **OpenZeppelin** upgradeable contracts.

## 🌍 Ecosystem Overview

The MeroMero project consists of four main components:

1.  **MeroMero Token ($MERO)**: The native currency of the ecosystem. An upgradeable ERC-20 token with Pausable, Burnable, and Permit capabilities.
2.  **MeroNFT Collection**: An upgradeable ERC-721 NFT collection with royalty support and URI storage.
3.  **MeroSwap**: A decentralized exchange allowing users to swap ETH for $MERO tokens.
4.  **MeroNFT Marketplace**: A platform for listing, buying, and selling MeroNFTs using $MERO tokens.

## 🚀 Deployed Contracts (Sepolia Testnet)

| Contract                   | Type            | Address                                      | Etherscan                                                                               |
| -------------------------- | --------------- | -------------------------------------------- | --------------------------------------------------------------------------------------- |
| **MeroMero Token ($MERO)** | Proxy (ERC1967) | `0x3d56169a0565674a38e36b290f5ab77f1d74b480` | [View](https://sepolia.etherscan.io/address/0x3d56169a0565674a38e36b290f5ab77f1d74b480) |
|                            | Implementation  | `0x12582b2c5b4f8d6ebe1ab0bfb9df2b97fabd884f` | [View](https://sepolia.etherscan.io/address/0x12582b2c5b4f8d6ebe1ab0bfb9df2b97fabd884f) |
| **MeroNFT Collection**     | Proxy (ERC1967) | `0x261e7b78c9cb5d7cf81e4e4e03476d6a25996085` | [View](https://sepolia.etherscan.io/address/0x261e7b78c9cb5d7cf81e4e4e03476d6a25996085) |
|                            | Implementation  | `0xaac7dd090e4b2796ad62a806fea19c214ac79613` | [View](https://sepolia.etherscan.io/address/0xaac7dd090e4b2796ad62a806fea19c214ac79613) |
| **MeroNFT Marketplace**    | Proxy (ERC1967) | `0x0c7150943b3a7826dcaae3b8014e0bd13555d56a` | [View](https://sepolia.etherscan.io/address/0x0c7150943b3a7826dcaae3b8014e0bd13555d56a) |
|                            | Implementation  | `0x51f053f96289203001607edb221d25d4078fb74b` | [View](https://sepolia.etherscan.io/address/0x51f053f96289203001607edb221d25d4078fb74b) |
| **MeroSwap**               | Immutable       | `0xb24239bf89b1aa02a3d5bf6c002a8368a79b18f7` | [View](https://sepolia.etherscan.io/address/0xb24239bf89b1aa02a3d5bf6c002a8368a79b18f7) |

> 📝 **For Web Implementation**: Use `https://sepolia.etherscan.io/address/{contractAddress}` as the base URL pattern for linking to contract pages in your web application.

## 📋 Features

### MeroMero Token ($MERO)

- **Standard ERC-20:** Full compliance with EIP-20.
- **Upgradeable (UUPS):** Logic can be upgraded without changing the contract address.
- **Burnable:** Token holders can destroy tokens.
- **Pausable:** Admin can freeze transfers in emergencies.
- **Permit:** Gasless approvals (EIP-2612).

### MeroNFT

- **ERC-721:** Standard NFT implementation.
- **Upgradeable (UUPS):** Logic can be upgraded.
- **Royalty Standard (EIP-2981):** Supports on-chain royalties.
- **URI Storage:** Metadata management.

### MeroSwap

- **ETH to Token Swap:** Buy $MERO with ETH.
- **Token to ETH Swap:** Sell $MERO for ETH.
- **Liquidity Management:** Owner can withdraw ETH and Tokens.

### MeroNFT Marketplace

- **Listings:** Users can list NFTs for sale in $MERO.
- **Buying:** Users can purchase listed NFTs.
- **Fees:** Platform fees and Royalties are automatically handled.
- **Cancellations:** Sellers can cancel listings.
- **Updates:** Sellers can update listing prices.

## 🛠 Tech Stack

- **Language:** Solidity (`^0.8.20`)
- **Framework:** Foundry (Forge, Cast, Anvil)
- **Libraries:** OpenZeppelin Contracts Upgradeable v5.0
- **Testing:** Foundry Native Tests (`.t.sol`)

## 🏗 Architecture

The project uses a shared `BaseContract` for common functionality like Ownership, Pausability, and UUPS Upgradability across the upgradeable contracts.

```mermaid
classDiagram
    class BaseContract {
        <<Abstract>>
        +initialize()
        +pause()
        +unpause()
        +authorizeUpgrade()
    }
    class MeroMero {
        +mint()
        +burn()
    }
    class MeroNFT {
        +safeMint()
        +setTokenURI()
    }
    class MeroNFTMarketplace {
        +listNFT()
        +buyNFT()
    }

    BaseContract <|-- MeroMero
    BaseContract <|-- MeroNFT
    BaseContract <|-- MeroNFTMarketplace
```

## 📦 Installation & Testing

1. **Clone the repository**

   ```bash
   git clone <repo-url>
   cd meromero_project
   ```

2. **Install dependencies**

   ```bash
   forge install
   ```

3. **Run Tests**

   ```bash
   forge test
   ```

4. **Deploy (Script)**
   ```bash
   forge script script/DeployEcosystem.s.sol --rpc-url <your_rpc_url> --private-key <your_private_key> --broadcast
   ```
