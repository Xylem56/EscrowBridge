// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/EscrowWithArbitrator.sol";

contract DeployEscrow is Script {
    function run() external {
        // Load private key from .env
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        // Start broadcast
        vm.startBroadcast(deployerPrivateKey);

        // Deploy contract
        EscrowWithArbitrator escrow = new EscrowWithArbitrator();

        console.log("EscrowWithArbitrator deployed at:", address(escrow));

        vm.stopBroadcast();
    }
}
