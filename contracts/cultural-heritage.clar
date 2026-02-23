;; Cultural Heritage Blockchain Preservation System
;; A decentralized smart contract for preserving and managing cultural heritage artifacts
;; Enables registration, verification, and provenance tracking of cultural artifacts

;; =================================
;; CONSTANTS
;; =================================

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1000))
(define-constant ERR_ARTIFACT_NOT_FOUND (err u1001))
(define-constant ERR_ARTIFACT_EXISTS (err u1002))
(define-constant ERR_INVALID_CATEGORY (err u1003))
(define-constant ERR_INVALID_ACCESS_LEVEL (err u1004))
(define-constant ERR_INVALID_CONDITION (err u1005))
(define-constant ERR_NOT_CURATOR (err u1006))
(define-constant ERR_ALREADY_VERIFIED (err u1007))
(define-constant ERR_VERIFICATION_FAILED (err u1008))
(define-constant ERR_INVALID_PARAMETERS (err u1009))
(define-constant ERR_CUSTODY_TRANSFER_FAILED (err u1010))

;; Heritage categories
(define-constant CATEGORY_ARCHAEOLOGICAL "archaeological")
(define-constant CATEGORY_ARTISTIC "artistic")
(define-constant CATEGORY_DOCUMENTARY "documentary")
(define-constant CATEGORY_ARCHITECTURAL "architectural")
(define-constant CATEGORY_DIGITAL "digital")

;; Access levels
(define-constant ACCESS_PUBLIC "public")
(define-constant ACCESS_RESTRICTED "restricted")
(define-constant ACCESS_PRIVATE "private")

;; Artifact conditions
(define-constant CONDITION_EXCELLENT "excellent")
(define-constant CONDITION_GOOD "good")
(define-constant CONDITION_FAIR "fair")
(define-constant CONDITION_POOR "poor")
(define-constant CONDITION_CRITICAL "critical")

;; =================================
;; DATA VARIABLES
;; =================================

;; Counter for artifact IDs
(define-data-var next-artifact-id uint u1)

;; Counter for verification requests
(define-data-var next-verification-id uint u1)

;; Total number of artifacts registered
(define-data-var total-artifacts uint u0)

;; Total number of verified artifacts
(define-data-var total-verified-artifacts uint u0)

;; =================================
;; DATA MAPS
;; =================================

;; Main artifact registry
(define-map artifacts uint {
    artifact-id: uint,
    name: (string-ascii 200),
    description: (string-ascii 500),
    category: (string-ascii 20),
    access-level: (string-ascii 15),
    institution: (string-ascii 100),
    location: (string-ascii 100),
    condition: (string-ascii 15),
    owner: principal,
    curator: principal,
    registration-date: uint,
    last-updated: uint,
    verified: bool,
    verification-count: uint,
    metadata-hash: (optional (string-ascii 64))
})

;; Artifact ownership history for provenance tracking
(define-map ownership-history {artifact-id: uint, sequence: uint} {
    previous-owner: principal,
    new-owner: principal,
    transfer-date: uint,
    transfer-reason: (string-ascii 200),
    verified-transfer: bool
})

;; Curator permissions
(define-map curators principal {
    authorized: bool,
    institution: (string-ascii 100),
    specialization: (string-ascii 50),
    authorization-date: uint
})

;; Artifact verification records
(define-map verifications {artifact-id: uint, verifier: principal} {
    verification-date: uint,
    verified: bool,
    notes: (string-ascii 300)
})

;; Artifact access permissions
(define-map access-permissions {artifact-id: uint, user: principal} {
    access-level: (string-ascii 15),
    granted-by: principal,
    granted-date: uint,
    expires: (optional uint)
})

;; Conservation records
(define-map conservation-records {artifact-id: uint, record-id: uint} {
    conservation-date: uint,
    performed-by: (string-ascii 100),
    conservation-type: (string-ascii 50),
    condition-before: (string-ascii 15),
    condition-after: (string-ascii 15),
    notes: (string-ascii 400)
})

;; =================================
;; PRIVATE FUNCTIONS
;; =================================

;; Validate artifact category
(define-private (is-valid-category (category (string-ascii 20)))
    (or 
        (is-eq category CATEGORY_ARCHAEOLOGICAL)
        (is-eq category CATEGORY_ARTISTIC)
        (is-eq category CATEGORY_DOCUMENTARY)
        (is-eq category CATEGORY_ARCHITECTURAL)
        (is-eq category CATEGORY_DIGITAL)
    )
)

;; Validate access level
(define-private (is-valid-access-level (access-level (string-ascii 15)))
    (or 
        (is-eq access-level ACCESS_PUBLIC)
        (is-eq access-level ACCESS_RESTRICTED)
        (is-eq access-level ACCESS_PRIVATE)
    )
)

;; Validate artifact condition
(define-private (is-valid-condition (condition (string-ascii 15)))
    (or 
        (is-eq condition CONDITION_EXCELLENT)
        (is-eq condition CONDITION_GOOD)
        (is-eq condition CONDITION_FAIR)
        (is-eq condition CONDITION_POOR)
        (is-eq condition CONDITION_CRITICAL)
    )
)

;; Check if user is authorized curator
(define-private (is-authorized-curator (user principal))
    (match (map-get? curators user)
        curator-info (get authorized curator-info)
        false
    )
)

;; Generate next artifact ID
(define-private (get-next-artifact-id)
    (let ((current-id (var-get next-artifact-id)))
        (var-set next-artifact-id (+ current-id u1))
        current-id
    )
)

;; Generate next verification ID
(define-private (get-next-verification-id)
    (let ((current-id (var-get next-verification-id)))
        (var-set next-verification-id (+ current-id u1))
        current-id
    )
)

;; =================================
;; PUBLIC FUNCTIONS - CURATOR MANAGEMENT
;; =================================

;; Authorize a new curator (only contract owner)
(define-public (authorize-curator 
    (curator principal) 
    (institution (string-ascii 100)) 
    (specialization (string-ascii 50))
)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set curators curator {
            authorized: true,
            institution: institution,
            specialization: specialization,
            authorization-date: stacks-block-height
        })
        (ok true)
    )
)

;; Revoke curator authorization (only contract owner)
(define-public (revoke-curator (curator principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set curators curator {
            authorized: false,
            institution: "",
            specialization: "",
            authorization-date: u0
        })
        (ok true)
    )
)

;; =================================
;; PUBLIC FUNCTIONS - ARTIFACT MANAGEMENT
;; =================================

;; Register a new cultural heritage artifact
(define-public (register-artifact 
    (name (string-ascii 200))
    (description (string-ascii 500))
    (category (string-ascii 20))
    (access-level (string-ascii 15))
    (institution (string-ascii 100))
    (location (string-ascii 100))
    (condition (string-ascii 15))
    (metadata-hash (optional (string-ascii 64)))
)
    (let 
        (
            (artifact-id (get-next-artifact-id))
            (current-height stacks-block-height)
        )
        ;; Validate parameters
        (asserts! (> (len name) u0) ERR_INVALID_PARAMETERS)
        (asserts! (> (len description) u0) ERR_INVALID_PARAMETERS)
        (asserts! (is-valid-category category) ERR_INVALID_CATEGORY)
        (asserts! (is-valid-access-level access-level) ERR_INVALID_ACCESS_LEVEL)
        (asserts! (is-valid-condition condition) ERR_INVALID_CONDITION)
        
        ;; Register the artifact
        (map-set artifacts artifact-id {
            artifact-id: artifact-id,
            name: name,
            description: description,
            category: category,
            access-level: access-level,
            institution: institution,
            location: location,
            condition: condition,
            owner: tx-sender,
            curator: tx-sender,
            registration-date: current-height,
            last-updated: current-height,
            verified: false,
            verification-count: u0,
            metadata-hash: metadata-hash
        })
        
        ;; Update counters
        (var-set total-artifacts (+ (var-get total-artifacts) u1))
        
        ;; Record initial ownership
        (map-set ownership-history {artifact-id: artifact-id, sequence: u0} {
            previous-owner: tx-sender,
            new-owner: tx-sender,
            transfer-date: current-height,
            transfer-reason: "Initial registration",
            verified-transfer: true
        })
        
        (ok artifact-id)
    )
)

;; Update artifact information (only owner or authorized curator)
(define-public (update-artifact
    (artifact-id uint)
    (name (string-ascii 200))
    (description (string-ascii 500))
    (location (string-ascii 100))
    (condition (string-ascii 15))
    (metadata-hash (optional (string-ascii 64)))
)
    (let 
        (
            (artifact-data (unwrap! (map-get? artifacts artifact-id) ERR_ARTIFACT_NOT_FOUND))
            (is-owner (is-eq tx-sender (get owner artifact-data)))
            (is-curator (is-authorized-curator tx-sender))
        )
        ;; Check authorization
        (asserts! (or is-owner is-curator) ERR_UNAUTHORIZED)
        ;; Validate condition
        (asserts! (is-valid-condition condition) ERR_INVALID_CONDITION)
        
        ;; Update the artifact
        (map-set artifacts artifact-id 
            (merge artifact-data {
                name: name,
                description: description,
                location: location,
                condition: condition,
                last-updated: stacks-block-height,
                metadata-hash: metadata-hash
            })
        )
        (ok true)
    )
)

;; Transfer artifact custody
(define-public (transfer-custody (artifact-id uint) (new-owner principal) (reason (string-ascii 200)))
    (let 
        (
            (artifact-data (unwrap! (map-get? artifacts artifact-id) ERR_ARTIFACT_NOT_FOUND))
            (is-owner (is-eq tx-sender (get owner artifact-data)))
            (is-curator (is-authorized-curator tx-sender))
            (current-sequence (get-ownership-sequence artifact-id))
        )
        ;; Check authorization
        (asserts! (or is-owner is-curator) ERR_UNAUTHORIZED)
        
        ;; Update artifact ownership
        (map-set artifacts artifact-id 
            (merge artifact-data {
                owner: new-owner,
                last-updated: stacks-block-height
            })
        )
        
        ;; Record ownership transfer
        (map-set ownership-history {artifact-id: artifact-id, sequence: (+ current-sequence u1)} {
            previous-owner: (get owner artifact-data),
            new-owner: new-owner,
            transfer-date: stacks-block-height,
            transfer-reason: reason,
            verified-transfer: (is-authorized-curator tx-sender)
        })
        
        (ok true)
    )
)

;; =================================
;; PUBLIC FUNCTIONS - VERIFICATION
;; =================================

;; Verify an artifact (only authorized curators)
(define-public (verify-artifact (artifact-id uint) (notes (string-ascii 300)))
    (let 
        (
            (artifact-data (unwrap! (map-get? artifacts artifact-id) ERR_ARTIFACT_NOT_FOUND))
        )
        ;; Check curator authorization
        (asserts! (is-authorized-curator tx-sender) ERR_NOT_CURATOR)
        
        ;; Check if already verified by this curator
        (asserts! (is-none (map-get? verifications {artifact-id: artifact-id, verifier: tx-sender})) ERR_ALREADY_VERIFIED)
        
        ;; Record verification
        (map-set verifications {artifact-id: artifact-id, verifier: tx-sender} {
            verification-date: stacks-block-height,
            verified: true,
            notes: notes
        })
        
        ;; Update artifact verification status
        (let ((current-count (get verification-count artifact-data)))
            (map-set artifacts artifact-id 
                (merge artifact-data {
                    verified: (>= (+ current-count u1) u2), ;; Requires 2 verifications
                    verification-count: (+ current-count u1),
                    last-updated: stacks-block-height
                })
            )
            
            ;; Update total verified count if now verified
            (if (and (not (get verified artifact-data)) (>= (+ current-count u1) u2))
                (var-set total-verified-artifacts (+ (var-get total-verified-artifacts) u1))
                true
            )
        )
        
        (ok true)
    )
)

;; =================================
;; PUBLIC FUNCTIONS - ACCESS CONTROL
;; =================================

;; Grant access permissions to an artifact
(define-public (grant-access 
    (artifact-id uint) 
    (user principal) 
    (access-level (string-ascii 15))
    (expires (optional uint))
)
    (let 
        (
            (artifact-data (unwrap! (map-get? artifacts artifact-id) ERR_ARTIFACT_NOT_FOUND))
            (is-owner (is-eq tx-sender (get owner artifact-data)))
            (is-curator (is-authorized-curator tx-sender))
        )
        ;; Check authorization
        (asserts! (or is-owner is-curator) ERR_UNAUTHORIZED)
        ;; Validate access level
        (asserts! (is-valid-access-level access-level) ERR_INVALID_ACCESS_LEVEL)
        
        (map-set access-permissions {artifact-id: artifact-id, user: user} {
            access-level: access-level,
            granted-by: tx-sender,
            granted-date: stacks-block-height,
            expires: expires
        })
        (ok true)
    )
)

;; =================================
;; PUBLIC FUNCTIONS - CONSERVATION
;; =================================

;; Record conservation activity
(define-public (record-conservation
    (artifact-id uint)
    (performed-by (string-ascii 100))
    (conservation-type (string-ascii 50))
    (condition-before (string-ascii 15))
    (condition-after (string-ascii 15))
    (notes (string-ascii 400))
)
    (let 
        (
            (artifact-data (unwrap! (map-get? artifacts artifact-id) ERR_ARTIFACT_NOT_FOUND))
            (is-owner (is-eq tx-sender (get owner artifact-data)))
            (is-curator (is-authorized-curator tx-sender))
            (record-id (get-conservation-record-count artifact-id))
        )
        ;; Check authorization
        (asserts! (or is-owner is-curator) ERR_UNAUTHORIZED)
        ;; Validate conditions
        (asserts! (is-valid-condition condition-before) ERR_INVALID_CONDITION)
        (asserts! (is-valid-condition condition-after) ERR_INVALID_CONDITION)
        
        ;; Record conservation
        (map-set conservation-records {artifact-id: artifact-id, record-id: record-id} {
            conservation-date: stacks-block-height,
            performed-by: performed-by,
            conservation-type: conservation-type,
            condition-before: condition-before,
            condition-after: condition-after,
            notes: notes
        })
        
        ;; Update artifact condition if changed
        (if (not (is-eq condition-before condition-after))
            (map-set artifacts artifact-id 
                (merge artifact-data {
                    condition: condition-after,
                    last-updated: stacks-block-height
                })
            )
            true
        )
        
        (ok record-id)
    )
)

;; =================================
;; READ-ONLY FUNCTIONS
;; =================================

;; Get artifact information
(define-read-only (get-artifact (artifact-id uint))
    (map-get? artifacts artifact-id)
)

;; Get ownership history count for sequencing
(define-read-only (get-ownership-sequence (artifact-id uint))
    (let ((count u0))
        (+ count (if (is-some (map-get? ownership-history {artifact-id: artifact-id, sequence: count})) u1 u0))
    )
)

;; Get conservation record count for sequencing
(define-read-only (get-conservation-record-count (artifact-id uint))
    (let ((count u0))
        (+ count (if (is-some (map-get? conservation-records {artifact-id: artifact-id, record-id: count})) u1 u0))
    )
)

;; Get curator information
(define-read-only (get-curator-info (curator principal))
    (map-get? curators curator)
)

;; Get verification status
(define-read-only (get-verification (artifact-id uint) (verifier principal))
    (map-get? verifications {artifact-id: artifact-id, verifier: verifier})
)

;; Get access permissions
(define-read-only (get-access-permissions (artifact-id uint) (user principal))
    (map-get? access-permissions {artifact-id: artifact-id, user: user})
)

;; Get ownership history
(define-read-only (get-ownership-history (artifact-id uint) (sequence uint))
    (map-get? ownership-history {artifact-id: artifact-id, sequence: sequence})
)

;; Get conservation record
(define-read-only (get-conservation-record (artifact-id uint) (record-id uint))
    (map-get? conservation-records {artifact-id: artifact-id, record-id: record-id})
)

;; Get total statistics
(define-read-only (get-total-artifacts)
    (var-get total-artifacts)
)

(define-read-only (get-total-verified-artifacts)
    (var-get total-verified-artifacts)
)

;; Get next artifact ID
(define-read-only (get-next-artifact-id-preview)
    (var-get next-artifact-id)
)

;; Check if artifact exists
(define-read-only (artifact-exists (artifact-id uint))
    (is-some (map-get? artifacts artifact-id))
)
