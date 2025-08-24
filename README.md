# TokenVote

**TokenVote** is a decentralized governance voting system smart contract built on the Stacks blockchain using Clarity. It enables token holders to create and vote on proposals with voting power proportional to their STX token balance, providing a fair and transparent governance mechanism.

## Features

- **Token-Weighted Voting**: Voting power is proportional to STX token balance
- **Proposal Management**: Create, vote on, and execute governance proposals
- **Time-Bound Voting**: Proposals have configurable duration periods
- **Anti-Double Voting**: Prevents users from voting multiple times on the same proposal
- **Minimum Token Requirements**: Configurable minimum STX balance required to create proposals
- **Proposal Execution**: Automatic execution tracking for passed proposals
- **Transparent Results**: Public functions to query proposal details and voting results

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Default Minimum Proposal Tokens**: 1,000,000 µSTX (1 STX)
- **Maximum Proposal Duration**: 52,560 blocks (~1 year)

## Project Structure

```
TokenVote/
├── README.md
├── TokenVote_contract/
│   ├── Clarinet.toml           # Clarinet configuration
│   ├── contracts/
│   │   └── TokenVote.clar      # Main smart contract
│   ├── tests/
│   │   └── TokenVote.test.ts   # TypeScript unit tests
│   ├── settings/               # Network configurations
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── package.json
│   ├── tsconfig.json
│   └── vitest.config.js
```

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) v2.0+
- [Node.js](https://nodejs.org/) v18+
- [Git](https://git-scm.com/)

### Setup

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd TokenVote
   ```

2. **Navigate to the contract directory**:
   ```bash
   cd TokenVote_contract
   ```

3. **Install dependencies**:
   ```bash
   npm install
   ```

4. **Check contract syntax**:
   ```bash
   clarinet check
   ```

## Usage Examples

### Creating a Proposal

```clarity
;; Create a proposal with 1440 block duration (~1 day)
(contract-call? .TokenVote create-proposal 
  "Increase block rewards" 
  "Proposal to increase mining rewards by 10% to incentivize network security" 
  u1440)
```

### Voting on a Proposal

```clarity
;; Vote FOR proposal #1
(contract-call? .TokenVote vote u1 true)

;; Vote AGAINST proposal #1
(contract-call? .TokenVote vote u1 false)
```

### Executing a Proposal

```clarity
;; Execute proposal #1 (only after voting period ends and proposal passes)
(contract-call? .TokenVote execute-proposal u1)
```

### Querying Proposal Information

```clarity
;; Get proposal details
(contract-call? .TokenVote get-proposal u1)

;; Get proposal results
(contract-call? .TokenVote get-proposal-results u1)

;; Check if proposal is still active
(contract-call? .TokenVote is-proposal-active u1)
```

## Contract Functions

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `create-proposal` | Create a new governance proposal | `title`, `description`, `duration` |
| `vote` | Vote on an active proposal | `proposal-id`, `vote-for` (boolean) |
| `execute-proposal` | Execute a passed proposal | `proposal-id` |
| `set-min-proposal-tokens` | Set minimum tokens for proposal creation (admin only) | `new-min` |

### Read-Only Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `get-proposal` | Get proposal details | `proposal-id` |
| `get-vote` | Get user's vote on a proposal | `proposal-id`, `voter` |
| `get-current-proposal-id` | Get the latest proposal ID | None |
| `get-min-proposal-tokens` | Get minimum tokens required for proposals | None |
| `is-proposal-active` | Check if a proposal is still accepting votes | `proposal-id` |
| `get-proposal-results` | Get voting results and status | `proposal-id` |

### Error Codes

| Code | Description |
|------|-------------|
| `u100` | Owner-only operation |
| `u101` | Proposal not found |
| `u102` | User has already voted |
| `u103` | Proposal voting period has ended |
| `u104` | Proposal voting period has not ended |
| `u105` | Insufficient token balance |
| `u106` | Invalid proposal duration |
| `u107` | Proposal did not pass |

## Development

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

### Local Development

1. **Start Clarinet console**:
   ```bash
   clarinet console
   ```

2. **Deploy contract locally**:
   ```clarity
   ::deploy_contract contracts/TokenVote.clar
   ```

3. **Test contract functions**:
   ```clarity
   (contract-call? .TokenVote get-current-proposal-id)
   ```

## Deployment

### Testnet Deployment

1. **Configure testnet settings** in `settings/Testnet.toml`

2. **Deploy using Clarinet**:
   ```bash
   clarinet deployments apply --network testnet
   ```

### Mainnet Deployment

1. **Configure mainnet settings** in `settings/Mainnet.toml`

2. **Deploy to mainnet**:
   ```bash
   clarinet deployments apply --network mainnet
   ```

## Security Considerations

### Implemented Security Features

- **Single Vote Enforcement**: Users cannot vote multiple times on the same proposal
- **Token Balance Verification**: Voting power is based on actual STX balance at vote time
- **Time-Bound Proposals**: Proposals automatically expire after the specified duration
- **Owner-Only Admin Functions**: Critical parameters can only be changed by contract owner
- **Balance Requirements**: Minimum token balance required to create proposals prevents spam

### Security Best Practices

1. **Audit Before Mainnet**: Thoroughly test all functions before mainnet deployment
2. **Monitor Proposal Activity**: Regularly check for suspicious proposal creation patterns
3. **Validate Parameters**: Always validate input parameters in client applications
4. **Consider Delegation**: Future versions might include vote delegation features
5. **Snapshot Voting**: Consider implementing snapshot-based voting to prevent vote manipulation

### Known Limitations

- **Flash Loan Attacks**: Voting power is based on current balance, potentially vulnerable to flash loans
- **No Quorum Requirements**: Proposals can pass with very low participation
- **Simple Majority**: Uses simple majority (>50%) rather than supermajority for sensitive changes
- **No Vote Changes**: Users cannot change their vote once cast

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the ISC License - see the LICENSE file for details.

## Support

For support and questions:

- Create an issue in the GitHub repository
- Check the [Stacks documentation](https://docs.stacks.co/)
- Review [Clarity language reference](https://docs.stacks.co/clarity/)

---

**Disclaimer**: This smart contract is provided as-is. Thoroughly test and audit before using in production environments. The developers are not responsible for any loss of funds or other damages.