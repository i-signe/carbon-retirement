;; title: carbon-retirement
;; version: 1.0.0
;; summary: A smart contract for permanently retiring carbon credits with transparent proof of environmental impact
;; description: This contract enables organizations and individuals to retire carbon credits,
;;              creating an immutable record of their environmental commitment on the blockchain.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-credit-type (err u105))

;; data vars
(define-data-var total-credits-retired uint u0)
(define-data-var retirement-id-nonce uint u0)
(define-data-var contract-paused bool false)

;; data maps
;; Map to store individual retirement records
(define-map retirements
    { retirement-id: uint }
    {
        beneficiary: principal,
        amount: uint,
        credit-type: (string-ascii 50),
        project-name: (string-ascii 100),
        vintage-year: uint,
        serial-number: (string-ascii 100),
        timestamp: uint,
        retired-by: principal
    }
)

;; Map to track total retirements by principal
(define-map user-retirements
    { user: principal }
    { total-retired: uint, retirement-count: uint }
)

;; Map to track retirements by credit type
(define-map credit-type-stats
    { credit-type: (string-ascii 50) }
    { total-retired: uint }
)

;; Map to track authorized verifiers who can validate retirements
(define-map authorized-verifiers
    { verifier: principal }
    { authorized: bool }
)

;; public functions

;; Retire carbon credits
(define-public (retire-credits
    (amount uint)
    (credit-type (string-ascii 50))
    (project-name (string-ascii 100))
    (vintage-year uint)
    (serial-number (string-ascii 100))
    (beneficiary principal))
    (let
        (
            (retirement-id (+ (var-get retirement-id-nonce) u1))
            (current-user-stats (default-to { total-retired: u0, retirement-count: u0 }
                (map-get? user-retirements { user: tx-sender })))
            (current-credit-stats (default-to { total-retired: u0 }
                (map-get? credit-type-stats { credit-type: credit-type })))
        )
        ;; Validate inputs
        (asserts! (not (var-get contract-paused)) err-unauthorized)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Create retirement record
        (map-set retirements
            { retirement-id: retirement-id }
            {
                beneficiary: beneficiary,
                amount: amount,
                credit-type: credit-type,
                project-name: project-name,
                vintage-year: vintage-year,
                serial-number: serial-number,
                timestamp: stacks-block-height,
                retired-by: tx-sender
            }
        )

        ;; Update user statistics
        (map-set user-retirements
            { user: tx-sender }
            {
                total-retired: (+ (get total-retired current-user-stats) amount),
                retirement-count: (+ (get retirement-count current-user-stats) u1)
            }
        )

        ;; Update credit type statistics
        (map-set credit-type-stats
            { credit-type: credit-type }
            { total-retired: (+ (get total-retired current-credit-stats) amount) }
        )

        ;; Update global total
        (var-set total-credits-retired (+ (var-get total-credits-retired) amount))
        (var-set retirement-id-nonce retirement-id)

        (ok retirement-id)
    )
)

;; Batch retire multiple credits in one transaction
(define-public (batch-retire-credits
    (retirements-list (list 10 {
        amount: uint,
        credit-type: (string-ascii 50),
        project-name: (string-ascii 100),
        vintage-year: uint,
        serial-number: (string-ascii 100),
        beneficiary: principal
    })))
    (begin
        (asserts! (not (var-get contract-paused)) err-unauthorized)
        (ok (map process-single-retirement retirements-list))
    )
)

;; Add an authorized verifier (owner only)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-verifiers { verifier: verifier } { authorized: true }))
    )
)

;; Remove an authorized verifier (owner only)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-verifiers { verifier: verifier } { authorized: false }))
    )
)

;; Pause/unpause the contract (owner only)
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set contract-paused paused))
    )
)

;; read only functions

;; Get retirement details by ID
(define-read-only (get-retirement (retirement-id uint))
    (ok (map-get? retirements { retirement-id: retirement-id }))
)

;; Get user retirement statistics
(define-read-only (get-user-stats (user principal))
    (ok (default-to { total-retired: u0, retirement-count: u0 }
        (map-get? user-retirements { user: user })))
)

;; Get credit type statistics
(define-read-only (get-credit-type-stats (credit-type (string-ascii 50)))
    (ok (default-to { total-retired: u0 }
        (map-get? credit-type-stats { credit-type: credit-type })))
)

;; Get total credits retired globally
(define-read-only (get-total-credits-retired)
    (ok (var-get total-credits-retired))
)

;; Get current retirement ID nonce
(define-read-only (get-retirement-id-nonce)
    (ok (var-get retirement-id-nonce))
)

;; Check if a verifier is authorized
(define-read-only (is-verifier-authorized (verifier principal))
    (ok (default-to false
        (get authorized (map-get? authorized-verifiers { verifier: verifier }))))
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions

;; Helper function for batch retirement processing
(define-private (process-single-retirement (retirement-data {
    amount: uint,
    credit-type: (string-ascii 50),
    project-name: (string-ascii 100),
    vintage-year: uint,
    serial-number: (string-ascii 100),
    beneficiary: principal
}))
    (retire-credits
        (get amount retirement-data)
        (get credit-type retirement-data)
        (get project-name retirement-data)
        (get vintage-year retirement-data)
        (get serial-number retirement-data)
        (get beneficiary retirement-data)
    )
)
