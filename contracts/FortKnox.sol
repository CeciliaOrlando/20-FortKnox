// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract FortKnox is ReentrancyGuard {
    mapping(address => uint256) public balances;
    
    event Withdrawal(address indexed recipient, uint256 amount);

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw(uint256 amount) public nonReentrant {
        require(balances[msg.sender] >= amount, "FortKnox: Saldo insuficiente.");
        
        balances[msg.sender] -= amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        
        require(success, "FortKnox: Falla en la transferencia de retiro.");

        emit Withdrawal(msg.sender, amount);
    }

    receive() external payable {
        deposit();
    }
}