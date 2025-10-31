# Tenant-Maintenance-Portal

Streamline maintenance requests and landlord-tenant communication.

## Overview

Tenant-Maintenance-Portal is a blockchain-based platform designed to revolutionize how maintenance requests are submitted, tracked, and resolved in rental properties. By leveraging smart contracts on the Stacks blockchain, this system provides transparent, immutable records of all maintenance activities, improving communication between tenants, landlords, and contractors.

## Problem Statement

Traditional maintenance request systems face numerous challenges:
- Lack of transparency in request status and resolution timelines
- Poor communication between tenants, landlords, and contractors
- No verifiable record of maintenance history
- Disputes over response times and completion quality
- Difficulty tracking multiple properties and contractors
- Lost or forgotten maintenance requests

## Solution

Tenant-Maintenance-Portal addresses these issues through:
- **Transparent Tracking**: All requests and updates recorded immutably on-chain
- **Real-Time Status Updates**: Tenants can track their requests from submission to completion
- **Contractor Management**: Assign and track contractor work with accountability
- **Photo Documentation**: Visual evidence of issues and completed work
- **Urgency Levels**: Prioritize critical maintenance issues
- **Communication History**: Complete audit trail of all interactions
- **Timeline Enforcement**: Track response and completion timelines

## Features

### Request Submission
- Submit maintenance requests with detailed descriptions
- Upload photo evidence of issues (references stored on-chain)
- Specify urgency levels (low, medium, high, emergency)
- Include specific location within the property
- Automatic timestamp for response time tracking
- Category classification (plumbing, electrical, HVAC, etc.)

### Tracking & Resolution
- Real-time status tracking (submitted, acknowledged, assigned, in-progress, completed)
- Contractor assignment and management
- Estimated and actual completion timelines
- Update history with timestamps
- Tenant verification of completed work
- Rating and feedback system
- Dispute resolution tracking

## Smart Contracts

### request-submission
Handles the creation and management of maintenance requests from tenants.

**Key Functions:**
- Submit new maintenance requests with full details
- Update request information
- Add photo evidence
- Modify urgency levels
- Cancel requests
- Query requests by property or tenant

### tracking-resolution
Manages the lifecycle of maintenance requests from assignment to completion.

**Key Functions:**
- Assign contractors to requests
- Update request status
- Record progress updates
- Set and track completion timelines
- Verify completed work
- Submit ratings and feedback
- Generate completion reports

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Storage:** IPFS (for photos, referenced on-chain)

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/miracleedo92-stack/Tenant-Maintenance-Portal.git

# Navigate to project directory
cd Tenant-Maintenance-Portal

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run tests
npm test
```

## Project Structure

```
Tenant-Maintenance-Portal/
├── contracts/
│   ├── request-submission.clar
│   └── tracking-resolution.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Use Cases

### For Tenants
1. **Submit Requests:** Easily report maintenance issues with photos and details
2. **Track Progress:** Monitor status from submission to completion
3. **Verify Work:** Confirm satisfactory completion before closing requests
4. **Maintain Records:** Access complete history of all maintenance activities
5. **Rate Service:** Provide feedback on contractor performance

### For Landlords
1. **Receive Requests:** Get notified of maintenance issues immediately
2. **Assign Contractors:** Select and dispatch appropriate service providers
3. **Monitor Timelines:** Track response and completion times
4. **Manage Properties:** Oversee maintenance across multiple properties
5. **Verify Completion:** Confirm work quality before payment
6. **Build History:** Create verifiable maintenance records for properties

### For Contractors
1. **Accept Assignments:** Receive clear work orders with details
2. **Update Progress:** Communicate status throughout the job
3. **Document Completion:** Upload completion photos and notes
4. **Build Reputation:** Accumulate ratings and reviews
5. **Track Work History:** Maintain portfolio of completed jobs

## Workflow Example

1. **Tenant Submits Request**
   - Broken water heater
   - Urgency: High
   - Photos attached
   - Location: Unit 4B, utility closet

2. **Landlord Reviews**
   - Acknowledges request within 2 hours
   - Assigns licensed plumber
   - Sets expected completion: 24 hours

3. **Contractor Updates**
   - Arrives on-site
   - Diagnoses issue
   - Orders replacement part
   - Installs new water heater
   - Uploads completion photos

4. **Tenant Verifies**
   - Confirms water heater working
   - Rates service: 5 stars
   - Request marked complete

5. **Blockchain Record**
   - Complete audit trail preserved
   - Timestamps for each step
   - Proof of timely response
   - Documentation for property history

## Benefits

### Transparency
- All parties can view request status
- Immutable record of all actions
- Verifiable response times
- Clear accountability

### Efficiency
- Faster issue resolution
- Reduced communication overhead
- Streamlined contractor assignment
- Automated tracking

### Trust
- Verifiable maintenance history
- Fair dispute resolution
- Contractor accountability
- Tenant protection

### Compliance
- Documented response times
- Legal protection for landlords
- Proof of maintenance for property value
- Warranty and insurance documentation

## Future Enhancements

- Integration with property management software
- Automated contractor matching based on issue type
- Predictive maintenance scheduling
- Bulk request management for large properties
- Mobile app for photo uploads
- Push notifications for status updates
- Payment escrow integration
- Emergency service priority queue
- Multilingual support
- AI-powered issue classification

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

This project is open source and available under the MIT License.

## Contact

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

Built to improve rental property maintenance and strengthen tenant-landlord relationships through transparency and accountability.
