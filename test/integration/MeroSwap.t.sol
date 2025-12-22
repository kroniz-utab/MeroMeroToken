// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {MeroSwap} from "../../src/exchange/MeroSwap.sol";
import {MeroMero} from "../../src/tokens/MeroMero.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract MeroSwapIntegrationTest is Test {
    MeroMero public meroToken;
    MeroSwap public meroSwap;

    address public owner;
    address public user1;

    uint256 RATE_PER_ETH = 100_000;

    function setUp() public {
        owner = makeAddr("owner");
        user1 = makeAddr("user1");

        vm.startPrank(owner);

        // Deploy MeroMero token
        MeroMero implementation = new MeroMero();
        bytes memory initData = abi.encodeWithSelector(MeroMero.initialize.selector, owner);
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        meroToken = MeroMero(address(proxy));

        // Deploy MeroSwap exchange
        meroSwap = new MeroSwap(address(meroToken));

        // Fund MeroSwap with tokens
        uint256 initialTokens = 500_000 * 10 ** meroToken.decimals();
        meroToken.transfer(address(meroSwap), initialTokens);

        vm.stopPrank();
    }

    function test_FullCycle_BuyAndSell() public {
        vm.startPrank(user1);

        vm.deal(user1, 2 ether);

        uint256 tokenBuyAmount = 0.5 ether;

        meroSwap.buyTokens{value: tokenBuyAmount}();
        assertEq(meroToken.balanceOf(user1), RATE_PER_ETH * tokenBuyAmount);
        assertEq(user1.balance, 2 ether - tokenBuyAmount);

        meroToken.approve(address(meroSwap), RATE_PER_ETH * tokenBuyAmount);
        meroSwap.sellTokens(RATE_PER_ETH * tokenBuyAmount);
        assertEq(meroToken.balanceOf(user1), 0);
        assertEq(user1.balance, 2 ether);

        vm.stopPrank();
    }

    function test_RevertIf_SellWithoutApprove() public {
        vm.startPrank(owner);
        vm.deal(address(meroSwap), 1 ether);
        vm.stopPrank();

        vm.startPrank(user1);
        vm.deal(user1, 10 ether);

        meroSwap.buyTokens{value: 1 ether}();

        vm.expectRevert();
        meroSwap.sellTokens(RATE_PER_ETH * 1 ether);

        vm.stopPrank();
    }

    function test_RevertIf_UserBuysMoreThanSupply() public {
        vm.startPrank(user1);
        vm.deal(user1, 10 ether);

        vm.expectRevert("Not enough tokens in the reserve");
        meroSwap.buyTokens{value: 9 ether}();

        vm.stopPrank();
    }
}
