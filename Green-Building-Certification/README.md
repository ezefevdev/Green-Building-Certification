# Green Building Certification Smart Contract

## Overview

The Green Building Certification smart contract is a blockchain-based system built on the Stacks blockchain using Clarity. It provides a transparent, immutable, and decentralized platform for verifying sustainable construction practices and issuing green building certifications.

## Features

### Core Functionality
- **Building Registration**: Property owners can register their buildings on the blockchain
- **Authorized Auditor Management**: Contract owner can add certified auditors to the system
- **Audit Report Submission**: Authorized auditors can submit comprehensive sustainability audit reports
- **Certification Issuance**: Automatic certification based on audit scores with different certification levels
- **Certification Renewal**: Support for renewing expired certifications with new audits
- **Certification Verification**: Public verification of building certification status

### Sustainability Metrics
The contract evaluates buildings across five key sustainability dimensions:
1. **Energy Efficiency**: Renewable energy usage, energy consumption optimization
2. **Water Conservation**: Water usage efficiency, recycling systems
3. **Material Sustainability**: Use of eco-friendly and recycled materials
4. **Waste Management**: Waste reduction and recycling practices
5. **Indoor Air Quality**: Ventilation systems and air quality management

### Certification Levels
Based on overall sustainability scores:
- **PLATINUM**: 90-100 points (Exceptional sustainability)
- **GOLD**: 80-89 points (Outstanding sustainability)
- **SILVER**: 70-79 points (Good sustainability)
- **BRONZE**: Below 70 points (Basic sustainability - not certified)

## Contract Structure

### Data Maps
- `buildings`: Stores building registration information
- `certifications`: Stores certification details and scores
- `authorized-auditors`: Manages certified auditor credentials
- `audit-reports`: Contains detailed audit findings and scores

### Key Constants
- `minimum-score`: 70 points (minimum score required for certification)
- Certification validity period: Approximately 1 year (52,560 blocks)

## Usage Guide

### For Building Owners

#### 1. Register Your Building
```clarity
(contract-call? .green-building-certification register-building
  "123 Green Street, Eco City"  ;; Building address
  "Residential Complex"         ;; Building type
  u2023                        ;; Construction year
  u5000                       ;; Total area in square meters
)
```

#### 2. Check Certification Status
```clarity
(contract-call? .green-building-certification get-certification u1)
(contract-call? .green-building-certification is-certification-valid u1)
```

### For Contract Administrator

#### Add Authorized Auditor
```clarity
(contract-call? .green-building-certification add-auditor
  'ST1AUDITOR123...                    ;; Auditor principal
  "Green Building Audits Inc"          ;; Company name
  "GBA-2023-001"                      ;; License number
  "Energy and Water Systems"           ;; Specialization
)
```

### For Authorized Auditors

#### 1. Submit Audit Report
```clarity
(contract-call? .green-building-certification submit-audit-report
  u1      ;; Building ID
  u85     ;; Energy efficiency score (0-100)
  u78     ;; Water conservation score (0-100)
  u82     ;; Material sustainability score (0-100)
  u75     ;; Waste management score (0-100)
  u80     ;; Indoor air quality score (0-100)
  0x1234... ;; Report hash (32 bytes)
)
```

#### 2. Issue Certification
```clarity
(contract-call? .green-building-certification issue-certification
  u1      ;; Building ID
  u1      ;; Audit ID
)
```

## Security Features

- **Authorization Controls**: Only contract owner can add auditors
- **Auditor Verification**: Only authorized auditors can submit reports and issue certifications
- **Score Validation**: All scores are validated to be within 0-100 range
- **Certification Expiry**: Certificates automatically expire after one year
- **Immutable Records**: All certifications and audit reports are permanently stored on blockchain

## Error Codes

| Code | Description |
|------|-------------|
| u100 | Not authorized to perform action |
| u101 | Building not found |
| u102 | Building already certified |
| u103 | Invalid score (must be 0-100) |
| u104 | Certification has expired |
| u105 | Insufficient score for certification |
| u106 | Auditor not found or not authorized |
| u107 | Record already exists |
| u108 | Invalid address (empty string) |
| u109 | Invalid area (must be greater than 0) |

## Benefits

### For Building Owners
- **Increased Property Value**: Certified green buildings typically have higher market values
- **Regulatory Compliance**: Meet environmental regulations and standards
- **Marketing Advantage**: Demonstrate commitment to sustainability
- **Transparency**: Immutable proof of sustainable practices

### For Auditors
- **Credential Verification**: Blockchain-verified auditor credentials
- **Reputation Building**: Track record of certifications issued
- **Fraud Prevention**: Tamper-proof audit reports

### for the Ecosystem
- **Environmental Impact**: Encourage sustainable construction practices
- **Data Integrity**: Immutable environmental performance records
- **Standardization**: Consistent evaluation criteria across all buildings
- **Public Verification**: Anyone can verify certification authenticity

## Technical Requirements

- **Blockchain**: Stacks blockchain
- **Language**: Clarity smart contract language
- **Minimum STX**: Small amount for transaction fees
- **Block Confirmations**: Standard Stacks confirmation times

## Future Enhancements

- Integration with IoT sensors for real-time monitoring
- Carbon credit generation based on certification levels
- Multi-signature approval for high-value certifications
- Integration with government environmental databases
- Mobile app for easy verification and management

## Support and Documentation

For technical support or questions about the smart contract implementation, please refer to the Stacks documentation or contact the development team.

## License

This smart contract is released under the MIT License. See LICENSE file for details.