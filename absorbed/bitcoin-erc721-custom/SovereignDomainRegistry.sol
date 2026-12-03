// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title SovereignDomainRegistry
 * @dev ERC-721 Registry binding multi-extension domains (.com, .io, .zil, .info, .pw, .her, .xyo)
 *      and Merkle DAG infrastructure liquidity proofs to an immutable token.
 */
contract SovereignDomainRegistry is ERC721, Ownable {
    
    bytes32 public immutable infrastructureMerkleRoot;
    string[] public registeredExtensions = ["com", "io", "zil", "info", "pw", "her", "xyo"];
    
    mapping(uint256 => string) private _tokenDomainURIs;

    constructor(bytes32 _merkleRoot) ERC721("SovereignDomainRegistry", "SDR") Ownable(msg.sender) {
        infrastructureMerkleRoot = _merkleRoot;
    }

    function mintSovereignAsset(address recipient, uint256 tokenId, string memory domainUri) external onlyOwner {
        _safeMint(recipient, tokenId);
        _tokenDomainURIs[tokenId] = domainUri;
    }

    function getMerkleRoot() external view returns (bytes32) {
        return infrastructureMerkleRoot;
    }
}
