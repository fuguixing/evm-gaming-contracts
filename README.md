# EVM Gaming Contracts (Foundry)

Production-style **Solidity** modules for Web3 gaming economies (public reference implementation).  
Production work (Spaace, Element, Silo Finance, etc.) was in **private company repositories**.

**Repo:** [github.com/fuguixing/evm-gaming-contracts](https://github.com/fuguixing/evm-gaming-contracts)

## Contents

| Contract | Purpose |
|----------|---------|
| `GameToken.sol` | Capped ERC-20 utility token with `MINTER_ROLE`, pause, and supply cap (in-game currency pattern). |
| `MerkleClaimRewards.sol` | Merkle-tree claim contract for quest / Battle Pass–style rewards (gas-efficient distribution). |

## Requirements

- [Foundry](https://book.getfoundry.sh/getting-started/installation)

## Setup

```bash
git clone https://github.com/fuguixing/evm-gaming-contracts.git
cd evm-gaming-contracts
forge install foundry-rs/forge-std@v1.9.4
forge install OpenZeppelin/openzeppelin-contracts@v5.0.2
forge build
forge test -vv
```

## Design notes (for reviewers)

- **Access control**: OpenZeppelin `AccessControl` for mint / root updates.
- **Safety**: `Pausable` emergency stop; custom errors on claims; `SafeERC20` transfers.
- **Claims**: Double-hashed leaves compatible with OpenZeppelin `MerkleProof.verifyCalldata`.
- **Gas**: Merkle claims scale to large player lists without on-chain loops over all users.

## Disclaimer

Reference implementation for review — not affiliated with any employer project.  
Audit required before mainnet deployment.

## License

MIT
