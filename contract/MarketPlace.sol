// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

 import {ERC721 } from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import { ERC721URIStorage } from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";


 import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
contract NFTMintMarket is ERC721, ERC721URIStorage, Ownable {

    uint private _nexttokenId;
    uint[] private listedTokenIds;

    struct Listings {
         uint price;
         address seller;
    }

    mapping(uint256 => Listings) public listings;
    event NFTListed(address owner , uint price , uint256 tokenId);
    event NFTMinted(address owner , uint tokenId , string uri);
    event ListingDeleted(uint256 tokenId);
    constructor()  ERC721("InitToken" , "INNT") Ownable(msg.sender){
   
    }
     
     function updateLisitings(uint256 tokenId , uint price) external   {
             require(ownerOf(tokenId)==msg.sender , "You need to be an owner to call this contract");
             require(price > 0 , "Your NFT must have a valid price");
             listings[tokenId] = Listings(price , msg.sender);
             listedTokenIds.push(tokenId);
             emit NFTListed(msg.sender , price , tokenId);

     }
    
     function cancelListings(uint256 tokenId) public {
         Listings memory listing = listings[tokenId];
         require(listing.seller==msg.sender , "You need to be the owner to delete the lisiting");
         
          delete listings[tokenId];
          deleteTokenIds(tokenId);
          emit ListingDeleted(tokenId);

     }

     function deleteTokenIds(uint256 tokenId) public {
     for(uint i = 0 ; i<listedTokenIds.length; i++){
           if(listedTokenIds[i]==tokenId){
            listedTokenIds[i] = listedTokenIds[listedTokenIds.length-1];
            listedTokenIds.pop();
            break;
           }
           
     }
     }
     //Minting a NFT
    function safeMint(string memory uri) public onlyOwner returns (uint256){
            uint tokenId = ++_nexttokenId;
            _safeMint(msg.sender, tokenId);
            _setTokenURI(tokenId , uri);
                 emit NFTMinted(msg.sender  , tokenId , uri);
            return tokenId;

    }
   
   
function buyNFT(uint256 tokenId) external payable  {
    Listings memory listing = listings[tokenId];

    require(listing.price > 0, "NFT not listed");
    require(msg.value >= listing.price, "Insufficient ETH");

    delete listings[tokenId];

    (bool ok, ) = listing.seller.call{value: listing.price}("");
    require(ok, "ETH transfer failed");

    _transfer(listing.seller, msg.sender, tokenId);

    if (msg.value > listing.price) {
        payable(msg.sender).call{value: msg.value - listing.price}("");
    }
}


   
   function getAllListings()  public view returns (Listings[] memory){
      uint count = listedTokenIds.length;
      Listings[] memory result = new Listings[](count);

      for(uint i = 0 ; i<count ; i++){
          uint256 tokenId = listedTokenIds[i];
          Listings memory listing = listings[tokenId];
          result[i] = listing;
      }
      return result;

   }

     function tokenURI (uint256 tokenId) public view override(ERC721 , ERC721URIStorage) returns(string memory){
         return super.tokenURI(tokenId);
    }
    function supportsInterface(bytes4 interfaceId)
    public
    view
    virtual
    override(ERC721 , ERC721URIStorage)
    returns (bool)
{
    return super.supportsInterface(interfaceId);
        
}
}