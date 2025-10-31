;; request-submission
;; Submit issues with photos, urgency level, and location

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-urgency (err u103))
(define-constant err-already-cancelled (err u104))
(define-constant err-invalid-status (err u105))

;; Data Variables
(define-data-var request-nonce uint u0)
(define-data-var total-requests uint u0)
(define-data-var total-emergency uint u0)
(define-data-var total-cancelled uint u0)

;; Data Maps
(define-map maintenance-requests
  { request-id: uint }
  {
    tenant: principal,
    property-id: (string-ascii 50),
    unit-location: (string-ascii 100),
    category: (string-ascii 50),
    title: (string-ascii 100),
    description: (string-utf8 500),
    urgency-level: (string-ascii 20),
    photo-hash: (optional (string-ascii 100)),
    additional-photos: (list 5 (string-ascii 100)),
    status: (string-ascii 20),
    submitted-at: uint,
    is-active: bool,
    landlord: (optional principal)
  }
)

(define-map property-landlords
  { property-id: (string-ascii 50) }
  { landlord: principal, registered-at: uint }
)

(define-map tenant-requests
  { tenant: principal, request-id: uint }
  { submitted-at: uint }
)

(define-map request-updates
  { request-id: uint, update-id: uint }
  {
    updated-by: principal,
    update-type: (string-ascii 50),
    notes: (string-utf8 300),
    timestamp: uint
  }
)

(define-map request-photos
  { request-id: uint, photo-id: uint }
  {
    photo-hash: (string-ascii 100),
    uploaded-by: principal,
    description: (optional (string-ascii 200)),
    uploaded-at: uint
  }
)

(define-map tenant-statistics
  { tenant: principal }
  {
    total-requests: uint,
    active-requests: uint,
    completed-requests: uint,
    cancelled-requests: uint,
    avg-resolution-time: uint
  }
)

(define-map property-statistics
  { property-id: (string-ascii 50) }
  {
    total-requests: uint,
    active-requests: uint,
    emergency-requests: uint,
    avg-response-time: uint
  }
)

;; Private Functions

(define-private (is-request-tenant (request-id uint) (user principal))
  (match (map-get? maintenance-requests { request-id: request-id })
    request (is-eq (get tenant request) user)
    false
  )
)

(define-private (is-property-landlord (property-id (string-ascii 50)) (user principal))
  (match (map-get? property-landlords { property-id: property-id })
    property (is-eq (get landlord property) user)
    false
  )
)

(define-private (update-tenant-stats (tenant principal) (increment-active bool))
  (let
    (
      (stats (default-to
        { total-requests: u0, active-requests: u0, completed-requests: u0,
          cancelled-requests: u0, avg-resolution-time: u0 }
        (map-get? tenant-statistics { tenant: tenant })
      ))
    )
    (map-set tenant-statistics
      { tenant: tenant }
      {
        total-requests: (+ (get total-requests stats) u1),
        active-requests: (if increment-active
          (+ (get active-requests stats) u1)
          (get active-requests stats)
        ),
        completed-requests: (get completed-requests stats),
        cancelled-requests: (get cancelled-requests stats),
        avg-resolution-time: (get avg-resolution-time stats)
      }
    )
    (ok true)
  )
)

;; Public Functions

;; Register property landlord
(define-public (register-property-landlord (property-id (string-ascii 50)))
  (begin
    (map-set property-landlords
      { property-id: property-id }
      { landlord: tx-sender, registered-at: stacks-block-height }
    )
    (map-set property-statistics
      { property-id: property-id }
      { total-requests: u0, active-requests: u0, emergency-requests: u0, avg-response-time: u0 }
    )
    (ok true)
  )
)

;; Submit maintenance request
(define-public (submit-request
  (property-id (string-ascii 50))
  (unit-location (string-ascii 100))
  (category (string-ascii 50))
  (title (string-ascii 100))
  (description (string-utf8 500))
  (urgency-level (string-ascii 20))
  (photo-hash (optional (string-ascii 100)))
  )
  (let
    (
      (request-id (+ (var-get request-nonce) u1))
      (landlord-info (map-get? property-landlords { property-id: property-id }))
    )
    (asserts!
      (or
        (is-eq urgency-level "low")
        (is-eq urgency-level "medium")
        (is-eq urgency-level "high")
        (is-eq urgency-level "emergency")
      )
      err-invalid-urgency
    )
    (var-set request-nonce request-id)
    (var-set total-requests (+ (var-get total-requests) u1))
    (if (is-eq urgency-level "emergency")
      (var-set total-emergency (+ (var-get total-emergency) u1))
      true
    )
    (map-set maintenance-requests
      { request-id: request-id }
      {
        tenant: tx-sender,
        property-id: property-id,
        unit-location: unit-location,
        category: category,
        title: title,
        description: description,
        urgency-level: urgency-level,
        photo-hash: photo-hash,
        additional-photos: (list),
        status: "submitted",
        submitted-at: stacks-block-height,
        is-active: true,
        landlord: (match landlord-info
          info (some (get landlord info))
          none
        )
      }
    )
    (map-set tenant-requests
      { tenant: tx-sender, request-id: request-id }
      { submitted-at: stacks-block-height }
    )
    (unwrap-panic (update-tenant-stats tx-sender true))
    (ok request-id)
  )
)

;; Add photo to request
(define-public (add-photo
  (request-id uint)
  (photo-id uint)
  (photo-hash (string-ascii 100))
  (description (optional (string-ascii 200)))
  )
  (let
    (
      (request (unwrap! (map-get? maintenance-requests { request-id: request-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get tenant request)) err-unauthorized)
    (map-set request-photos
      { request-id: request-id, photo-id: photo-id }
      {
        photo-hash: photo-hash,
        uploaded-by: tx-sender,
        description: description,
        uploaded-at: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Update request urgency
(define-public (update-urgency (request-id uint) (new-urgency (string-ascii 20)))
  (let
    (
      (request (unwrap! (map-get? maintenance-requests { request-id: request-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get tenant request)) err-unauthorized)
    (asserts! (get is-active request) err-invalid-status)
    (asserts!
      (or
        (is-eq new-urgency "low")
        (is-eq new-urgency "medium")
        (is-eq new-urgency "high")
        (is-eq new-urgency "emergency")
      )
      err-invalid-urgency
    )
    (ok (map-set maintenance-requests
      { request-id: request-id }
      (merge request { urgency-level: new-urgency })
    ))
  )
)

;; Add update to request
(define-public (add-update
  (request-id uint)
  (update-id uint)
  (update-type (string-ascii 50))
  (notes (string-utf8 300))
  )
  (let
    (
      (request (unwrap! (map-get? maintenance-requests { request-id: request-id }) err-not-found))
    )
    (asserts!
      (or
        (is-eq tx-sender (get tenant request))
        (match (get landlord request)
          landlord (is-eq tx-sender landlord)
          false
        )
      )
      err-unauthorized
    )
    (ok (map-set request-updates
      { request-id: request-id, update-id: update-id }
      {
        updated-by: tx-sender,
        update-type: update-type,
        notes: notes,
        timestamp: stacks-block-height
      }
    ))
  )
)

;; Cancel request
(define-public (cancel-request (request-id uint) (reason (string-utf8 200)))
  (let
    (
      (request (unwrap! (map-get? maintenance-requests { request-id: request-id }) err-not-found))
      (stats (unwrap! (map-get? tenant-statistics { tenant: tx-sender }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get tenant request)) err-unauthorized)
    (asserts! (get is-active request) err-already-cancelled)
    (map-set maintenance-requests
      { request-id: request-id }
      (merge request { status: "cancelled", is-active: false })
    )
    (map-set tenant-statistics
      { tenant: tx-sender }
      (merge stats {
        active-requests: (- (get active-requests stats) u1),
        cancelled-requests: (+ (get cancelled-requests stats) u1)
      })
    )
    (var-set total-cancelled (+ (var-get total-cancelled) u1))
    (ok true)
  )
)

;; Update request status (landlord only)
(define-public (update-request-status (request-id uint) (new-status (string-ascii 20)))
  (let
    (
      (request (unwrap! (map-get? maintenance-requests { request-id: request-id }) err-not-found))
    )
    (asserts!
      (match (get landlord request)
        landlord (is-eq tx-sender landlord)
        false
      )
      err-unauthorized
    )
    (ok (map-set maintenance-requests
      { request-id: request-id }
      (merge request { status: new-status })
    ))
  )
)

;; Read-only Functions

;; Get request details
(define-read-only (get-request (request-id uint))
  (map-get? maintenance-requests { request-id: request-id })
)

;; Get request photo
(define-read-only (get-photo (request-id uint) (photo-id uint))
  (map-get? request-photos { request-id: request-id, photo-id: photo-id })
)

;; Get request update
(define-read-only (get-update (request-id uint) (update-id uint))
  (map-get? request-updates { request-id: request-id, update-id: update-id })
)

;; Get tenant statistics
(define-read-only (get-tenant-stats (tenant principal))
  (map-get? tenant-statistics { tenant: tenant })
)

;; Get property statistics
(define-read-only (get-property-stats (property-id (string-ascii 50)))
  (map-get? property-statistics { property-id: property-id })
)

;; Get property landlord
(define-read-only (get-property-landlord (property-id (string-ascii 50)))
  (map-get? property-landlords { property-id: property-id })
)

;; Check if user is request tenant
(define-read-only (is-tenant (request-id uint) (user principal))
  (is-request-tenant request-id user)
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-requests: (var-get total-requests),
    total-emergency: (var-get total-emergency),
    total-cancelled: (var-get total-cancelled),
    active-requests: (- (- (var-get total-requests) (var-get total-cancelled)) u0)
  }
)

;; Check if request is active
(define-read-only (is-request-active (request-id uint))
  (match (map-get? maintenance-requests { request-id: request-id })
    request (get is-active request)
    false
  )
)

;; title: request-submission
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

