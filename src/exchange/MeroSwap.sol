// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract MeroSwap is Ownable, ReentrancyGuard {
    IERC20 public meroToken;
    uint256 public TOKEN_PER_ETH = 100_000;

    event TokensPurchased(address indexed buyer, uint256 ethAmount, uint256 tokenAmount);
    event TokensSold(address indexed seller, uint256 tokenAmount, uint256 ethAmount);

    constructor(address _tokenAdress) Ownable(msg.sender) {
        require(_tokenAdress != address(0), "Invalid token address");

        meroToken = IERC20(_tokenAdress);
    }

    function buyTokens() public payable nonReentrant {
        require(msg.value > 0, "Send ETH to buy some tokens");

        uint256 tokenAmount = msg.value * TOKEN_PER_ETH;
        require(meroToken.balanceOf(address(this)) >= tokenAmount, "Not enough tokens in the reserve");

        bool success = meroToken.transfer(msg.sender, tokenAmount);
        require(success, "Token transfer failed");
        emit TokensPurchased(msg.sender, msg.value, tokenAmount);
    }

    function sellTokens(uint256 tokenAmount) public payable nonReentrant {
        require(tokenAmount > 0, "Specify an amount of token to sell");
        require(
            meroToken.balanceOf(msg.sender) >= tokenAmount,
            "Your balance is lower than the amount of tokens you want to sell"
        );

        uint256 ethToPay = tokenAmount / TOKEN_PER_ETH;
        require(address(this).balance >= ethToPay, "Not enough ETH in the reserve");

        bool success = meroToken.transferFrom(msg.sender, address(this), tokenAmount);
        require(success, "Token transfer failed");

        (bool sent,) = payable(msg.sender).call{value: ethToPay}("");
        require(sent, "ETH transfer failed");

        emit TokensSold(msg.sender, tokenAmount, ethToPay);
    }

    function withdrawETH() public onlyOwner nonReentrant {
        (bool success,) = payable(owner()).call{value: address(this).balance}("");
        require(success, "ETH Withdrawal failed");
    }

    function withdrawTokens(uint256 amount) public onlyOwner nonReentrant {
        bool success = meroToken.transfer(owner(), amount);
        require(success, "Token Withdrawal failed");
    }
}
