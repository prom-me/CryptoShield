# CryptoShield

A post-quantum cryptography protocol for tracking quantum-resistant encryption adoption, security tech migration progress, and crypto infrastructure evolution across organizations and systems.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Data Structures](#data-structures)
- [Error Codes](#error-codes)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

CryptoShield is a Clarity smart contract built on the Stacks blockchain that enables organizations to track and manage their transition to post-quantum cryptography (PQC). As quantum computing advances threaten traditional cryptographic methods, CryptoShield provides a transparent, immutable registry for monitoring quantum-resistant encryption adoption across enterprise infrastructure.

The protocol supports NIST Post-Quantum Cryptography (PQC) standardized algorithms and provides comprehensive tracking of migration status, security levels, and organizational readiness.

## Features

- **Organization Registry**: Register and manage organizations adopting post-quantum cryptography
- **System Tracking**: Track individual systems and infrastructure components within organizations
- **Migration Status Management**: Monitor migration progress through defined stages (Not Started, Planning, In Progress, Testing, Completed)
- **NIST PQC Algorithm Support**: Track adoption of standardized quantum-resistant algorithms:
  - CRYSTALS-Kyber (Key encapsulation)
  - CRYSTALS-Dilithium (Digital signatures)
  - FALCON (Digital signatures)
  - SPHINCS+ (Hash-based signatures)
- **Security Level Classification**: Rate systems on a 1-5 security scale
- **Migration Scoring**: Track organization-wide migration progress as a percentage (0-100)
- **Admin Delegation**: Assign multiple administrators per organization
- **Global Statistics**: View protocol-wide adoption metrics
- **Migration History**: Maintain complete audit trail of migration records
- **Readiness Assessment**: Evaluate organizational migration readiness levels

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Blockchain | Stacks |
| Smart Contract Language | Clarity 3 |
| Protocol Version | 1.0.0 |
| Epoch | Latest |
| NIST PQC Standards | Supported |

### Supported Algorithms

| Algorithm | Type | Constant Value |
|-----------|------|----------------|
| CRYSTALS-Kyber | Key Encapsulation | u1 |
| CRYSTALS-Dilithium | Digital Signatures | u2 |
| FALCON | Digital Signatures | u3 |
| SPHINCS+ | Hash-based Signatures | u4 |

### Migration Status Codes

| Status | Value | Description |
|--------|-------|-------------|
| Not Started | u0 | Migration not initiated |
| Planning | u1 | Migration in planning phase |
| In Progress | u2 | Active migration underway |
| Testing | u3 | Migration under testing |
| Completed | u4 | Migration successfully completed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Stacks Wallet](https://www.hiro.so/wallet) - For deployment and interaction
- Node.js 16+ (optional, for testing frameworks)

### Setup

1. Clone the repository:

```bash
git clone https://github.com/your-org/CryptoShield.git
cd CryptoShield
```

2. Navigate to the contract directory:

```bash
cd CryptoShield_contract
```

3. Install dependencies and check the contract:

```bash
clarinet check
```

4. Run the console for interactive testing:

```bash
clarinet console
```

## Usage Examples

### Register an Organization

```clarity
(contract-call? .CryptoShield register-organization "Acme Corporation")
```

### Add an Organization Administrator

```clarity
(contract-call? .CryptoShield add-org-admin 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Register a System

```clarity
(contract-call? .CryptoShield register-system
    tx-sender                           ;; organization principal
    "Authentication Service"            ;; system name
    "Main user authentication system"   ;; description
    u0                                  ;; current algorithm (legacy)
    u2                                  ;; target algorithm (CRYSTALS-Dilithium)
    u4                                  ;; security level (1-5)
)
```

### Update Migration Status

```clarity
(contract-call? .CryptoShield update-migration-status
    tx-sender      ;; organization principal
    u1             ;; system ID
    u2             ;; new status (In Progress)
    "Started key rotation to Dilithium signatures"  ;; notes
)
```

### Update Migration Score

```clarity
(contract-call? .CryptoShield update-migration-score tx-sender u75)
```

### Query Organization Details

```clarity
(contract-call? .CryptoShield get-organization 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Get Global Statistics

```clarity
(contract-call? .CryptoShield get-global-stats)
```

### Check Migration Readiness

```clarity
(contract-call? .CryptoShield get-migration-readiness 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions

### Public Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `register-organization` | `name: string-ascii(64)` | Register a new organization in the protocol |
| `add-org-admin` | `admin: principal` | Add an administrator to your organization |
| `remove-org-admin` | `admin: principal` | Remove an administrator from your organization |
| `register-system` | `org, name, description, current-algorithm, target-algorithm, security-level` | Register a new system for tracking |
| `update-migration-status` | `org, system-id, new-status, notes` | Update the migration status of a system |
| `update-migration-score` | `org, new-score` | Update the organization's overall migration score (0-100) |
| `deactivate-organization` | None | Deactivate your organization |
| `reactivate-organization` | None | Reactivate your organization |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-organization` | `org: principal` | Organization details or none |
| `get-system` | `org: principal, system-id: uint` | System details or none |
| `get-migration-record` | `org, system-id, record-id` | Migration record or none |
| `get-algorithm-stats` | `algo: uint` | Algorithm adoption statistics |
| `get-global-stats` | None | Protocol-wide statistics |
| `is-admin` | `org: principal, admin: principal` | Boolean admin status |
| `get-org-system-count` | `org: principal` | Number of registered systems |
| `get-status-name` | `status: uint` | Human-readable status name |
| `get-pqc-algorithms` | None | Map of supported PQC algorithms |
| `get-migration-readiness` | `org: principal` | Organization readiness assessment |

## Data Structures

### Organization

```clarity
{
    name: (string-ascii 64),
    registered-at: uint,
    total-systems: uint,
    migration-score: uint,    ;; 0-100 percentage
    is-active: bool
}
```

### System

```clarity
{
    name: (string-ascii 64),
    description: (string-ascii 256),
    current-algorithm: uint,
    target-algorithm: uint,
    migration-status: uint,
    security-level: uint,     ;; 1-5 scale
    registered-at: uint,
    last-updated: uint
}
```

### Migration Record

```clarity
{
    from-algorithm: uint,
    to-algorithm: uint,
    started-at: uint,
    completed-at: uint,
    notes: (string-ascii 256)
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller is not authorized for this operation |
| u101 | ERR-ALREADY-REGISTERED | Organization is already registered |
| u102 | ERR-NOT-FOUND | Requested resource not found |
| u103 | ERR-INVALID-STATUS | Invalid migration status value |
| u104 | ERR-INVALID-ALGORITHM | Invalid algorithm type |
| u105 | ERR-MIGRATION-IN-PROGRESS | Migration already in progress |
| u106 | ERR-INVALID-SCORE | Invalid score value (must be 0-100 for migration score, 1-5 for security level) |

## Deployment Guide

### Local Development (Devnet)

1. Start the Devnet environment:

```bash
cd CryptoShield_contract
clarinet integrate
```

2. Deploy contracts using the Clarinet console.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Ensure you have testnet STX for deployment fees

3. Deploy using Clarinet:

```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure sufficient STX balance for deployment

3. Deploy to mainnet:

```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Verification

After deployment, verify the contract by:

1. Checking global stats initialization:

```clarity
(contract-call? .CryptoShield get-global-stats)
```

2. Verifying algorithm constants:

```clarity
(contract-call? .CryptoShield get-pqc-algorithms)
```

## Security Notes

### Access Control

- Only the organization principal or designated admins can modify organization data
- Admin delegation is controlled exclusively by the organization owner
- System registration and updates require organization authorization

### Data Integrity

- All timestamps use `stacks-block-height` for immutable time tracking
- Migration records create an audit trail that cannot be modified after creation
- Algorithm and status validation prevents invalid data entry

### Best Practices

1. **Key Management**: Secure the principal keys used for organization registration
2. **Admin Delegation**: Limit admin access to trusted parties only
3. **Migration Verification**: Thoroughly test systems at each migration stage before advancing status
4. **Score Accuracy**: Maintain accurate migration scores to reflect true organizational readiness

### Audit Considerations

- The contract maintains comprehensive logging through migration records
- All state changes are recorded on-chain with block height timestamps
- Organization deactivation preserves historical data for audit purposes

### Known Limitations

- String fields are limited to ASCII characters (64 chars for names, 256 for descriptions)
- Security levels use a simplified 1-5 scale
- Algorithm types are limited to current NIST PQC standards

## License

This project is open source. See the LICENSE file for details.

---

For more information about post-quantum cryptography standards, visit the [NIST Post-Quantum Cryptography Project](https://csrc.nist.gov/projects/post-quantum-cryptography).
