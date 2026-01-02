## Cyfrin Updraft's Chainlink Fundamentals Token Shop

A token shop implementation using Chainlink Data Feeds for ETH/USD price conversion. Users can send ETH to the contract and receive CLF tokens based on the current ETH price.

This project builds on the contracts from the [Cyfrin Updraft Chainlink Fundamentals](https://updraft.cyfrin.io/courses/chainlink-fundamentals) course, adding a comprehensive test suite and deployment scripts.

** WARNING None of the contracts are audited!

## Contracts 

- TokenShop.sol - Accepts ETH and mints CLF tokens based on Chainlink price feed data
- CLFToken.sol - ERC20 token with role-based minting (AccessControl)

## Prerequisites

- Foundry
- Git
- Learn how to correctly manage your private keys here: https://updraft.cyfrin.io/courses/foundry/foundry-simple-storage/never-use-a-env-file

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Deploy to Anvil 

```shell
$ forge script script/DeployTokenShop.s.sol
```

### Deploy to Sepolia 

```shell
forge script script/DeployTokenShop.s.sol --rpc-url <sepolia_rpc_url> --broadcast --account <wallet-name>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
