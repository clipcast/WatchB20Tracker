// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {B20Constants} from "base-std/lib/B20Constants.sol";
import {B20FactoryLib} from "base-std/lib/B20FactoryLib.sol";
import {IB20Factory} from "base-std/interfaces/IB20Factory.sol";
import {StdPrecompiles} from "base-std/StdPrecompiles.sol";

contract CreateWatchB20 is Script {
    function run() external returns (address token) {
        address account = vm.envAddress("ACCOUNT_ADDRESS");

        // Salt unik untuk WatchB20Tracker
        bytes32 salt = keccak256("watchb20tracker-v1");

        // Params: name, symbol, admin, decimals
        bytes memory params = B20FactoryLib.encodeAssetCreateParams(
            "WatchB20",   // name
            "WCB",         // symbol
            account,          // initial admin
            18              // decimals
        );

        // initCalls: grant MINT_ROLE + set supply cap 1 juta
        bytes[] memory initCalls = new bytes[](2);
        initCalls[0] = B20FactoryLib.encodeGrantRole(
            B20Constants.MINT_ROLE, account
        );
        initCalls[1] = B20FactoryLib.encodeUpdateSupplyCap(
            1_000_000e18  // 1 juta token
        );

        vm.startBroadcast();
        token = StdPrecompiles.B20_FACTORY.createB20(
            IB20Factory.B20Variant.ASSET,
            salt,
            params,
            initCalls
        );
        vm.stopBroadcast();

        console.log("WatchB20 token deployed at:", token);
    }
}