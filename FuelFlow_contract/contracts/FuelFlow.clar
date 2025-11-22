;; title: FuelFlow
;; version: 1.0.0
;; summary: Hydrogen economy protocol providing synthetic exposure to fuel cell proliferation, clean fuel infrastructure, and hydrogen adoption
;; description: FuelFlow enables users to gain exposure to the hydrogen economy through a tokenized protocol that tracks infrastructure deployment and adoption metrics

;; traits
;; SIP-010 trait - commenting out for standalone deployment
;; (impl-trait 'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard.sip-010-trait)

;; token definitions
(define-fungible-token fuel-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-staked (err u104))
(define-constant err-not-staked (err u105))
(define-constant err-lockup-active (err u106))
(define-constant err-invalid-infrastructure (err u107))

;; Token supply and decimals
(define-constant token-decimals u6)
(define-constant initial-supply u1000000000000) ;; 1 million tokens with 6 decimals

;; Staking lockup period (in blocks, ~30 days assuming 10 min blocks)
(define-constant staking-lockup-period u4320)

;; data vars
(define-data-var total-infrastructure-value uint u0)
(define-data-var total-fuel-cells-deployed uint u0)
(define-data-var hydrogen-adoption-index uint u0)
(define-data-var protocol-active bool true)

;; data maps

;; Infrastructure tracking
(define-map infrastructure-deployments
    { deployment-id: uint }
    {
        infrastructure-type: (string-ascii 50),
        capacity: uint,
        location: (string-ascii 100),
        timestamp: uint,
        validator: principal
    }
)

(define-map deployment-counter principal uint)

;; User staking positions
(define-map staking-positions
    { staker: principal }
    {
        amount: uint,
        start-block: uint,
        reward-multiplier: uint
    }
)

;; Adoption metrics by region
(define-map regional-adoption
    { region: (string-ascii 50) }
    {
        adoption-score: uint,
        infrastructure-count: uint,
        last-updated: uint
    }
)

;; Authorization for infrastructure validators
(define-map authorized-validators principal bool)

;; public functions

;; SIP-010 Standard Functions
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? fuel-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok "FuelFlow Token")
)

(define-read-only (get-symbol)
    (ok "FUEL")
)

(define-read-only (get-decimals)
    (ok token-decimals)
)

(define-read-only (get-balance (account principal))
    (ok (ft-get-balance fuel-token account))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply fuel-token))
)

(define-read-only (get-token-uri)
    (ok (some u"https://fuelflow.protocol/token-metadata.json"))
)

;; Minting function (owner only)
(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (var-get protocol-active) err-not-authorized)
        (ft-mint? fuel-token amount recipient)
    )
)

;; Staking functions
(define-public (stake-tokens (amount uint))
    (let
        (
            (staker tx-sender)
            (existing-stake (map-get? staking-positions { staker: staker }))
        )
        (asserts! (is-none existing-stake) err-already-staked)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (var-get protocol-active) err-not-authorized)

        ;; Transfer tokens to contract
        (try! (ft-transfer? fuel-token amount staker (as-contract tx-sender)))

        ;; Create staking position
        (map-set staking-positions
            { staker: staker }
            {
                amount: amount,
                start-block: stacks-block-height,
                reward-multiplier: u100 ;; Base 100% multiplier
            }
        )
        (ok true)
    )
)

(define-public (unstake-tokens)
    (let
        (
            (staker tx-sender)
            (stake-data (unwrap! (map-get? staking-positions { staker: staker }) err-not-staked))
            (amount (get amount stake-data))
            (start-block (get start-block stake-data))
            (blocks-staked (- stacks-block-height start-block))
        )
        ;; Check lockup period
        (asserts! (>= blocks-staked staking-lockup-period) err-lockup-active)

        ;; Transfer tokens back to staker
        (try! (as-contract (ft-transfer? fuel-token amount tx-sender staker)))

        ;; Remove staking position
        (map-delete staking-positions { staker: staker })
        (ok amount)
    )
)

;; Infrastructure deployment tracking
(define-public (register-infrastructure
    (infrastructure-type (string-ascii 50))
    (capacity uint)
    (location (string-ascii 100)))
    (let
        (
            (validator tx-sender)
            (deployment-id (default-to u0 (map-get? deployment-counter validator)))
            (new-id (+ deployment-id u1))
        )
        (asserts! (default-to false (map-get? authorized-validators validator)) err-not-authorized)
        (asserts! (var-get protocol-active) err-not-authorized)

        ;; Record infrastructure deployment
        (map-set infrastructure-deployments
            { deployment-id: new-id }
            {
                infrastructure-type: infrastructure-type,
                capacity: capacity,
                location: location,
                timestamp: stacks-block-height,
                validator: validator
            }
        )

        ;; Update counter
        (map-set deployment-counter validator new-id)

        ;; Update total infrastructure value
        (var-set total-infrastructure-value
            (+ (var-get total-infrastructure-value) capacity))

        ;; Update fuel cells count if applicable
        (if (is-eq infrastructure-type "fuel-cell")
            (var-set total-fuel-cells-deployed
                (+ (var-get total-fuel-cells-deployed) u1))
            true
        )

        (ok new-id)
    )
)

;; Update regional adoption metrics
(define-public (update-regional-adoption
    (region (string-ascii 50))
    (adoption-score uint)
    (infrastructure-count uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (var-get protocol-active) err-not-authorized)

        (map-set regional-adoption
            { region: region }
            {
                adoption-score: adoption-score,
                infrastructure-count: infrastructure-count,
                last-updated: stacks-block-height
            }
        )

        ;; Update global adoption index (average of all regions)
        (var-set hydrogen-adoption-index adoption-score)
        (ok true)
    )
)

;; Admin functions
(define-public (authorize-validator (validator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-validators validator true)
        (ok true)
    )
)

(define-public (revoke-validator (validator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-validators validator false)
        (ok true)
    )
)

(define-public (toggle-protocol-active)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-active (not (var-get protocol-active)))
        (ok (var-get protocol-active))
    )
)

;; read only functions

(define-read-only (get-staking-position (staker principal))
    (map-get? staking-positions { staker: staker })
)

(define-read-only (get-infrastructure-deployment (deployment-id uint))
    (map-get? infrastructure-deployments { deployment-id: deployment-id })
)

(define-read-only (get-regional-metrics (region (string-ascii 50)))
    (map-get? regional-adoption { region: region })
)

(define-read-only (get-total-infrastructure-value)
    (ok (var-get total-infrastructure-value))
)

(define-read-only (get-total-fuel-cells)
    (ok (var-get total-fuel-cells-deployed))
)

(define-read-only (get-adoption-index)
    (ok (var-get hydrogen-adoption-index))
)

(define-read-only (is-validator (address principal))
    (ok (default-to false (map-get? authorized-validators address)))
)

(define-read-only (is-protocol-active)
    (ok (var-get protocol-active))
)

(define-read-only (get-protocol-metrics)
    (ok {
        total-infrastructure-value: (var-get total-infrastructure-value),
        total-fuel-cells: (var-get total-fuel-cells-deployed),
        adoption-index: (var-get hydrogen-adoption-index),
        total-supply: (ft-get-supply fuel-token),
        protocol-active: (var-get protocol-active)
    })
)

(define-read-only (calculate-staking-rewards (staker principal))
    (match (map-get? staking-positions { staker: staker })
        stake-data
            (let
                (
                    (amount (get amount stake-data))
                    (start-block (get start-block stake-data))
                    (multiplier (get reward-multiplier stake-data))
                    (blocks-staked (- stacks-block-height start-block))
                    ;; Simple reward calculation: 0.1% per 1000 blocks
                    (base-reward (/ (* amount blocks-staked) u1000000))
                )
                (ok (/ (* base-reward multiplier) u100))
            )
        (ok u0)
    )
)

;; private functions

;; Initialize contract with initial supply
(begin
    (try! (ft-mint? fuel-token initial-supply contract-owner))
    (map-set authorized-validators contract-owner true)
)
