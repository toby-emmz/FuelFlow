# FuelFlow

A decentralized hydrogen economy protocol on the Stacks blockchain that provides synthetic exposure to fuel cell proliferation, clean fuel infrastructure deployment, and hydrogen adoption metrics.

## Overview

FuelFlow enables users to gain exposure to the hydrogen economy through a tokenized protocol that tracks real-world infrastructure deployment and adoption metrics. The protocol features a SIP-010 compliant fungible token (FUEL) with staking mechanisms and infrastructure tracking capabilities.

## Features

- **SIP-010 Compliant Token**: Fully compatible with Stacks fungible token standard
- **Staking Mechanism**: Lock tokens for a 30-day period to earn rewards based on infrastructure growth
- **Infrastructure Tracking**: Authorized validators can register hydrogen infrastructure deployments
- **Regional Adoption Metrics**: Track hydrogen adoption across different geographic regions
- **Protocol Metrics Dashboard**: Real-time visibility into total infrastructure value, fuel cells deployed, and adoption index
- **Validator Authorization**: Permissioned infrastructure reporting system
- **Reward Calculation**: Transparent staking rewards based on time and multiplier

## Technical Specifications

### Token Details
- **Name**: FuelFlow Token
- **Symbol**: FUEL
- **Decimals**: 6
- **Initial Supply**: 1,000,000 tokens (1,000,000,000,000 with decimals)
- **Blockchain**: Stacks
- **Language**: Clarity v3

### Smart Contract Architecture

#### Data Structures

**Infrastructure Deployments**
- Deployment ID (unique identifier)
- Infrastructure type (e.g., "fuel-cell", "hydrogen-station")
- Capacity (measured in protocol-defined units)
- Location (geographic identifier)
- Timestamp (block height)
- Validator (principal who registered the deployment)

**Staking Positions**
- Staker address
- Staked amount
- Start block
- Reward multiplier (base: 100%)

**Regional Adoption**
- Region identifier
- Adoption score
- Infrastructure count
- Last updated block

### Constants

```clarity
Staking lockup period: 4,320 blocks (~30 days at 10 min/block)
Token decimals: 6
Initial supply: 1,000,000,000,000 (1M with 6 decimals)
```

### Error Codes

- `u100`: Owner-only operation
- `u101`: Not authorized
- `u102`: Insufficient balance
- `u103`: Invalid amount
- `u104`: Already staked
- `u105`: Not staked
- `u106`: Lockup period still active
- `u107`: Invalid infrastructure

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or later
- [Node.js](https://nodejs.org/) v16 or later (for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd FuelFlow
```

2. Navigate to the contract directory:
```bash
cd FuelFlow_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if test files exist):
```bash
clarinet test
```

## Usage Examples

### Token Operations

#### Check Token Balance
```clarity
(contract-call? .FuelFlow get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Transfer Tokens
```clarity
(contract-call? .FuelFlow transfer
    u1000000  ;; 1 token (with 6 decimals)
    tx-sender
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    none)
```

### Staking Operations

#### Stake Tokens
```clarity
(contract-call? .FuelFlow stake-tokens u5000000) ;; Stake 5 tokens
```

#### Check Staking Position
```clarity
(contract-call? .FuelFlow get-staking-position tx-sender)
```

#### Calculate Rewards
```clarity
(contract-call? .FuelFlow calculate-staking-rewards tx-sender)
```

#### Unstake Tokens (after lockup period)
```clarity
(contract-call? .FuelFlow unstake-tokens)
```

### Infrastructure Management

#### Register Infrastructure (Validator Only)
```clarity
(contract-call? .FuelFlow register-infrastructure
    "fuel-cell"
    u1000  ;; Capacity
    "California-USA")
```

#### Get Infrastructure Details
```clarity
(contract-call? .FuelFlow get-infrastructure-deployment u1)
```

### Regional Metrics

#### Update Regional Adoption (Owner Only)
```clarity
(contract-call? .FuelFlow update-regional-adoption
    "North-America"
    u850  ;; Adoption score
    u42)  ;; Infrastructure count
```

#### Get Regional Metrics
```clarity
(contract-call? .FuelFlow get-regional-metrics "North-America")
```

### Protocol Metrics

#### Get All Protocol Metrics
```clarity
(contract-call? .FuelFlow get-protocol-metrics)
```

Returns:
- Total infrastructure value
- Total fuel cells deployed
- Hydrogen adoption index
- Total token supply
- Protocol active status

## Contract Functions Documentation

### Public Functions

#### SIP-010 Standard Functions

**`transfer`**
- Transfers tokens from sender to recipient
- Parameters: amount (uint), sender (principal), recipient (principal), memo (optional buff)
- Returns: (response bool uint)

**`mint`**
- Mints new tokens to a recipient (owner only)
- Parameters: amount (uint), recipient (principal)
- Returns: (response bool uint)

#### Staking Functions

**`stake-tokens`**
- Stakes tokens for the lockup period
- Parameters: amount (uint)
- Returns: (response bool uint)
- Note: User must not have an existing stake

**`unstake-tokens`**
- Unstakes tokens after lockup period
- Parameters: none
- Returns: (response uint uint)
- Note: Requires minimum lockup period to have passed

#### Infrastructure Functions

**`register-infrastructure`**
- Registers a new infrastructure deployment (validator only)
- Parameters: infrastructure-type (string-ascii 50), capacity (uint), location (string-ascii 100)
- Returns: (response uint uint)

**`update-regional-adoption`**
- Updates adoption metrics for a region (owner only)
- Parameters: region (string-ascii 50), adoption-score (uint), infrastructure-count (uint)
- Returns: (response bool uint)

#### Admin Functions

**`authorize-validator`**
- Grants validator status to a principal (owner only)
- Parameters: validator (principal)
- Returns: (response bool uint)

**`revoke-validator`**
- Removes validator status (owner only)
- Parameters: validator (principal)
- Returns: (response bool uint)

**`toggle-protocol-active`**
- Toggles protocol active status (owner only)
- Parameters: none
- Returns: (response bool uint)

### Read-Only Functions

**`get-name`** - Returns token name
**`get-symbol`** - Returns token symbol
**`get-decimals`** - Returns token decimals
**`get-balance`** - Returns balance for an account
**`get-total-supply`** - Returns total token supply
**`get-token-uri`** - Returns token metadata URI
**`get-staking-position`** - Returns staking data for a user
**`get-infrastructure-deployment`** - Returns infrastructure deployment details
**`get-regional-metrics`** - Returns adoption metrics for a region
**`get-total-infrastructure-value`** - Returns total infrastructure value
**`get-total-fuel-cells`** - Returns total fuel cells deployed
**`get-adoption-index`** - Returns global hydrogen adoption index
**`is-validator`** - Checks if an address is an authorized validator
**`is-protocol-active`** - Returns protocol active status
**`get-protocol-metrics`** - Returns comprehensive protocol metrics
**`calculate-staking-rewards`** - Calculates pending staking rewards

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .FuelFlow get-name)
```

### Testnet Deployment

1. Configure Testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract deployment on Stacks Explorer

## Security Notes

### Critical Security Considerations

1. **Owner Privileges**: The contract owner has significant control including:
   - Minting new tokens
   - Authorizing/revoking validators
   - Updating regional adoption metrics
   - Toggling protocol active status

2. **Validator Authorization**: Only authorized validators can register infrastructure deployments. Ensure validators are trustworthy entities.

3. **Staking Lockup**: Tokens are locked for 4,320 blocks (~30 days). Users cannot unstake before this period ends.

4. **Single Stake Limitation**: Users can only have one active staking position at a time. To stake additional tokens, they must unstake first.

5. **No Emergency Withdrawal**: There is no emergency withdrawal mechanism. Staked tokens must wait the full lockup period.

6. **Reward Calculation**: Staking rewards are calculated but not automatically distributed. Implementation of reward distribution should be added for production use.

7. **Token Minting**: Unlimited minting capability exists for the owner. Consider implementing a max supply cap for production.

### Best Practices

- Conduct thorough security audits before mainnet deployment
- Implement multi-signature wallet for contract owner operations
- Establish clear governance for validator authorization
- Monitor infrastructure registrations for accuracy
- Implement rate limiting for infrastructure registrations if needed
- Consider time-locks for critical admin functions
- Implement comprehensive testing suite

### Audit Recommendations

Before production deployment:
- Professional smart contract audit
- Economic model review
- Game theory analysis of staking incentives
- Infrastructure validation process review
- Token economics analysis

## Protocol Mechanics

### Staking Rewards

Rewards are calculated using the formula:
```
base_reward = (amount × blocks_staked) / 1,000,000
final_reward = (base_reward × multiplier) / 100
```

Where:
- `amount`: Staked token amount
- `blocks_staked`: Number of blocks since staking began
- `multiplier`: Base multiplier is 100 (representing 100%)

Approximate annual yield at base multiplier: ~0.1% per 1,000 blocks

### Infrastructure Tracking

The protocol tracks:
- Total infrastructure value (sum of all capacities)
- Total fuel cells deployed (count of "fuel-cell" type)
- Regional adoption scores
- Validator-submitted deployments

### Token Metadata

Token metadata URI: `https://fuelflow.protocol/token-metadata.json`

Note: This URI should be updated to point to actual metadata following the SIP-010 standard.

## Contributing

Contributions are welcome. Please ensure:
- Code follows Clarity best practices
- All tests pass
- Security considerations are documented
- Changes are backward compatible where possible

## License

Please specify license terms for this project.

## Support

For questions, issues, or feature requests, please open an issue in the repository.

## Disclaimer

This smart contract is provided as-is. Users should conduct their own research and security audits before interacting with the protocol. Staking involves locking tokens for extended periods. Understand the risks before participating.
