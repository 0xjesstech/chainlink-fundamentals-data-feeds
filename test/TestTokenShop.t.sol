//SPDX-License-Identifier: MIT

pragma solidity ^0.8.26;

import {Test, console2} from "forge-std/Test.sol";
import {TokenShop} from "../src/TokenShop.sol";
import {CLFToken} from "../src/CLFToken.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {DeployTokenShop} from "script/DeployTokenShop.s.sol";
import {CodeConstants} from "script/HelperConfig.s.sol";

contract TokenShopTest is Test, CodeConstants {
    TokenShop public tokenShop;
    CLFToken public tokenContract;
    HelperConfig public helperConfig;
    address public deployerAddress;

    address constant PLAYER = address(1);
    uint256 public constant STARTING_USER_BALANCE = 12 ether;

    function setUp() external {
        DeployTokenShop deployer = new DeployTokenShop();
        (tokenShop, helperConfig, tokenContract, deployerAddress) = deployer.run();
        vm.deal(PLAYER, STARTING_USER_BALANCE);
    }

    function testDeployerAddressHasMinterRole() public {
        bytes32 minterRole = tokenContract.MINTER_ROLE();
        assert(tokenContract.hasRole(minterRole, deployerAddress));
    }

    function testTokenShopAddressHasMinterRole() public {
        bytes32 minterRole = tokenContract.MINTER_ROLE();
        assert(tokenContract.hasRole(minterRole, address(tokenShop)));
    }

    // ISSUE: Contract owner (deployer) can mint tokens directly without using the shop. It would be great to limit minting to only the shop contract.
    function testDeployerCanMintTokensDirectly() public {
        vm.deal(deployerAddress, STARTING_USER_BALANCE);
        uint256 amountToMint = 1000 * 10 ** tokenShop.i_tokenDecimals();
        vm.prank(deployerAddress);
        tokenContract.mint(deployerAddress, amountToMint);
        uint256 deployerBalance = tokenContract.balanceOf(deployerAddress);
        assert(deployerBalance == amountToMint);
    }

    function testPlayerCanBuyTokens() public {
        //Player deposit ETH to buy tokens first
        uint256 playerStartingTokenBalance = tokenContract.balanceOf(PLAYER);
        uint256 shopStartingBalance = address(tokenShop).balance;

        vm.prank(PLAYER);
        // Send ETH to the contract (this will trigger the receive function)
        (bool success,) = address(tokenShop).call{value: 1 ether}("");
        require(success, "Failed to send ETH to TokenShop");

        uint256 playerEndingTokenBalance = tokenContract.balanceOf(PLAYER);
        uint256 shopEndingBalance = address(tokenShop).balance;

        console2.log("Player starting token balance:", playerStartingTokenBalance);
        console2.log("Player ending token balance:", playerEndingTokenBalance);
        console2.log("Shop starting ETH balance:", shopStartingBalance);
        console2.log("Shop ending ETH balance:", shopEndingBalance);

        // Check that the player received tokens
        assert(playerEndingTokenBalance > playerStartingTokenBalance);
        assert(shopEndingBalance > shopStartingBalance);
    }

    function testOwnerCanWithdrawFunds() public {
        // First, have the player buy some tokens to fund the shop
        vm.prank(PLAYER);
        (bool success,) = address(tokenShop).call{value: 1 ether}("");
        require(success, "Failed to send ETH to TokenShop");

        uint256 shopBalanceBefore = address(tokenShop).balance;
        uint256 ownerBalanceBefore = deployerAddress.balance;

        // Now, have the owner withdraw the funds
        vm.prank(deployerAddress);
        tokenShop.withdraw();

        uint256 shopBalanceAfter = address(tokenShop).balance;
        uint256 ownerBalanceAfter = deployerAddress.balance;

        console2.log("Shop balance before withdraw:", shopBalanceBefore);
        console2.log("Shop balance after withdraw:", shopBalanceAfter);
        console2.log("Owner balance before withdraw:", ownerBalanceBefore);
        console2.log("Owner balance after withdraw:", ownerBalanceAfter);

        // Check that the shop's balance is zero and the owner's balance increased
        assert(shopBalanceAfter == 0);
        assert(ownerBalanceAfter > ownerBalanceBefore);
    }
}
