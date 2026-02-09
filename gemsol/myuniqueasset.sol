// SPDX-License-Identifier: MIT
pragma solidity >=0.8.30;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/access/Ownable.sol";


contract MyUniqueAssets is ERC721URIStorage, ERC2981, Ownable {
    uint256 private nextTokenId;
    uint256 public mintPrice;
    uint256 public constant MAX_SUPPLY = 100; // Boosted for your real project!

    event NFTMinted(address indexed to, uint256 tokenId);
    event NFTBurned(uint256 tokenId);
    event Withdrawn(uint256 amount);

    constructor() ERC721("MyUniqueAssets", "MUA") Ownable(msg.sender) {
        mintPrice = 0.01 ether;
        _setDefaultRoyalty(msg.sender, 500); // 5% Royalty
    }

    // MANDATORY: Tells marketplaces (OpenSea) we support Royalties and NFTs
    function supportsInterface(bytes4 interfaceId) 
        public 
        view 
        override(ERC721URIStorage, ERC2981) 
        returns (bool) 
    {
        return super.supportsInterface(interfaceId);
    }

    // MANDATORY: Tells the world where the NFT image lives
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }  

    function mintNft(address _to, string memory _tokenURI) public payable {
        require(_to != address(0), "Invalid recipient");
        require(nextTokenId < MAX_SUPPLY, "No more NFTs available");
        require(msg.value >= mintPrice, "Insufficient payment");

        uint256 tokenId = nextTokenId;
        _safeMint(_to, tokenId);
        _setTokenURI(tokenId, _tokenURI);
        
        emit NFTMinted(_to, tokenId);
        nextTokenId++;
    }

    function burnNft(uint256 _tokenId) public {
        // Check if the person clicking is the owner
        require(ownerOf(_tokenId) == msg.sender, "Not the owner");
        _burn(_tokenId);
        emit NFTBurned(_tokenId);
    }

    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        
        // The most gas-efficient and standard way to withdraw
        (bool success, ) = owner().call{value: balance}("");
        require(success, "Transfer failed");
        
        emit Withdrawn(balance);
    }
}