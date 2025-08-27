// SPDX-License-Identifier: MIT
pragma solidity 0.8.27;

import {GrayVault} from "../src/GrayVault.sol";
import {GrayToken} from "../src/GrayToken.sol";
import {Test} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";



contract GrayVaultTest is Test
{
    address public owner=address(0x111);
    address public user=address(0x222);
    GrayToken token;
    GrayVault vault;

    address user1=address(0x11);
    address user2=address(0x22);
    address user3=address(0x33);


    function setUp() public
    {
        vm.startPrank(owner);
        token= new GrayToken();
        vault = new GrayVault(token);
        token.mint(user,100 ether);
        token.mint(user1,100 ether);
        token.mint(user2,100 ether);
        token.mint(user3,100 ether);
        vm.stopPrank();

        vm.prank(user);
        token.approve(address(vault),type(uint256).max);
         vm.prank(user1);
        token.approve(address(vault),type(uint256).max);

        vm.prank(user2);
        token.approve(address(vault),type(uint256).max);

        vm.prank(user3);
        token.approve(address(vault),type(uint256).max);

        targetContract(address(vault));

    }

  // helper function: pick user by index
    function _selectUser(uint8 index) internal view returns (address) {
        if (index % 3 == 0) return user1;
        if (index % 3 == 1) return user2;
        return user3;
    }
    function test_userCanDeposit() public
    {
        vm.prank(user);
        vault.deposit(50 ether);
        assertEq(vault.balanceOf(user),50 ether);
        assertEq(token.balanceOf(address(vault)),50 ether);

    }
    function test_userCanWithdraw() public
    {
        vm.startPrank(user);
        vault.deposit(70 ether);
        vault.withdraw(30 ether);
        vm.stopPrank();
        assertEq(token.balanceOf(user),60 ether);
        assertEq(vault.balanceOf(user), 40 ether);
    }
    function test_FailWithdrawMoreThanDeposited() public
    {
        vm.startPrank(user);
        vault.deposit(20 ether);
        vm.stopPrank();
        vm.expectRevert("not enough balance !");
        vault.withdraw(200 ether);
    }
    function test_WithdrawCantZero() public
    {
        vm.startPrank(user);
        vault.deposit(20 ether);
        vm.stopPrank();
        vm.expectRevert("must greater than 0 !");
        vault.withdraw(0 ether);
    }
    function test_ShowBalanceOfUser() public
    {
        vm.prank(user);
        vault.deposit(10 ether);
       uint256 balance =vault.balanceOf(user);

       assertEq(balance,10 ether);
    }
    function test_CheckTokenIsNotZero() public
    {
        vm.prank(owner);
        vm.expectRevert("token not have address");
        new GrayVault(IERC20(address(0)));

    }
    function test_ZeroValueCantDeposit() public
    {
        vm.prank(user);
        vm.expectRevert("amount must greater than 0 !");
        vault.deposit(0);
    }

    function test_FuzzDeposite(uint256 amount,uint8 userIndex) public
    {
        address users=_selectUser(userIndex);
        uint256 userBal = token.balanceOf(user);
        if (userBal < 1) return; // skip iteration
        amount = bound(amount, 1, userBal);
        uint256 beforeVaultBal= token.balanceOf(address(vault));
        uint256 beforeUserBal=token.balanceOf(users);
        vm.prank(users);
        vault.deposit(amount);

        assertEq(token.balanceOf(users),beforeUserBal - amount);
        assertEq(token.balanceOf(address(vault)),beforeVaultBal + amount);
        assertEq(vault.balanceOf(users),amount);
    }

    function test_fuzzWithdraw(uint256 amount) public
    {
        
        uint256 userBalInVault = vault.balances(user);
        if (userBalInVault == 0) return;
        amount = bound(amount, 1, userBalInVault);
        uint256 beforeVaultBal = token.balanceOf(address(vault));
        uint256 beforeUserBal = token.balanceOf(user);

        vm.prank(user);
        vault.withdraw(amount);
        assertEq(token.balanceOf(address(vault)), beforeVaultBal - amount);
        assertEq(token.balanceOf(user), beforeUserBal + amount);
        assertEq(vault.balances(user), userBalInVault - amount);
    }
    function invariant_totalBalanceBacked() public view
    {
        uint256 contractBal=token.balanceOf(address(vault));
        uint256 sumBalances=vault.balances(user1)+ vault.balances(user2);
        assertGe(contractBal,sumBalances,"Vault undercollateralized");


    }

    function invariant_noNegativeBalance() public view
    {
        uint256 user1Bal=vault.balances(user1);
        uint256 user2Bal=vault.balances(user2);

        assertGe(user1Bal,0,"user1 balance went negative");
        assertGe(user2Bal,0,"user2 balance went negative");
    }

    function test_PausePreventsTransfer() public
    {
        vm.prank(owner);
        vault.pause();

        vm.startPrank(user);
        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));
        vault.deposit(10 ether);
        vm.stopPrank();

    }

    function test_UnpauseAllowsTransfer() public
    {
        vm.prank(owner);
        vault.pause();
        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));
        vault.deposit(100 ether);

        vm.prank(owner);
        vault.unpause();
        vm.prank(user);
        vault.deposit(10 ether);

        assertEq(vault.balanceOf(user),10 ether);


    }

    function test_userCanEmergencyWithdrawAfterPause() public
    {
        vm.prank(user);
        vault.deposit(10 ether);

        assertEq(vault.balanceOf(user),10 ether);
        vm.prank(owner);
        vault.pause();

        vm.prank(user);
        vault.emergencyWithdraw();
        assertEq(vault.balanceOf(user),0);
        
        
    }

    function test_userCantEmergencyWithdrawWhenUnpause() public
    {
        vm.startPrank(user);
        vault.deposit(100 ether);
        vm.expectRevert(abi.encodeWithSignature("ExpectedPause()"));
        vault.emergencyWithdraw();
        vm.stopPrank();        
    }

}