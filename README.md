# BioAuth

A decentralized biometric security index tracking system built on the Stacks blockchain using Clarity smart contracts. BioAuth enables organizations to register, manage, and monitor biometric authentication systems with comprehensive security scoring across facial recognition, fingerprint technology, and behavioral authentication.

## Overview

BioAuth provides a transparent and immutable framework for tracking biometric authentication system performance. The contract maintains security indices for multiple authentication methods and provides detailed logging capabilities for audit trails and compliance requirements.

## Features

- **Multi-Modal Biometric Tracking**: Monitor facial recognition, fingerprint, and behavioral authentication scores
- **Security Index Calculation**: Automatic calculation of overall security indices based on individual biometric scores
- **System Registration**: Register and manage multiple biometric authentication systems
- **Authorization Management**: Grant and revoke access permissions to authorized users
- **Authentication Logging**: Comprehensive logging system for tracking authentication attempts
- **Status Management**: Enable or disable systems with active status tracking
- **Security Level Classification**: Automatic classification into critical, high, medium, or low security levels
- **Ownership Control**: Owner-based access control for system modifications

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity 3.0
- **Contract Version**: 1.0.0

### Data Structures

#### Biometric Systems Map
Stores comprehensive information about each registered biometric system:
- System ID (unique identifier)
- Owner principal
- System name (up to 50 ASCII characters)
- Facial recognition score (0-100)
- Fingerprint technology score (0-100)
- Behavioral authentication score (0-100)
- Overall security index (calculated average)
- Active status flag
- Last updated block height

#### User Systems Map
Tracks authorization relationships between users and systems:
- User principal and system ID composite key
- Authorization status

#### Authentication Logs Map
Records authentication attempts for audit purposes:
- System ID and log index composite key
- Authentication type (up to 20 ASCII characters)
- Timestamp (block height)
- Success/failure status

### Score Validation
All biometric scores must be within the range of 0-100. The overall security index is calculated as the arithmetic mean of the three individual scores.

### Security Levels
Systems are automatically classified based on their overall security index:
- **Critical**: Index >= 90
- **High**: Index >= 70 and < 90
- **Medium**: Index >= 50 and < 70
- **Low**: Index < 50

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for testing)
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd BioAuth
```

2. Navigate to the contract directory:
```bash
cd BioAuth_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering a New Biometric System

Register a new biometric authentication system with initial scores:

```clarity
(contract-call? .BioAuth register-system
    "Corporate HQ Security System"
    u85  ;; facial-score
    u90  ;; fingerprint-score
    u75  ;; behavioral-score
)
;; Returns: (ok u1) - System ID 1
```

### Updating System Scores

Update the biometric scores for an existing system (owner only):

```clarity
(contract-call? .BioAuth update-system-scores
    u1   ;; system-id
    u88  ;; new facial-score
    u92  ;; new fingerprint-score
    u80  ;; new behavioral-score
)
;; Returns: (ok true)
```

### Logging Authentication Attempts

Record an authentication attempt:

```clarity
(contract-call? .BioAuth log-authentication
    u1                 ;; system-id
    "facial"          ;; auth-type
    true              ;; success
)
;; Returns: (ok u1) - Log index
```

### Granting Authorization

Allow another user to access system data and log authentication attempts:

```clarity
(contract-call? .BioAuth grant-authorization
    u1                                    ;; system-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; user principal
)
;; Returns: (ok true)
```

### Toggling System Status

Deactivate or reactivate a biometric system:

```clarity
(contract-call? .BioAuth toggle-system-status u1)
;; Returns: (ok false) - New status
```

### Querying System Information

Retrieve detailed information about a system:

```clarity
(contract-call? .BioAuth get-system u1)
;; Returns: System details including all scores and metadata
```

### Checking Security Level

Determine the security classification of a system:

```clarity
(contract-call? .BioAuth get-security-level u1)
;; Returns: (ok "high")
```

### Retrieving Authentication Logs

Access historical authentication records:

```clarity
(contract-call? .BioAuth get-auth-log u1 u1)
;; Returns: Log entry details
```

## Contract Functions Documentation

### Public Functions

#### register-system
```clarity
(register-system (system-name (string-ascii 50))
                 (facial-score uint)
                 (fingerprint-score uint)
                 (behavioral-score uint))
```
Registers a new biometric authentication system with initial scores.

**Parameters:**
- `system-name`: Name of the system (max 50 characters)
- `facial-score`: Facial recognition score (0-100)
- `fingerprint-score`: Fingerprint technology score (0-100)
- `behavioral-score`: Behavioral authentication score (0-100)

**Returns:** `(ok uint)` - The new system ID

**Errors:**
- `err-invalid-score (u103)`: Score exceeds maximum value of 100

#### update-system-scores
```clarity
(update-system-scores (system-id uint)
                      (facial-score uint)
                      (fingerprint-score uint)
                      (behavioral-score uint))
```
Updates the biometric scores for an existing system. Only the system owner can perform this action.

**Parameters:**
- `system-id`: ID of the system to update
- `facial-score`: New facial recognition score (0-100)
- `fingerprint-score`: New fingerprint technology score (0-100)
- `behavioral-score`: New behavioral authentication score (0-100)

**Returns:** `(ok bool)`

**Errors:**
- `err-not-found (u101)`: System does not exist
- `err-unauthorized (u104)`: Caller is not the system owner
- `err-invalid-score (u103)`: Score exceeds maximum value

#### log-authentication
```clarity
(log-authentication (system-id uint)
                    (auth-type (string-ascii 20))
                    (success bool))
```
Records an authentication attempt for auditing purposes. Only authorized users can log authentication events.

**Parameters:**
- `system-id`: ID of the system
- `auth-type`: Type of authentication (e.g., "facial", "fingerprint", "behavioral")
- `success`: Whether the authentication was successful

**Returns:** `(ok uint)` - The log index

**Errors:**
- `err-not-found (u101)`: System does not exist
- `err-unauthorized (u104)`: Caller is not authorized

#### toggle-system-status
```clarity
(toggle-system-status (system-id uint))
```
Activates or deactivates a biometric system. Only the system owner can toggle status.

**Parameters:**
- `system-id`: ID of the system

**Returns:** `(ok bool)` - The new active status

**Errors:**
- `err-not-found (u101)`: System does not exist
- `err-unauthorized (u104)`: Caller is not the system owner

#### grant-authorization
```clarity
(grant-authorization (system-id uint) (user principal))
```
Grants another user authorization to access system data and log authentication attempts.

**Parameters:**
- `system-id`: ID of the system
- `user`: Principal address of the user to authorize

**Returns:** `(ok bool)`

**Errors:**
- `err-not-found (u101)`: System does not exist
- `err-unauthorized (u104)`: Caller is not the system owner

#### revoke-authorization
```clarity
(revoke-authorization (system-id uint) (user principal))
```
Revokes a user's authorization to access system data. The owner cannot revoke their own authorization.

**Parameters:**
- `system-id`: ID of the system
- `user`: Principal address of the user to revoke

**Returns:** `(ok bool)`

**Errors:**
- `err-not-found (u101)`: System does not exist
- `err-unauthorized (u104)`: Caller is not the system owner or attempting to revoke own access

### Read-Only Functions

#### get-system
```clarity
(get-system (system-id uint))
```
Retrieves complete information about a biometric system.

**Returns:** Optional system details or none

#### get-auth-log
```clarity
(get-auth-log (system-id uint) (log-index uint))
```
Retrieves a specific authentication log entry.

**Returns:** Optional log entry or none

#### get-log-count
```clarity
(get-log-count (system-id uint))
```
Returns the total number of authentication logs for a system.

**Returns:** Map containing log count

#### is-authorized
```clarity
(is-authorized (user principal) (system-id uint))
```
Checks if a user is authorized to access a system.

**Returns:** Boolean indicating authorization status

#### get-total-systems
```clarity
(get-total-systems)
```
Returns the total number of registered systems.

**Returns:** `(ok uint)`

#### get-active-systems
```clarity
(get-active-systems)
```
Returns the number of currently active systems.

**Returns:** `(ok uint)`

#### get-security-index
```clarity
(get-security-index (system-id uint))
```
Returns the calculated overall security index for a system.

**Returns:** `(ok uint)` or error

**Errors:**
- `err-not-found (u101)`: System does not exist

#### get-security-level
```clarity
(get-security-level (system-id uint))
```
Returns the security classification level based on the overall index.

**Returns:** `(ok string-ascii)` - "critical", "high", "medium", or "low"

**Errors:**
- `err-not-found (u101)`: System does not exist

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `BioAuth_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `BioAuth_contract/settings/Mainnet.toml`

2. Ensure you have sufficient STX tokens for deployment fees

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the generated deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

6. Verify contract on Stacks Explorer

### Post-Deployment Steps

1. Note the deployed contract address
2. Test basic functions using the Stacks CLI or web interface
3. Update frontend configurations with the contract address
4. Monitor initial transactions for any issues

## Security Notes

### Access Control
- **Owner Privileges**: System owners have exclusive rights to update scores, toggle status, and manage authorizations
- **Authorization System**: Granular permission system allows controlled access to system data and logging functions
- **Self-Revocation Protection**: Owners cannot accidentally revoke their own system access

### Data Validation
- **Score Boundaries**: All biometric scores are validated to ensure they fall within 0-100 range
- **Existence Checks**: All operations verify system existence before proceeding
- **Authorization Verification**: Authentication logging requires explicit authorization

### Audit Trail
- **Immutable Logs**: All authentication attempts are permanently recorded on-chain
- **Timestamp Tracking**: Block height tracking provides verifiable timestamps
- **Complete History**: Full audit trail available for compliance and security analysis

### Best Practices

1. **Score Management**: Regularly update biometric scores to reflect current system performance
2. **Authorization Review**: Periodically review and revoke unnecessary authorizations
3. **Log Monitoring**: Monitor authentication logs for suspicious patterns
4. **Status Management**: Disable inactive systems to maintain accurate metrics
5. **Secure Key Management**: Protect private keys for system owner accounts
6. **Input Validation**: Always validate inputs before calling contract functions
7. **Error Handling**: Implement proper error handling in client applications

### Known Limitations

- System names are limited to 50 ASCII characters
- Authentication type descriptions are limited to 20 ASCII characters
- Log indices increment indefinitely (no automatic cleanup)
- Overall index calculation uses simple averaging (equal weights)

### Recommendations

- Implement off-chain monitoring systems for real-time alerts
- Consider implementing weighted scoring if certain biometric methods are more critical
- Establish regular score update schedules based on security audits
- Maintain backup records of system configurations
- Document authorization grants for compliance purposes

## License

This project is provided as-is for educational and commercial use. Please review the license file for detailed terms and conditions.

## Contributing

Contributions are welcome. Please submit pull requests or open issues for bugs, feature requests, or documentation improvements.

## Support

For questions, issues, or feature requests, please open an issue in the project repository or contact the development team.
