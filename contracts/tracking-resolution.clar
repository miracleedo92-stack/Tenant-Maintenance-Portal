;; tracking-resolution
;; Track status, contractor assignment, completion timeline

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-status (err u203))
(define-constant err-already-assigned (err u204))
(define-constant err-not-completed (err u205))
(define-constant err-already-verified (err u206))

;; Data Variables
(define-data-var total-assignments uint u0)
(define-data-var total-completed uint u0)
(define-data-var total-verified uint u0)
(define-data-var avg-completion-time uint u0)

;; Data Maps
(define-map request-tracking
  { request-id: uint }
  {
    status: (string-ascii 20),
    assigned-contractor: (optional principal),
    assigned-at: (optional uint),
    started-at: (optional uint),
    estimated-completion: (optional uint),
    completed-at: (optional uint),
    verified-at: (optional uint),
    verified-by: (optional principal),
    is-completed: bool,
    is-verified: bool
  }
)

(define-map contractor-assignments
  { contractor: principal, request-id: uint }
  {
    assigned-at: uint,
    accepted: bool,
    status: (string-ascii 20)
  }
)

(define-map progress-updates
  { request-id: uint, update-id: uint }
  {
    updated-by: principal,
    status: (string-ascii 20),
    notes: (string-utf8 500),
    photo-hash: (optional (string-ascii 100)),
    percentage-complete: uint,
    timestamp: uint
  }
)

(define-map completion-reports
  { request-id: uint }
  {
    completed-by: principal,
    work-performed: (string-utf8 500),
    materials-used: (optional (string-utf8 300)),
    completion-photos: (list 5 (string-ascii 100)),
    actual-hours: uint,
    completed-at: uint
  }
)

(define-map verification-records
  { request-id: uint }
  {
    verified-by: principal,
    rating: uint,
    feedback: (string-utf8 500),
    issues-remaining: bool,
    follow-up-needed: bool,
    verified-at: uint
  }
)

(define-map contractor-statistics
  { contractor: principal }
  {
    total-assignments: uint,
    completed-assignments: uint,
    avg-rating: uint,
    total-hours: uint,
    on-time-completion: uint
  }
)

(define-map timeline-tracking
  { request-id: uint }
  {
    response-time: (optional uint),
    resolution-time: (optional uint),
    total-updates: uint,
    last-update: uint
  }
)

;; Private Functions

(define-private (update-contractor-stats (contractor principal) (completed bool) (rating uint))
  (let
    (
      (stats (default-to
        { total-assignments: u0, completed-assignments: u0, avg-rating: u0,
          total-hours: u0, on-time-completion: u0 }
        (map-get? contractor-statistics { contractor: contractor })
      ))
      (new-completed (if completed (+ (get completed-assignments stats) u1) (get completed-assignments stats)))
      (total-ratings (* (get avg-rating stats) (get completed-assignments stats)))
      (new-avg (if completed
        (/ (+ total-ratings rating) new-completed)
        (get avg-rating stats)
      ))
    )
    (map-set contractor-statistics
      { contractor: contractor }
      {
        total-assignments: (+ (get total-assignments stats) u1),
        completed-assignments: new-completed,
        avg-rating: new-avg,
        total-hours: (get total-hours stats),
        on-time-completion: (get on-time-completion stats)
      }
    )
    (ok true)
  )
)

;; Public Functions

;; Assign contractor to request
(define-public (assign-contractor
  (request-id uint)
  (contractor principal)
  (estimated-completion uint)
  )
  (let
    (
      (tracking (map-get? request-tracking { request-id: request-id }))
    )
    (asserts!
      (or
        (is-none tracking)
        (is-none (get assigned-contractor (unwrap-panic tracking)))
      )
      err-already-assigned
    )
    (map-set request-tracking
      { request-id: request-id }
      {
        status: "assigned",
        assigned-contractor: (some contractor),
        assigned-at: (some stacks-block-height),
        started-at: none,
        estimated-completion: (some estimated-completion),
        completed-at: none,
        verified-at: none,
        verified-by: none,
        is-completed: false,
        is-verified: false
      }
    )
    (map-set contractor-assignments
      { contractor: contractor, request-id: request-id }
      {
        assigned-at: stacks-block-height,
        accepted: false,
        status: "assigned"
      }
    )
    (map-set timeline-tracking
      { request-id: request-id }
      {
        response-time: (some stacks-block-height),
        resolution-time: none,
        total-updates: u0,
        last-update: stacks-block-height
      }
    )
    (var-set total-assignments (+ (var-get total-assignments) u1))
    (unwrap-panic (update-contractor-stats contractor false u0))
    (ok true)
  )
)

;; Contractor accepts assignment
(define-public (accept-assignment (request-id uint))
  (let
    (
      (assignment (unwrap! (map-get? contractor-assignments { contractor: tx-sender, request-id: request-id }) err-not-found))
      (tracking (unwrap! (map-get? request-tracking { request-id: request-id }) err-not-found))
    )
    (asserts! (is-eq (some tx-sender) (get assigned-contractor tracking)) err-unauthorized)
    (map-set contractor-assignments
      { contractor: tx-sender, request-id: request-id }
      (merge assignment { accepted: true, status: "accepted" })
    )
    (map-set request-tracking
      { request-id: request-id }
      (merge tracking { status: "accepted", started-at: (some stacks-block-height) })
    )
    (ok true)
  )
)

;; Update progress
(define-public (update-progress
  (request-id uint)
  (update-id uint)
  (status (string-ascii 20))
  (notes (string-utf8 500))
  (photo-hash (optional (string-ascii 100)))
  (percentage-complete uint)
  )
  (let
    (
      (tracking (unwrap! (map-get? request-tracking { request-id: request-id }) err-not-found))
      (timeline (unwrap! (map-get? timeline-tracking { request-id: request-id }) err-not-found))
    )
    (asserts! (is-eq (some tx-sender) (get assigned-contractor tracking)) err-unauthorized)
    (asserts! (<= percentage-complete u100) err-invalid-status)
    (map-set progress-updates
      { request-id: request-id, update-id: update-id }
      {
        updated-by: tx-sender,
        status: status,
        notes: notes,
        photo-hash: photo-hash,
        percentage-complete: percentage-complete,
        timestamp: stacks-block-height
      }
    )
    (map-set request-tracking
      { request-id: request-id }
      (merge tracking { status: status })
    )
    (map-set timeline-tracking
      { request-id: request-id }
      (merge timeline {
        total-updates: (+ (get total-updates timeline) u1),
        last-update: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Submit completion report
(define-public (submit-completion
  (request-id uint)
  (work-performed (string-utf8 500))
  (materials-used (optional (string-utf8 300)))
  (completion-photos (list 5 (string-ascii 100)))
  (actual-hours uint)
  )
  (let
    (
      (tracking (unwrap! (map-get? request-tracking { request-id: request-id }) err-not-found))
      (timeline (unwrap! (map-get? timeline-tracking { request-id: request-id }) err-not-found))
    )
    (asserts! (is-eq (some tx-sender) (get assigned-contractor tracking)) err-unauthorized)
    (asserts! (not (get is-completed tracking)) err-invalid-status)
    (map-set completion-reports
      { request-id: request-id }
      {
        completed-by: tx-sender,
        work-performed: work-performed,
        materials-used: materials-used,
        completion-photos: completion-photos,
        actual-hours: actual-hours,
        completed-at: stacks-block-height
      }
    )
    (map-set request-tracking
      { request-id: request-id }
      (merge tracking {
        status: "completed",
        completed-at: (some stacks-block-height),
        is-completed: true
      })
    )
    (map-set timeline-tracking
      { request-id: request-id }
      (merge timeline {
        resolution-time: (some (- stacks-block-height (unwrap-panic (get response-time timeline))))
      })
    )
    (var-set total-completed (+ (var-get total-completed) u1))
    (ok true)
  )
)

;; Verify completed work
(define-public (verify-completion
  (request-id uint)
  (rating uint)
  (feedback (string-utf8 500))
  (issues-remaining bool)
  (follow-up-needed bool)
  )
  (let
    (
      (tracking (unwrap! (map-get? request-tracking { request-id: request-id }) err-not-found))
    )
    (asserts! (get is-completed tracking) err-not-completed)
    (asserts! (not (get is-verified tracking)) err-already-verified)
    (asserts! (<= rating u5) err-invalid-status)
    (map-set verification-records
      { request-id: request-id }
      {
        verified-by: tx-sender,
        rating: rating,
        feedback: feedback,
        issues-remaining: issues-remaining,
        follow-up-needed: follow-up-needed,
        verified-at: stacks-block-height
      }
    )
    (map-set request-tracking
      { request-id: request-id }
      (merge tracking {
        verified-at: (some stacks-block-height),
        verified-by: (some tx-sender),
        is-verified: true
      })
    )
    (match (get assigned-contractor tracking)
      contractor (unwrap-panic (update-contractor-stats contractor true rating))
      false
    )
    (var-set total-verified (+ (var-get total-verified) u1))
    (ok true)
  )
)

;; Update status (landlord override)
(define-public (update-status (request-id uint) (new-status (string-ascii 20)))
  (let
    (
      (tracking (unwrap! (map-get? request-tracking { request-id: request-id }) err-not-found))
    )
    (ok (map-set request-tracking
      { request-id: request-id }
      (merge tracking { status: new-status })
    ))
  )
)

;; Read-only Functions

;; Get request tracking
(define-read-only (get-tracking (request-id uint))
  (map-get? request-tracking { request-id: request-id })
)

;; Get contractor assignment
(define-read-only (get-assignment (contractor principal) (request-id uint))
  (map-get? contractor-assignments { contractor: contractor, request-id: request-id })
)

;; Get progress update
(define-read-only (get-progress (request-id uint) (update-id uint))
  (map-get? progress-updates { request-id: request-id, update-id: update-id })
)

;; Get completion report
(define-read-only (get-completion-report (request-id uint))
  (map-get? completion-reports { request-id: request-id })
)

;; Get verification record
(define-read-only (get-verification (request-id uint))
  (map-get? verification-records { request-id: request-id })
)

;; Get contractor statistics
(define-read-only (get-contractor-stats (contractor principal))
  (map-get? contractor-statistics { contractor: contractor })
)

;; Get timeline
(define-read-only (get-timeline (request-id uint))
  (map-get? timeline-tracking { request-id: request-id })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-assignments: (var-get total-assignments),
    total-completed: (var-get total-completed),
    total-verified: (var-get total-verified),
    completion-rate: (if (> (var-get total-assignments) u0)
      (/ (* (var-get total-completed) u100) (var-get total-assignments))
      u0
    )
  }
)

;; Check if request is completed
(define-read-only (is-completed (request-id uint))
  (match (map-get? request-tracking { request-id: request-id })
    tracking (get is-completed tracking)
    false
  )
)

;; Check if request is verified
(define-read-only (is-verified (request-id uint))
  (match (map-get? request-tracking { request-id: request-id })
    tracking (get is-verified tracking)
    false
  )
)

;; title: tracking-resolution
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

