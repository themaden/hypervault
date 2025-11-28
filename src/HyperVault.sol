// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "lib/openzeppelin-contracts/contracts/token/ERC20/extensions/ERC4626.sol";
import "lib/openzeppelin-contracts/contracts/access/Ownable.sol";
// MockUSDC'deki mint fonksiyonunu kullanabilmek için interface (arayüz) ekliyoruz
interface IMockMint {
    function mint(address to, uint256 amount) external;
}

contract HyperVault is ERC4626, Ownable {
    
    constructor(IERC20 asset) 
        ERC4626(asset) 
        ERC20("HyperVault Token", "hvUSDC") 
        Ownable(msg.sender) 
    {}

    // SİHİRLİ FONKSİYON: Kasaya havadan para ekle (Faiz Simülasyonu)
    // Bunu sadece sen (Admin) çağırabilirsin.
    function addFakeYield(uint256 amount) external onlyOwner {
        // MockUSDC kontratına git ve bu kasaya (address(this)) yeni para bas
        IMockMint(asset()).mint(address(this), amount);
    }
}