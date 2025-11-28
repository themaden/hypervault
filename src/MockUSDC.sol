// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "lib/openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";

// Bu bizim sahte dolarımız. Adı: Test USDC, Sembolü: mUSDC
contract MockUSDC is ERC20 {
    constructor() ERC20("Test USDC", "mUSDC") {
        // Kontratı kuran kişiye (Sana) 1 Milyon Dolar basar!
        _mint(msg.sender, 1000000 * 10**18); 
    }
    
    // Testlerde başkasına para vermek istersen diye açık musluk
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}