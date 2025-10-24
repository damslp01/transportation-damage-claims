(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-status (err u102))
(define-constant err-unauthorized (err u103))

(define-map claims
  { claim-id: uint }
  {
    claimant: principal,
    damage-description: (string-ascii 200),
    damage-amount: uint,
    liability-party: principal,
    status: (string-ascii 20),
    settlement-amount: uint,
    created-at: uint
  }
)

(define-map documentation
  { doc-id: uint }
  {
    claim-id: uint,
    doc-hash: (buff 32),
    uploaded-by: principal,
    timestamp: uint
  }
)

(define-data-var claim-nonce uint u0)
(define-data-var doc-nonce uint u0)

(define-read-only (get-claim (claim-id uint))
  (map-get? claims { claim-id: claim-id })
)

(define-read-only (get-documentation (doc-id uint))
  (map-get? documentation { doc-id: doc-id })
)

(define-public (file-claim (damage-description (string-ascii 200)) (damage-amount uint) (liability-party principal))
  (let
    (
      (claim-id (var-get claim-nonce))
    )
    (map-set claims
      { claim-id: claim-id }
      {
        claimant: tx-sender,
        damage-description: damage-description,
        damage-amount: damage-amount,
        liability-party: liability-party,
        status: "filed",
        settlement-amount: u0,
        created-at: stacks-block-height
      }
    )
    (var-set claim-nonce (+ claim-id u1))
    (ok claim-id)
  )
)

(define-public (upload-documentation (claim-id uint) (doc-hash (buff 32)))
  (let
    (
      (doc-id (var-get doc-nonce))
      (claim (unwrap! (get-claim claim-id) err-not-found))
    )
    (map-set documentation
      { doc-id: doc-id }
      {
        claim-id: claim-id,
        doc-hash: doc-hash,
        uploaded-by: tx-sender,
        timestamp: stacks-block-height
      }
    )
    (var-set doc-nonce (+ doc-id u1))
    (ok doc-id)
  )
)

(define-public (process-settlement (claim-id uint) (settlement-amount uint))
  (let
    (
      (claim (unwrap! (get-claim claim-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set claims
      { claim-id: claim-id }
      (merge claim { status: "settled", settlement-amount: settlement-amount })
    )
    (ok true)
  )
)

(define-public (update-claim-status (claim-id uint) (new-status (string-ascii 20)))
  (let
    (
      (claim (unwrap! (get-claim claim-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set claims
      { claim-id: claim-id }
      (merge claim { status: new-status })
    )
    (ok true)
  )
)


;; title: claims-processor
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

