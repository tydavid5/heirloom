// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {Heirloom} from "../src/Heirloom.sol";
import {MockStock} from "../src/MockStock.sol";

/// Deploy Heirloom plus ten labelled test stock tokens.
/// Base Sepolia: forge script script/Deploy.s.sol --rpc-url https://sepolia.base.org --broadcast
/// The deployer key comes from PRIVATE_KEY in the environment, never in code.
contract Deploy is Script {
    function run() external {
        uint256 key = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(key);
        Heirloom heirloom = new Heirloom();
        MockStock tNVDA = new MockStock("Test NVIDIA Stock (test token)", "tNVDA");
        MockStock tAAPL = new MockStock("Test Apple Stock (test token)", "tAAPL");
        MockStock tMETA = new MockStock("Test Meta Stock (test token)", "tMETA");
        MockStock tGOOGL = new MockStock("Test Alphabet Stock (test token)", "tGOOGL");
        MockStock tAMZN = new MockStock("Test Amazon Stock (test token)", "tAMZN");
        MockStock tTSLA = new MockStock("Test Tesla Stock (test token)", "tTSLA");
        MockStock tMSFT = new MockStock("Test Microsoft Stock (test token)", "tMSFT");
        MockStock tSPXC = new MockStock("Test SpaceX Stock (test token)", "tSPXC");
        MockStock tSNDK = new MockStock("Test SanDisk Stock (test token)", "tSNDK");
        MockStock tMSTR = new MockStock("Test Strategy Stock (test token)", "tMSTR");
        vm.stopBroadcast();
        console.log("Heirloom", address(heirloom));
        console.log("tNVDA", address(tNVDA));
        console.log("tAAPL", address(tAAPL));
        console.log("tMETA", address(tMETA));
        console.log("tGOOGL", address(tGOOGL));
        console.log("tAMZN", address(tAMZN));
        console.log("tTSLA", address(tTSLA));
        console.log("tMSFT", address(tMSFT));
        console.log("tSPXC", address(tSPXC));
        console.log("tSNDK", address(tSNDK));
        console.log("tMSTR", address(tMSTR));
    }
}
