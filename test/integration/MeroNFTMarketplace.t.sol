// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.30;

import {Test, console} from "forge-std/Test.sol";
import {MeroMero} from "../../src/tokens/MeroMero.sol";
import {MeroNFT} from "../../src/tokens/MeroNFT.sol";
import {MeroNFTMarketplace} from "../../src/exchange/MeroNFTMarketplace.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract MeroNFTMarketplaceTest is Test {
    MeroMero public token;
    MeroNFT public nft;
    MeroNFTMarketplace public marketplace;

    address public admin = makeAddr("admin");
    address public creator = makeAddr("creator");
    address public buyer = makeAddr("buyer");
    address public otherUser = makeAddr("otherUser");

    function setUp() public {
        vm.startPrank(admin);

        MeroMero tokenImpl = new MeroMero();
        bytes memory tokenInitData = abi.encodeWithSelector(MeroMero.initialize.selector, admin);
        token = MeroMero(address(new ERC1967Proxy(address(tokenImpl), tokenInitData)));

        MeroNFT nftImpl = new MeroNFT();
        bytes memory nftInitData = abi.encodeWithSelector(MeroNFT.initialize.selector, admin, 0.1 ether);
        nft = MeroNFT(address(new ERC1967Proxy(address(nftImpl), nftInitData)));

        MeroNFTMarketplace marketplaceImpl = new MeroNFTMarketplace(address(nft), address(token));
        marketplace = MeroNFTMarketplace(
            address(
                new ERC1967Proxy(
                    address(marketplaceImpl), abi.encodeWithSelector(MeroNFTMarketplace.initialize.selector, admin)
                )
            )
        );

        token.mint(buyer, 2 ether);
        token.mint(otherUser, 2 ether);

        vm.stopPrank();
    }

    function _createItem() internal {
        vm.startPrank(creator);
        vm.deal(creator, 1 ether);
        nft.buyCreatorLicense{value: nft.licensePrice()}();
        nft.mintNFT("ipfs://token-metadata-uri");

        vm.stopPrank();
    }

    function _listItem(uint256 tokenId, uint256 priceOnMero) internal {
        vm.startPrank(creator);
        nft.approve(address(marketplace), tokenId);
        marketplace.listItem(tokenId, priceOnMero);
        vm.stopPrank();
    }

    function test_ListItemToMarketplace() public {
        _createItem();
        _listItem(1, 0.55 ether);

        (address seller, uint256 priceOnMero, bool isActive) = marketplace.listings(1);
        assertEq(seller, creator);
        assertEq(priceOnMero, 0.55 ether);
        assertEq(isActive, true);
    }

    function test_BuyItemDistributionFee() public {
        uint256 price = 1000;
        uint256 marketplaceFeeBps = 250; // 2.5%
        uint256 totalBps = 10000;

        uint256 buyerInitialBalance = token.balanceOf(buyer);
        uint256 creatorInitialBalance = token.balanceOf(creator);

        _createItem();
        _listItem(1, price);

        vm.startPrank(buyer);
        token.approve(address(marketplace), price);

        marketplace.buyItem(1);

        uint256 expectedMarketplaceFee = (price * marketplaceFeeBps) / totalBps;

        assertEq(token.balanceOf(buyer), buyerInitialBalance - price);
        assertEq(token.balanceOf(creator), creatorInitialBalance + (price - expectedMarketplaceFee));
        vm.stopPrank();
    }

    function test_BuyItemToThirdHand() public {
        uint256 initialPrice = 1000;
        uint256 secondHandPrice = 2000;

        uint256 marketplaceFeeBps = 250; // 2.5%
        uint256 totalBps = 10000;

        uint256 buyerInitialBalance = token.balanceOf(buyer);
        uint256 creatorInitialBalance = token.balanceOf(creator);
        uint256 otherUserInitialBalance = token.balanceOf(otherUser);

        _createItem();
        _listItem(1, initialPrice);

        vm.startPrank(buyer);
        token.approve(address(marketplace), initialPrice);

        marketplace.buyItem(1);

        assertEq(nft.ownerOf(1), buyer);

        nft.approve(address(marketplace), 1);
        marketplace.listItem(1, secondHandPrice);

        vm.stopPrank();

        vm.startPrank(otherUser);
        token.approve(address(marketplace), secondHandPrice);
        marketplace.buyItem(1);

        assertEq(nft.ownerOf(1), otherUser);
        /**
         * Calculations:
         * First Purchase:
         * - Buyer pays 1000 tokens.
         * - Creator receives 975 tokens (1000 - 2.5% fee).
         * - Marketplace earns 25 tokens as fee.
         *
         * Second Purchase:
         * - OtherUser pays 2000 tokens.
         * - Creator receives 100 tokens as royalty (5% of 2000).
         * - Marketplace earns 50 tokens as fee.
         * - Buyer receives 1850 tokens (2000 - 2.5% fee - 5% royalty).
         */
        uint256 expectedMarketplaceFeeSecond = (secondHandPrice * marketplaceFeeBps) / totalBps;
        uint256 expectedRoyalty = (secondHandPrice * 500) / totalBps; // 5% royalty

        assertEq(
            token.balanceOf(buyer),
            buyerInitialBalance - initialPrice + (secondHandPrice - expectedMarketplaceFeeSecond - expectedRoyalty)
        );
        assertEq(
            token.balanceOf(creator),
            creatorInitialBalance + (initialPrice - (initialPrice * marketplaceFeeBps) / totalBps) + expectedRoyalty
        );
        assertEq(
            token.balanceOf(otherUser),
            otherUserInitialBalance - secondHandPrice
        );

        vm.stopPrank();
    }

    function test_CancelListing() public {
        _createItem();
        _listItem(1, 0.55 ether);

        vm.startPrank(creator);
        marketplace.delistItem(1);

        (,, bool isActive) = marketplace.listings(1);
        assertEq(isActive, false);
        vm.stopPrank();
    }

    function test_RevertWhen_CancelingTwice() public {
        _createItem();
        _listItem(1, 0.55 ether);

        vm.startPrank(creator);
        marketplace.delistItem(1);

        vm.expectRevert();
        marketplace.delistItem(1);
        vm.stopPrank();
    }

    function test_RevertWhen_BuyingDelistItem() public {
        _createItem();
        _listItem(1, 0.55 ether);

        vm.startPrank(creator);
        marketplace.delistItem(1);
        vm.stopPrank();

        vm.startPrank(buyer);
        token.approve(address(marketplace), 0.55 ether);
        vm.expectRevert();
        marketplace.buyItem(1);
        vm.stopPrank();
    }
}
