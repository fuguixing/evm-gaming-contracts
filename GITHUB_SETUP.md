# 推送到 GitHub（给客户看）

## 1. 本地验证（需先安装 Foundry）

Windows: https://book.getfoundry.sh/getting-started/installation

```bash
cd solidity-samples
forge install foundry-rs/forge-std@v1.9.4
forge install OpenZeppelin/openzeppelin-contracts@v5.0.2
forge test -vv
```

应看到全部 tests passed。

## 2. 新建 GitHub 仓库

1. GitHub → 仓库已创建：`fuguixing/evm-gaming-contracts`
2. Public
3. 不要勾选添加 README（本地已有）

## 3. 推送

```bash
cd solidity-samples
git init
git add .
git commit -m "Add Solidity gaming samples: GameToken and MerkleClaimRewards"
git branch -M main
git remote add origin https://github.com/fuguixing/evm-gaming-contracts.git
git push -u origin main
```

## 4. 发给客户的 Upwork 回复

```
Hi,

Most of my production Web3 work is in private repos. Here is a public sample repo:

https://github.com/fuguixing/evm-gaming-contracts

It includes:
- GameToken (capped ERC-20, roles, pause)
- MerkleClaimRewards (Merkle claim for quest/Battle Pass–style rewards)
- Foundry tests

I’m ready for the skill test — please share format and deadline.

Best,
Xing
```
