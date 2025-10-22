;; title: BioAuth
;; version: 1.0.0
;; summary: Biometric security index tracking system
;; description: Tracks facial recognition, fingerprint tech, and behavioral authentication systems
;; This contract manages biometric authentication data and security indices

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-unauthorized (err u104))

;; data vars
;;
(define-data-var total-systems uint u0)
(define-data-var active-systems uint u0)

;; data maps
;;

;; Map to store biometric system details
(define-map biometric-systems
    { system-id: uint }
    {
        owner: principal,
        system-name: (string-ascii 50),
        facial-score: uint,
        fingerprint-score: uint,
        behavioral-score: uint,
        overall-index: uint,
        is-active: bool,
        last-updated: uint
    }
)

;; Map to track user's biometric systems
(define-map user-systems
    { user: principal, system-id: uint }
    { authorized: bool }
)

;; Map for system authentication logs
(define-map auth-logs
    { system-id: uint, log-index: uint }
    {
        auth-type: (string-ascii 20),
        timestamp: uint,
        success: bool
    }
)

;; Track log count per system
(define-map system-log-count
    { system-id: uint }
    { count: uint }
)

;; public functions
;;

;; Register a new biometric authentication system
(define-public (register-system (system-name (string-ascii 50))
                                (facial-score uint)
                                (fingerprint-score uint)
                                (behavioral-score uint))
    (let
        (
            (new-system-id (+ (var-get total-systems) u1))
            (overall-index (calculate-overall-index facial-score fingerprint-score behavioral-score))
        )
        ;; Validate scores (0-100)
        (asserts! (and (<= facial-score u100) (<= fingerprint-score u100) (<= behavioral-score u100)) err-invalid-score)

        ;; Store the new system
        (map-set biometric-systems
            { system-id: new-system-id }
            {
                owner: tx-sender,
                system-name: system-name,
                facial-score: facial-score,
                fingerprint-score: fingerprint-score,
                behavioral-score: behavioral-score,
                overall-index: overall-index,
                is-active: true,
                last-updated: stacks-block-height
            }
        )

        ;; Associate system with owner
        (map-set user-systems
            { user: tx-sender, system-id: new-system-id }
            { authorized: true }
        )

        ;; Initialize log count
        (map-set system-log-count
            { system-id: new-system-id }
            { count: u0 }
        )

        ;; Update counters
        (var-set total-systems new-system-id)
        (var-set active-systems (+ (var-get active-systems) u1))

        (ok new-system-id)
    )
)

;; Update biometric scores for a system
(define-public (update-system-scores (system-id uint)
                                     (facial-score uint)
                                     (fingerprint-score uint)
                                     (behavioral-score uint))
    (let
        (
            (system (unwrap! (map-get? biometric-systems { system-id: system-id }) err-not-found))
            (overall-index (calculate-overall-index facial-score fingerprint-score behavioral-score))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner system)) err-unauthorized)

        ;; Validate scores
        (asserts! (and (<= facial-score u100) (<= fingerprint-score u100) (<= behavioral-score u100)) err-invalid-score)

        ;; Update the system
        (map-set biometric-systems
            { system-id: system-id }
            (merge system {
                facial-score: facial-score,
                fingerprint-score: fingerprint-score,
                behavioral-score: behavioral-score,
                overall-index: overall-index,
                last-updated: stacks-block-height
            })
        )

        (ok true)
    )
)

;; Log an authentication attempt
(define-public (log-authentication (system-id uint)
                                   (auth-type (string-ascii 20))
                                   (success bool))
    (let
        (
            (system (unwrap! (map-get? biometric-systems { system-id: system-id }) err-not-found))
            (log-count-data (default-to { count: u0 } (map-get? system-log-count { system-id: system-id })))
            (new-log-index (+ (get count log-count-data) u1))
        )
        ;; Verify authorization
        (asserts! (is-authorized tx-sender system-id) err-unauthorized)

        ;; Create log entry
        (map-set auth-logs
            { system-id: system-id, log-index: new-log-index }
            {
                auth-type: auth-type,
                timestamp: stacks-block-height,
                success: success
            }
        )

        ;; Update log count
        (map-set system-log-count
            { system-id: system-id }
            { count: new-log-index }
        )

        (ok new-log-index)
    )
)

;; Toggle system active status
(define-public (toggle-system-status (system-id uint))
    (let
        (
            (system (unwrap! (map-get? biometric-systems { system-id: system-id }) err-not-found))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner system)) err-unauthorized)

        ;; Update active status
        (map-set biometric-systems
            { system-id: system-id }
            (merge system {
                is-active: (not (get is-active system)),
                last-updated: stacks-block-height
            })
        )

        ;; Update active systems counter
        (if (get is-active system)
            (var-set active-systems (- (var-get active-systems) u1))
            (var-set active-systems (+ (var-get active-systems) u1))
        )

        (ok (not (get is-active system)))
    )
)

;; Grant authorization to another user
(define-public (grant-authorization (system-id uint) (user principal))
    (let
        (
            (system (unwrap! (map-get? biometric-systems { system-id: system-id }) err-not-found))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner system)) err-unauthorized)

        ;; Grant authorization
        (map-set user-systems
            { user: user, system-id: system-id }
            { authorized: true }
        )

        (ok true)
    )
)

;; Revoke authorization from a user
(define-public (revoke-authorization (system-id uint) (user principal))
    (let
        (
            (system (unwrap! (map-get? biometric-systems { system-id: system-id }) err-not-found))
        )
        ;; Verify ownership
        (asserts! (is-eq tx-sender (get owner system)) err-unauthorized)

        ;; Prevent owner from revoking their own access
        (asserts! (not (is-eq user tx-sender)) err-unauthorized)

        ;; Revoke authorization
        (map-set user-systems
            { user: user, system-id: system-id }
            { authorized: false }
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get biometric system details
(define-read-only (get-system (system-id uint))
    (map-get? biometric-systems { system-id: system-id })
)

;; Get authentication log entry
(define-read-only (get-auth-log (system-id uint) (log-index uint))
    (map-get? auth-logs { system-id: system-id, log-index: log-index })
)

;; Get total log count for a system
(define-read-only (get-log-count (system-id uint))
    (default-to { count: u0 } (map-get? system-log-count { system-id: system-id }))
)

;; Check if user is authorized for a system
(define-read-only (is-authorized (user principal) (system-id uint))
    (match (map-get? user-systems { user: user, system-id: system-id })
        auth-data (get authorized auth-data)
        false
    )
)

;; Get total systems count
(define-read-only (get-total-systems)
    (ok (var-get total-systems))
)

;; Get active systems count
(define-read-only (get-active-systems)
    (ok (var-get active-systems))
)

;; Get overall security index for a system
(define-read-only (get-security-index (system-id uint))
    (match (map-get? biometric-systems { system-id: system-id })
        system (ok (get overall-index system))
        err-not-found
    )
)

;; Calculate security level based on overall index
(define-read-only (get-security-level (system-id uint))
    (match (map-get? biometric-systems { system-id: system-id })
        system
            (let ((index (get overall-index system)))
                (ok
                    (if (>= index u90)
                        "critical"
                        (if (>= index u70)
                            "high"
                            (if (>= index u50)
                                "medium"
                                "low"
                            )
                        )
                    )
                )
            )
        err-not-found
    )
)

;; private functions
;;

;; Calculate overall security index from individual scores (average)
(define-private (calculate-overall-index (facial uint) (fingerprint uint) (behavioral uint))
    (/ (+ (+ facial fingerprint) behavioral) u3)
)
