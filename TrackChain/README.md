# TrackChain 🔗

A decentralized supply chain tracking platform built on Stacks, delivering complete transparency and authenticity verification secured by Bitcoin's immutable ledger.

## Overview

TrackChain empowers businesses and end-users to monitor shipments throughout their entire journey. Every record is permanently stored on-chain and anchored to Bitcoin, ensuring an unalterable history of custody and authenticity.

## Features

- **Shipment Initiation**: Senders can create shipments with comprehensive start and end location data
- **Real-Time Phase Updates**: Track shipment phase and location at each point
- **Secure Handoffs**: Transfer shipments between logistics partners with full traceability
- **Permanent History Trail**: Complete audit record of every shipment action
- **Delegate Verification**: Senders can verify trusted delegates to manage shipments
- **Bitcoin-Secured**: All records anchored to Bitcoin through Stacks blockchain

## Smart Contract Functions

### Public Functions

#### `initiate-shipment`
Create a new shipment in the tracking system.
```clarity
(initiate-shipment "Shipment Title" "Start Location" "End Location")
```

#### `update-shipment-phase`
Update shipment phase and add a new record.
```clarity
(update-shipment-phase shipment-id updated-phase "Position" "Note")
```

Phase codes:
- `0` - Initiated
- `1` - Dispatched
- `2` - Delivered
- `3` - Verified

#### `handoff-shipment`
Transfer shipment to another holder.
```clarity
(handoff-shipment shipment-id next-holder-principal "Position" "Handoff note")
```

#### `verify-delegate`
Grant verification to trusted delegates.
```clarity
(verify-delegate delegate-principal)
```

#### `unverify-delegate`
Revoke delegate verification.
```clarity
(unverify-delegate delegate-principal)
```

### Read-Only Functions

#### `get-shipment`
Retrieve shipment information.
```clarity
(get-shipment shipment-id)
```

#### `get-record`
Get specific record details.
```clarity
(get-record shipment-id record-number)
```

#### `get-record-count`
Get total number of records for a shipment.
```clarity
(get-record-count shipment-id)
```

#### `is-delegate-verified`
Check if an address is a verified delegate.
```clarity
(is-delegate-verified delegate-principal sender-principal)
```

## Use Cases

- **Retail Logistics**: Track products from manufacturer to store shelves
- **Pharmaceutical Distribution**: Monitor medication shipments with compliance tracking
- **Precious Cargo**: Secure tracking for jewelry, art, and collectibles
- **Cross-Border Trade**: Monitor international shipments through customs
- **Perishable Goods**: Track time-sensitive food and medical supplies

## Architecture

```
Sender → Carrier A → Hub → Carrier B → Recipient
   ↓         ↓        ↓        ↓          ↓
[Initiate] [Handoff] [Update] [Handoff] [Verify]
   ↓         ↓        ↓        ↓          ↓
       ← Stacks Blockchain (Clarity) ←
                   ↓
         Bitcoin (Finality Layer)
```

## Getting Started

### Prerequisites
- Stacks Wallet (Hiro Wallet, Xverse, or Leather)
- STX tokens for transaction fees
- Clarinet for local development (optional)

### Example Usage

```clarity
;; 1. Sender initiates a shipment
(contract-call? .trackchain initiate-shipment 
    "Tech Equipment - Invoice #98765" 
    "Factory - Shenzhen, China" 
    "Office - Seattle, USA")
;; Returns: (ok u0) - shipment ID

;; 2. Update phase when dispatched
(contract-call? .trackchain update-shipment-phase 
    u0 
    u1 
    "Logistics Hub - Hong Kong" 
    "Cleared export customs, en route")

;; 3. Handoff to air carrier
(contract-call? .trackchain handoff-shipment 
    u0 
    'ST1AIRCARRIER... 
    "Airport - Hong Kong" 
    "Loaded on flight CA123")

;; 4. Query shipment details
(contract-call? .trackchain get-shipment u0)
```

## Roadmap

- [x] **Phase 1**: Core smart contract development
- [ ] **Phase 2**: Web-based tracking dashboard
- [ ] **Phase 3**: Mobile app with real-time notifications
- [ ] **Phase 4**: API integration for logistics providers
- [ ] **Phase 5**: IoT device connectivity for automatic updates
- [ ] **Phase 6**: Advanced analytics and route optimization

## Contributing

We welcome community contributions! 

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request
