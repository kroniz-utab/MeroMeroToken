// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.20;

import {BaseContract} from "../abstract/BaseContract.sol";
import {
    ERC721URIStorageUpgradeable
} from "@openzeppelin/contracts-upgradeable/token/ERC721/extensions/ERC721URIStorageUpgradeable.sol";
import {ERC2981Upgradeable} from "@openzeppelin/contracts-upgradeable/token/common/ERC2981Upgradeable.sol";

contract MeroNFT is BaseContract, ERC721URIStorageUpgradeable, ERC2981Upgradeable {
    uint256 public nextTokenid;
    uint256 public licensePrice;

    uint256 public constant DEFAULT_ROYALTY_BPS = 500; // 5%

    mapping(address => bool) public isCreator;

    event LicensePurchased(address indexed buyer);
    event NFTMinted(address indexed creator, uint256 tokenId, string tokenURI);

    function initialize(address initialOwner, uint256 _licensePrice) public initializer {
        __BaseContract_init(initialOwner);
        __ERC721_init("MeroNFT Collection", "MERONFT");
        __ERC721URIStorage_init();

        nextTokenid = 1;
        licensePrice = _licensePrice;
    }

    function buyCreatorLicense() external payable {
        require(msg.value == licensePrice, "Incorrect payment amount");
        require(!isCreator[msg.sender], "Already a licensed creator");

        isCreator[msg.sender] = true;

        emit LicensePurchased(msg.sender);
    }

    function mintNFT(string memory tokenURI) external whenNotPaused {
        require(isCreator[msg.sender], "You need a Creator License to mint NFTs");

        uint256 tokenId = nextTokenid;
        _safeMint(msg.sender, tokenId);
        _setTokenURI(tokenId, tokenURI);
        _setTokenRoyalty(tokenId, msg.sender, uint96(DEFAULT_ROYALTY_BPS));

        nextTokenid++;
        emit NFTMinted(msg.sender, tokenId, tokenURI);
    }

    function withdrawETH() external onlyOwner {}

    function grantLicense(address user) external onlyOwner {
        require(!isCreator[user], "User already has a Creator License");
        isCreator[user] = true;
        emit LicensePurchased(user);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721URIStorageUpgradeable, ERC2981Upgradeable)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
