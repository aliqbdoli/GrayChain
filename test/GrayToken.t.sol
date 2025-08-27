// SPDX-License-Identifier: MIT
pragma solidity 0.8.27;

import {Test} from "forge-std/Test.sol";
import {GrayToken} from "../src/GrayToken.sol";

contract GrayTokenTest is Test
{
    GrayToken token;

    address owner=address(0x1111);
    address user= address(0x2222);

    function setUp() public
    {
        vm.prank(owner);
       token= new GrayToken();  
    }

    function test_Mint() public
    {
        vm.prank(owner);
        token.mint(user,100 ether);

        assertEq(token.balanceOf(user),100 ether);
    }

    function test_Burn() public
    {
        vm.startPrank(owner);
        token.mint(user,100 ether);
        token.burn(user,50 ether);
        vm.stopPrank();

        assertEq(token.balanceOf(user),50 ether);
        
    }

   
}