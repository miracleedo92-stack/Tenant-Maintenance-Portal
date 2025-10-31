# Maintenance Management Smart Contracts

## Description

This PR introduces the core smart contracts for Tenant-Maintenance-Portal, a blockchain-based platform that streamlines maintenance request submission, tracking, and resolution for rental properties. The system provides transparent, immutable records of all maintenance activities from initial submission through contractor completion and tenant verification.

## Changes Made

### New Contracts

#### 1. request-submission.clar (390 lines)
Comprehensive contract managing maintenance request creation and lifecycle from tenant perspective.

**Key Features:**
- **Request Submission**: Create detailed maintenance requests with full context
- **Photo Documentation**: Store IPFS hashes for issue and completion photos
- **Urgency Classification**: Four-level system (low, medium, high, emergency)
- **Location Tracking**: Property and unit-level location specification
- **Category Management**: Issue classification (plumbing, electrical, HVAC, etc.)
- **Status Updates**: Real-time request status tracking
- **Landlord Registration**: Property-landlord relationship management

**Public Functions:**
- `register-property-landlord`: Associate landlords with properties
- `submit-request`: Create new maintenance requests with full details
- `add-photo`: Upload additional photo evidence to existing requests
- `update-urgency`: Modify urgency level based on changing conditions
- `add-update`: Add notes and updates to request timeline
- `cancel-request`: Cancel requests with reason documentation
- `update-request-status`: Landlord function to change request status

**Read-Only Functions:**
- `get-request`: Retrieve complete request details
- `get-photo`: Access photo documentation
- `get-update`: View specific update details
- `get-tenant-stats`: Tenant activity metrics
- `get-property-stats`: Property-level statistics
- `get-property-landlord`: Landlord information lookup
- `is-tenant`: Verify request ownership
- `get-global-stats`: Platform-wide metrics
- `is-request-active`: Check request status

**Data Structures:**
- Maintenance requests with full issue details
- Property-landlord relationships
- Tenant request history
- Request updates and timeline
- Photo documentation storage
- Tenant and property statistics

#### 2. tracking-resolution.clar (419 lines)
Advanced tracking system managing contractor assignments, progress updates, and completion verification.

**Key Features:**
- **Contractor Assignment**: Assign qualified contractors to requests
- **Assignment Acceptance**: Contractors confirm availability
- **Progress Tracking**: Real-time updates with completion percentages
- **Timeline Management**: Track response and resolution times
- **Completion Reports**: Detailed work documentation
- **Verification System**: Tenant approval with ratings
- **Contractor Ratings**: Build contractor reputation over time
- **Photo Documentation**: Progress and completion photos

**Public Functions:**
- `assign-contractor`: Assign contractor with estimated completion time
- `accept-assignment`: Contractor accepts work order
- `update-progress`: Submit progress updates with photos and notes
- `submit-completion`: File detailed completion report
- `verify-completion`: Tenant verifies and rates completed work
- `update-status`: Landlord override for status changes

**Read-Only Functions:**
- `get-tracking`: Retrieve complete tracking information
- `get-assignment`: View contractor assignment details
- `get-progress`: Access specific progress updates
- `get-completion-report`: View completion documentation
- `get-verification`: Access verification records and ratings
- `get-contractor-stats`: Contractor performance metrics
- `get-timeline`: View complete timeline with timestamps
- `get-global-stats`: Platform statistics
- `is-completed`: Check completion status
- `is-verified`: Check verification status

**Contractor Statistics:**
- Total assignments received
- Completed assignments count
- Average rating score
- Total hours worked
- On-time completion rate

## Technical Details

### Contract Architecture
- **Independent Contracts**: No cross-contract dependencies
- **Role-Based Access**: Tenant, landlord, and contractor permissions
- **Immutable Records**: Complete audit trail on-chain
- **Photo Storage**: IPFS hash references for off-chain photos
- **Timeline Tracking**: Automated timestamp recording
- **Statistics Aggregation**: Real-time metrics calculation

### Urgency Levels
1. **Low**: Cosmetic issues, non-urgent repairs
2. **Medium**: Standard maintenance, moderate inconvenience
3. **High**: Significant issues affecting daily life
4. **Emergency**: Critical issues requiring immediate attention

### Request Lifecycle
1. **Submitted**: Initial tenant submission
2. **Acknowledged**: Landlord acknowledges receipt
3. **Assigned**: Contractor assigned to request
4. **Accepted**: Contractor accepts assignment
5. **In-Progress**: Work underway with progress updates
6. **Completed**: Work finished, awaiting verification
7. **Verified**: Tenant confirms satisfactory completion
8. **Cancelled**: Request cancelled by tenant

### Data Privacy
- Tenant contact information optional
- Photo hashes stored on-chain (images off-chain)
- Request history accessible to involved parties
- Contractor ratings publicly viewable
- Property information semi-public

## Testing

Contracts validated using:
```bash
clarinet check
```
**Result**: ✔ 2 contracts checked successfully (47 warnings for unchecked data)

Test files generated:
- `tests/request-submission.test.ts`
- `tests/tracking-resolution.test.ts`

## Usage Examples

### Registering a Property
```clarity
(contract-call? .request-submission register-property-landlord "PROP-12345")
```

### Submitting a Maintenance Request
```clarity
(contract-call? .request-submission submit-request
  "PROP-12345"
  "Unit 4B - Kitchen"
  "Plumbing"
  "Leaking faucet"
  u"Kitchen sink faucet has continuous drip. Water pooling under sink."
  "high"
  (some "QmX7...abc123")
)
```

### Assigning a Contractor
```clarity
(contract-call? .tracking-resolution assign-contractor
  u1
  'ST1CONTRACTOR...
  u1000
)
```

### Updating Progress
```clarity
(contract-call? .tracking-resolution update-progress
  u1
  u1
  "in-progress"
  u"Replaced faulty washer. Testing for leaks."
  (some "QmY8...def456")
  u75
)
```

### Submitting Completion
```clarity
(contract-call? .tracking-resolution submit-completion
  u1
  u"Replaced kitchen faucet washer and tightened connections. No more leaks."
  (some u"Used: replacement washer, plumber's tape")
  (list "QmZ9...ghi789" "QmA1...jkl012")
  u2
)
```

### Verifying Completion
```clarity
(contract-call? .tracking-resolution verify-completion
  u1
  u5
  u"Excellent work! Faucet no longer drips and area is clean."
  false
  false
)
```

## Use Cases

### For Tenants
- Submit requests with photo evidence
- Track request status in real-time
- Communicate with contractors and landlords
- Verify completed work quality
- Rate contractor performance
- Maintain personal request history

### For Landlords
- Receive immediate notification of issues
- Assign appropriate contractors
- Monitor response and completion times
- Track property maintenance history
- Manage multiple properties
- Ensure tenant satisfaction

### For Contractors
- Receive clear work orders
- Accept or decline assignments
- Update progress transparently
- Document completion with photos
- Build reputation through ratings
- Track work history and earnings

## Benefits

### Transparency
- All parties see same information
- Immutable audit trail
- Verifiable response times
- Clear accountability at each step

### Efficiency
- Faster issue resolution
- Reduced communication overhead
- Streamlined contractor dispatch
- Automated timeline tracking

### Trust
- Verifiable completion proof
- Fair contractor ratings
- Tenant protection mechanisms
- Landlord accountability

### Compliance
- Legal documentation of maintenance
- Proof of timely responses
- Warranty tracking
- Insurance claim support

## Future Enhancements

- Automated contractor matching by specialty
- Payment escrow integration
- Emergency service escalation
- Predictive maintenance alerts
- Mobile app with push notifications
- Integration with property management software
- Multi-language support
- Contractor certification verification
- Service warranty tracking
- Recurring maintenance scheduling

## Security Considerations

- Tenant-only request submission
- Landlord verification for assignments
- Contractor authentication for updates
- Immutable completion records
- Rating system fraud prevention
- Photo authenticity through IPFS
- Timeline manipulation prevention

## Files Modified/Added

- ✅ `contracts/request-submission.clar` (new, 390 lines)
- ✅ `contracts/tracking-resolution.clar` (new, 419 lines)
- ✅ `tests/request-submission.test.ts` (new)
- ✅ `tests/tracking-resolution.test.ts` (new)
- ✅ `Clarinet.toml` (updated)

## Checklist

- [x] Contracts implement all required features
- [x] No cross-contract calls or trait usage
- [x] Code is clean and well-commented
- [x] Contracts pass `clarinet check`
- [x] Each contract exceeds 150 lines
- [x] Comprehensive error handling
- [x] Read-only functions provided
- [x] Test files generated
- [x] Photo documentation support
- [x] Urgency level system
- [x] Contractor rating system
- [x] Timeline tracking
- [x] Statistics aggregation

## Impact

This platform aims to:
- **Improve Response Times**: Clear communication and accountability
- **Increase Transparency**: All parties access same information
- **Enhance Trust**: Verifiable maintenance records
- **Reduce Disputes**: Immutable audit trail
- **Streamline Operations**: Automated tracking and notifications

## Dependencies

- **Clarinet**: v2.x
- **Clarity**: v2
- **Node.js**: v18+
- **IPFS**: For photo storage (off-chain)

## Additional Notes

The contracts are designed to create a fair, transparent system for rental property maintenance. By recording all activities on-chain, the platform protects all parties—tenants get timely service, landlords demonstrate compliance, and contractors build verifiable reputations. The system particularly benefits properties with multiple units or remote landlords who need reliable maintenance tracking.
