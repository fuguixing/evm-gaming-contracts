// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {GameToken} from "../src/GameToken.sol";

contract GameTokenTest is Test {
    GameToken internal token;
    address internal admin = makeAddr("admin");
    address internal player = makeAddr("player");

    function setUp() public {
        token = new GameToken("Xelora Sample", "XSAM", 1_000_000 ether, admin);
    }

    function test_mint_within_cap() public {
        vm.prank(admin);
        token.mint(player, 100 ether);
        assertEq(token.balanceOf(player), 100 ether);
        assertEq(token.totalSupply(), 100 ether);
    }

    function test_revert_mint_over_cap() public {
        vm.prank(admin);
        vm.expectRevert("cap exceeded");
        token.mint(player, 1_000_000 ether + 1);
    }

    function test_revert_mint_when_paused() public {
        vm.startPrank(admin);
        token.pause();
        vm.expectRevert();
        token.mint(player, 1 ether);
        vm.stopPrank();
    }

    function test_non_minter_cannot_mint() public {
        vm.prank(player);
        vm.expectRevert();
        token.mint(player, 1 ether);
    }
}
