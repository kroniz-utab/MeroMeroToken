// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {MeroMero} from "../../src/tokens/MeroMero.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract MeroMeroTest is Test {
    MeroMero public implementation;
    MeroMero public token;

    address public owner;
    address public user1;
    address public user2;

    function setUp() public {
        owner = makeAddr("owner");
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");

        vm.startPrank(owner);

        implementation = new MeroMero();

        bytes memory initData = abi.encodeWithSelector(MeroMero.initialize.selector, owner);

        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);

        token = MeroMero(address(proxy));

        vm.stopPrank();
    }

    function test_InitialStates() public view {
        assertEq(token.name(), "MeroMero");
        assertEq(token.symbol(), "MERO");
        assertEq(token.decimals(), 18);
        assertEq(token.totalSupply(), 1000000 * 10 ** token.decimals());
        assertEq(token.balanceOf(owner), 1000000 * 10 ** token.decimals());
    }

    function test_Mint() public {
        vm.startPrank(owner);

        uint256 minAmount = 500 ether;

        token.mint(user1, minAmount);

        assertEq(token.balanceOf(user1), minAmount);

        vm.stopPrank();
    }

    function test_RevertWhen_NonOwnerMints() public {
        vm.startPrank(user1);

        vm.expectRevert(
            abi.encodeWithSelector(
                OwnableUpgradeable.OwnableUnauthorizedAccount.selector, // Selector untuk OwnableUnauthorizedAccount(address)
                user1
            )
        );

        token.mint(user1, 100 ether);

        vm.stopPrank();
    }

    function test_Transfer() public {
        vm.startPrank(owner);

        uint256 transferAmount = 100 ether;

        bool success = token.transfer(user1, transferAmount);

        assertTrue(success, "Transfer should be successful");

        assertEq(token.balanceOf(user1), transferAmount);
        assertEq(token.balanceOf(owner), (1_000_000 ether) - transferAmount);

        vm.stopPrank();
    }

    function testFuzz_Mint(uint256 amount) public {
        vm.assume(amount > 0 && amount < 1_000_000 ether);

        vm.startPrank(owner);

        token.mint(user1, amount);

        assertEq(token.balanceOf(user1), amount);

        vm.stopPrank();
    }
}
