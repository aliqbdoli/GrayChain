// SPDX-License-Identifier: MIT
pragma solidity 0.8.27;

// Import ERC20 interface for interacting with the token
import {IERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
// Import Ownable to restrict sensitive functions to the contract owner
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
// Import SafeERC20 for safe transfer operations
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
// Import ReentrancyGuard to prevent reentrancy attacks
import  {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
// Import Pausable to allow contract pause/unpause functionality
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";

// Vault contract to deposit, withdraw, and manage user funds securely
contract GrayVault is Ownable ,ReentrancyGuard,Pausable {

    using SafeERC20 for IERC20;

    // ERC20 token accepted by this vault
    IERC20 public immutable TOKEN;

    // Mapping of user addresses to their deposited balances
    mapping (address => uint256) public balances;

    // Events for logging important actions
    event Deposited(address indexed user,uint256 amount);
    event Withdraw(address indexed user,uint256 amount);
    event EmergencyWithdrawn(address indexed user, uint256 amount);

    // Constructor: initialize vault with ERC20 token
    constructor(IERC20 _token) Ownable(msg.sender) {
        require(address(_token) != address(0),"token not have address");
        TOKEN=_token;
    }

    // Deposit tokens into the vault
    function deposit(uint256 amount) external nonReentrant whenNotPaused {
        require(amount > 0,"amount must greater than 0 !");
        require(amount <= TOKEN.balanceOf(msg.sender), "insufficient token balance");
        require(balances[msg.sender] + amount >= balances[msg.sender], "Overflow detected");

        // Update user balance
        balances[msg.sender] += amount;

        // Transfer tokens to vault
        TOKEN.safeTransferFrom(msg.sender,address(this),amount);

        emit Deposited(msg.sender,amount);
    }

    // Withdraw user tokens from the vault
    function withdraw(uint256 amount) external nonReentrant whenNotPaused {
        require(amount > 0,"must greater than 0 !");
        require(balances[msg.sender] >= amount , "not enough balance !");

        // Update balance
        balances[msg.sender] -= amount;

        // Transfer tokens back to user
        TOKEN.safeTransfer(msg.sender,amount);

        emit Withdraw(msg.sender,amount);
    }

    // Return balance of a specific user
    function balanceOf(address user) external view returns (uint256) {
        return balances[user];
    }

    // Pause all deposit/withdraw functionality (only owner)
    function pause() external onlyOwner {
        _pause();
    }

    // Unpause contract (only owner)
    function unpause() external onlyOwner {
        _unpause();
    }

    // Emergency withdraw for users when contract is paused
    function emergencyWithdraw() external whenPaused {
        uint256 amount=balances[msg.sender];
        require(amount >0,"user balance is 0");

        // Reset balance
        balances[msg.sender]= 0 ;

        // Transfer all tokens back
        require(TOKEN.transfer(msg.sender,amount),"Transfer Failed");

        emit EmergencyWithdrawn(msg.sender,amount);
    }
}
