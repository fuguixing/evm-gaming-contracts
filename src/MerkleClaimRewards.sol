// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/// @title MerkleClaimRewards
/// @notice Gas-efficient batch reward claims for quests / Battle Pass–style payouts.
/// @dev Leaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount)))); OZ double-hash style.
contract MerkleClaimRewards is AccessControl, Pausable {
    using SafeERC20 for IERC20;

    bytes32 public constant ROOT_MANAGER_ROLE = keccak256("ROOT_MANAGER_ROLE");

    IERC20 public immutable rewardToken;
    bytes32 public merkleRoot;

    mapping(address => uint256) public claimed;

    event MerkleRootUpdated(bytes32 indexed oldRoot, bytes32 indexed newRoot);
    event Claimed(address indexed account, uint256 amount, uint256 totalClaimed);

    error AlreadyClaimed();
    error InvalidProof();
    error InsufficientFunding();

    constructor(address admin, IERC20 token_) {
        require(admin != address(0), "admin zero");
        require(address(token_) != address(0), "token zero");
        rewardToken = token_;
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(ROOT_MANAGER_ROLE, admin);
    }

    function setMerkleRoot(bytes32 root_) external onlyRole(ROOT_MANAGER_ROLE) whenNotPaused {
        bytes32 old = merkleRoot;
        merkleRoot = root_;
        emit MerkleRootUpdated(old, root_);
    }

    function claim(uint256 amount, bytes32[] calldata proof) external whenNotPaused {
        if (claimed[msg.sender] > 0) revert AlreadyClaimed();

        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(msg.sender, amount))));
        if (!MerkleProof.verifyCalldata(proof, merkleRoot, leaf)) revert InvalidProof();

        uint256 balance = rewardToken.balanceOf(address(this));
        if (balance < amount) revert InsufficientFunding();

        claimed[msg.sender] = amount;
        rewardToken.safeTransfer(msg.sender, amount);
        emit Claimed(msg.sender, amount, amount);
    }

    function pause() external onlyRole(DEFAULT_ADMIN_ROLE) {
        _pause();
    }

    function unpause() external onlyRole(DEFAULT_ADMIN_ROLE) {
        _unpause();
    }
}
