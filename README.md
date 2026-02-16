# UrbanIndex

Tokenized exposure to global urbanization indices and smart infrastructure development on the Stacks blockchain.

## Overview

UrbanIndex is a Clarity smart contract that enables investment in global urbanization and smart city infrastructure development through tokenized index funds. The contract manages multiple regional urbanization indices, tracks infrastructure projects, and provides a SIP-010 compliant fungible token (URBX) representing fractional ownership in these investments.

## Features

- **SIP-010 Compliant Token**: Fully compliant fungible token standard for interoperability
- **Multiple Urbanization Indices**: Create and manage region-specific urbanization indices
- **Investment Mechanism**: Stake STX to receive proportional URBX tokens based on index value
- **Redemption System**: Burn tokens to redeem proportional STX value
- **Infrastructure Project Tracking**: Link and monitor real infrastructure projects to indices
- **Operator Authorization**: Flexible permission system for authorized operators
- **Dynamic Index Valuation**: Update index values to reflect market conditions
- **Transparent Staking**: Track individual user stakes per index
- **Project Completion Monitoring**: Record and update infrastructure project progress

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: URBX
- **Token Name**: UrbanIndex Token
- **Decimals**: 6
- **Clarity Version**: 3
- **Epoch**: Latest

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (optional, for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd UrbanIndex
```

2. Navigate to the contract directory:
```bash
cd UrbanIndex_contract
```

3. Check the contract:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### For Investors

#### Invest in an Urbanization Index

```clarity
;; Invest 1000 STX in index 1
(contract-call? .UrbanIndex invest-in-index u1 u1000000000)
```

This will:
- Transfer STX to the contract
- Mint URBX tokens based on the index value
- Update your stake in the specified index

#### Redeem Tokens

```clarity
;; Redeem 500 URBX tokens from index 1
(contract-call? .UrbanIndex redeem-tokens u1 u500000000)
```

This will:
- Burn your URBX tokens
- Return proportional STX based on current index value
- Update your stake accordingly

#### Check Your Balance

```clarity
;; Get URBX token balance
(contract-call? .UrbanIndex get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get stake in specific index
(contract-call? .UrbanIndex get-user-stake 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1)
```

#### Transfer Tokens

```clarity
;; Transfer 100 URBX tokens to another address
(contract-call? .UrbanIndex transfer u100000000 tx-sender 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG none)
```

### For Contract Owner/Operators

#### Create a New Urbanization Index

```clarity
;; Create "Singapore Smart City" index with initial value of 100 STX
(contract-call? .UrbanIndex create-urbanization-index
    "Singapore Smart City"
    "Southeast Asia"
    u100000000)
```

#### Update Index Value

```clarity
;; Update index 1 to new value of 150 STX
(contract-call? .UrbanIndex update-index-value u1 u150000000)
```

#### Create Infrastructure Project

```clarity
;; Create a smart traffic system project for index 1
(contract-call? .UrbanIndex create-infrastructure-project
    "Smart Traffic Management System"
    u1
    u5000000000)
```

#### Update Project Completion

```clarity
;; Update project 0 to 75% completion
(contract-call? .UrbanIndex update-project-completion u0 u75)
```

#### Authorize an Operator

```clarity
;; Authorize an operator to manage indices
(contract-call? .UrbanIndex set-operator-authorization
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    true)
```

#### Toggle Index Status

```clarity
;; Deactivate index 1
(contract-call? .UrbanIndex toggle-index-status u1 false)

;; Reactivate index 1
(contract-call? .UrbanIndex toggle-index-status u1 true)
```

### Query Functions

#### Get Index Information

```clarity
;; Get details of index 1
(contract-call? .UrbanIndex get-urbanization-index u1)
```

Returns:
- name: Index name
- region: Geographic region
- current-value: Current index value in STX
- total-investment: Total STX invested
- is-active: Active status
- last-updated: Block height of last update

#### Get Infrastructure Project Details

```clarity
;; Get project 0 details
(contract-call? .UrbanIndex get-infrastructure-project u0)
```

#### Get Total Indices Count

```clarity
(contract-call? .UrbanIndex get-total-indices)
```

#### Check Token Information

```clarity
;; Get token name
(contract-call? .UrbanIndex get-name)

;; Get token symbol
(contract-call? .UrbanIndex get-symbol)

;; Get decimals
(contract-call? .UrbanIndex get-decimals)

;; Get total supply
(contract-call? .UrbanIndex get-total-supply)
```

## Contract Functions Documentation

### SIP-010 Standard Functions

| Function | Type | Description |
|----------|------|-------------|
| `transfer` | Public | Transfer tokens between addresses |
| `get-name` | Read-only | Get token name |
| `get-symbol` | Read-only | Get token symbol |
| `get-decimals` | Read-only | Get token decimals (6) |
| `get-balance` | Read-only | Get token balance of an account |
| `get-total-supply` | Read-only | Get total token supply |
| `get-token-uri` | Read-only | Get token metadata URI |

### Index Management Functions

| Function | Type | Access | Description |
|----------|------|--------|-------------|
| `create-urbanization-index` | Public | Owner/Operator | Create a new regional urbanization index |
| `update-index-value` | Public | Owner/Operator | Update the current value of an index |
| `toggle-index-status` | Public | Owner | Activate or deactivate an index |
| `get-urbanization-index` | Read-only | Public | Get index details by ID |
| `get-total-indices` | Read-only | Public | Get total number of indices |

### Investment Functions

| Function | Type | Access | Description |
|----------|------|--------|-------------|
| `invest-in-index` | Public | Public | Invest STX and receive URBX tokens |
| `redeem-tokens` | Public | Public | Burn URBX tokens and receive STX |
| `get-user-stake` | Read-only | Public | Get user's stake in a specific index |

### Infrastructure Project Functions

| Function | Type | Access | Description |
|----------|------|--------|-------------|
| `create-infrastructure-project` | Public | Owner/Operator | Create a new infrastructure project |
| `update-project-completion` | Public | Owner/Operator | Update project completion percentage |
| `get-infrastructure-project` | Read-only | Public | Get project details by ID |
| `get-next-project-id` | Read-only | Public | Get the next available project ID |

### Authorization Functions

| Function | Type | Access | Description |
|----------|------|--------|-------------|
| `set-operator-authorization` | Public | Owner | Authorize or revoke operator status |
| `is-authorized-operator` | Read-only | Public | Check if an address is an authorized operator |
| `set-token-uri` | Public | Owner | Set token metadata URI |

## Token Economics

### Investment Calculation

When investing in an index:
```
Tokens Minted = (STX Amount × 1,000,000) / Index Value
```

### Redemption Calculation

When redeeming tokens:
```
STX Returned = (Token Amount × Index Value) / 1,000,000
```

### Example

If an index has a current value of 100 STX:
- Investing 1,000 STX yields: (1,000 × 1,000,000) / 100 = 10,000,000 URBX (10 tokens)
- Redeeming 10,000,000 URBX yields: (10,000,000 × 100) / 1,000,000 = 1,000 STX

Note: Index values can change over time, affecting redemption amounts.

## Deployment Guide

### Using Clarinet

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Manual Deployment

1. Compile the contract:
```bash
clarinet check
```

2. Deploy using Stacks CLI or web wallet:
- Use the contract code from `contracts/UrbanIndex.clar`
- Set appropriate contract name and deployment parameters

3. After deployment, initialize by:
- Creating the first urbanization index
- Setting token URI (optional)
- Authorizing operators (if needed)

### Post-Deployment Setup

1. Create initial urbanization indices:
```clarity
(contract-call? .UrbanIndex create-urbanization-index "Index Name" "Region" u100000000)
```

2. Set token metadata URI:
```clarity
(contract-call? .UrbanIndex set-token-uri u"https://example.com/token-metadata.json")
```

3. Authorize operators (optional):
```clarity
(contract-call? .UrbanIndex set-operator-authorization 'STXXXXX... true)
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner |
| u101 | err-not-authorized | Unauthorized sender |
| u102 | err-invalid-amount | Invalid amount provided |
| u103 | err-insufficient-balance | Insufficient token balance |
| u104 | err-index-not-found | Index or project not found |
| u105 | err-index-already-exists | Index already exists |
| u106 | err-invalid-price | Invalid price or value |
| u107 | err-index-inactive | Index is not active |
| u108 | err-transfer-failed | Transfer operation failed |

## Security Considerations

### Access Control

- **Owner-Only Functions**: Contract deployment address has exclusive access to:
  - Toggling index status
  - Setting token URI
  - Authorizing operators

- **Operator Functions**: Owner can delegate specific functions to authorized operators:
  - Creating urbanization indices
  - Updating index values
  - Creating infrastructure projects
  - Updating project completion

### Investment Safety

- **Active Index Check**: Investments can only be made in active indices
- **Amount Validation**: All amounts must be greater than zero
- **Balance Verification**: Redemptions verify sufficient token balance and stake
- **STX Transfer Validation**: All STX transfers use try! to catch failures

### Best Practices

1. **Regular Index Updates**: Keep index values current to reflect real market conditions
2. **Operator Management**: Only authorize trusted operators for index management
3. **Index Deactivation**: Deactivate indices before major restructuring
4. **Project Monitoring**: Regularly update infrastructure project completion percentages
5. **Gradual Redemption**: Consider redemption limits for large stakeholders to prevent liquidity issues

### Potential Risks

- **Index Valuation**: Index values are set by owner/operators; ensure reliable valuation mechanisms
- **Liquidity**: Contract must maintain sufficient STX for redemptions
- **Centralization**: Owner has significant control; consider multi-sig or DAO governance
- **Smart Contract Risk**: Always audit before deploying to mainnet

### Audit Recommendations

Before mainnet deployment:
- Conduct professional security audit
- Implement comprehensive test suite
- Consider adding time-locks for sensitive operations
- Implement circuit breakers for emergency situations
- Add events/logging for better transparency

## Development

### Project Structure

```
UrbanIndex/
├── README.md
└── UrbanIndex_contract/
    ├── Clarinet.toml
    ├── package.json
    └── contracts/
        └── UrbanIndex.clar
```

### Testing

Create test files in the `tests/` directory:

```bash
mkdir -p UrbanIndex_contract/tests
```

Example test structure:
```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "Can create urbanization index",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        // Test implementation
    }
});
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## License

Specify your license here (e.g., MIT, Apache 2.0, etc.)

## Contact

For questions, issues, or suggestions, please open an issue on the repository.

## Roadmap

Potential future enhancements:
- Multi-signature governance for index management
- Automated index value updates via oracle integration
- Dividend distribution mechanisms for index performance
- Cross-chain bridge support
- DAO governance for decentralized decision-making
- Enhanced project milestone tracking with proof verification
- Secondary market integration for URBX tokens
- Risk assessment metrics per index
- Portfolio management tools for multiple indices

## Disclaimer

This smart contract is provided as-is. Always conduct thorough testing and auditing before deploying to mainnet. Investment in urbanization indices carries risks, and token holders should understand the mechanics and risks before participating.
