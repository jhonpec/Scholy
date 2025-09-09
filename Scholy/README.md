# Scholy - Decentralized Academic Research Collaboration Protocol

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Stacks](https://img.shields.io/badge/Built%20on-Stacks-purple.svg)](https://stacks.co)
[![Clarity](https://img.shields.io/badge/Language-Clarity-blue.svg)](https://clarity-lang.org)

Scholy is a decentralized protocol built on the Stacks blockchain that revolutionizes academic research collaboration through token-based funding and transparent peer review mechanisms. By leveraging smart contracts, ScholarHub creates a trustless environment where researchers can contribute resources, propose research, and participate in peer reviews while building reputation within the academic community.

## 🎯 Overview

ScholarHub addresses key challenges in traditional academic research:
- **Funding Bottlenecks**: Democratizes research funding through community token contributions
- **Peer Review Transparency**: Creates an open, weight-based review system
- **Reputation Building**: Establishes quantifiable academic reputation scores
- **Incentive Alignment**: Rewards active participation in the research ecosystem

## ✨ Key Features

### 🏛️ Scholar Registration & Token Staking
- Researchers contribute STX tokens to join the network
- Token contributions determine voting weight in peer reviews
- Automatic verification and reputation initialization

### 📝 Research Proposal System
- Submit detailed research proposals with abstracts
- Categorize research by academic field
- Set custom review periods for peer evaluation

### 🔬 Decentralized Peer Review
- Weight-based voting system using token stake and reputation
- Transparent review process with public outcomes
- Protection against duplicate reviews

### 📊 Reputation Metrics
- Dynamic reputation scoring based on participation
- Publication tracking and academic weight calculation
- Reputation boosts for quality contributions

### 💰 Research Incentives
- Claim rewards based on token stake and reputation
- Time-based incentive calculations
- Automatic distribution mechanism

## 🏗️ Architecture

### Smart Contract Structure

```
ScholarHub Contract
├── Data Variables
│   ├── total-research-tokens
│   ├── research-proposal-counter
│   └── peer-review-threshold (85%)
├── Data Maps
│   ├── academic-scholars
│   ├── research-proposals
│   ├── peer-reviews
│   └── reputation-metrics
└── Functions
    ├── Public Functions (9)
    ├── Read-Only Functions (8)
    └── Private Functions (1)
```

### Key Data Structures

#### Academic Scholar Profile
```clarity
{
    research-tokens: uint,      // STX tokens staked
    reputation-score: uint,     // Current reputation (0-100)
    last-publication-block: uint, // Last activity block
    is-verified: bool          // Verification status
}
```

#### Research Proposal
```clarity
{
    principal-investigator: principal,
    research-title: (string-ascii 100),
    abstract: (string-utf8 500),
    positive-reviews: uint,
    negative-reviews: uint,
    review-deadline: uint,
    funded: bool,
    research-field: (string-ascii 20)
}
```

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for staking
- Basic understanding of Clarity smart contracts

### Deployment
1. Deploy the contract to Stacks blockchain
2. The deployer becomes the dean with administrative privileges
3. Initial reputation metrics are set for the dean

### For Researchers

#### 1. Join the Network
```clarity
(contract-call? .scholarhub contribute-research-tokens u1000)
```
- Minimum recommended: 1000 STX tokens
- Grants verified scholar status
- Initializes reputation at 50/100

#### 2. Submit Research Proposal
```clarity
(contract-call? .scholarhub submit-research-proposal 
    "AI Ethics in Healthcare" 
    "Research on ethical implications..." 
    "Computer Science" 
    u1000) ;; 1000 block review period
```
**Requirements:**
- Minimum 750 tokens staked
- Verified scholar status
- Valid proposal details

#### 3. Participate in Peer Review
```clarity
(contract-call? .scholarhub submit-peer-review u1 true) ;; Recommend proposal #1
```
**Benefits:**
- +4 reputation points per review
- Increased academic weight
- Community contribution recognition

### For Administrators

#### Modify Review Threshold
```clarity
(contract-call? .scholarhub modify-peer-review-threshold u90) ;; Set to 90%
```
Only the dean can adjust the peer review approval threshold (1-100%).

## 📋 Function Reference

### Public Functions

| Function | Description | Requirements |
|----------|-------------|--------------|
| `contribute-research-tokens` | Stake STX tokens to join network | Sufficient STX balance |
| `withdraw-research-tokens` | Withdraw staked tokens | Sufficient staked balance |
| `submit-research-proposal` | Submit new research proposal | 750+ tokens, verified status |
| `submit-peer-review` | Review a research proposal | Verified scholar, active proposal |
| `finalize-funding-decision` | Finalize proposal funding status | Past review deadline |
| `claim-research-incentives` | Claim participation rewards | Verified scholar status |
| `modify-peer-review-threshold` | Update approval threshold | Dean privileges only |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-scholar-details` | Retrieve scholar information | Scholar profile or none |
| `get-research-proposal` | Get proposal details | Proposal data or none |
| `get-peer-review` | Check specific review | Review data or none |
| `get-reputation-score` | Get reputation metrics | Reputation data or none |
| `calculate-academic-weight` | Calculate voting weight | Academic weight value |
| `is-research-active` | Check if proposal is active | Boolean status |

## 💡 Usage Examples

### Complete Workflow Example

```clarity
;; 1. Alice joins as a researcher
(contract-call? .scholarhub contribute-research-tokens u2000)

;; 2. Alice submits a research proposal
(contract-call? .scholarhub submit-research-proposal 
    "Blockchain in Education" 
    "Exploring decentralized learning platforms and their impact on traditional education systems..." 
    "Education Technology" 
    u500)

;; 3. Bob reviews Alice's proposal
(contract-call? .scholarhub submit-peer-review u1 true)

;; 4. After review period, finalize the decision
(contract-call? .scholarhub finalize-funding-decision u1)

;; 5. Alice claims her research incentives
(contract-call? .scholarhub claim-research-incentives)
```

### Checking Proposal Status
```clarity
;; Get proposal details
(contract-call? .scholarhub get-research-proposal u1)

;; Check if proposal is still active
(contract-call? .scholarhub is-research-active u1)

;; Get total proposals count
(contract-call? .scholarhub get-proposal-count)
```

## 🔧 Configuration

### Default Settings
- **Peer Review Threshold**: 85% approval required
- **Minimum Proposal Stake**: 750 tokens
- **Initial Reputation Score**: 50/100
- **Maximum Reputation Score**: 100/100

### Reputation Boosts
- **Peer Review Participation**: +4 points
- **Approved Research Proposal**: +12 points
- **Maximum Score Cap**: 100 points

### Academic Weight Calculation
```
Academic Weight = Research Tokens × Reputation Score
```

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u300 | `err-dean-only` | Action requires dean privileges |
| u301 | `err-scholar-missing` | Scholar not found in registry |
| u302 | `err-insufficient-tokens` | Insufficient token balance |
| u303 | `err-scholar-registered` | Scholar already exists |
| u304 | `err-invalid-token-amount` | Invalid token amount |
| u305 | `err-research-concluded` | Research review period ended |
| u306 | `err-review-submitted` | Review already submitted |
| u307 | `err-not-qualified-scholar` | Scholar not qualified/verified |

## 🛡️ Security Considerations

### Access Controls
- Dean-only functions for administrative tasks
- Scholar verification requirements
- Token balance validations

### Anti-Gaming Measures
- One review per scholar per proposal
- Minimum stake requirements for proposals
- Reputation cap prevents score inflation

### Token Safety
- Proper STX transfer validations
- Balance checks before withdrawals
- Protected contract token storage

## 🔮 Future Enhancements

### Planned Features
- **Multi-token Support**: Accept various tokens for staking
- **Research Collaboration**: Multi-investigator proposals
- **Publication Tracking**: Link to actual research outputs
- **Grant Distribution**: Automated funding distribution
- **Academic Credentials**: Integration with institutional verification

### Governance Evolution
- **DAO Transition**: Community-governed parameter updates
- **Voting Mechanisms**: Token-weighted governance decisions
- **Proposal Categories**: Specialized review criteria by field

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit a pull request with detailed description

### Development Setup
```bash
git clone https://github.com/your-org/scholarhub
cd scholarhub
clarinet check
clarinet test