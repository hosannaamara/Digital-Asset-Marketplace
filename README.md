# Digital Asset Marketplace & NFT Royalty Management

A comprehensive blockchain-based digital asset marketplace built on the Stacks blockchain that provides automated NFT trading, royalty distribution, and creator earnings management across decentralized networks.

## Features

### Core Capabilities
- **Decentralized NFT Marketplace**: Manage digital assets across global creator networks
- **Real-time Price Discovery**: Advanced algorithms for market analysis and fair pricing
- **Automated Royalty Distribution**: Continuous creator earnings with transparent revenue sharing
- **Transparent Transaction History**: Complete audit trails for all marketplace activities
- **Multi-creator Collaboration**: Role-based authorization and portfolio management
- **Marketplace Treasury Management**: Automated fee collection and revenue distribution

### Key Benefits
- **Creator Empowerment**: Automated royalty distribution and earnings tracking
- **Market Transparency**: Verifiable pricing and transaction history
- **Anti-Manipulation**: Automated detection of suspicious trading patterns
- **Reduced Friction**: Streamlined NFT trading and collection processes
- **Community Governance**: Multi-stakeholder marketplace management

## System Architecture

### Smart Contract Components

#### Asset Registry
- Creator registration and asset management
- Floor price establishment and tracking
- Real-time market price monitoring
- Asset activity status management

#### Trading System
- Sale price analysis and market sentiment assessment
- Variance detection algorithms
- Market sentiment classification (stable, volatile, underpriced, overpriced)
- Automated investigation triggering for suspicious activity

#### Investigation Management
- Automated case creation for market manipulation
- Loss estimation and impact assessment
- Investigation resolution and reporting
- Historical case tracking and analytics

#### Access Control
- Marketplace administrator privileges for platform management
- Authorized curator access for asset verification and sales
- Creator ownership verification and portfolio tracking
- Multi-role permission system with granular controls

## Getting Started

### Prerequisites
- Stacks blockchain development environment
- Clarinet CLI tool for testing and deployment
- STX tokens for transaction fees and marketplace operations

### Installation

1. Clone the repository:
```bash
git clone repo
cd repo
```

2. Initialize the Clarinet project:
```bash
clarinet new nft-marketplace-royalty
cd nft-marketplace-royalty
```

3. Deploy the smart contract:
```bash
clarinet contract deploy nft-marketplace-royalty
```

### Quick Start

#### 1. Authorize Curators
```clarity
(contract-call? .nft-marketplace-royalty authorize-curator 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### 2. List Digital Assets
```clarity
(contract-call? .nft-marketplace-royalty list-digital-asset 
  'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE 
  "Cosmic Dreams #001 - Digital Art Collection")
```

#### 3. Execute Asset Sales
```clarity
(contract-call? .nft-marketplace-royalty execute-asset-sale u1 u25000000)
```

## Usage Examples

### Asset Listing
List new digital assets in the marketplace:
```clarity
;; List a new NFT artwork
(contract-call? .nft-marketplace-royalty list-digital-asset 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
  "Abstract Geometry Series - Piece #042")
```

### NFT Trading
Execute sales with automatic market analysis:
```clarity
;; Execute sale at market price (stable market)
(contract-call? .nft-marketplace-royalty execute-asset-sale u1 u15000000)

;; Execute sale at suspicious price (triggers investigation)
(contract-call? .nft-marketplace-royalty execute-asset-sale u1 u500000)
```

### Investigation Management
Monitor and resolve market manipulation cases:
```clarity
;; Close market manipulation investigation
(contract-call? .nft-marketplace-royalty close-market-investigation u1)
```

## Data Queries

### Asset Information
```clarity
;; Get complete asset details
(contract-call? .nft-marketplace-royalty get-asset-details u1)

;; Get transaction history
(contract-call? .nft-marketplace-royalty get-transaction-record u1 u1)

;; Check price variance
(contract-call? .nft-marketplace-royalty get-asset-price-variance u1)
```

### Marketplace Analytics
```clarity
;; Get marketplace metrics
(contract-call? .nft-marketplace-royalty get-marketplace-metrics)

;; Check creator portfolio
(contract-call? .nft-marketplace-royalty get-creator-portfolio-size 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Configuration

### Market Analysis Thresholds
- **Underpriced**: 50% below floor price
- **Fair Price**: Within 50% of floor price
- **Overpriced**: 200% above floor price

### Marketplace Fee Structure
- **Basic Tier** (< 10 STX): 2.5%
- **Premium Tier** (10-100 STX): 5%
- **Luxury Tier** (> 100 STX): 10%

### System Limits
- Maximum assets: 999,999
- Maximum transactions: 999,999
- Asset title limit: 100 characters
- Minimum listing: 1 STXGV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Security Features

### Access Control
- **Marketplace Owner**: Full platform control and treasury management
- **Authorized Curators**: Asset verification and sales execution rights
- **Creators**: Asset ownership and delisting privileges

### Input Validation
- Principal address validation
- Asset ID range checking
- Price validation with minimum thresholds
- Title format verification

### Financial Security
- Protected treasury management
- Secure marketplace fee collection
- Balance verification for withdrawals
- Automated royalty distribution

### Market Integrity
- Real-time price manipulation detection
- Automated investigation system
- Historical transaction analysis
- Market sentiment monitoring

## Testing

Run the test suite:
```bash
clarinet test
```

Test specific marketplace functions:
```bash
clarinet console
# Test asset listing
(contract-call? .nft-marketplace-royalty list-digital-asset tx-sender "Test NFT Collection")
```

## Revenue Model

### Creator Benefits
- **Instant Royalties**: Automated distribution on every sale
- **Portfolio Tracking**: Comprehensive asset management
- **Market Analytics**: Real-time performance insights
- **Creator Protection**: Anti-manipulation safeguards

### Marketplace Economics
- **Tiered Fee Structure**: Fair pricing based on transaction value
- **Volume Incentives**: Reduced fees for high-volume traders
- **Creator Revenue**: Primary and secondary sale earnings
- **Platform Sustainability**: Self-sustaining treasury model

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## Support

For support and questions:
- Create an issue in the GitHub repository
- Join our Discord community
- Check the documentation for detailed guides
- Contact the development team
