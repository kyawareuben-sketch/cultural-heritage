
## 🎯 Project Overview

The Cultural Heritage Blockchain system provides a trustless, decentralized platform for:
- **Digital Artifact Registration**: Register cultural artifacts with comprehensive metadata
- **Provenance Tracking**: Immutable ownership and custody history
- **Heritage Authentication**: Community-driven verification system
- **Access Control**: Curator-managed permissions for sensitive artifacts
- **Preservation Records**: Maintain detailed conservation and restoration history

## 🏛️ Core Features

### Artifact Management
- Register new cultural artifacts with detailed metadata
- Update artifact information (preservation status, condition, location)
- Transfer custody between institutions or curators
- Manage public/private access permissions

### Verification System
- Community-driven verification process
- Curator approval system for sensitive heritage items
- Immutable audit trail for all artifact interactions
- Authentication through multiple stakeholder consensus

### Heritage Categories
- **Archaeological**: Ancient artifacts, archaeological findings
- **Artistic**: Paintings, sculptures, cultural artworks
- **Documentary**: Historical documents, manuscripts, letters
- **Architectural**: Building designs, structural heritage
- **Digital**: Born-digital heritage content, digitized materials

## 🔧 Technical Architecture

### Smart Contract: `cultural-heritage.clar`

**Core Data Structures:**
- Artifact registry with comprehensive metadata
- Ownership and custody tracking
- Verification status and authentication records
- Curator permissions and access controls

**Key Functions:**
- `register-artifact`: Register new heritage items
- `update-artifact`: Modify artifact information
- `transfer-custody`: Change artifact custody
- `verify-artifact`: Community verification process
- `set-curator-permissions`: Manage access controls

## 🚀 Getting Started

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet)
- Node.js and npm
- Stacks Wallet for testing

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd cultural-heritage
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

### Deployment

1. Configure network settings in `settings/` directory
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

## 📋 Usage Examples

### Register a New Artifact

```clarity
(contract-call? .cultural-heritage register-artifact 
    u1 
    "Ancient Mesopotamian Tablet"
    "Clay tablet with cuneiform script from 3000 BCE"
    "archaeological"
    "public"
    "British Museum"
    "London, UK"
    "excellent")
```

### Verify an Artifact

```clarity
(contract-call? .cultural-heritage verify-artifact u1)
```

### Transfer Custody

```clarity
(contract-call? .cultural-heritage transfer-custody u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## 🗂️ Project Structure

```
cultural-heritage/
├── contracts/
│   └── cultural-heritage.clar     # Main heritage preservation contract
├── tests/
│   └── cultural-heritage_test.ts  # Test files
├── settings/
│   ├── Devnet.toml               # Development configuration
│   ├── Testnet.toml              # Testnet configuration
│   └── Mainnet.toml              # Mainnet configuration
├── docs/                         # Documentation
├── Clarinet.toml                 # Project configuration
├── package.json                  # Node.js dependencies
└── README.md                     # This file
```

## 🧪 Testing

The project includes comprehensive tests covering:
- Artifact registration and management
- Ownership and custody transfers
- Verification processes
- Access control and permissions
- Edge cases and error handling

Run tests with:
```bash
clarinet test
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🏛️ Use Cases

### Museums & Galleries
- Digital catalog management
- Provenance verification
- Loan tracking between institutions
- Public access management

### Archaeological Projects
- Site documentation
- Artifact discovery logging
- Chain of custody maintenance
- Research collaboration

### Cultural Institutions
- Heritage preservation planning
- Community engagement
- Educational resource management
- Cultural impact assessment

## 🔮 Future Enhancements

- NFT integration for digital ownership
- IPFS integration for metadata storage
- Multi-language support
- Mobile application interface
- Institutional partnerships API
- Advanced search and filtering
- 3D model integration
- VR/AR visualization support

---

Built with ❤️ for cultural preservation and blockchain technology.