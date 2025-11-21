# WorkFlow

Remote work infrastructure oracle aggregating collaboration tech adoption and distributed workforce trends into synthetic trading positions.

## Overview

WorkFlow is a Clarity smart contract deployed on the Stacks blockchain that enables authorized oracles to submit workforce metrics, aggregates the data, and creates synthetic trading positions based on remote work trends. The contract provides a decentralized mechanism for tracking and trading on the evolution of distributed work infrastructure.

## Features

- **Oracle Authorization System**: Contract owner can authorize and revoke oracle providers who submit workforce data
- **Collaboration Metrics Tracking**: Record adoption rates and active user counts for collaboration tools
- **Workforce Trend Monitoring**: Track distributed workforce trends including geographic spread and remote work percentages
- **Data Aggregation**: Automatically aggregate multiple oracle submissions to calculate average values
- **Synthetic Trading Positions**: Create LONG or SHORT positions based on aggregated workforce metrics
- **Position Management**: Track, update, and close trading positions with profit/loss calculations
- **Multi-Oracle Validation**: Require minimum oracle submissions before allowing position creation

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Contract Name**: WorkFlow
- **Version**: 1.0.0

### Data Structures

#### Collaboration Metrics
- Tool name (up to 50 characters)
- Adoption rate (percentage * 100, max 10000)
- Active users count
- Data provider address
- Submission timestamp

#### Workforce Trends
- Category name (up to 50 characters)
- Trend score (0-10000)
- Geographic spread (number of countries)
- Remote work percentage (percentage * 100, max 10000)
- Data provider address
- Submission timestamp

#### Trading Positions
- Position type (LONG or SHORT)
- Underlying metric reference
- Entry and current values
- Position creator
- Active status
- Creation timestamp

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd WorkFlow
```

2. Install Clarinet (if not already installed):
```bash
# macOS/Linux
brew install clarinet

# Or download from GitHub releases
```

3. Navigate to the contract directory:
```bash
cd WorkFlow_contract
```

4. Check the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Authorizing an Oracle

Only the contract owner can authorize oracle providers:

```clarity
(contract-call? .WorkFlow authorize-oracle 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Submitting Collaboration Metrics

Authorized oracles can submit collaboration tool adoption data:

```clarity
(contract-call? .WorkFlow submit-collaboration-metric
    "Slack"
    u7550  ;; 75.50% adoption rate
    u50000 ;; 50,000 active users
)
```

### Submitting Workforce Trends

Authorized oracles can submit distributed workforce trend data:

```clarity
(contract-call? .WorkFlow submit-workforce-trend
    "Remote-First-Companies"
    u8200  ;; Trend score 82.00
    u45    ;; Operating in 45 countries
    u6500  ;; 65% remote workforce
)
```

### Creating a Trading Position

Users can create synthetic trading positions based on aggregated metrics:

```clarity
(contract-call? .WorkFlow create-trading-position
    "LONG"
    "Slack"
    u100   ;; 100 shares
)
```

### Updating Position Value

Anyone can update a position's current value using latest aggregated data:

```clarity
(contract-call? .WorkFlow update-position-value u1)
```

### Calculating Position P&L

Check profit or loss for a specific position:

```clarity
(contract-call? .WorkFlow calculate-position-pnl u1)
```

### Closing a Position

Position creators can close their positions:

```clarity
(contract-call? .WorkFlow close-position u1)
```

## Contract Functions Documentation

### Administrative Functions

#### `authorize-oracle`
- **Access**: Contract owner only
- **Parameters**: `oracle` (principal)
- **Description**: Authorize a new oracle provider to submit data
- **Returns**: `(ok bool)`

#### `revoke-oracle`
- **Access**: Contract owner only
- **Parameters**: `oracle` (principal)
- **Description**: Revoke oracle authorization
- **Returns**: `(ok bool)`

#### `set-min-oracle-count`
- **Access**: Contract owner only
- **Parameters**: `new-min` (uint)
- **Description**: Set minimum number of oracle submissions required for position creation
- **Returns**: `(ok bool)`

### Oracle Functions

#### `submit-collaboration-metric`
- **Access**: Authorized oracles only
- **Parameters**:
  - `tool-name` (string-ascii 50)
  - `adoption-rate` (uint, max 10000)
  - `active-users` (uint)
- **Description**: Submit collaboration tool adoption metrics
- **Returns**: `(ok submission-id)`

#### `submit-workforce-trend`
- **Access**: Authorized oracles only
- **Parameters**:
  - `category` (string-ascii 50)
  - `trend-score` (uint, max 10000)
  - `geographic-spread` (uint)
  - `remote-percentage` (uint, max 10000)
- **Description**: Submit distributed workforce trend data
- **Returns**: `(ok submission-id)`

### Trading Functions

#### `create-trading-position`
- **Access**: Public
- **Parameters**:
  - `position-type` (string-ascii 20, "LONG" or "SHORT")
  - `underlying-metric` (string-ascii 50)
  - `shares` (uint)
- **Description**: Create a synthetic trading position based on aggregated metrics
- **Requirements**: Metric must have minimum oracle submissions
- **Returns**: `(ok position-id)`

#### `update-position-value`
- **Access**: Public
- **Parameters**: `position-id` (uint)
- **Description**: Update position's current value using latest aggregated data
- **Returns**: `(ok bool)`

#### `close-position`
- **Access**: Position creator only
- **Parameters**: `position-id` (uint)
- **Description**: Close an active trading position
- **Returns**: `(ok bool)`

### Read-Only Functions

#### `is-authorized`
- **Parameters**: `oracle` (principal)
- **Returns**: `bool` - Whether the address is an authorized oracle

#### `get-collaboration-metric`
- **Parameters**: `tool-name` (string-ascii 50), `submission-id` (uint)
- **Returns**: Optional collaboration metric data

#### `get-workforce-trend`
- **Parameters**: `category` (string-ascii 50), `submission-id` (uint)
- **Returns**: Optional workforce trend data

#### `get-aggregated-data`
- **Parameters**: `metric-key` (string-ascii 50)
- **Returns**: Optional aggregated data including total submissions and average value

#### `get-trading-position`
- **Parameters**: `position-id` (uint)
- **Returns**: Optional trading position details

#### `get-user-position`
- **Parameters**: `user` (principal), `position-id` (uint)
- **Returns**: Optional user position holdings

#### `calculate-position-pnl`
- **Parameters**: `position-id` (uint)
- **Returns**: `(ok pnl-data)` containing profit/loss amount, percentage, and profit status

#### `get-total-data-points`
- **Returns**: `(ok uint)` - Total number of data submissions

#### `get-position-counter`
- **Returns**: `(ok uint)` - Current position counter

#### `get-min-oracle-count`
- **Returns**: `(ok uint)` - Minimum oracle count required for position creation

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `WorkFlow_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
cd WorkFlow_contract
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Note the deployed contract address for interaction

### Mainnet Deployment

1. Configure mainnet settings in `WorkFlow_contract/settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract deployment on Stacks Explorer

### Post-Deployment Steps

1. Authorize initial oracle providers using `authorize-oracle`
2. Set appropriate minimum oracle count with `set-min-oracle-count`
3. Begin oracle data submissions
4. Monitor aggregated metrics before enabling trading

## Security Notes

### Access Control

- **Contract Owner Privileges**: Only the contract owner (deployer) can authorize/revoke oracles and set minimum oracle counts
- **Oracle Authorization**: Only authorized oracles can submit collaboration metrics and workforce trends
- **Position Creator Rights**: Only position creators can close their own positions

### Data Validation

- Adoption rates and remote percentages are capped at 10000 (100.00%)
- Trend scores are validated to be within 0-10000 range
- Position creation requires minimum oracle submissions to ensure data reliability
- Shares must be greater than zero for position creation

### Best Practices

1. **Oracle Diversity**: Authorize multiple independent oracle providers to prevent single points of failure
2. **Minimum Oracle Count**: Set an appropriate minimum (default: 3) to ensure data quality
3. **Regular Updates**: Update position values periodically to reflect current market conditions
4. **Data Verification**: Cross-reference oracle submissions with external sources
5. **Position Monitoring**: Regularly check P&L calculations before closing positions

### Known Limitations

- Position values are based on aggregated averages, which may lag real-time changes
- No built-in mechanism for oracle reputation or data quality scoring
- Position profit/loss is calculated but not automatically settled with tokens
- No slippage protection or maximum loss limits on positions

### Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Unauthorized access attempt
- `u102`: Invalid data provided
- `u103`: Position not found
- `u104`: Insufficient balance (reserved for future use)
- `u105`: Oracle already authorized
- `u106`: Oracle not authorized

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project is provided as-is for educational and commercial use. Please review the license file for specific terms.

## Support

For questions, issues, or feature requests, please open an issue on the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Special thanks to the Stacks and Clarinet development communities.
