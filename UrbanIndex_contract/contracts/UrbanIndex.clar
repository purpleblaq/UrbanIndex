;; title: UrbanIndex
;; version: 1.0.0
;; summary: Tokenized exposure to global urbanization indices and smart infrastructure development
;; description: This contract manages urbanization index tokens representing investments in
;;              smart city infrastructure and urban development projects across different regions.

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for UrbanIndex shares
(define-fungible-token urban-index-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-index-not-found (err u104))
(define-constant err-index-already-exists (err u105))
(define-constant err-invalid-price (err u106))
(define-constant err-index-inactive (err u107))
(define-constant err-transfer-failed (err u108))

;; Token decimals (6 decimal places)
(define-constant token-decimals u6)
(define-constant token-multiplier u1000000)

;; data vars
(define-data-var total-indices uint u0)
(define-data-var token-name (string-ascii 32) "UrbanIndex Token")
(define-data-var token-symbol (string-ascii 10) "URBX")
(define-data-var token-uri (optional (string-utf8 256)) none)

;; data maps
;; Store urbanization indices by region/city
(define-map urbanization-indices
    { index-id: uint }
    {
        name: (string-ascii 64),
        region: (string-ascii 64),
        current-value: uint,
        total-investment: uint,
        is-active: bool,
        last-updated: uint
    }
)

;; Track infrastructure projects
(define-map infrastructure-projects
    { project-id: uint }
    {
        name: (string-ascii 128),
        index-id: uint,
        allocated-amount: uint,
        completion-percentage: uint,
        is-active: bool
    }
)

;; User stakes in specific indices
(define-map user-index-stakes
    { user: principal, index-id: uint }
    { staked-amount: uint }
)

;; Authorization map for operators
(define-map authorized-operators
    { operator: principal }
    { authorized: bool }
)

;; Project counter
(define-data-var next-project-id uint u0)

;; public functions

;; SIP-010 Standard Functions
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? urban-index-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok (var-get token-name))
)

(define-read-only (get-symbol)
    (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
    (ok token-decimals)
)

(define-read-only (get-balance (account principal))
    (ok (ft-get-balance urban-index-token account))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply urban-index-token))
)

(define-read-only (get-token-uri)
    (ok (var-get token-uri))
)

;; Set token URI (owner only)
(define-public (set-token-uri (new-uri (string-utf8 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set token-uri (some new-uri)))
    )
)

;; Authorize or revoke operator status
(define-public (set-operator-authorization (operator principal) (authorized bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-operators { operator: operator } { authorized: authorized }))
    )
)

;; Create a new urbanization index
(define-public (create-urbanization-index
    (name (string-ascii 64))
    (region (string-ascii 64))
    (initial-value uint))
    (let
        (
            (new-index-id (+ (var-get total-indices) u1))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-operator tx-sender)) err-owner-only)
        (asserts! (is-none (map-get? urbanization-indices { index-id: new-index-id })) err-index-already-exists)
        (asserts! (> initial-value u0) err-invalid-price)

        (map-set urbanization-indices
            { index-id: new-index-id }
            {
                name: name,
                region: region,
                current-value: initial-value,
                total-investment: u0,
                is-active: true,
                last-updated: stacks-block-height
            }
        )
        (var-set total-indices new-index-id)
        (ok new-index-id)
    )
)

;; Update index value
(define-public (update-index-value (index-id uint) (new-value uint))
    (let
        (
            (index (unwrap! (map-get? urbanization-indices { index-id: index-id }) err-index-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-operator tx-sender)) err-owner-only)
        (asserts! (> new-value u0) err-invalid-price)
        (asserts! (get is-active index) err-index-inactive)

        (ok (map-set urbanization-indices
            { index-id: index-id }
            (merge index { current-value: new-value, last-updated: stacks-block-height })
        ))
    )
)

;; Invest in an urbanization index by minting tokens
(define-public (invest-in-index (index-id uint) (stx-amount uint))
    (let
        (
            (index (unwrap! (map-get? urbanization-indices { index-id: index-id }) err-index-not-found))
            (current-stake (default-to { staked-amount: u0 }
                (map-get? user-index-stakes { user: tx-sender, index-id: index-id })))
            (tokens-to-mint (calculate-tokens-for-investment stx-amount (get current-value index)))
        )
        (asserts! (get is-active index) err-index-inactive)
        (asserts! (> stx-amount u0) err-invalid-amount)

        ;; Transfer STX to contract
        (try! (stx-transfer? stx-amount tx-sender (as-contract tx-sender)))

        ;; Mint tokens to investor
        (try! (ft-mint? urban-index-token tokens-to-mint tx-sender))

        ;; Update user stake
        (map-set user-index-stakes
            { user: tx-sender, index-id: index-id }
            { staked-amount: (+ (get staked-amount current-stake) tokens-to-mint) }
        )

        ;; Update total investment in index
        (map-set urbanization-indices
            { index-id: index-id }
            (merge index {
                total-investment: (+ (get total-investment index) stx-amount),
                last-updated: stacks-block-height
            })
        )

        (ok tokens-to-mint)
    )
)

;; Redeem tokens for proportional share of index value
(define-public (redeem-tokens (index-id uint) (token-amount uint))
    (let
        (
            (index (unwrap! (map-get? urbanization-indices { index-id: index-id }) err-index-not-found))
            (user-stake (unwrap! (map-get? user-index-stakes { user: tx-sender, index-id: index-id }) err-insufficient-balance))
            (stx-to-return (calculate-stx-for-redemption token-amount (get current-value index)))
        )
        (asserts! (>= (get staked-amount user-stake) token-amount) err-insufficient-balance)
        (asserts! (> token-amount u0) err-invalid-amount)

        ;; Burn tokens
        (try! (ft-burn? urban-index-token token-amount tx-sender))

        ;; Transfer STX back to user
        (try! (as-contract (stx-transfer? stx-to-return tx-sender tx-sender)))

        ;; Update user stake
        (map-set user-index-stakes
            { user: tx-sender, index-id: index-id }
            { staked-amount: (- (get staked-amount user-stake) token-amount) }
        )

        (ok stx-to-return)
    )
)

;; Create infrastructure project linked to an index
(define-public (create-infrastructure-project
    (name (string-ascii 128))
    (index-id uint)
    (allocated-amount uint))
    (let
        (
            (project-id (var-get next-project-id))
            (index (unwrap! (map-get? urbanization-indices { index-id: index-id }) err-index-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-operator tx-sender)) err-owner-only)
        (asserts! (get is-active index) err-index-inactive)
        (asserts! (> allocated-amount u0) err-invalid-amount)

        (map-set infrastructure-projects
            { project-id: project-id }
            {
                name: name,
                index-id: index-id,
                allocated-amount: allocated-amount,
                completion-percentage: u0,
                is-active: true
            }
        )

        (var-set next-project-id (+ project-id u1))
        (ok project-id)
    )
)

;; Update project completion percentage
(define-public (update-project-completion (project-id uint) (completion-percentage uint))
    (let
        (
            (project (unwrap! (map-get? infrastructure-projects { project-id: project-id }) err-index-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-operator tx-sender)) err-owner-only)
        (asserts! (<= completion-percentage u100) err-invalid-amount)

        (ok (map-set infrastructure-projects
            { project-id: project-id }
            (merge project { completion-percentage: completion-percentage })
        ))
    )
)

;; Toggle index active status
(define-public (toggle-index-status (index-id uint) (active bool))
    (let
        (
            (index (unwrap! (map-get? urbanization-indices { index-id: index-id }) err-index-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (ok (map-set urbanization-indices
            { index-id: index-id }
            (merge index { is-active: active })
        ))
    )
)

;; read only functions

;; Get urbanization index details
(define-read-only (get-urbanization-index (index-id uint))
    (ok (unwrap! (map-get? urbanization-indices { index-id: index-id }) err-index-not-found))
)

;; Get user stake in specific index
(define-read-only (get-user-stake (user principal) (index-id uint))
    (ok (default-to { staked-amount: u0 }
        (map-get? user-index-stakes { user: user, index-id: index-id })))
)

;; Get infrastructure project details
(define-read-only (get-infrastructure-project (project-id uint))
    (ok (unwrap! (map-get? infrastructure-projects { project-id: project-id }) err-index-not-found))
)

;; Get total number of indices
(define-read-only (get-total-indices)
    (ok (var-get total-indices))
)

;; Check if operator is authorized
(define-read-only (is-authorized-operator (operator principal))
    (default-to false (get authorized (map-get? authorized-operators { operator: operator })))
)

;; Get next project ID
(define-read-only (get-next-project-id)
    (ok (var-get next-project-id))
)

;; private functions

;; Calculate tokens to mint based on STX investment and current index value
(define-private (calculate-tokens-for-investment (stx-amount uint) (index-value uint))
    ;; Tokens = (STX amount * multiplier) / index value
    (/ (* stx-amount token-multiplier) index-value)
)

;; Calculate STX to return based on tokens and current index value
(define-private (calculate-stx-for-redemption (token-amount uint) (index-value uint))
    ;; STX = (tokens * index value) / multiplier
    (/ (* token-amount index-value) token-multiplier)
)
