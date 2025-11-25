# AcademicDAO Smart Contract

## Overview
The AcademicDAO smart contract enables university communities to fund bounties for curriculum change proposals that require faculty senate approval.

## Key Features

### 1. Faculty Management
- Contract owner can add/remove faculty members
- Only active faculty members can vote on proposals

### 2. Proposal Creation
- Anyone can create a curriculum change proposal
- Proposals include title, description, and proposer information
- Automatic voting period setup (~10 days / 1440 blocks)

### 3. Bounty Funding
- Community members can fund proposals with STX tokens
- Multiple contributions are tracked per contributor
- Funds are held in the contract until proposal resolution

### 4. Voting System
- Only active faculty members can vote
- One vote per faculty member per proposal
- Votes are recorded as yes/no
- Voting ends after the specified voting period

### 5. Proposal Finalization
- After voting period ends, anyone can finalize the proposal
- Requires minimum quorum (default: 5 votes)
- Approval requires more yes votes than no votes
- Rejected proposals allow contributors to claim refunds

### 6. Bounty Distribution
- Approved proposals: proposer can claim the full bounty
- Rejected proposals: contributors can claim their refunds

## Main Functions

### Public Functions
- `add-faculty-member(member)` - Add a faculty member (owner only)
- `remove-faculty-member(member)` - Remove a faculty member (owner only)
- `create-proposal(title, description)` - Create a new proposal
- `fund-proposal(proposal-id, amount)` - Add funds to a proposal bounty
- `vote-on-proposal(proposal-id, vote-yes)` - Cast a vote (faculty only)
- `finalize-proposal(proposal-id)` - Finalize voting and determine outcome
- `claim-bounty(proposal-id)` - Claim bounty if approved (proposer only)
- `claim-refund(proposal-id)` - Claim refund if rejected (contributors)
- `set-minimum-quorum(new-quorum)` - Update minimum votes required (owner only)
- `set-voting-period(new-period)` - Update voting period in blocks (owner only)

### Read-Only Functions
- `get-proposal(proposal-id)` - Get proposal details
- `is-faculty-member(member)` - Check if address is faculty
- `get-vote(proposal-id, voter)` - Get a specific vote
- `get-contribution(proposal-id, contributor)` - Get contribution amount
- `get-proposal-count()` - Get total number of proposals
- `get-minimum-quorum()` - Get current quorum requirement
- `get-voting-period()` - Get current voting period

## Workflow

1. **Setup**: Contract owner adds faculty members
2. **Propose**: Anyone creates a curriculum change proposal
3. **Fund**: Community members fund the proposal bounty
4. **Vote**: Faculty members vote yes/no during voting period
5. **Finalize**: After voting period, proposal is finalized based on votes
6. **Distribute**: 
   - If approved: proposer claims bounty
   - If rejected: contributors claim refunds

## Security Features

- Owner-only faculty management
- Vote verification (one vote per faculty)
- Proposal status checks (prevent double-claiming)
- Time-locked voting periods
- Quorum requirements
- Contribution tracking for refunds

## Configuration

- Default minimum quorum: 5 votes
- Default voting period: 1440 blocks (~10 days)
- Both values are configurable by contract owner

## Status Values

Proposals can have the following statuses:
- `active` - Currently accepting votes
- `approved` - Passed faculty vote
- `rejected` - Failed faculty vote
- `claimed` - Bounty has been distributed
