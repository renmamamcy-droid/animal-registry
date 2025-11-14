
A decentralized blockchain-based registry system for tracking pets and livestock ownership, medical records, breeding history, and transfer of ownership. This smart contract provides a permanent, tamper-proof record of animal identification and ownership data on the Stacks blockchain.

## Overview

The Animal Registry contract allows owners to register their animals with unique identifiers, maintain comprehensive records including medical history and breeding lineage, and securely transfer ownership. The system supports both pets and livestock, providing a universal solution for animal identification and tracking.

## Core Features

### Animal Registration
- Register animals with unique blockchain-based IDs
- Record species, breed, age, gender, and physical characteristics
- Store microchip/tag numbers for cross-referencing
- Immutable creation timestamps

### Ownership Management
- Clear ownership records linked to Stacks addresses
- Secure ownership transfers with verification
- Complete ownership history tracking
- Multi-animal support per owner

### Medical Records
- Log vaccinations, treatments, and health checkups
- Veterinarian verification system
- Timestamped medical event tracking
- Accessible health history for new owners

### Breeding Records
- Track breeding events and lineage
- Record parent-offspring relationships
- Maintain genetic history
- Support pedigree verification

### Verification System
- Authorized veterinarian registry
- Medical record authentication
- Transfer validation
- Status tracking (active, deceased, lost)

## Contract Functions

### Public Functions

**register-animal** - Register a new animal with owner details and physical characteristics

**transfer-ownership** - Transfer animal ownership to another address with validation

**add-medical-record** - Record medical events (requires veterinarian authorization)

**add-breeding-record** - Log breeding events and offspring information

**register-veterinarian** - Add authorized veterinarians to the verification system

**update-animal-status** - Update animal status (active, deceased, lost, stolen)

**update-physical-attributes** - Modify physical characteristics as animal grows

### Read-Only Functions

**get-animal-info** - Retrieve complete animal information

**get-owner-animals** - List all animals owned by a specific address

**get-medical-history** - Access complete medical record history

**get-breeding-history** - View breeding events and lineage

**is-veterinarian** - Check if an address is an authorized veterinarian

**get-animal-status** - Check current status of an animal

**verify-ownership** - Confirm ownership of a specific animal

## Data Structures

- **animals**: Primary registry mapping animal IDs to complete records
- **owner-animals**: Index of animals by owner address
- **medical-records**: Chronological medical event history
- **breeding-records**: Parent-offspring relationship tracking
- **veterinarians**: Authorized veterinarian registry
- **ownership-history**: Complete transfer audit trail

## Use Cases

- Pet ownership verification for travel and veterinary care
- Livestock tracking for farms and agricultural operations
- Breeding program management and pedigree documentation
- Lost pet recovery through immutable identification
- Ownership dispute resolution
- Insurance claim verification
- Import/export documentation for animals

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for transactions

### Testing

```bash
clarinet check
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## Security Considerations

- Only registered veterinarians can add medical records
- Ownership transfers require current owner authorization
- Animal IDs are sequential and cannot be reused
- All records are immutable once created
- Status updates restricted to current owner

## Technical Details

- Language: Clarity
- Blockchain: Stacks
- Contract Standard: SIP-009 compatible structure
- Storage: On-chain data maps and lists

## License

MIT License
