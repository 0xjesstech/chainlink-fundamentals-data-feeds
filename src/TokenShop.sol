// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {CLFToken} from "./CLFToken.sol";

contract TokenShop is Ownable {
    AggregatorV3Interface internal immutable i_priceFeed;
    CLFToken public immutable i_token;
    uint8 public immutable i_tokenDecimals;
    int256 public immutable i_tokenUsdPrice;

    event BalanceWithdrawn();

    error TokenShop__ZeroETHSent();
    error TokenShop__CouldNotWithdraw();

    constructor(address tokenAddress, AggregatorV3Interface priceFeedAddress, uint8 tokenDecimals, int256 tokenUsdPrice)
        Ownable(msg.sender)
    {
        i_token = CLFToken(tokenAddress);
        i_priceFeed = priceFeedAddress;
        i_tokenDecimals = tokenDecimals;
        i_tokenUsdPrice = tokenUsdPrice;
    }

    /**
     * Returns the latest answer
     */
    function getChainlinkDataFeedLatestAnswer() public view returns (int256) {
        (, /*uint80 roundID*/ int256 price,/*uint startedAt*/ /*uint timeStamp*/ /*uint80 answeredInRound*/,,) =
            i_priceFeed.latestRoundData();
        return price;
    }

    function amountToMint(uint256 amountInEth) public view returns (uint256) {
        // Sent amountETH, convert to USD amount
        uint256 ethUsd = uint256(getChainlinkDataFeedLatestAnswer()) * 10 ** 10; // ETH/USD price with 8 decimal places -> 18 decimals
        uint256 ethAmountInUsd = (amountInEth * ethUsd) / 10 ** 18; // ETH = 18 decimals
        return (ethAmountInUsd * 10 ** i_tokenDecimals) / uint256(i_tokenUsdPrice); // * 10 ** TOKEN_DECIMALS since tokenAmount needs to be in TOKEN_DECIMALS
    }

    receive() external payable {
        // convert the ETH amount to a token amount to mint
        if (msg.value == 0) {
            revert TokenShop__ZeroETHSent();
        }
        i_token.mint(msg.sender, amountToMint(msg.value));
    }

    function withdraw() external onlyOwner {
        (bool success,) = payable(owner()).call{value: address(this).balance}("");
        if (!success) {
            revert TokenShop__CouldNotWithdraw();
        }
        emit BalanceWithdrawn();
    }
}
