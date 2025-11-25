# AcademicDAO

A decentralized autonomous organization (DAO) smart contract that enables university communities to fund bounties for curriculum change proposals that pass faculty senate votes on the Stacks blockchain.

## Overview

AcademicDAO provides a transparent and decentralized platform for managing curriculum change proposals within university communities. Community members can create proposals, fund bounties to incentivize implementation, and faculty members vote to approve or reject changes. When proposals pass faculty senate votes, proposers receive the accumulated bounty funds.

## Features

- **Proposal Management**: Create and track curriculum change proposals with titles and descriptions
- **Community Funding**: Allow any community member to contribute STX tokens as bounties for proposals
- **Faculty Voting**: Designated faculty members can vote yes or no on active proposals
- **Democratic Decision-Making**: Proposals require minimum quorum and majority approval to pass
- **Automated Bounty Distribution**: Approved proposals enable proposers to claim accumulated bounties
- **Refund Mechanism**: Contributors receive refunds when proposals are rejected
- **Role-Based Access Control**: Contract owner manages faculty member roster
- **Configurable Parameters**: Adjustable voting periods and minimum quorum requirements
- **Transparent Tracking**: All votes, contributions, and proposal states are recorded on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 3
- **Default Voting Period**: 1440 blocks (approximately 10 days)
- **Default Minimum Quorum**: 5 faculty votes
- **Currency**: STX (Stacks tokens)

## Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (optional, for additional tooling)
- Stacks wallet (for deployment and interaction)

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd AcademicDAO
```

2. Navigate to the contract directory:
```bash
cd AcademicDAO_contract
```

3. Verify the contract setup:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Project Structure

```
AcademicDAO/
├── AcademicDAO_contract/
│   ├── contracts/
│   │   └── AcademicDAO.clar       # Main smart contract
│   ├── Clarinet.toml               # Clarinet configuration
│   ├── package.json                # Node.js dependencies
│   └── CONTRACT_SUMMARY.md         # Contract summary
└── README.md                       # This file
```

## Usage Examples

### Creating a Proposal

```clarity
(contract-call? .AcademicDAO create-proposal
  "Add Machine Learning Course"
  "Proposal to add ML fundamentals to CS curriculum with focus on ethical AI")
```

### Funding a Proposal

```clarity
(contract-call? .AcademicDAO fund-proposal
  u1        ;; proposal-id
  u1000000) ;; amount in micro-STX (1 STX = 1,000,000 micro-STX)
```

### Voting on a Proposal (Faculty Only)

```clarity
(contract-call? .AcademicDAO vote-on-proposal
  u1    ;; proposal-id
  true) ;; vote-yes (true for yes, false for no)
```

### Finalizing a Proposal

After the voting period ends:

```clarity
(contract-call? .AcademicDAO finalize-proposal u1)
```

### Claiming Bounty (Approved Proposals)

```clarity
(contract-call? .AcademicDAO claim-bounty u1)
```

### Claiming Refund (Rejected Proposals)

```clarity
(contract-call? .AcademicDAO claim-refund u1)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**`add-faculty-member`**
- **Description**: Add a new faculty member to the voting roster
- **Access**: Contract owner only
- **Parameters**: `member` (principal)
- **Returns**: `(response bool uint)`

**`remove-faculty-member`**
- **Description**: Remove a faculty member from the voting roster
- **Access**: Contract owner only
- **Parameters**: `member` (principal)
- **Returns**: `(response bool uint)`

**`set-minimum-quorum`**
- **Description**: Update the minimum number of votes required for proposals
- **Access**: Contract owner only
- **Parameters**: `new-quorum` (uint)
- **Returns**: `(response bool uint)`

**`set-voting-period`**
- **Description**: Update the voting period duration in blocks
- **Access**: Contract owner only
- **Parameters**: `new-period` (uint)
- **Returns**: `(response bool uint)`

#### Proposal Functions

**`create-proposal`**
- **Description**: Create a new curriculum change proposal
- **Access**: Any user
- **Parameters**:
  - `title` (string-ascii 100)
  - `description` (string-ascii 500)
- **Returns**: `(response uint uint)` - Returns the new proposal ID

**`fund-proposal`**
- **Description**: Contribute STX tokens to a proposal bounty
- **Access**: Any user
- **Parameters**:
  - `proposal-id` (uint)
  - `amount` (uint) - Amount in micro-STX
- **Returns**: `(response bool uint)`

**`vote-on-proposal`**
- **Description**: Cast a vote on an active proposal
- **Access**: Active faculty members only
- **Parameters**:
  - `proposal-id` (uint)
  - `vote-yes` (bool) - true for yes, false for no
- **Returns**: `(response bool uint)`

**`finalize-proposal`**
- **Description**: Finalize voting and determine proposal outcome
- **Access**: Any user (after voting period ends)
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response string-ascii uint)` - Returns "approved" or "rejected"

**`claim-bounty`**
- **Description**: Claim bounty for an approved proposal
- **Access**: Proposal creator only
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`

**`claim-refund`**
- **Description**: Claim refund for a rejected proposal
- **Access**: Contributors only
- **Parameters**: `proposal-id` (uint)
- **Returns**: `(response bool uint)`

### Read-Only Functions

**`get-proposal`**
- **Description**: Retrieve proposal details
- **Parameters**: `proposal-id` (uint)
- **Returns**: Full proposal data including status, votes, and bounty amount

**`is-faculty-member`**
- **Description**: Check if an address is an active faculty member
- **Parameters**: `member` (principal)
- **Returns**: `(response bool uint)`

**`get-vote`**
- **Description**: Get a specific voter's vote on a proposal
- **Parameters**: `proposal-id` (uint), `voter` (principal)
- **Returns**: Vote record or none

**`get-contribution`**
- **Description**: Get contribution amount for a specific contributor
- **Parameters**: `proposal-id` (uint), `contributor` (principal)
- **Returns**: Contribution record or none

**`get-proposal-count`**
- **Description**: Get the total number of proposals created
- **Returns**: `(response uint uint)`

**`get-minimum-quorum`**
- **Description**: Get the current minimum quorum requirement
- **Returns**: `(response uint uint)`

**`get-voting-period`**
- **Description**: Get the current voting period in blocks
- **Returns**: `(response uint uint)`

## Proposal Lifecycle

1. **Creation**: Any user creates a proposal with a title and description
2. **Funding**: Community members contribute STX tokens to the proposal bounty
3. **Voting**: Faculty members vote yes or no during the voting period (default: 1440 blocks)
4. **Finalization**: After voting period ends, anyone can finalize the proposal
5. **Resolution**:
   - **Approved**: If yes votes > no votes and quorum is met, proposer can claim bounty
   - **Rejected**: Contributors can claim refunds of their contributions

## Proposal States

- **active**: Proposal is open for funding and voting
- **approved**: Proposal passed faculty vote and bounty is claimable
- **rejected**: Proposal failed faculty vote and refunds are available
- **claimed**: Bounty has been claimed by proposer

## Error Codes

- `u100` - Owner only: Function restricted to contract owner
- `u101` - Not found: Proposal, vote, or contribution not found
- `u102` - Unauthorized: Caller lacks required permissions
- `u103` - Already exists: Resource already exists
- `u104` - Invalid amount: Amount must be greater than zero
- `u105` - Already voted: Faculty member has already voted on this proposal
- `u106` - Proposal closed: Proposal is not in active state or voting period ended
- `u107` - Insufficient votes: Quorum not met for proposal finalization
- `u108` - Proposal not approved: Proposal must be approved to claim bounty
- `u109` - Already claimed: Bounty or refund already claimed
- `u110` - Invalid status: Proposal status does not allow this operation

## Deployment Guide

### Local Testing with Clarinet

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract (automatically deployed in console):
```clarity
(contract-call? .AcademicDAO get-proposal-count)
```

3. Add faculty members (as contract owner):
```clarity
(contract-call? .AcademicDAO add-faculty-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Testnet Deployment

1. Configure your testnet account in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Mainnet Deployment

1. Thoroughly test on testnet first

2. Configure mainnet deployment settings

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Verify the contract address and save it for frontend integration

## Security Considerations

### Access Control

- Only the contract owner can add/remove faculty members and adjust governance parameters
- Only active faculty members can vote on proposals
- Only proposal creators can claim approved bounties
- Only contributors can claim refunds for their contributions

### Financial Security

- All STX transfers are handled through the contract using `stx-transfer?`
- Funds are held by the contract until proposals are finalized
- Bounties can only be claimed once by approved proposers
- Refunds can only be claimed once per contributor

### Voting Integrity

- Each faculty member can vote only once per proposal
- Votes cannot be changed after submission
- Voting is only allowed during the active voting period
- Proposals require minimum quorum to be finalized

### Best Practices

- Verify all faculty member addresses before adding them
- Set appropriate voting periods and quorum requirements for your institution
- Regularly audit faculty member roster for accuracy
- Monitor proposal activity for any suspicious patterns
- Test all operations thoroughly on testnet before mainnet deployment

### Known Limitations

- Proposal titles limited to 100 characters
- Proposal descriptions limited to 500 characters
- No mechanism to cancel proposals once created
- Voting period starts immediately upon proposal creation
- Contributors cannot withdraw funds from active proposals

## Frontend Integration

To interact with this contract from a web application:

1. Use [@stacks/connect](https://github.com/hirosystems/connect) for wallet integration
2. Use [@stacks/transactions](https://github.com/hirosystems/stacks.js/tree/master/packages/transactions) for contract calls
3. Use [@stacks/blockchain-api-client](https://github.com/hirosystems/stacks-blockchain-api/tree/master/client) for reading contract state

Example contract call from JavaScript:

```javascript
import { openContractCall } from '@stacks/connect';
import { uintCV, stringAsciiCV } from '@stacks/transactions';

await openContractCall({
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
  contractName: 'AcademicDAO',
  functionName: 'create-proposal',
  functionArgs: [
    stringAsciiCV('Add Machine Learning Course'),
    stringAsciiCV('Proposal to add ML fundamentals to CS curriculum')
  ],
  onFinish: (data) => {
    console.log('Transaction ID:', data.txId);
  }
});
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is licensed under the MIT License. See the LICENSE file for details.

## Support

For questions, issues, or suggestions:

- Open an issue on GitHub
- Review the CONTRACT_SUMMARY.md for additional technical details
- Consult the [Clarity Language Reference](https://docs.stacks.co/clarity/overview)
- Join the Stacks community on [Discord](https://discord.gg/stacks)

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for academic governance innovation.