# Solidity Smart Contract Coding Challenge Solution

This repository contains my completed solution for a Solidity smart contract technical assessment.

## Overview

The objective of this challenge was to implement a mintable ERC-20 token that behaves similarly to Wrapped ETH while supporting dividend distribution to token holders.

The implementation was completed entirely within `contracts/Token.sol`, as required by the challenge instructions.

## Requirements

Ensure you have the following installed:

* Node.js v20+
* Hardhat (included as a development dependency)

## Installation

Clone the repository and install dependencies:

```bash
git clone <repository-url>
cd <repository-name>
npm install
```

## Running the Tests

Execute the provided test suite using:

```bash
npm test
```

### Test Results

The implementation successfully passes all provided tests:

```text
11 passing
0 failing
```

## Implemented Features

### ERC-20 Functionality

* Token transfers
* Token approvals
* Allowance management
* Delegated transfers using `transferFrom`

### ETH-Backed Token Minting

Users can deposit ETH and receive an equivalent amount of tokens.

Example:

```text
Deposit: 100 ETH
Receive: 100 TEST tokens
```

### Token Burning

Users can burn their entire token balance and receive the equivalent amount of ETH.

Example:

```text
Burn: 100 TEST tokens
Receive: 100 ETH
```

### Efficient Token Holder Tracking

To efficiently maintain active token holders, the implementation uses:

* An array of active token holders
* A mapping of holder indexes
* O(1) insertion and removal using the swap-and-pop pattern

Only addresses with non-zero balances are tracked as active holders.

### Dividend Distribution

The contract supports dividend distribution in ETH to token holders.

Features include:

* Proportional dividend allocation based on current token ownership
* Dividend accumulation across multiple distributions
* Withdrawal of dividends at any time
* Preservation of accrued dividends even after transferring or burning tokens

## Technical Approach

The implementation uses:

* Solidity 0.7.0
* SafeMath for arithmetic operations
* Efficient holder management using swap-and-pop removal
* Independent dividend accounting to preserve historical entitlements

## Project Structure

```text
contracts/
├── Token.sol
├── IERC20.sol
├── IMintableToken.sol
├── IDividends.sol
└── SafeMath.sol

test/
└── token.test.js
```

## Demonstration

A Loom walkthrough demonstrating the implementation and successful test execution:

https://www.loom.com/share/ff353af310304227b1511c9e4168ae16

## Summary

This solution implements:

* ERC-20 token functionality
* ETH-backed minting and burning
* Efficient holder tracking
* Dividend distribution and accounting
* Dividend withdrawals
* Persistent dividend ownership after token transfers or burns

All provided tests pass successfully.
