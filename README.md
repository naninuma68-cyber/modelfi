
## Overview

ModelFi provides a trustless system that enables AI model creators to register, verify, and license their models while offering users a secure marketplace to discover and access verified AI models. The platform ensures model authenticity through a decentralized verification system and provides transparent licensing mechanisms.

## Features

### 🔐 Model Registration
- Register AI models with comprehensive metadata
- SHA-256 hash verification for model integrity
- Support for multiple license types (Open Source, Commercial, Research-only, Custom)
- Rich metadata including tags, framework, model size, and descriptions

### 🛡️ Decentralized Verification
- Community-driven verification system
- Verifier reputation tracking
- Transparent verification process with audit trails
- Specialization-based verifier matching

### 💰 Licensing & Revenue
- Flexible licensing with customizable pricing
- Automated revenue distribution
- License expiration management
- Revenue tracking for model owners

### ⭐ Rating & Reviews
- Community-driven model ratings (1-5 stars)
- Optional review comments
- Average rating calculations
- Rating history tracking

### 📊 Analytics & Tracking
- Download count monitoring
- Revenue analytics
- Model performance metrics
- Verifier statistics

## Smart Contract Architecture

### Core Data Structures

#### Models Map
Stores comprehensive model information including:
- Owner and metadata
- Verification status
- License terms and pricing
- Usage statistics
- Community ratings

#### Verifiers Map
Manages the verification network:
- Verifier credentials and specialties
- Reputation scores
- Verification history
- Activity status

#### Verification Requests Map
Tracks verification processes:
- Request timestamps
- Verification status
- Results and comments
- Completion tracking

#### Model Licenses Map
Records license purchases:
- License types and terms
- Expiration dates
- Payment amounts
- Purchase history

#### Revenue Tracking Map
Monitors earnings:
- Total revenue earned
- License sales count
- Withdrawal history

## Contract Functions

### Public Functions

#### Model Management
- `register-model`: Register a new AI model
- `purchase-license`: Buy a license for a verified model
- `rate-model`: Rate and review a licensed model

#### Verification System
- `register-verifier`: Join as a model verifier
- `request-verification`: Request model verification
- `complete-verification`: Complete verification process

#### Administration
- `set-platform-fee`: Update platform fees (admin only)
- `set-verification-fee`: Update verification costs (admin only)

### Read-Only Functions

#### Data Retrieval
- `get-model`: Retrieve model information
- `get-owner-models`: Get models owned by a principal
- `get-model-license`: Check license status
- `get-verifier`: Get verifier information
- `get-verification-request`: Check verification status
- `get-model-rating`: Get rating information
- `get-revenue-info`: View revenue statistics

#### Analytics
- `get-model-average-rating`: Calculate average model rating
- `get-platform-fee`: View current platform fee
- `get-verification-fee`: View verification cost

## License Types

1. **Open Source** (`LICENSE_OPEN_SOURCE`): Free access with open-source terms
2. **Commercial** (`LICENSE_COMMERCIAL`): Paid commercial usage rights
3. **Research Only** (`LICENSE_RESEARCH_ONLY`): Academic and research use only
4. **Custom** (`LICENSE_CUSTOM`): Bespoke licensing terms

## Verification Statuses

- **Pending** (`STATUS_PENDING`): Awaiting verification
- **Verified** (`STATUS_VERIFIED`): Successfully verified
- **Rejected** (`STATUS_REJECTED`): Failed verification

## Getting Started

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet) installed
- [Node.js](https://nodejs.org/) for testing
- Stacks wallet for interaction

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd modelfi
```

2. Install dependencies:
```bash
npm install
```

3. Run contract checks:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

### Local Development

Start a local Stacks blockchain:
```bash
clarinet integrate
```

Deploy contracts:
```bash
clarinet deploy --testnet
```

## Usage Examples

### Registering a Model
```clarity
(register-model 
    "GPT-Style Language Model" 
    "A transformer-based language model for text generation" 
    "a1b2c3d4e5f6789012345678901234567890123456789012345678901234567890"
    u2  ;; Commercial license
    u5000000  ;; 5 STX price
    (list "NLP" "transformer" "text-gen")
    u1000000000  ;; 1GB model size
    "PyTorch"
)
```

### Purchasing a License
```clarity
(purchase-license u1 u8640)  ;; Model ID 1, 1 month duration
```

### Rating a Model
```clarity
(rate-model u1 u5 (some "Excellent performance and well-documented"))
```

## Security Features

- Contract owner authorization for administrative functions
- Input validation for all parameters
- License expiration enforcement
- Revenue tracking integrity
- Verifier reputation system

## Fee Structure

- **Platform Fee**: 1 STX (adjustable by admin)
- **Verification Fee**: 0.5 STX (adjustable by admin)
- **License Fees**: Set by model owners

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Size**: 464+ lines
- **Gas Optimization**: Efficient data structures and minimal external calls
- **Security**: No cross-contract calls, comprehensive input validation

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add tests for new functionality
5. Ensure `clarinet check` passes
6. Submit a pull request

## Testing

Run the test suite:
```bash
npm test
```

Individual test files are located in the `tests/` directory.

## Roadmap

- [ ] Advanced search and filtering
- [ ] Model versioning support
- [ ] Integration with IPFS for model storage
- [ ] Cross-chain compatibility
- [ ] Advanced analytics dashboard
- [ ] Batch operations support

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support, please:
1. Check the documentation
2. Search existing issues
3. Create a new issue with detailed information
4. Join our community discussions

---

**ModelFi** - Democratizing AI model verification and licensing through blockchain technology.