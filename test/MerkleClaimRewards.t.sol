// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MerkleClaimRewards} from "../src/MerkleClaimRewards.sol";
import {GameToken} from "../src/GameToken.sol";

contract MerkleClaimRewardsTest is Test {
    GameToken internal token;
    MerkleClaimRewards internal rewards;
    address internal admin = makeAddr("admin");
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    uint256 internal constant ALICE_AMOUNT = 100 ether;
    uint256 internal constant BOB_AMOUNT = 50 ether;

    function setUp() public {
        token = new GameToken("Reward", "RWD", 10_000 ether, admin);
        rewards = new MerkleClaimRewards(admin, token);

        vm.prank(admin);
        token.mint(address(rewards), 1_000 ether);
    }

    function test_claim_with_valid_proof() public {
        bytes32 root = _buildRoot();
        vm.prank(admin);
        rewards.setMerkleRoot(root);

        bytes32[] memory proof = _proofFor(alice, ALICE_AMOUNT);

        vm.prank(alice);
        rewards.claim(ALICE_AMOUNT, proof);

        assertEq(token.balanceOf(alice), ALICE_AMOUNT);
        assertEq(rewards.claimed(alice), ALICE_AMOUNT);
    }

    function test_revert_double_claim() public {
        bytes32 root = _buildRoot();
        vm.prank(admin);
        rewards.setMerkleRoot(root);

        bytes32[] memory proof = _proofFor(alice, ALICE_AMOUNT);

        vm.startPrank(alice);
        rewards.claim(ALICE_AMOUNT, proof);
        vm.expectRevert(MerkleClaimRewards.AlreadyClaimed.selector);
        rewards.claim(ALICE_AMOUNT, proof);
        vm.stopPrank();
    }

    function test_revert_invalid_proof() public {
        bytes32 root = _buildRoot();
        vm.prank(admin);
        rewards.setMerkleRoot(root);

        bytes32[] memory proof = _proofFor(bob, BOB_AMOUNT);

        vm.prank(alice);
        vm.expectRevert(MerkleClaimRewards.InvalidProof.selector);
        rewards.claim(ALICE_AMOUNT, proof);
    }

    function _leaf(address account, uint256 amount) internal pure returns (bytes32) {
        return keccak256(bytes.concat(keccak256(abi.encode(account, amount))));
    }

    function _buildRoot() internal view returns (bytes32) {
        bytes32 leafAlice = _leaf(alice, ALICE_AMOUNT);
        bytes32 leafBob = _leaf(bob, BOB_AMOUNT);
        bytes32 pair = leafAlice < leafBob
            ? keccak256(abi.encodePacked(leafAlice, leafBob))
            : keccak256(abi.encodePacked(leafBob, leafAlice));
        return pair;
    }

    function _proofFor(address account, uint256 amount) internal view returns (bytes32[] memory) {
        bytes32 leafAlice = _leaf(alice, ALICE_AMOUNT);
        bytes32 leafBob = _leaf(bob, BOB_AMOUNT);

        if (account == alice && amount == ALICE_AMOUNT) {
            return _toArray(leafBob);
        }
        if (account == bob && amount == BOB_AMOUNT) {
            return _toArray(leafAlice);
        }
        revert("unknown leaf");
    }

    function _toArray(bytes32 sibling) internal pure returns (bytes32[] memory proof) {
        proof = new bytes32[](1);
        proof[0] = sibling;
    }
}
