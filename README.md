# Carbon Retirement Smart Contract

A transparent and immutable smart contract for permanently retiring carbon credits on the Stacks blockchain. This contract enables organizations and individuals to create verifiable, on-chain records of their environmental commitment through carbon credit retirement.

## Overview

The carbon-retirement contract provides a decentralized solution for recording carbon credit retirements with full transparency and permanent proof of environmental impact. Each retirement is recorded on-chain with detailed metadata including project information, vintage year, serial numbers, and beneficiary details.

## Features

- **Permanent Retirement Records**: Immutable on-chain records of retired carbon credits
- **Detailed Metadata Tracking**: Store credit type, project name, vintage year, and serial numbers
- **Batch Processing**: Retire multiple carbon credits in a single transaction (up to 10 credits)
- **User Statistics**: Track total retirements and retirement counts per user
- **Credit Type Analytics**: Monitor total retirements by credit type
- **Global Statistics**: View cumulative environmental impact across all retirements
- **Authorized Verifiers**: Support for authorized third-party verifiers
- **Pausable Contract**: Emergency pause functionality for contract owner
- **Beneficiary Support**: Retire credits on behalf of other principals

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Data Structures

#### Retirement Record
Each retirement contains:
- `beneficiary`: Principal receiving credit for the retirement
- `amount`: Number of carbon credits retired
- `credit-type`: Type of carbon credit (max 50 characters)
- `project-name`: Name of the carbon offset project (max 100 characters)
- `vintage-year`: Year the carbon credit was generated
- `serial-number`: Unique identifier for the credit (max 100 characters)
- `timestamp`: Block height when retirement occurred
- `retired-by`: Principal who executed the retirement

#### User Statistics
- `total-retired`: Cumulative carbon credits retired by user
- `retirement-count`: Number of retirement transactions

#### Credit Type Statistics
- `total-retired`: Total credits retired for a specific credit type

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (optional, for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd carbon-retirement
```

2. Navigate to the contract directory:
```bash
cd carbon-retirement_contract
```

3. Install dependencies (if using Node.js testing):
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Retire Carbon Credits

Retire carbon credits with full metadata:

```clarity
(contract-call? .carbon-retirement retire-credits
    u100                    ;; amount: 100 credits
    "VCS"                   ;; credit-type: Verified Carbon Standard
    "Amazon Rainforest"     ;; project-name
    u2023                   ;; vintage-year
    "VCS-123456"            ;; serial-number
    tx-sender)              ;; beneficiary
```

### Batch Retire Credits

Retire multiple credits in one transaction:

```clarity
(contract-call? .carbon-retirement batch-retire-credits
    (list
        {
            amount: u50,
            credit-type: "VCS",
            project-name: "Solar Farm Project",
            vintage-year: u2023,
            serial-number: "VCS-111111",
            beneficiary: tx-sender
        }
        {
            amount: u75,
            credit-type: "Gold Standard",
            project-name: "Wind Energy Initiative",
            vintage-year: u2022,
            serial-number: "GS-222222",
            beneficiary: 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
        }
    ))
```

### Query Retirement Details

Get details of a specific retirement:

```clarity
(contract-call? .carbon-retirement get-retirement u1)
```

### Get User Statistics

View total retirements for a user:

```clarity
(contract-call? .carbon-retirement get-user-stats tx-sender)
```

### Get Credit Type Statistics

View total retirements for a credit type:

```clarity
(contract-call? .carbon-retirement get-credit-type-stats "VCS")
```

### Get Global Statistics

View total credits retired globally:

```clarity
(contract-call? .carbon-retirement get-total-credits-retired)
```

## Contract Functions Documentation

### Public Functions

#### retire-credits
Retire carbon credits with complete metadata.

**Parameters:**
- `amount` (uint): Number of credits to retire (must be > 0)
- `credit-type` (string-ascii 50): Type of carbon credit
- `project-name` (string-ascii 100): Name of the offset project
- `vintage-year` (uint): Year the credit was generated
- `serial-number` (string-ascii 100): Unique credit identifier
- `beneficiary` (principal): Who receives credit for the retirement

**Returns:** `(response uint uint)` - Retirement ID on success

**Errors:**
- `u102`: Invalid amount (amount must be > 0)
- `u104`: Unauthorized (contract is paused)

#### batch-retire-credits
Retire multiple carbon credits in a single transaction.

**Parameters:**
- `retirements-list` (list 10): List of retirement records (max 10)

**Returns:** `(response (list 10 (response uint uint)) uint)`

**Errors:**
- `u104`: Unauthorized (contract is paused)

#### add-verifier
Add an authorized verifier (owner only).

**Parameters:**
- `verifier` (principal): Address to authorize

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Owner only

#### remove-verifier
Remove an authorized verifier (owner only).

**Parameters:**
- `verifier` (principal): Address to deauthorize

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Owner only

#### set-contract-paused
Pause or unpause the contract (owner only).

**Parameters:**
- `paused` (bool): True to pause, false to unpause

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Owner only

### Read-Only Functions

#### get-retirement
Retrieve retirement details by ID.

**Parameters:**
- `retirement-id` (uint): ID of the retirement record

**Returns:** `(response (optional retirement-record) uint)`

#### get-user-stats
Get retirement statistics for a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `(response {total-retired: uint, retirement-count: uint} uint)`

#### get-credit-type-stats
Get retirement statistics for a credit type.

**Parameters:**
- `credit-type` (string-ascii 50): Credit type identifier

**Returns:** `(response {total-retired: uint} uint)`

#### get-total-credits-retired
Get global total of all retired credits.

**Returns:** `(response uint uint)`

#### get-retirement-id-nonce
Get the current retirement ID counter.

**Returns:** `(response uint uint)`

#### is-verifier-authorized
Check if a principal is an authorized verifier.

**Parameters:**
- `verifier` (principal): Address to check

**Returns:** `(response bool uint)`

#### is-contract-paused
Check if the contract is currently paused.

**Returns:** `(response bool uint)`

#### get-contract-owner
Get the contract owner address.

**Returns:** `(response principal uint)`

## Deployment Guide

### Devnet Deployment

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .carbon-retirement get-contract-owner)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract deployment on Stacks Explorer

## Security Notes

### Access Control
- The contract owner has exclusive rights to:
  - Add and remove authorized verifiers
  - Pause and unpause the contract
- The contract owner is set to `tx-sender` at deployment and cannot be changed

### Validation
- All retirement amounts must be greater than zero
- Contract enforces pause state for retirement operations
- Input validation on all string parameters (length limits enforced)

### Immutability
- Retirement records are permanent and cannot be modified or deleted
- All retirement data is stored on-chain and publicly verifiable
- Historical records remain accessible even if contract is paused

### Best Practices
- Verify serial numbers are unique before retirement to prevent double-counting
- Maintain off-chain records matching on-chain retirements
- Use authorized verifiers for additional validation when needed
- Monitor contract pause state before executing retirements
- Consider batch operations to reduce transaction costs

### Known Limitations
- Maximum batch size is 10 retirements per transaction
- String fields have maximum length constraints (credit-type: 50, project-name: 100, serial-number: 100)
- No built-in duplicate serial number prevention (must be handled off-chain)
- Contract owner cannot be transferred or updated

## Error Codes

- `u100`: Owner only - Function restricted to contract owner
- `u101`: Not found - Requested record does not exist
- `u102`: Invalid amount - Amount must be greater than zero
- `u103`: Already exists - Record already exists
- `u104`: Unauthorized - Operation not permitted (e.g., contract paused)
- `u105`: Invalid credit type - Credit type validation failed

## Contributing

Contributions are welcome. Please ensure:
- All code follows Clarity best practices
- Comprehensive tests are included
- Documentation is updated accordingly
- Security considerations are addressed

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support

For questions, issues, or contributions, please open an issue in the repository or contact the development team.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language, enabling transparent and verifiable carbon credit retirement for a sustainable future.
