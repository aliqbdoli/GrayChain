// SPDX-License-Identifier: MIT
pragma solidity 0.8.27;

// Import standard ERC20 implementation
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
// Import Ownable to restrict mint/burn functions
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

// Simple ERC20 token with mint and burn functionality
contract GrayToken is ERC20 , Ownable {

    // Initialize ERC20 with name and symbol
    constructor () ERC20("GrayToken", "GRE") Ownable(msg.sender){}

    // Mint new tokens (only owner)
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to,amount);
    }
    
    // Burn tokens from a specific account (only owner)
    function burn(address from,uint256 amount) external onlyOwner {
        _burn(from,amount);
    }
}
