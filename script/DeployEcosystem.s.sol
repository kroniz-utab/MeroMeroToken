// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";

// contracts
import {MeroMero} from "../src/tokens/MeroMero.sol";
import {MeroNFT} from "../src/tokens/MeroNFT.sol";
import {MeroSwap} from "../src/exchange/MeroSwap.sol";
import {MeroNFTMarketplace} from "../src/exchange/MeroNFTMarketplace.sol";

// proxy
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract DeployMeroEcosystem is Script {
    uint256 constant SWAP_INITIAL_MERO_LIQUIDITY = 500_000 ether;

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("METAMASK_PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("=============================================");
        console.log("START DEPLOYMENT");
        console.log("Deployer Address:", deployer);
        console.log("Balance:", deployer.balance);
        console.log("=============================================");

        vm.startBroadcast(deployerPrivateKey);
        console.log("1. Deploying MeroMero Token...");

        MeroMero tokenImpl = new MeroMero();
        bytes memory meroMeroInitData = abi.encodeWithSelector(MeroMero.initialize.selector, deployer);
        MeroMero meroMero = MeroMero(address(new ERC1967Proxy(address(tokenImpl), meroMeroInitData)));

        console.log(" -> MeroMero deployed at:", address(meroMero));

        console.log("2. Deploying MeroNFT Token...");
        MeroNFT nftImpl = new MeroNFT();
        bytes memory meroNFTInitData = abi.encodeWithSelector(MeroNFT.initialize.selector, deployer, 0.1 ether);
        MeroNFT meroNFT = MeroNFT(address(new ERC1967Proxy(address(nftImpl), meroNFTInitData)));

        console.log(" -> MeroNFT deployed at:", address(meroNFT));

        console.log("3. Deploying MeroSwap Exchange...");
        MeroSwap meroSwap = new MeroSwap(address(meroMero));
        meroMero.transfer(address(meroSwap), SWAP_INITIAL_MERO_LIQUIDITY);
        console.log("Send ", SWAP_INITIAL_MERO_LIQUIDITY / 1 ether, " MERO to MeroSwap for liquidity");
        console.log(" -> MeroSwap deployed at:", address(meroSwap));

        console.log("4. Deploying MeroNFTMarketplace...");
        MeroNFTMarketplace marketplaceImpl = new MeroNFTMarketplace(address(meroNFT), address(meroMero));
        bytes memory marketplaceInitData = abi.encodeWithSelector(MeroNFTMarketplace.initialize.selector, deployer);
        MeroNFTMarketplace meroNFTMarketplace =
            MeroNFTMarketplace(address(new ERC1967Proxy(address(marketplaceImpl), marketplaceInitData)));
        console.log(" -> MeroNFTMarketplace deployed at:", address(meroNFTMarketplace));

        vm.stopBroadcast();

        console.log("=============================================");
        console.log("DEPLOYMENT COMPLETED");
        console.log("MeroMero Token Address:", address(meroMero));
        console.log("MeroNFT Token Address:", address(meroNFT));
        console.log("MeroSwap Exchange Address:", address(meroSwap));
        console.log("MeroNFTMarketplace Address:", address(meroNFTMarketplace));
        console.log("=============================================");
    }
}
