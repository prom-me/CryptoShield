;; title: CryptoShield
;; version: 1.0.0
;; summary: Post-quantum cryptography protocol for tracking quantum-resistant encryption adoption
;; description: A smart contract that tracks quantum-resistant encryption adoption,
;;              security tech migration progress, and crypto infrastructure evolution
;;              across organizations and systems.

;; ========================================
;; TRAITS
;; ========================================

;; ========================================
;; CONSTANTS
;; ========================================

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-REGISTERED (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-INVALID-ALGORITHM (err u104))
(define-constant ERR-MIGRATION-IN-PROGRESS (err u105))
(define-constant ERR-INVALID-SCORE (err u106))

;; Migration status constants
(define-constant STATUS-NOT-STARTED u0)
(define-constant STATUS-PLANNING u1)
(define-constant STATUS-IN-PROGRESS u2)
(define-constant STATUS-TESTING u3)
(define-constant STATUS-COMPLETED u4)

;; Quantum-resistant algorithm types (NIST PQC standards)
(define-constant ALGO-CRYSTALS-KYBER u1)      ;; Key encapsulation
(define-constant ALGO-CRYSTALS-DILITHIUM u2)  ;; Digital signatures
(define-constant ALGO-FALCON u3)               ;; Digital signatures
(define-constant ALGO-SPHINCS-PLUS u4)         ;; Hash-based signatures

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; ========================================
;; DATA VARIABLES
;; ========================================

;; Global statistics
(define-data-var total-organizations uint u0)
(define-data-var total-systems uint u0)
(define-data-var total-migrations-completed uint u0)
(define-data-var protocol-version uint u1)

;; ========================================
;; DATA MAPS
;; ========================================

;; Organization registry - tracks entities adopting PQC
(define-map organizations
    principal
    {
        name: (string-ascii 64),
        registered-at: uint,
        total-systems: uint,
        migration-score: uint,  ;; 0-100 percentage of systems migrated
        is-active: bool
    }
)

;; System registry - tracks individual systems/infrastructure
(define-map systems
    { org: principal, system-id: uint }
    {
        name: (string-ascii 64),
        description: (string-ascii 256),
        current-algorithm: uint,
        target-algorithm: uint,
        migration-status: uint,
        security-level: uint,  ;; 1-5 scale
        registered-at: uint,
        last-updated: uint
    }
)

;; Migration records - tracks migration history
(define-map migration-records
    { org: principal, system-id: uint, record-id: uint }
    {
        from-algorithm: uint,
        to-algorithm: uint,
        started-at: uint,
        completed-at: uint,
        notes: (string-ascii 256)
    }
)

;; Organization system counter
(define-map org-system-counter
    principal
    uint
)

;; Organization migration record counter
(define-map org-migration-counter
    { org: principal, system-id: uint }
    uint
)

;; Algorithm adoption statistics
(define-map algorithm-adoption
    uint
    {
        total-systems: uint,
        active-migrations: uint
    }
)

;; Authorized administrators per organization
(define-map org-admins
    { org: principal, admin: principal }
    bool
)

;; ========================================
;; PRIVATE FUNCTIONS
;; ========================================

;; Check if caller is organization owner or admin
(define-private (is-org-authorized (org principal))
    (or
        (is-eq tx-sender org)
        (default-to false (map-get? org-admins { org: org, admin: tx-sender }))
    )
)

;; Validate migration status
(define-private (is-valid-status (status uint))
    (and (>= status STATUS-NOT-STARTED) (<= status STATUS-COMPLETED))
)

;; Validate algorithm type
(define-private (is-valid-algorithm (algo uint))
    (and (>= algo ALGO-CRYSTALS-KYBER) (<= algo ALGO-SPHINCS-PLUS))
)

;; Get algorithm name
(define-private (get-algorithm-name (algo uint))
    (if (is-eq algo ALGO-CRYSTALS-KYBER)
        "CRYSTALS-Kyber"
        (if (is-eq algo ALGO-CRYSTALS-DILITHIUM)
            "CRYSTALS-Dilithium"
            (if (is-eq algo ALGO-FALCON)
                "FALCON"
                (if (is-eq algo ALGO-SPHINCS-PLUS)
                    "SPHINCS+"
                    "Unknown"
                )
            )
        )
    )
)

;; Update algorithm adoption stats
(define-private (increment-algorithm-adoption (algo uint))
    (let (
        (current-stats (default-to { total-systems: u0, active-migrations: u0 }
                        (map-get? algorithm-adoption algo)))
    )
        (map-set algorithm-adoption algo {
            total-systems: (+ (get total-systems current-stats) u1),
            active-migrations: (get active-migrations current-stats)
        })
    )
)

;; ========================================
;; PUBLIC FUNCTIONS
;; ========================================

;; Register a new organization
(define-public (register-organization (name (string-ascii 64)))
    (let (
        (existing (map-get? organizations tx-sender))
    )
        (asserts! (is-none existing) ERR-ALREADY-REGISTERED)
        (map-set organizations tx-sender {
            name: name,
            registered-at: stacks-block-height,
            total-systems: u0,
            migration-score: u0,
            is-active: true
        })
        (map-set org-system-counter tx-sender u0)
        (var-set total-organizations (+ (var-get total-organizations) u1))
        (ok true)
    )
)

;; Add an admin to organization
(define-public (add-org-admin (admin principal))
    (let (
        (org-data (map-get? organizations tx-sender))
    )
        (asserts! (is-some org-data) ERR-NOT-FOUND)
        (map-set org-admins { org: tx-sender, admin: admin } true)
        (ok true)
    )
)

;; Remove an admin from organization
(define-public (remove-org-admin (admin principal))
    (let (
        (org-data (map-get? organizations tx-sender))
    )
        (asserts! (is-some org-data) ERR-NOT-FOUND)
        (map-delete org-admins { org: tx-sender, admin: admin })
        (ok true)
    )
)

;; Register a new system for an organization
(define-public (register-system
    (org principal)
    (name (string-ascii 64))
    (description (string-ascii 256))
    (current-algorithm uint)
    (target-algorithm uint)
    (security-level uint)
)
    (let (
        (org-data (unwrap! (map-get? organizations org) ERR-NOT-FOUND))
        (current-count (default-to u0 (map-get? org-system-counter org)))
        (new-system-id (+ current-count u1))
    )
        (asserts! (is-org-authorized org) ERR-NOT-AUTHORIZED)
        (asserts! (is-valid-algorithm target-algorithm) ERR-INVALID-ALGORITHM)
        (asserts! (and (>= security-level u1) (<= security-level u5)) ERR-INVALID-SCORE)

        (map-set systems { org: org, system-id: new-system-id } {
            name: name,
            description: description,
            current-algorithm: current-algorithm,
            target-algorithm: target-algorithm,
            migration-status: STATUS-NOT-STARTED,
            security-level: security-level,
            registered-at: stacks-block-height,
            last-updated: stacks-block-height
        })

        (map-set org-system-counter org new-system-id)
        (map-set org-migration-counter { org: org, system-id: new-system-id } u0)

        ;; Update organization stats
        (map-set organizations org (merge org-data {
            total-systems: (+ (get total-systems org-data) u1)
        }))

        ;; Update global stats
        (var-set total-systems (+ (var-get total-systems) u1))

        ;; Track target algorithm adoption
        (increment-algorithm-adoption target-algorithm)

        (ok new-system-id)
    )
)

;; Update migration status for a system
(define-public (update-migration-status
    (org principal)
    (system-id uint)
    (new-status uint)
    (notes (string-ascii 256))
)
    (let (
        (system-data (unwrap! (map-get? systems { org: org, system-id: system-id }) ERR-NOT-FOUND))
        (org-data (unwrap! (map-get? organizations org) ERR-NOT-FOUND))
        (migration-count (default-to u0 (map-get? org-migration-counter { org: org, system-id: system-id })))
        (new-record-id (+ migration-count u1))
    )
        (asserts! (is-org-authorized org) ERR-NOT-AUTHORIZED)
        (asserts! (is-valid-status new-status) ERR-INVALID-STATUS)

        ;; Update system status
        (map-set systems { org: org, system-id: system-id }
            (merge system-data {
                migration-status: new-status,
                last-updated: stacks-block-height,
                current-algorithm: (if (is-eq new-status STATUS-COMPLETED)
                    (get target-algorithm system-data)
                    (get current-algorithm system-data)
                )
            })
        )

        ;; Create migration record
        (map-set migration-records { org: org, system-id: system-id, record-id: new-record-id } {
            from-algorithm: (get current-algorithm system-data),
            to-algorithm: (get target-algorithm system-data),
            started-at: (if (is-eq new-status STATUS-IN-PROGRESS) stacks-block-height u0),
            completed-at: (if (is-eq new-status STATUS-COMPLETED) stacks-block-height u0),
            notes: notes
        })

        (map-set org-migration-counter { org: org, system-id: system-id } new-record-id)

        ;; Update completed migrations count
        (if (is-eq new-status STATUS-COMPLETED)
            (var-set total-migrations-completed (+ (var-get total-migrations-completed) u1))
            true
        )

        (ok true)
    )
)

;; Update organization migration score
(define-public (update-migration-score (org principal) (new-score uint))
    (let (
        (org-data (unwrap! (map-get? organizations org) ERR-NOT-FOUND))
    )
        (asserts! (is-org-authorized org) ERR-NOT-AUTHORIZED)
        (asserts! (<= new-score u100) ERR-INVALID-SCORE)

        (map-set organizations org (merge org-data {
            migration-score: new-score
        }))
        (ok true)
    )
)

;; Deactivate organization
(define-public (deactivate-organization)
    (let (
        (org-data (unwrap! (map-get? organizations tx-sender) ERR-NOT-FOUND))
    )
        (map-set organizations tx-sender (merge org-data {
            is-active: false
        }))
        (ok true)
    )
)

;; Reactivate organization
(define-public (reactivate-organization)
    (let (
        (org-data (unwrap! (map-get? organizations tx-sender) ERR-NOT-FOUND))
    )
        (map-set organizations tx-sender (merge org-data {
            is-active: true
        }))
        (ok true)
    )
)

;; ========================================
;; READ-ONLY FUNCTIONS
;; ========================================

;; Get organization details
(define-read-only (get-organization (org principal))
    (map-get? organizations org)
)

;; Get system details
(define-read-only (get-system (org principal) (system-id uint))
    (map-get? systems { org: org, system-id: system-id })
)

;; Get migration record
(define-read-only (get-migration-record (org principal) (system-id uint) (record-id uint))
    (map-get? migration-records { org: org, system-id: system-id, record-id: record-id })
)

;; Get algorithm adoption stats
(define-read-only (get-algorithm-stats (algo uint))
    (map-get? algorithm-adoption algo)
)

;; Get global statistics
(define-read-only (get-global-stats)
    {
        total-organizations: (var-get total-organizations),
        total-systems: (var-get total-systems),
        total-migrations-completed: (var-get total-migrations-completed),
        protocol-version: (var-get protocol-version)
    }
)

;; Check if principal is org admin
(define-read-only (is-admin (org principal) (admin principal))
    (default-to false (map-get? org-admins { org: org, admin: admin }))
)

;; Get organization system count
(define-read-only (get-org-system-count (org principal))
    (default-to u0 (map-get? org-system-counter org))
)

;; Get migration status name
(define-read-only (get-status-name (status uint))
    (if (is-eq status STATUS-NOT-STARTED)
        "Not Started"
        (if (is-eq status STATUS-PLANNING)
            "Planning"
            (if (is-eq status STATUS-IN-PROGRESS)
                "In Progress"
                (if (is-eq status STATUS-TESTING)
                    "Testing"
                    (if (is-eq status STATUS-COMPLETED)
                        "Completed"
                        "Unknown"
                    )
                )
            )
        )
    )
)

;; Get quantum-resistant algorithm constants
(define-read-only (get-pqc-algorithms)
    {
        kyber: ALGO-CRYSTALS-KYBER,
        dilithium: ALGO-CRYSTALS-DILITHIUM,
        falcon: ALGO-FALCON,
        sphincs-plus: ALGO-SPHINCS-PLUS
    }
)

;; Check organization migration readiness
(define-read-only (get-migration-readiness (org principal))
    (let (
        (org-data (map-get? organizations org))
    )
        (match org-data
            data {
                is-registered: true,
                is-active: (get is-active data),
                total-systems: (get total-systems data),
                migration-score: (get migration-score data),
                readiness-level: (if (>= (get migration-score data) u80)
                    "High"
                    (if (>= (get migration-score data) u50)
                        "Medium"
                        (if (>= (get migration-score data) u20)
                            "Low"
                            "Not Started"
                        )
                    )
                )
            }
            {
                is-registered: false,
                is-active: false,
                total-systems: u0,
                migration-score: u0,
                readiness-level: "Not Registered"
            }
        )
    )
)

;; ========================================
;; CONTRACT INITIALIZATION
;; ========================================

;; Initialize algorithm adoption tracking
(map-set algorithm-adoption ALGO-CRYSTALS-KYBER { total-systems: u0, active-migrations: u0 })
(map-set algorithm-adoption ALGO-CRYSTALS-DILITHIUM { total-systems: u0, active-migrations: u0 })
(map-set algorithm-adoption ALGO-FALCON { total-systems: u0, active-migrations: u0 })
(map-set algorithm-adoption ALGO-SPHINCS-PLUS { total-systems: u0, active-migrations: u0 })
