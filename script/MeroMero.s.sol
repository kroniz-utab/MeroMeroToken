// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {MeroMero} from "../src/MeroMero.sol";

contract DeployMeroMero is Script {
  function run() external {
    vm.startBroadcast();
    address deployer = msg.sender;
    MeroMero token = new MeroMero(deployer);

    vm.stopBroadcast();

    console.log("MeroMero deployed to:", address(token));
    console.log("Deployer address:", deployer);
  }
}