# GreenProject

**A Decentralized Voting System for Environmental Project Funding**

GreenProject is a smart contract built on the Stacks blockchain that enables decentralized decision-making for environmental project funding. The platform allows users to propose eco-friendly initiatives, vote on projects using weighted voting power, and automatically distribute funds to approved projects.

## 🌱 Features

- **Project Proposals**: Anyone can submit environmental project proposals with funding goals
- **Weighted Voting System**: Configurable voting power for different stakeholders
- **Time-Limited Voting**: 24-hour voting periods for each project (144 blocks)
- **Automatic Fund Distribution**: Approved projects automatically receive funding
- **Transparent Governance**: All votes and project data are stored on-chain
- **Fund Management**: Secure deposit and withdrawal mechanism for project funding

## 🏗️ Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Testing Framework**: Vitest with Clarinet SDK
- **Minimum Voting Period**: 144 blocks (~24 hours)

## 📦 Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- Node.js (v16 or higher)
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GreenProject
```

2. Navigate to the contract directory:
```bash
cd GreenProject_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Start Clarinet console:
```bash
clarinet console
```

## 🚀 Usage Examples

### Proposing a Project

```clarity
;; Propose a new environmental project
(contract-call? .GreenProject propose-project 
  "Solar Panel Installation"
  "Installing solar panels on 100 homes to reduce carbon footprint and provide clean energy"
  u50000) ;; 50,000 STX funding goal
```

### Voting on a Project

```clarity
;; Vote in favor of project ID 1
(contract-call? .GreenProject vote-on-project u1 true)

;; Vote against project ID 1
(contract-call? .GreenProject vote-on-project u1 false)
```

### Depositing Funds

```clarity
;; Deposit 100,000 STX to the contract for project funding
(contract-call? .GreenProject deposit-funds u100000)
```

### Funding an Approved Project

```clarity
;; Fund project ID 1 (if voting passed and period ended)
(contract-call? .GreenProject fund-project u1)
```

## 📋 Contract Functions Documentation

### Public Functions

#### `propose-project`
**Parameters:**
- `title`: Project title (max 100 characters)
- `description`: Project description (max 500 characters) 
- `funding-goal`: Amount of STX requested

**Returns:** Project ID

Creates a new project proposal with a 24-hour voting period.

#### `vote-on-project`
**Parameters:**
- `project-id`: ID of the project to vote on
- `support`: Boolean (true for yes, false for no)

**Returns:** Success confirmation

Allows users to vote on active projects using their voting power.

#### `fund-project`
**Parameters:**
- `project-id`: ID of the approved project

**Returns:** Success confirmation

Transfers funds to approved projects after voting period ends.

#### `deposit-funds`
**Parameters:**
- `amount`: Amount of STX to deposit

**Returns:** Deposited amount

Adds STX to the contract balance for funding projects.

#### `set-voting-power`
**Parameters:**
- `user`: Principal address
- `power`: Voting power amount

**Returns:** Success confirmation

**Note:** Only contract owner can set voting power.

### Read-Only Functions

#### `get-project`
Returns project details by ID.

#### `get-user-vote`
Returns a user's vote on a specific project.

#### `get-voting-power`
Returns a user's voting power (defaults to 1).

#### `get-contract-balance`
Returns current contract STX balance.

#### `get-next-project-id`
Returns the next available project ID.

#### `is-voting-active`
Checks if voting is still active for a project.

## 🚀 Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contracts:
```bash
::deploy_contracts
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## 🔒 Security Notes

### Access Controls
- Only the contract owner can set voting power for users
- Users can only vote once per project
- Voting is only allowed during active periods

### Fund Security
- Contract balance is protected and can only be used for approved projects
- Funds are automatically transferred to project proposers upon approval
- All fund movements are recorded on-chain

### Voting Integrity
- Each user can vote only once per project
- Votes are weighted based on assigned voting power
- Voting periods are enforced at the blockchain level

### Error Handling
The contract includes comprehensive error handling:
- `ERR_UNAUTHORIZED` (u100): Insufficient permissions
- `ERR_PROJECT_NOT_FOUND` (u101): Invalid project ID
- `ERR_ALREADY_VOTED` (u102): User already voted on project
- `ERR_VOTING_CLOSED` (u103): Voting period has ended
- `ERR_INSUFFICIENT_FUNDS` (u104): Contract lacks required funds

## 🧪 Testing

Run the test suite:
```bash
npm test
```

Generate coverage report:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

## 📁 Project Structure

```
GreenProject/
├── GreenProject_contract/
│   ├── contracts/
│   │   └── GreenProject.clar          # Main smart contract
│   ├── tests/
│   │   └── GreenProject.test.ts       # Test suite
│   ├── settings/
│   │   ├── Devnet.toml               # Development configuration
│   │   ├── Testnet.toml              # Testnet configuration
│   │   └── Mainnet.toml              # Mainnet configuration
│   ├── Clarinet.toml                 # Project configuration
│   ├── package.json                  # Dependencies and scripts
│   ├── tsconfig.json                 # TypeScript configuration
│   └── vitest.config.js              # Test configuration
└── README.md                         # This file
```

## 📝 License

This project is licensed under the ISC License.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 🔗 Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Stacks.js Libraries](https://github.com/hirosystems/stacks.js)