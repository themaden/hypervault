// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/HyperVault.sol";
import "../src/MockUSDC.sol";

contract HyperVaultTest is Test {
    HyperVault public vault;
    MockUSDC public usdc;

    // Hayali kullanıcımız Ali
    address ali = address(0x1);

    // 1. SAHNE HAZIRLIĞI (Her testten önce burası çalışır)
    function setUp() public {
        // Önce sahte doları bas
        usdc = new MockUSDC();
        
        // Sonra kasayı kur (Kasaya diyoruz ki: "Sen bu MockUSDC ile çalışacaksın")
        vault = new HyperVault(IERC20(address(usdc)));

        // Ali'nin cebine 1000 Dolar koyalım
        usdc.mint(ali, 1000 * 10**18);
    }

    // 2. TEST SENARYOSU: PARA YATIRMA
    function testDeposit() public {
        // Mülakat Sorusu: "Kullanıcıyı nasıl simüle ettin?"
        // Cevap: "vm.startPrank kullandım."
        
        // Ali'nin kılığına gir (Prank)
        vm.startPrank(ali);

        // Ali kasaya 100 Dolar yatırmak istiyor.
        uint256 yatirilanMiktar = 100 * 10**18;

        // 1. Adım: Kasaya cüzdanımdan para çekme izni ver (Approve)
        usdc.approve(address(vault), yatirilanMiktar);

        // 2. Adım: Parayı yatır
        vault.deposit(yatirilanMiktar, ali);

        // KONTROL ANI (Assert)
        // Ali'nin elinde 100 tane "Kasa Tokenı" (hvUSDC) var mı?
        // Eğer yoksa test başarısız olur ve kırmızı yanar.
        assertEq(vault.balanceOf(ali), yatirilanMiktar);
        
        // Ali'nin rolünden çık
        vm.stopPrank();
    }

     function testYieldAndWithdraw() public {
        vm.startPrank(ali);
        
        // 1. Ali 100 Dolar yatırır
        usdc.approve(address(vault), 100 * 10**18);
        vault.deposit(100 * 10**18, ali);
        
        vm.stopPrank(); // Ali şimdilik beklesin

        // -----------------------------------------------------
        // 2. SİMÜLASYON ZAMANI: Kasa faiz kazansın
        // -----------------------------------------------------
        
        // Kasaya 10 Dolar (Yield) ekliyoruz
        vault.addFakeYield(10 * 10**18);

        // KONTROL: Kasadaki toplam para 110 oldu mu?
        assertEq(vault.totalAssets(), 110 * 10**18);

        // -----------------------------------------------------
        // 3. FİNAL: Ali parasını faiziyle çeksin
        // -----------------------------------------------------
        vm.startPrank(ali);

        // Ali elindeki tüm hisseleri (shares) verip parasını istiyor
        // redeem fonksiyonu: Hisse ver -> Para al
        vault.redeem(vault.balanceOf(ali), ali, ali);

        // Ali'nin cüzdanında artık 1000 (başlangıç) - 100 (yatırdığı) + 110 (çektiği) = 1010 olmalı?
        // Başlangıçta 1000 vardı, 100 yatırdı (900 kaldı), 110 geri aldı = 1010.
        // Ama test kurulumunda (setUp) Ali'ye 1000 vermiştik.
        // Mantığı basitleştirelim: Ali'nin şu anki bakiyesi 1000 (ana para) + 10 (kâr) olmalı.
        
        assertApproxEqAbs(usdc.balanceOf(ali), 1010 * 10**18, 100);
        
        vm.stopPrank();
    }
}