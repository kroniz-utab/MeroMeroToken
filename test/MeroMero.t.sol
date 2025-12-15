// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {MeroMero} from "../src/MeroMero.sol";

interface IOwnable {
  error OwnableUnauthorizedAccount(address account);
}

interface IPausable {
  error EnforcedPause();
}

contract MeroMeroTest is Test {
  MeroMero public token;
  address public owner = makeAddr("owner");
  address public user1 = makeAddr("user1");
  address public user2 = makeAddr("user2");

  function setUp() public {
    vm.prank(owner);
    token = new MeroMero(owner);

    vm.prank(owner);
    token.transfer(user1, 1000 * 10 ** 18); //? user 1 punya 1000 Mero
  }


  function testMetadata() public view {
    assertEq(token.name(), "MeroMero");
    assertEq(token.symbol(), "MERO");
    assertEq(token.decimals(), 18);
  }

  function testInitialSupply() public {
    uint256 expectedOwnerBalance = (1000000 - 1000) * 10 ** 18;
    assertEq(token.balanceOf(owner), expectedOwnerBalance);

    assertEq(token.balanceOf(user1), 1000 * 10 ** 18);
  }

  // * Minting test
  function testMintByOwner() public {
    uint256 amountToMint = 500 * 10 ** 18;

    vm.prank(owner);
    token.mint(user1, amountToMint);

    assertEq(token.balanceOf(user1), 1500 * 10 ** 18);
  }

  function testRevertByNonOwner() public {
    vm.prank(user1);
    vm.expectRevert(
      abi.encodeWithSelector(IOwnable.OwnableUnauthorizedAccount.selector, user1)
    );
    token.mint(user1, 1000);
  }

  //* Burning test
  function testBurningToken() public {
    uint256 burnAmount = 100 * 10 ** 18;
    uint256 startBalance = token.balanceOf(user1);

    vm.prank(user1);
    token.burn(burnAmount);

    assertEq(token.balanceOf(user1), startBalance - burnAmount);

    uint256 currentSupply = token.totalSupply();
    assertEq(currentSupply, (1000000 * 10 ** 18) - burnAmount);
  }

  function testBurnExceedsBalance() public {
    uint256 hugeAmount = 2000000 * 10 ** 18;

    vm.prank(user1);
    vm.expectRevert();
    token.burn(hugeAmount);
  }

  // * Pausable Test
  function testPauseBlockTransfer() public {
    vm.prank(owner);
    token.pause();

    assertTrue(token.paused());

    vm.prank(user1);
    vm.expectRevert(IPausable.EnforcedPause.selector);
    token.transfer(user2, 10);
  }

  function testUnpauseResumesTransfer() public {
    vm.prank(owner);
    token.pause();

    vm.prank(owner);
    token.unpause();

    vm.prank(user1);
    bool success = token.transfer(user2, 100);
    assertTrue(success);
    assertEq(token.balanceOf(user2), 100);
  }

  function testRevertPauseByNonOwner() public {
    vm.prank(user1);

    vm.expectRevert(
      abi.encodeWithSelector(IOwnable.OwnableUnauthorizedAccount.selector, user1)
    );

    token.pause();
  }

  // * Test allowance (Approve & TransferFrom)
  function testTransferFrom() public  {
    uint256 allowanceAmount = 500 * 10 ** 18;

    vm.prank(user1);
    token.approve(user2, allowanceAmount);

    assertEq(token.allowance(user1, user2), allowanceAmount);

    vm.prank(user2);
    token.transferFrom(user1, user2, allowanceAmount);

    assertEq(token.balanceOf(user2), allowanceAmount);
    assertEq(token.allowance(user1, user2), 0);
  }
}