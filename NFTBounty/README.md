# NFTBounty - Digital Art Commission Platform

Trustless marketplace connecting art patrons with digital creators through smart contract escrow.

## Overview

NFTBounty allows art collectors to post commission requests that digital artists can accept and fulfill. Payment is automatic upon acceptance.

## Key Features

- **Commission Board**: Post detailed art briefs with payment offers
- **Creator Discovery**: Artists browse and accept matching commissions
- **Portfolio Building**: Track completed works and build prestige
- **Bonus Payments**: Reward exceptional artwork beyond base rate
- **Time Flexibility**: Adjustable deadlines for creative work
- **Platform Fee**: 2.5% commission on transactions

## Core Functions

### For Patrons
- `open-commission(brief, payment, timeframe)` - Post art request
- `revoke-commission(id)` - Cancel unfulfilled commission
- `extend-time(id, additional)` - Adjust completion deadline
- `bonus-artist(artist, amount)` - Reward outstanding work

### For Artists
- `accept-commission(id)` - Take commission and receive payment
- `view-creator(address)` - Check artist stats

### Read-Only
- `view-commission(id)` - Get commission details
- `commission-count()` - Total commissions posted
- `calculate-cut(amount)` - Preview platform fee

## Workflow

1. **Patron** posts commission with payment (funds escrowed)
2. **Artist** accepts commission before cutoff time
3. **Payment** released instantly minus platform fee
4. **Stats** updated with prestige boost and earnings

## Commission States

- `active` - Open for artists
- `claimed` - Artist working on it
- `void` - Cancelled by patron

## Error Codes

- `u501` - Commission not found
- `u502` - Access forbidden
- `u503` - Already completed
- `u504` - Insufficient funds
- `u505` - Invalid data
- `u506` - Time expired

## Admin Controls

Contract admin can set platform cut (max 12%):
```clarity
(set-platform-cut new-fee)
```

## Ideal For

- NFT art platforms
- Custom artwork requests
- Digital content creation
- Creative freelancing

---

**Empowering Digital Creators | Stacks Blockchain**