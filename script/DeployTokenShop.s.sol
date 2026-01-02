//SPDX-License-Identifier: MIT

pragma solidity ^0.8.26;

import {Script, console2} from "forge-std/Script.sol";
import {TokenShop} from "../src/TokenShop.sol";
import {CLFToken} from "../src/CLFToken.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {MockV3Aggregator} from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";

contract DeployTokenShop is Script {
    function run() external returns (TokenShop, HelperConfig, CLFToken, address) {
        HelperConfig helperConfig = new HelperConfig();
        address priceFeedAddress = helperConfig.getConfig().priceFeedAddress;
        address deployerAddress = helperConfig.getConfig().wallet;

        vm.startBroadcast(deployerAddress);
        CLFToken token = new CLFToken();
        TokenShop shop = new TokenShop(
            address(token),
            MockV3Aggregator(priceFeedAddress),
            helperConfig.TOKEN_DECIMALS(),
            helperConfig.TOKEN_USD_PRICE()
        );
        token.grantRole(token.MINTER_ROLE(), address(shop));
        vm.stopBroadcast();

        return (shop, helperConfig, token, deployerAddress);
    }
}
