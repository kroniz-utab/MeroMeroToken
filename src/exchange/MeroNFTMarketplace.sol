// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {BaseContract} from "../abstract/BaseContract.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ReentrancyGuardUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/ReentrancyGuardUpgradeable.sol";
import {IERC2981} from "@openzeppelin/contracts/interfaces/IERC2981.sol";

contract MeroNFTMarketplace is BaseContract, ReentrancyGuardUpgradeable {
    struct Listing {
        address seller;
        uint256 price;
        bool isActive;
    }

    IERC721 public immutable nftContract;
    IERC20 public immutable paymentToken;

    uint256 public constant PLATFORM_FEE_BPS = 250;
    uint256 public constant TOTAL_BPS = 10000;

    mapping(uint256 => Listing) public listings;

    event NFTListed(address indexed seller, uint256 indexed tokenId, uint256 price);
    event NFTSold(address indexed buyer, uint256 indexed tokenId, uint256 price);
    event NFTDelisted(address indexed seller, uint256 indexed tokenId);

    constructor(address _nftAddress, address _paymentTokenAddress) {
        require(_nftAddress != address(0), "Invalid NFT address");
        require(_paymentTokenAddress != address(0), "Invalid payment token address");

        nftContract = IERC721(_nftAddress);
        paymentToken = IERC20(_paymentTokenAddress);
        _disableInitializers();
    }

    function initialize(address initialOwner) public initializer {
        __BaseContract_init(initialOwner);
        __ReentrancyGuard_init();
    }

    function listItem(uint256 tokenId, uint256 price) external whenNotPaused {
        require(price > 0, "Price must be greater than zero");
        require(nftContract.ownerOf(tokenId) == msg.sender, "You do not own this NFT");

        require(
            nftContract.getApproved(tokenId) == address(this)
                || nftContract.isApprovedForAll(msg.sender, address(this)),
            "Marketplace not approved"
        );

        listings[tokenId] = Listing(msg.sender, price, true);
        emit NFTListed(msg.sender, tokenId, price);
    }

    function delistItem(uint256 tokenId) external whenNotPaused {
        Listing memory listedItem = listings[tokenId];
        require(listedItem.isActive, "NFT not listed");
        require(listedItem.seller == msg.sender, "You are not the seller");
        require(nftContract.ownerOf(tokenId) == listedItem.seller, "Seller no longer owns the NFT");

        delete listings[tokenId];
        emit NFTDelisted(msg.sender, tokenId);
    }

    function buyItem(uint256 tokenId) external nonReentrant whenNotPaused {
        Listing memory listedItem = listings[tokenId];
        require(listedItem.isActive, "NFT not listed");
        require(nftContract.ownerOf(tokenId) == listedItem.seller, "Seller no longer owns the NFT");
        require(paymentToken.balanceOf(msg.sender) >= listedItem.price, "Insufficient balance to buy NFT");
        require(paymentToken.allowance(msg.sender, address(this)) >= listedItem.price, "Insufficient token allowance");

        uint256 totalPrice = listedItem.price;
        uint256 platformShare = (totalPrice * PLATFORM_FEE_BPS) / TOTAL_BPS;

        address royaltyReceiver;
        uint256 royaltyAmount;

        if (nftContract.supportsInterface(type(IERC2981).interfaceId)) {
            (royaltyReceiver, royaltyAmount) = IERC2981(address(nftContract)).royaltyInfo(tokenId, totalPrice);
        } else {
            royaltyReceiver = address(0);
            royaltyAmount = 0;
        }

        require(platformShare + royaltyAmount <= totalPrice, "Invalid royalty or platform fee");
        uint256 sellerShare = totalPrice - platformShare - royaltyAmount;

        if (platformShare > 0) {
            require(paymentToken.transferFrom(msg.sender, owner(), platformShare), "Platform fee transfer failed");
        }

        if (royaltyAmount > 0 && royaltyReceiver != address(0)) {
            require(paymentToken.transferFrom(msg.sender, royaltyReceiver, royaltyAmount), "Royalty transfer failed");
        }

        require(paymentToken.transferFrom(msg.sender, listedItem.seller, sellerShare), "Seller payment failed");

        nftContract.safeTransferFrom(listedItem.seller, msg.sender, tokenId);

        delete listings[tokenId];
        emit NFTSold(msg.sender, tokenId, totalPrice);
    }
}
