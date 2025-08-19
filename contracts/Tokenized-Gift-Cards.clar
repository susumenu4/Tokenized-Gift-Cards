(define-non-fungible-token gift-card uint)

(define-data-var last-token-id uint u0)
(define-data-var contract-owner principal tx-sender)

(define-map gift-card-data 
    uint 
    {
        issuer: principal,
        original-value: uint,
        current-value: uint,
        expiry-height: uint,
        active: bool
    }
)

(define-map authorized-retailers principal bool)

(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-NOT-OWNER (err u103))
(define-constant ERR-EXPIRED (err u104))
(define-constant ERR-INSUFFICIENT-VALUE (err u105))
(define-constant ERR-INACTIVE (err u106))
(define-constant ERR-INVALID-VALUE (err u107))

(define-public (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-public (get-token-uri (token-id uint))
    (ok none)
)

(define-public (get-owner (token-id uint))
    (ok (nft-get-owner? gift-card token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) ERR-NOT-OWNER)
        (match (get-gift-card-info token-id)
            card-info (begin
                (asserts! (get active card-info) ERR-INACTIVE)
                (asserts! (< stacks-block-height (get expiry-height card-info)) ERR-EXPIRED)
                (nft-transfer? gift-card token-id sender recipient)
            )
            ERR-NOT-FOUND
        )
    )
)

(define-public (add-retailer (retailer principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
        (ok (map-set authorized-retailers retailer true))
    )
)

(define-public (remove-retailer (retailer principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
        (ok (map-delete authorized-retailers retailer))
    )
)

(define-public (issue-gift-card (recipient principal) (value uint) (validity-blocks uint))
    (let 
        (
            (token-id (+ (var-get last-token-id) u1))
            (expiry-height (+ stacks-block-height validity-blocks))
        )
        (asserts! (default-to false (map-get? authorized-retailers tx-sender)) ERR-NOT-AUTHORIZED)
        (asserts! (> value u0) ERR-INVALID-VALUE)
        (try! (nft-mint? gift-card token-id recipient))
        (map-set gift-card-data token-id 
            {
                issuer: tx-sender,
                original-value: value,
                current-value: value,
                expiry-height: expiry-height,
                active: true
            }
        )
        (var-set last-token-id token-id)
        (ok token-id)
    )
)

(define-public (redeem-gift-card (token-id uint) (amount uint))
    (let 
        (
            (card-info (unwrap! (get-gift-card-info token-id) ERR-NOT-FOUND))
            (card-owner (unwrap! (nft-get-owner? gift-card token-id) ERR-NOT-FOUND))
            (current-height stacks-block-height)
            (remaining-value (- (get current-value card-info) amount))
        )
        (asserts! (is-eq tx-sender card-owner) ERR-NOT-OWNER)
        (asserts! (get active card-info) ERR-INACTIVE)
        (asserts! (< current-height (get expiry-height card-info)) ERR-EXPIRED)
        (asserts! (>= (get current-value card-info) amount) ERR-INSUFFICIENT-VALUE)
        (asserts! (> amount u0) ERR-INVALID-VALUE)
        
        (if (is-eq remaining-value u0)
            (begin
                (map-set gift-card-data token-id (merge card-info { current-value: u0, active: false }))
                (ok { redeemed: amount, remaining: u0, card-depleted: true })
            )
            (begin
                (map-set gift-card-data token-id (merge card-info { current-value: remaining-value }))
                (ok { redeemed: amount, remaining: remaining-value, card-depleted: false })
            )
        )
    )
)

(define-public (deactivate-gift-card (token-id uint))
    (let 
        (
            (card-info (unwrap! (get-gift-card-info token-id) ERR-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender (get issuer card-info)) ERR-NOT-AUTHORIZED)
        (map-set gift-card-data token-id (merge card-info { active: false }))
        (ok true)
    )
)

(define-public (check-expiry (token-id uint))
    (let 
        (
            (card-info (unwrap! (get-gift-card-info token-id) ERR-NOT-FOUND))
            (current-height stacks-block-height)
        )
        (if (>= current-height (get expiry-height card-info))
            (begin
                (map-set gift-card-data token-id (merge card-info { active: false }))
                (ok { expired: true, blocks-remaining: u0, deactivated: true })
            )
            (ok { expired: false, blocks-remaining: (- (get expiry-height card-info) current-height), deactivated: false })
        )
    )
)

(define-read-only (get-gift-card-info (token-id uint))
    (map-get? gift-card-data token-id)
)

(define-read-only (get-gift-card-balance (token-id uint))
    (match (get-gift-card-info token-id)
        card-info (ok (get current-value card-info))
        ERR-NOT-FOUND
    )
)

(define-read-only (is-authorized-retailer (retailer principal))
    (default-to false (map-get? authorized-retailers retailer))
)

(define-read-only (is-gift-card-active (token-id uint))
    (match (get-gift-card-info token-id)
        card-info (ok (and 
            (get active card-info) 
            (< stacks-block-height (get expiry-height card-info))
        ))
        ERR-NOT-FOUND
    )
)

(define-read-only (get-gift-card-details (token-id uint))
    (let 
        (
            (card-info (unwrap! (get-gift-card-info token-id) ERR-NOT-FOUND))
            (owner (nft-get-owner? gift-card token-id))
            (current-height stacks-block-height)
        )
        (ok {
            owner: owner,
            issuer: (get issuer card-info),
            original-value: (get original-value card-info),
            current-value: (get current-value card-info),
            expiry-height: (get expiry-height card-info),
            active: (get active card-info),
            expired: (>= current-height (get expiry-height card-info))
        })
    )
)

(map-set authorized-retailers tx-sender true)
