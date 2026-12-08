// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {Heirloom} from "../src/Heirloom.sol";
import {MockStock} from "../src/MockStock.sol";

/// Deploy Heirloom plus two labelled test stock tokens.
/// Base Sepolia: forge script script/Deploy.s.sol --rpc-url https://sepolia.base.org --broadcast
/// The deployer key comes from PRIVATE_KEY in the environment, never in code.
contract Deploy is Script {
    function run() external {
        uint256 key = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(key);
        Heirloom heirloom = new Heirloom();
        MockStock tNVDA = new MockStock("Test NVIDIA Stock (test token)", "tNVDA");
        MockStock tAAPL = new MockStock("Test Apple Stock (test token)", "tAAPL");
        vm.stopBroadcast();
        console.log("Heirloom", address(heirloom));
        console.log("tNVDA", address(tNVDA));
        console.log("tAAPL", address(tAAPL));
    }
}
