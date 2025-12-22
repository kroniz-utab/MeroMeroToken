// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {MeroNFT} from "../../src/tokens/MeroNFT.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract MeroNFTTest is Test {
    MeroNFT public nft;
    address admin = makeAddr("admin");
    address creator = makeAddr("creator");
    address user = makeAddr("user");

    function setUp() public {
        vm.startPrank(admin);

        MeroNFT nftImpl = new MeroNFT();
        bytes memory initialData = abi.encodeWithSelector(MeroNFT.initialize.selector, admin, 0.1 ether);

        nft = MeroNFT(address(new ERC1967Proxy(address(nftImpl), initialData)));

        vm.stopPrank();
    }

    function test_BuyLicense() public {
        vm.deal(creator, 1 ether);
        vm.startPrank(creator);
        nft.buyCreatorLicense{value: nft.licensePrice()}();

        assertTrue(nft.isCreator(creator));
        vm.stopPrank();
    }

    function test_RevertIf_BuyLicenseWithInsufficientPayment() public {
        vm.deal(creator, 1 ether);
        vm.startPrank(creator);

        vm.expectRevert("Incorrect payment amount");
        nft.buyCreatorLicense{value: 0.05 ether}();
        vm.stopPrank();
    }

    function test_MintNFT() public {
        vm.deal(creator, 1 ether);

        vm.startPrank(creator);
        nft.buyCreatorLicense{value: nft.licensePrice()}();

        nft.mintNFT("ipfs://token-metadata-uri");

        assertEq(nft.ownerOf(1), creator);
        assertEq(nft.tokenURI(1), "ipfs://token-metadata-uri");
        vm.stopPrank();
    }

    function test_RevertIf_NonCreatorMintsNFT() public {
        vm.prank(user);

        vm.expectRevert("You need a Creator License to mint NFTs");
        nft.mintNFT("ipfs://token-metadata-uri");
    }

    function test_RoyaltyInfo() public {
        vm.deal(creator, 1 ether);

        vm.startPrank(creator);
        nft.buyCreatorLicense{value: nft.licensePrice()}();

        nft.mintNFT("ipfs://token-metadata-uri");

        (address receiver, uint256 royaltyAmount) = nft.royaltyInfo(1, 10000);

        assertEq(receiver, creator);
        assertEq(royaltyAmount, 500); // 5% of 10000
        vm.stopPrank();
    }
}
