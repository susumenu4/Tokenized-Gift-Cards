# 🎁 Tokenized Gift Cards

A Clarity smart contract that enables retailers to issue redeemable NFT gift cards on the Stacks blockchain.

## ✨ Features

- 🏪 **Retailer Authorization**: Only authorized retailers can issue gift cards
- 🎫 **NFT Gift Cards**: Each gift card is a unique NFT with embedded value
- 💰 **Partial Redemption**: Redeem any amount up to the card's current value
- ⏰ **Expiration System**: Gift cards automatically expire after specified blocks
- 🔄 **Transferable**: Gift cards can be transferred between users
- 👑 **Owner Controls**: Contract owner manages retailer permissions

## 🚀 Quick Start

### Prerequisites
- Clarinet installed
- Stacks wallet for testing

### Installation
```bash
git clone <repository-url>
cd Tokenized-Gift-Cards
clarinet console
```

## 📋 Contract Functions

### 🏪 Retailer Management
```clarity
;; Add authorized retailer (contract owner only)
(contract-call? .Tokenized-Gift-Cards add-retailer 'ST1RETAILER...)

;; Remove retailer authorization
(contract-call? .Tokenized-Gift-Cards remove-retailer 'ST1RETAILER...)

;; Check if retailer is authorized
(contract-call? .Tokenized-Gift-Cards is-authorized-retailer 'ST1RETAILER...)
```

### 🎫 Gift Card Operations
```clarity
;; Issue new gift card (authorized retailers only)
(contract-call? .Tokenized-Gift-Cards issue-gift-card 'ST1RECIPIENT... u1000 u144) ;; 1000 units, expires in 144 blocks

;; Redeem gift card value (card owner only)
(contract-call? .Tokenized-Gift-Cards redeem-gift-card u1 u250) ;; Redeem 250 units from card #1

;; Transfer gift card to another user
(contract-call? .Tokenized-Gift-Cards transfer u1 'ST1SENDER... 'ST1RECIPIENT...)

;; Deactivate gift card (issuer only)
(contract-call? .Tokenized-Gift-Cards deactivate-gift-card u1)
```

### 📊 Read-Only Functions
```clarity
;; Get gift card balance
(contract-call? .Tokenized-Gift-Cards get-gift-card-balance u1)

;; Check if gift card is active
(contract-call? .Tokenized-Gift-Cards is-gift-card-active u1)

;; Get complete gift card details
(contract-call? .Tokenized-Gift-Cards get-gift-card-details u1)

;; Check expiry status
(contract-call? .Tokenized-Gift-Cards check-expiry u1)
```

## 🔧 Usage Examples

### Scenario 1: Coffee Shop Issues Gift Card
```clarity
;; 1. Contract owner adds coffee shop as retailer
(contract-call? .Tokenized-Gift-Cards add-retailer 'ST1COFFEESHOP...)

;; 2. Coffee shop issues $50 gift card (5000 cents) to customer
(contract-call? .Tokenized-Gift-Cards issue-gift-card 'ST1CUSTOMER... u5000 u1008) ;; ~1 week expiry

;; 3. Customer redeems $12.50 for a latte
(contract-call? .Tokenized-Gift-Cards redeem-gift-card u1 u1250)

;; 4. Check remaining balance
(contract-call? .Tokenized-Gift-Cards get-gift-card-balance u1) ;; Returns u3750 ($37.50)
```

### Scenario 2: Gift Card Transfer
```clarity
;; Customer transfers remaining gift card to friend
(contract-call? .Tokenized-Gift-Cards transfer u1 'ST1CUSTOMER... 'ST1FRIEND...)

;; Friend can now redeem the remaining value
(contract-call? .Tokenized-Gift-Cards redeem-gift-card u1 u3750)
```

## 📏 Contract Specifications

- **Token Standard**: NFT-compliant with SIP-009
- **Value Units**: Flexible (retailers define their own units)
- **Expiration**: Block-height based with automatic deactivation
- **Access Control**: Role-based (contract owner → retailers → customers)

## 🛠️ Testing

```bash
clarinet test
```

## ⚠️ Error Codes

- `u101`: Not authorized
- `u102`: Gift card not found  
- `u103`: Not owner
- `u104`: Gift card expired
- `u105`: Insufficient card value
- `u106`: Gift card inactive
- `u107`: Invalid value (must be > 0)

## 📄 License

MIT License - Feel free to use in your projects!
