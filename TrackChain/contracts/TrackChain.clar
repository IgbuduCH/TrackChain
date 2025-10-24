;; TrackChain - Supply Chain Tracking Smart Contract
;; A decentralized supply chain tracker secured by Bitcoin through Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-shipment-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-shipment-exists (err u103))
(define-constant err-invalid-phase (err u104))

;; Data Variables
(define-data-var shipment-sequence uint u0)

;; Shipment Phase Options
(define-constant PHASE-INITIATED u0)
(define-constant PHASE-DISPATCHED u1)
(define-constant PHASE-DELIVERED u2)
(define-constant PHASE-VERIFIED u3)

;; Data Maps
(define-map shipments
    { shipment-id: uint }
    {
        shipment-title: (string-ascii 100),
        sender: principal,
        active-holder: principal,
        phase: uint,
        initiated-at: uint,
        last-updated: uint,
        start-location: (string-ascii 100),
        end-location: (string-ascii 100)
    }
)

(define-map shipment-history
    { shipment-id: uint, record: uint }
    {
        holder: principal,
        phase: uint,
        position: (string-ascii 100),
        recorded-time: uint,
        note: (string-ascii 256)
    }
)

(define-map shipment-record-count
    { shipment-id: uint }
    { records: uint }
)

(define-map verified-delegates
    { delegate: principal, sender: principal }
    { verified: bool }
)

;; Read-only functions
(define-read-only (get-shipment (shipment-id uint))
    (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-record (shipment-id uint) (record uint))
    (map-get? shipment-history { shipment-id: shipment-id, record: record })
)

(define-read-only (get-record-count (shipment-id uint))
    (default-to { records: u0 } (map-get? shipment-record-count { shipment-id: shipment-id }))
)

(define-read-only (is-delegate-verified (delegate principal) (sender principal))
    (default-to false (get verified (map-get? verified-delegates { delegate: delegate, sender: sender })))
)

;; Private functions
(define-private (increment-record-count (shipment-id uint))
    (let
        (
            (existing-records (get records (get-record-count shipment-id)))
            (updated-records (+ existing-records u1))
        )
        (map-set shipment-record-count
            { shipment-id: shipment-id }
            { records: updated-records }
        )
        updated-records
    )
)

;; Public functions
(define-public (initiate-shipment (shipment-title (string-ascii 100)) (start-location (string-ascii 100)) (end-location (string-ascii 100)))
    (let
        (
            (shipment-id (var-get shipment-sequence))
            (current-block stacks-block-height)
        )
        ;; Create shipment
        (map-set shipments
            { shipment-id: shipment-id }
            {
                shipment-title: shipment-title,
                sender: tx-sender,
                active-holder: tx-sender,
                phase: PHASE-INITIATED,
                initiated-at: current-block,
                last-updated: current-block,
                start-location: start-location,
                end-location: end-location
            }
        )
        ;; Initialize record count
        (map-set shipment-record-count
            { shipment-id: shipment-id }
            { records: u0 }
        )
        ;; Record initial history
        (map-set shipment-history
            { shipment-id: shipment-id, record: u0 }
            {
                holder: tx-sender,
                phase: PHASE-INITIATED,
                position: start-location,
                recorded-time: current-block,
                note: "Shipment initiated in system"
            }
        )
        ;; Increment record count
        (increment-record-count shipment-id)
        ;; Increment shipment sequence
        (var-set shipment-sequence (+ shipment-id u1))
        (ok shipment-id)
    )
)

(define-public (update-shipment-phase (shipment-id uint) (updated-phase uint) (position (string-ascii 100)) (note (string-ascii 256)))
    (let
        (
            (shipment-data (unwrap! (get-shipment shipment-id) err-shipment-not-found))
            (next-record (get records (get-record-count shipment-id)))
            (current-block stacks-block-height)
        )
        ;; Check if caller is active holder or verified delegate
        (asserts! (or 
            (is-eq tx-sender (get active-holder shipment-data))
            (is-delegate-verified tx-sender (get sender shipment-data))
        ) err-access-denied)
        
        ;; Validate phase
        (asserts! (<= updated-phase PHASE-VERIFIED) err-invalid-phase)
        
        ;; Update shipment
        (map-set shipments
            { shipment-id: shipment-id }
            (merge shipment-data {
                phase: updated-phase,
                last-updated: current-block
            })
        )
        
        ;; Add record
        (map-set shipment-history
            { shipment-id: shipment-id, record: next-record }
            {
                holder: tx-sender,
                phase: updated-phase,
                position: position,
                recorded-time: current-block,
                note: note
            }
        )
        
        ;; Increment record count
        (increment-record-count shipment-id)
        (ok true)
    )
)

(define-public (handoff-shipment (shipment-id uint) (next-holder principal) (position (string-ascii 100)) (note (string-ascii 256)))
    (let
        (
            (shipment-data (unwrap! (get-shipment shipment-id) err-shipment-not-found))
            (next-record (get records (get-record-count shipment-id)))
            (current-block stacks-block-height)
        )
        ;; Check if caller is active holder or verified delegate
        (asserts! (or 
            (is-eq tx-sender (get active-holder shipment-data))
            (is-delegate-verified tx-sender (get sender shipment-data))
        ) err-access-denied)
        
        ;; Update shipment holder
        (map-set shipments
            { shipment-id: shipment-id }
            (merge shipment-data {
                active-holder: next-holder,
                last-updated: current-block,
                phase: PHASE-DISPATCHED
            })
        )
        
        ;; Add record
        (map-set shipment-history
            { shipment-id: shipment-id, record: next-record }
            {
                holder: next-holder,
                phase: PHASE-DISPATCHED,
                position: position,
                recorded-time: current-block,
                note: note
            }
        )
        
        ;; Increment record count
        (increment-record-count shipment-id)
        (ok true)
    )
)

(define-public (verify-delegate (delegate principal))
    (begin
        (map-set verified-delegates
            { delegate: delegate, sender: tx-sender }
            { verified: true }
        )
        (ok true)
    )
)

(define-public (unverify-delegate (delegate principal))
    (begin
        (map-set verified-delegates
            { delegate: delegate, sender: tx-sender }
            { verified: false }
        )
        (ok true)
    )
)