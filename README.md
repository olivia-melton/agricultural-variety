# Agricultural Variety IP Registry

An intellectual property registry smart contract for managing plant breeding and agricultural variety development rights on the Stacks blockchain. This contract enables breeders to register new varieties, transfer ownership, and issue licenses while maintaining comprehensive records of genetic traits and cultivation requirements.

## Overview

The Agricultural Variety smart contract provides a decentralized system for registering and managing intellectual property rights for agricultural plant varieties. It serves as an immutable registry that tracks variety ownership, licensing agreements, and detailed metadata about each registered variety including genetic traits, cultivation requirements, and disease resistance characteristics.

## Features

- **Variety Registration**: Register new agricultural varieties with comprehensive metadata including genetic traits, cultivation requirements, yield characteristics, and disease resistance information
- **Ownership Management**: Transfer ownership of registered varieties to other principals with full audit trail
- **License Issuance**: Issue time-bound licenses for varieties with customizable license types
- **License Management**: Revoke licenses and validate license status with expiration tracking
- **Metadata Updates**: Update variety metadata while maintaining ownership controls
- **Variety Lifecycle**: Deactivate varieties (soft delete) while preserving historical records
- **Ownership Verification**: Query tools to verify variety ownership and license validity
- **Immutable Registry**: All registrations and transfers are permanently recorded on the blockchain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: agricultural-variety

### Data Structures

**Varieties Map**
- Stores core variety information including owner, name, species, description, registration date, and breeder
- Tracks active/inactive status for lifecycle management

**Variety Metadata Map**
- Stores technical information: genetic traits, cultivation requirements, yield characteristics, disease resistance
- Separate from main variety data for optimized storage and retrieval

**Licenses Map**
- Tracks license agreements with variety ID, licensee, licensor, dates, and license type
- Includes expiration and active status for validation

**Owner Varieties Map**
- Maintains relationship between principals and their owned varieties

**Licensee Licenses Map**
- Tracks licenses held by each principal

### Error Codes

- `u100` - ERR-NOT-AUTHORIZED: Caller is not authorized to perform this action
- `u101` - ERR-VARIETY-NOT-FOUND: Variety does not exist or is inactive
- `u102` - ERR-VARIETY-ALREADY-EXISTS: Variety already registered
- `u103` - ERR-INVALID-VARIETY-ID: Invalid variety identifier
- `u104` - ERR-TRANSFER-FAILED: Ownership transfer failed
- `u105` - ERR-LICENSE-NOT-FOUND: License does not exist
- `u106` - ERR-LICENSE-EXPIRED: License has expired
- `u107` - ERR-INVALID-PARAMETERS: Invalid input parameters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) v14 or higher (for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd agricultural-variety
```

2. Install Clarinet (if not already installed):
```bash
# macOS
brew install clarinet

# Linux/WSL
wget -nv https://github.com/hirosystems/clarinet/releases/download/v1.7.0/clarinet-linux-x64.tar.gz -O clarinet-linux-x64.tar.gz
tar -xf clarinet-linux-x64.tar.gz
chmod +x ./clarinet
sudo mv ./clarinet /usr/local/bin
```

3. Navigate to the contract directory:
```bash
cd agricultural-variety_contract
```

4. Check the contract:
```bash
clarinet check
```

## Usage Examples

### Register a New Variety

```clarity
(contract-call? .agricultural-variety register-variety
    "Golden Harvest Wheat"
    "Triticum aestivum"
    u"High-yield winter wheat variety developed for temperate climates"
    u"Early maturity gene, drought tolerance markers, enhanced protein content"
    u"Requires well-drained soil, optimal pH 6.0-7.0, full sun exposure"
    u"Average yield 4.5 tons/hectare, consistent performance across growing seasons"
    u"Resistant to stem rust, moderate resistance to powdery mildew"
)
```

### Transfer Variety Ownership

```clarity
(contract-call? .agricultural-variety transfer-variety
    u1  ;; variety-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; new owner principal
)
```

### Issue a License

```clarity
(contract-call? .agricultural-variety issue-license
    u1  ;; variety-id
    'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5  ;; licensee principal
    u52560  ;; expiry-date (block height, approximately 1 year)
    "Commercial Production"  ;; license-type
)
```

### Revoke a License

```clarity
(contract-call? .agricultural-variety revoke-license
    u1  ;; license-id
)
```

### Update Variety Metadata

```clarity
(contract-call? .agricultural-variety update-variety-metadata
    u1  ;; variety-id
    u"Updated genetic traits information"
    u"Updated cultivation requirements"
    u"Updated yield characteristics"
    u"Updated disease resistance profile"
)
```

### Query Variety Information

```clarity
;; Get variety details
(contract-call? .agricultural-variety get-variety u1)

;; Get variety metadata
(contract-call? .agricultural-variety get-variety-metadata u1)

;; Check if principal owns variety
(contract-call? .agricultural-variety is-variety-owner
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u1
)

;; Validate license
(contract-call? .agricultural-variety is-license-valid u1)

;; Check if principal has valid license for variety
(contract-call? .agricultural-variety has-valid-license
    'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5
    u1  ;; variety-id
    u1  ;; license-id
)
```

## Contract Functions Documentation

### Public Functions

#### register-variety

Registers a new agricultural variety with full metadata.

**Parameters:**
- `variety-name` (string-ascii 100): Name of the variety
- `species` (string-ascii 50): Scientific species name
- `description` (string-utf8 500): Detailed description
- `genetic-traits` (string-utf8 300): Genetic characteristics
- `cultivation-requirements` (string-utf8 300): Growing requirements
- `yield-characteristics` (string-utf8 200): Expected yield information
- `disease-resistance` (string-utf8 200): Disease resistance profile

**Returns:** `(response uint uint)` - New variety ID on success

**Authorization:** Any principal can register varieties

#### transfer-variety

Transfers ownership of a variety to another principal.

**Parameters:**
- `variety-id` (uint): ID of the variety to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(response bool uint)` - true on success

**Authorization:** Must be current owner of the variety

#### issue-license

Issues a license for a registered variety.

**Parameters:**
- `variety-id` (uint): ID of the variety to license
- `licensee` (principal): Address of the licensee
- `expiry-date` (uint): Block height when license expires
- `license-type` (string-ascii 50): Type of license

**Returns:** `(response uint uint)` - New license ID on success

**Authorization:** Must be current owner of the variety

#### revoke-license

Revokes an active license.

**Parameters:**
- `license-id` (uint): ID of the license to revoke

**Returns:** `(response bool uint)` - true on success

**Authorization:** Must be the licensor who issued the license

#### update-variety-metadata

Updates technical metadata for a variety.

**Parameters:**
- `variety-id` (uint): ID of the variety
- `genetic-traits` (string-utf8 300): Updated genetic information
- `cultivation-requirements` (string-utf8 300): Updated cultivation info
- `yield-characteristics` (string-utf8 200): Updated yield info
- `disease-resistance` (string-utf8 200): Updated disease resistance info

**Returns:** `(response bool uint)` - true on success

**Authorization:** Must be current owner of the variety

#### deactivate-variety

Deactivates a variety (soft delete).

**Parameters:**
- `variety-id` (uint): ID of the variety to deactivate

**Returns:** `(response bool uint)` - true on success

**Authorization:** Must be current owner of the variety

### Read-Only Functions

#### get-variety

Retrieves complete variety information.

**Parameters:**
- `variety-id` (uint): ID of the variety

**Returns:** `(response {...} uint)` - Variety data structure

#### get-variety-metadata

Retrieves variety metadata.

**Parameters:**
- `variety-id` (uint): ID of the variety

**Returns:** `(response {...} uint)` - Metadata structure

#### get-license

Retrieves license information.

**Parameters:**
- `license-id` (uint): ID of the license

**Returns:** `(response {...} uint)` - License data structure

#### is-variety-owner

Checks if a principal owns a specific variety.

**Parameters:**
- `owner` (principal): Address to check
- `variety-id` (uint): ID of the variety

**Returns:** `(response bool uint)` - true if owner, false otherwise

#### is-license-valid

Validates if a license is active and not expired.

**Parameters:**
- `license-id` (uint): ID of the license

**Returns:** `(response bool uint)` - true if valid, false otherwise

#### has-valid-license

Checks if a principal has a valid license for a specific variety.

**Parameters:**
- `licensee` (principal): Address to check
- `variety-id` (uint): ID of the variety
- `license-id` (uint): ID of the license

**Returns:** `(response bool uint)` - true if license is valid for this variety and licensee

#### get-variety-nonce

Returns the current variety ID counter.

**Returns:** `(response uint uint)` - Current nonce value

#### get-license-nonce

Returns the current license ID counter.

**Returns:** `(response uint uint)` - Current nonce value

#### get-variety-owner

Returns the owner of a variety.

**Parameters:**
- `variety-id` (uint): ID of the variety

**Returns:** `(response principal uint)` - Owner's principal

#### is-variety-active

Checks if a variety is active.

**Parameters:**
- `variety-id` (uint): ID of the variety

**Returns:** `(response bool uint)` - true if active, false otherwise

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Test contract functions in the REPL:
```clarity
(contract-call? .agricultural-variety register-variety
    "Test Variety"
    "Test Species"
    u"Description"
    u"Traits"
    u"Requirements"
    u"Yield"
    u"Resistance"
)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

5. Verify contract deployment on Stacks Explorer

## Testing

Run contract tests using Clarinet:

```bash
# Check contract syntax
clarinet check

# Run all tests
clarinet test

# Run specific test file
clarinet test tests/agricultural-variety_test.ts
```

## Security Notes

### Access Control

- **Registration**: Open to all principals - any user can register new varieties
- **Ownership Operations**: Restricted to current variety owner (transfer, update metadata, deactivate)
- **License Issuance**: Only variety owners can issue licenses for their varieties
- **License Revocation**: Only the original licensor can revoke licenses

### Important Considerations

1. **Immutability**: All variety registrations and ownership transfers are permanently recorded on-chain and cannot be reversed
2. **Soft Deletion**: Deactivated varieties remain in the registry but are marked inactive - they cannot be reactivated
3. **License Expiration**: Licenses are validated based on block height - ensure expiry dates account for network conditions
4. **Input Validation**: The contract validates that variety names and species are non-empty, but does not enforce uniqueness
5. **No Central Authority**: After deployment, there is no contract owner with special privileges - all operations follow the defined authorization rules
6. **Data Permanence**: All data stored on-chain is publicly visible and permanent

### Best Practices

- Verify variety information carefully before registration as it becomes part of the permanent blockchain record
- Use meaningful variety names and detailed descriptions for clarity
- Set appropriate license expiration dates considering block production rates
- Maintain off-chain records of variety IDs and license IDs for reference
- Monitor license expiration and renew before expiry if needed
- Consider implementing additional verification layers for high-value varieties in your application logic

### Audit Status

This contract has not undergone a formal security audit. Users should review the code and test thoroughly before production use.

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is available for use under standard open-source licensing terms. Please review the license file for specific terms and conditions.

## Support

For questions, issues, or suggestions:
- Open an issue on the project repository
- Review existing documentation and code comments
- Consult the Clarity language documentation at https://docs.stacks.co/clarity

## References

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Stacks Blockchain](https://www.stacks.co/)
