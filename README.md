# UnionChain

A decentralized protocol for creating and managing unions, enabling collective bargaining, democratic governance, and transparent treasury management on the Stacks blockchain.

## Overview

UnionChain is a trustless collective bargaining and union governance protocol built with Clarity smart contracts on the Stacks blockchain. It provides a transparent, decentralized platform for workers to organize, vote on proposals, manage collective funds, and negotiate collective bargaining agreements with employers.

## Features

- **Decentralized Union Creation**: Create and manage autonomous worker unions on-chain
- **Democratic Governance**: Member-driven proposal system with configurable voting parameters
- **Collective Bargaining**: Create, negotiate, and sign agreements between unions and employers
- **Transparent Treasury Management**: Track contributions and manage collective funds with accountability
- **Membership Management**: Join, leave, and track union memberships with voting power allocation
- **On-Chain Voting**: Vote on proposals with configurable voting periods and quorum requirements
- **Agreement Lifecycle**: Draft, sign, and finalize collective bargaining agreements with multi-party signatures

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Name**: UnionChain
- **Version**: 1.0.0

### Core Components

1. **Union Registry**: Stores union metadata, member counts, treasury balances, and governance parameters
2. **Membership System**: Tracks active members and their voting power
3. **Governance Engine**: Manages proposal creation, voting, and execution
4. **Bargaining Agreements**: Facilitates negotiation and signing of collective agreements
5. **Treasury System**: Handles contributions and withdrawals with proper authorization

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0 or higher
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart)
- Node.js v14 or higher (optional, for testing)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/UnionChain.git
cd UnionChain
```

2. Navigate to the contract directory:
```bash
cd UnionChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run Clarinet console:
```bash
clarinet console
```

## Usage Examples

### Creating a Union

```clarity
;; Create a union with name, minimum votes required, and voting period (in blocks)
(contract-call? .UnionChain create-union "Tech Workers Union" u10 u144)
;; Returns: (ok u1) - where u1 is the union ID
```

### Joining a Union

```clarity
;; Join an existing union by ID
(contract-call? .UnionChain join-union u1)
;; Returns: (ok true)
```

### Contributing to Treasury

```clarity
;; Contribute STX to union treasury
(contract-call? .UnionChain contribute-to-treasury u1 u1000000)
;; Contributes 1 STX (1,000,000 micro-STX) to union ID 1
```

### Creating a Proposal

```clarity
;; Create a governance proposal
(contract-call? .UnionChain create-proposal
  u1                           ;; union-id
  "Wage Increase Initiative"   ;; title
  "Propose 15% wage increase"  ;; description
  "policy"                     ;; proposal-type
)
;; Returns: (ok u1) - where u1 is the proposal ID
```

### Voting on a Proposal

```clarity
;; Vote on a proposal (true = for, false = against)
(contract-call? .UnionChain vote-on-proposal u1 true)
;; Returns: (ok true)
```

### Executing a Proposal

```clarity
;; Execute a proposal after voting period expires
(contract-call? .UnionChain execute-proposal u1)
;; Returns: (ok true) if passed, (ok false) if failed
```

### Creating a Collective Bargaining Agreement

```clarity
;; Create an agreement with an employer
(contract-call? .UnionChain create-agreement
  u1                                  ;; union-id
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; employer address
  "2024 Employment Terms"             ;; title
  "40 hour work week, benefits..."   ;; terms
  u52560                              ;; duration in blocks (~1 year)
)
;; Returns: (ok u1) - where u1 is the agreement ID
```

### Signing an Agreement

```clarity
;; Union member or employer signs the agreement
(contract-call? .UnionChain sign-agreement u1)
;; Returns: (ok true)
```

### Finalizing an Agreement

```clarity
;; Finalize agreement after both parties sign
(contract-call? .UnionChain finalize-agreement u1)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

#### Union Management

**`create-union`**
```clarity
(define-public (create-union
  (name (string-ascii 50))
  (min-votes-required uint)
  (voting-period uint))
  (response uint uint))
```
Creates a new union with specified governance parameters.
- **Parameters**:
  - `name`: Union name (max 50 characters)
  - `min-votes-required`: Minimum votes needed for proposals to pass
  - `voting-period`: Voting period duration in blocks
- **Returns**: Union ID on success
- **Errors**: `err-invalid-params` if parameters are invalid

**`join-union`**
```clarity
(define-public (join-union (union-id uint))
  (response bool uint))
```
Joins an existing union as a member.
- **Parameters**: `union-id`: ID of the union to join
- **Returns**: `true` on success
- **Errors**: `err-not-found`, `err-already-exists`

**`leave-union`**
```clarity
(define-public (leave-union (union-id uint))
  (response bool uint))
```
Leaves a union (deactivates membership).
- **Parameters**: `union-id`: ID of the union to leave
- **Returns**: `true` on success
- **Errors**: `err-not-found`, `err-not-member`

#### Treasury Management

**`contribute-to-treasury`**
```clarity
(define-public (contribute-to-treasury
  (union-id uint)
  (amount uint))
  (response bool uint))
```
Contributes STX to the union treasury.
- **Parameters**:
  - `union-id`: Target union ID
  - `amount`: Amount in micro-STX
- **Returns**: `true` on success
- **Errors**: `err-not-found`, `err-not-member`, `err-invalid-params`

**`withdraw-from-treasury`**
```clarity
(define-public (withdraw-from-treasury
  (union-id uint)
  (amount uint)
  (recipient principal))
  (response bool uint))
```
Withdraws funds from union treasury (requires authorization).
- **Parameters**:
  - `union-id`: Source union ID
  - `amount`: Amount to withdraw in micro-STX
  - `recipient`: Receiving address
- **Returns**: `true` on success
- **Errors**: `err-unauthorized`, `err-insufficient-funds`

#### Governance

**`create-proposal`**
```clarity
(define-public (create-proposal
  (union-id uint)
  (title (string-ascii 100))
  (description (string-ascii 500))
  (proposal-type (string-ascii 20)))
  (response uint uint))
```
Creates a new governance proposal.
- **Parameters**:
  - `union-id`: Union ID
  - `title`: Proposal title (max 100 characters)
  - `description`: Proposal description (max 500 characters)
  - `proposal-type`: Type of proposal (e.g., "policy", "treasury", "amendment")
- **Returns**: Proposal ID on success
- **Errors**: `err-not-found`, `err-not-member`, `err-invalid-params`

**`vote-on-proposal`**
```clarity
(define-public (vote-on-proposal
  (proposal-id uint)
  (vote-for bool))
  (response bool uint))
```
Casts a vote on an active proposal.
- **Parameters**:
  - `proposal-id`: Target proposal ID
  - `vote-for`: `true` for approval, `false` for rejection
- **Returns**: `true` on success
- **Errors**: `err-not-found`, `err-not-member`, `err-already-voted`, `err-proposal-expired`

**`execute-proposal`**
```clarity
(define-public (execute-proposal (proposal-id uint))
  (response bool uint))
```
Executes a proposal after voting period ends.
- **Parameters**: `proposal-id`: Proposal to execute
- **Returns**: `true` if passed, `false` if failed
- **Errors**: `err-not-found`, `err-proposal-active`, `err-already-exists`

#### Collective Bargaining

**`create-agreement`**
```clarity
(define-public (create-agreement
  (union-id uint)
  (employer principal)
  (title (string-ascii 100))
  (terms (string-ascii 500))
  (duration uint))
  (response uint uint))
```
Creates a collective bargaining agreement.
- **Parameters**:
  - `union-id`: Union ID
  - `employer`: Employer's principal address
  - `title`: Agreement title
  - `terms`: Agreement terms
  - `duration`: Validity period in blocks
- **Returns**: Agreement ID on success
- **Errors**: `err-not-found`, `err-not-member`, `err-invalid-params`

**`sign-agreement`**
```clarity
(define-public (sign-agreement (agreement-id uint))
  (response bool uint))
```
Signs an agreement (callable by union members or employer).
- **Parameters**: `agreement-id`: Agreement to sign
- **Returns**: `true` on success
- **Errors**: `err-not-found`, `err-not-member`, `err-proposal-expired`

**`finalize-agreement`**
```clarity
(define-public (finalize-agreement (agreement-id uint))
  (response bool uint))
```
Finalizes an agreement after both parties sign.
- **Parameters**: `agreement-id`: Agreement to finalize
- **Returns**: `true` on success
- **Errors**: `err-not-found`, `err-unauthorized`, `err-proposal-expired`

### Read-Only Functions

**`get-union`**
```clarity
(define-read-only (get-union (union-id uint))
  (response {...} uint))
```
Retrieves union details by ID.

**`get-member`**
```clarity
(define-read-only (get-member (union-id uint) (member principal))
  (response {...} uint))
```
Retrieves member details.

**`is-member`**
```clarity
(define-read-only (is-member (union-id uint) (member principal))
  (response bool uint))
```
Checks if an address is an active member.

**`get-proposal`**
```clarity
(define-read-only (get-proposal (proposal-id uint))
  (response {...} uint))
```
Retrieves proposal details.

**`get-vote`**
```clarity
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (response (optional {...}) uint))
```
Retrieves vote details for a specific voter.

**`get-agreement`**
```clarity
(define-read-only (get-agreement (agreement-id uint))
  (response {...} uint))
```
Retrieves agreement details.

**`get-contribution`**
```clarity
(define-read-only (get-contribution (union-id uint) (contributor principal))
  (response {...} uint))
```
Retrieves contribution details for a member.

**`get-union-count`**
```clarity
(define-read-only (get-union-count)
  (response uint uint))
```
Returns total number of unions created.

**`get-proposal-count`**
```clarity
(define-read-only (get-proposal-count)
  (response uint uint))
```
Returns total number of proposals created.

**`get-agreement-count`**
```clarity
(define-read-only (get-agreement-count)
  (response uint uint))
```
Returns total number of agreements created.

## Deployment Guide

### Local Deployment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. The contract is automatically deployed in the console environment.

3. Test contract functions:
```clarity
(contract-call? .UnionChain create-union "Test Union" u5 u100)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Check the contract:
```bash
clarinet check
```

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production parameters

2. Run comprehensive tests:
```bash
clarinet test
```

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

**Important**: Ensure you have sufficient STX for deployment fees and thoroughly audit the contract before mainnet deployment.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action requires contract owner privileges |
| u101 | `err-not-found` | Requested entity not found |
| u102 | `err-unauthorized` | Caller lacks required authorization |
| u103 | `err-already-exists` | Entity already exists |
| u104 | `err-invalid-params` | Invalid parameters provided |
| u105 | `err-not-member` | Caller is not a union member |
| u106 | `err-already-voted` | Voter has already cast a vote |
| u107 | `err-proposal-expired` | Proposal voting period has ended |
| u108 | `err-proposal-active` | Proposal is still active |
| u109 | `err-insufficient-votes` | Not enough votes to pass proposal |
| u110 | `err-insufficient-funds` | Insufficient treasury funds |

## Security Considerations

### Access Control
- Union creation is permissionless - anyone can create a union
- Only active members can vote on proposals or sign agreements
- Treasury withdrawals require authorization (contract owner or union creator)
- Double-voting is prevented through vote tracking

### Economic Security
- STX transfers use built-in `stx-transfer?` for safety
- Treasury balance is tracked and validated before withdrawals
- Contributions are recorded for transparency and accountability

### Governance Security
- Proposals have time-bound voting periods
- Proposals cannot be executed until voting period expires
- Executed proposals cannot be re-executed
- Minimum vote thresholds prevent low-participation decisions

### Best Practices
- **Voting Period**: Set reasonable voting periods (144 blocks = ~24 hours on Stacks)
- **Minimum Votes**: Configure appropriate quorum based on union size
- **Treasury Management**: Implement proposal-based withdrawal authorization in production
- **Agreement Duration**: Use realistic duration values (52560 blocks = ~1 year)
- **Member Verification**: Verify member status before critical operations

### Known Limitations
- Treasury withdrawal currently allows contract owner or union creator direct access; consider implementing proposal-based authorization for production use
- Voting power is uniformly set to 1 per member; future versions could implement weighted voting
- No mechanism for dispute resolution or agreement cancellation
- String length limitations may restrict detailed terms descriptions

### Audit Recommendations
Before production deployment:
1. Conduct professional smart contract audit
2. Test all functions extensively on testnet
3. Implement comprehensive integration tests
4. Review access control mechanisms
5. Validate economic incentives and game theory
6. Test edge cases (expired proposals, concurrent votes, etc.)

## Development

### Running Tests

```bash
clarinet test
```

### Code Structure

```
UnionChain_contract/
├── contracts/
│   └── UnionChain.clar          # Main contract
├── settings/
│   ├── Devnet.toml              # Development configuration
│   ├── Testnet.toml             # Testnet configuration
│   └── Mainnet.toml             # Mainnet configuration
├── tests/                       # Test files
├── Clarinet.toml                # Project configuration
└── package.json                 # Node dependencies
```

### Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is open source. Please check the LICENSE file for details.

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

## Roadmap

Future enhancements may include:
- Weighted voting based on tenure or contribution
- Multi-signature treasury management
- Dispute resolution mechanisms
- Agreement amendment functionality
- Integration with external arbitration services
- Enhanced member roles and permissions
- Delegation and proxy voting
- Treasury investment strategies

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contracts. Special thanks to the Stacks community and Hiro Systems for development tools and documentation.
