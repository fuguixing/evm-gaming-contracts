# EVM Gaming Contracts

Foundry project with two Solidity modules for Web3 game economies.

## Contracts

| Contract | Description |
|----------|-------------|
| `GameToken.sol` | ERC-20 token with supply cap, `MINTER_ROLE`, and emergency pause. |
| `MerkleClaimRewards.sol` | Merkle-proof reward claims; one claim per address; admin updates the merkle root. |

## Setup

```bash
forge install foundry-rs/forge-std@v1.9.4
forge install OpenZeppelin/openzeppelin-contracts@v5.0.2
forge build
forge test -vv
```

## Tests

- `GameTokenTest` — mint, cap, pause, access control
- `MerkleClaimRewardsTest` — valid claim, double claim, invalid proof

## License

MIT
