;; AI Model Registry - ModelFi
;; A decentralized registry for verifying and licensing open-source AI models
;; Provides a trustless system for model registration, verification, and licensing

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_MODEL_NOT_FOUND (err u101))
(define-constant ERR_MODEL_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_MODEL_DATA (err u103))
(define-constant ERR_VERIFICATION_FAILED (err u104))
(define-constant ERR_INSUFFICIENT_PAYMENT (err u105))
(define-constant ERR_LICENSE_EXPIRED (err u106))
(define-constant ERR_INVALID_LICENSE_TYPE (err u107))
(define-constant ERR_VERIFIER_NOT_FOUND (err u108))
(define-constant ERR_ALREADY_VERIFIED (err u109))
(define-constant ERR_INVALID_RATING (err u110))

;; License types
(define-constant LICENSE_OPEN_SOURCE u1)
(define-constant LICENSE_COMMERCIAL u2)
(define-constant LICENSE_RESEARCH_ONLY u3)
(define-constant LICENSE_CUSTOM u4)

;; Verification status
(define-constant STATUS_PENDING u1)
(define-constant STATUS_VERIFIED u2)
(define-constant STATUS_REJECTED u3)

;; Data Variables
(define-data-var next-model-id uint u1)
(define-data-var next-verifier-id uint u1)
(define-data-var platform-fee uint u1000000) ;; 1 STX in micro-STX
(define-data-var verification-fee uint u500000) ;; 0.5 STX in micro-STX

;; Model data structure
(define-map models
    uint
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-ascii 500),
        model-hash: (string-ascii 64),
        license-type: uint,
        license-price: uint,
        verification-status: uint,
        created-at: uint,
        updated-at: uint,
        download-count: uint,
        rating-sum: uint,
        rating-count: uint,
        tags: (list 10 (string-ascii 20)),
        model-size: uint,
        framework: (string-ascii 50)
    }
)

;; Model ownership tracking
(define-map model-owners
    principal
    (list 100 uint)
)

;; Licensed models tracking
(define-map model-licenses
    { model-id: uint, licensee: principal }
    {
        license-type: uint,
        expires-at: uint,
        payment-amount: uint,
        licensed-at: uint
    }
)

;; Verifier data structure
(define-map verifiers
    uint
    {
        verifier: principal,
        reputation: uint,
        total-verifications: uint,
        successful-verifications: uint,
        active: bool,
        specialties: (list 5 (string-ascii 30)),
        joined-at: uint
    }
)

;; Verification requests
(define-map verification-requests
    { model-id: uint, verifier-id: uint }
    {
        requested-at: uint,
        status: uint,
        result: (optional (string-ascii 200)),
        completed-at: (optional uint)
    }
)

;; Model ratings
(define-map model-ratings
    { model-id: uint, rater: principal }
    {
        rating: uint,
        comment: (optional (string-ascii 200)),
        rated-at: uint
    }
)

;; Revenue tracking
(define-map revenue-tracking
    principal
    {
        total-earned: uint,
        total-licenses-sold: uint,
        last-withdrawal: uint
    }
)

;; Read-only functions

;; Get model by ID
(define-read-only (get-model (model-id uint))
    (map-get? models model-id)
)

;; Get model owner's models
(define-read-only (get-owner-models (owner principal))
    (default-to (list) (map-get? model-owners owner))
)

;; Get model license info
(define-read-only (get-model-license (model-id uint) (licensee principal))
    (map-get? model-licenses { model-id: model-id, licensee: licensee })
)

;; Get verifier info
(define-read-only (get-verifier (verifier-id uint))
    (map-get? verifiers verifier-id)
)

;; Get verification request
(define-read-only (get-verification-request (model-id uint) (verifier-id uint))
    (map-get? verification-requests { model-id: model-id, verifier-id: verifier-id })
)

;; Get model rating
(define-read-only (get-model-rating (model-id uint) (rater principal))
    (map-get? model-ratings { model-id: model-id, rater: rater })
)

;; Get revenue info
(define-read-only (get-revenue-info (owner principal))
    (map-get? revenue-tracking owner)
)

;; Get platform fee
(define-read-only (get-platform-fee)
    (var-get platform-fee)
)

;; Get verification fee
(define-read-only (get-verification-fee)
    (var-get verification-fee)
)

;; Calculate model average rating
(define-read-only (get-model-average-rating (model-id uint))
    (match (get-model model-id)
        model-data
        (if (> (get rating-count model-data) u0)
            (some (/ (get rating-sum model-data) (get rating-count model-data)))
            none
        )
        none
    )
)

;; Public functions

;; Register a new AI model
(define-public (register-model
    (name (string-ascii 100))
    (description (string-ascii 500))
    (model-hash (string-ascii 64))
    (license-type uint)
    (license-price uint)
    (tags (list 10 (string-ascii 20)))
    (model-size uint)
    (framework (string-ascii 50))
)
    (let
        (
            (model-id (var-get next-model-id))
            (current-block-height stacks-block-height)
        )
        (asserts! (and (> (len name) u0) (<= (len name) u100)) ERR_INVALID_MODEL_DATA)
        (asserts! (and (> (len description) u0) (<= (len description) u500)) ERR_INVALID_MODEL_DATA)
        (asserts! (is-eq (len model-hash) u64) ERR_INVALID_MODEL_DATA)
        (asserts! (and (>= license-type u1) (<= license-type u4)) ERR_INVALID_LICENSE_TYPE)
        
        ;; Create model entry
        (map-set models model-id
            {
                owner: tx-sender,
                name: name,
                description: description,
                model-hash: model-hash,
                license-type: license-type,
                license-price: license-price,
                verification-status: STATUS_PENDING,
                created-at: current-block-height,
                updated-at: current-block-height,
                download-count: u0,
                rating-sum: u0,
                rating-count: u0,
                tags: tags,
                model-size: model-size,
                framework: framework
            }
        )
        
        ;; Update owner's model list
        (let ((current-models (default-to (list) (map-get? model-owners tx-sender))))
            (map-set model-owners tx-sender (unwrap! (as-max-len? (append current-models model-id) u100) ERR_INVALID_MODEL_DATA))
        )
        
        ;; Increment model counter
        (var-set next-model-id (+ model-id u1))
        
        (ok model-id)
    )
)

;; Register as a verifier
(define-public (register-verifier (specialties (list 5 (string-ascii 30))))
    (let
        (
            (verifier-id (var-get next-verifier-id))
            (current-block-height stacks-block-height)
        )
        (asserts! (> (len specialties) u0) ERR_INVALID_MODEL_DATA)
        
        (map-set verifiers verifier-id
            {
                verifier: tx-sender,
                reputation: u100,
                total-verifications: u0,
                successful-verifications: u0,
                active: true,
                specialties: specialties,
                joined-at: current-block-height
            }
        )
        
        (var-set next-verifier-id (+ verifier-id u1))
        
        (ok verifier-id)
    )
)

;; Request model verification
(define-public (request-verification (model-id uint) (verifier-id uint))
    (let
        (
            (model (unwrap! (get-model model-id) ERR_MODEL_NOT_FOUND))
            (verifier (unwrap! (get-verifier verifier-id) ERR_VERIFIER_NOT_FOUND))
            (verification-cost (var-get verification-fee))
        )
        (asserts! (is-eq tx-sender (get owner model)) ERR_NOT_AUTHORIZED)
        (asserts! (is-eq (get verification-status model) STATUS_PENDING) ERR_ALREADY_VERIFIED)
        (asserts! (get active verifier) ERR_VERIFIER_NOT_FOUND)
        
        ;; Create verification request
        (map-set verification-requests
            { model-id: model-id, verifier-id: verifier-id }
            {
                requested-at: stacks-block-height,
                status: STATUS_PENDING,
                result: none,
                completed-at: none
            }
        )
        
        (ok true)
    )
)

;; Complete verification (by verifier)
(define-public (complete-verification (model-id uint) (verifier-id uint) (verification-result bool) (result-comment (string-ascii 200)))
    (let
        (
            (verifier-data (unwrap! (get-verifier verifier-id) ERR_VERIFIER_NOT_FOUND))
            (verification-request (unwrap! (get-verification-request model-id verifier-id) ERR_VERIFICATION_FAILED))
            (model (unwrap! (get-model model-id) ERR_MODEL_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender (get verifier verifier-data)) ERR_NOT_AUTHORIZED)
        (asserts! (is-eq (get status verification-request) STATUS_PENDING) ERR_VERIFICATION_FAILED)
        
        ;; Update verification request
        (map-set verification-requests
            { model-id: model-id, verifier-id: verifier-id }
            (merge verification-request
                {
                    status: (if verification-result STATUS_VERIFIED STATUS_REJECTED),
                    result: (some result-comment),
                    completed-at: (some stacks-block-height)
                }
            )
        )
        
        ;; Update model verification status
        (map-set models model-id
            (merge model
                {
                    verification-status: (if verification-result STATUS_VERIFIED STATUS_REJECTED),
                    updated-at: stacks-block-height
                }
            )
        )
        
        ;; Update verifier statistics
        (map-set verifiers verifier-id
            (merge verifier-data
                {
                    total-verifications: (+ (get total-verifications verifier-data) u1),
                    successful-verifications: (if verification-result
                        (+ (get successful-verifications verifier-data) u1)
                        (get successful-verifications verifier-data)
                    )
                }
            )
        )
        
        (ok verification-result)
    )
)

;; Purchase model license
(define-public (purchase-license (model-id uint) (license-duration uint))
    (let
        (
            (model (unwrap! (get-model model-id) ERR_MODEL_NOT_FOUND))
            (license-cost (get license-price model))
            (platform-cost (var-get platform-fee))
            (total-cost (+ license-cost platform-cost))
            (expires-at (+ stacks-block-height license-duration))
        )
        (asserts! (is-eq (get verification-status model) STATUS_VERIFIED) ERR_VERIFICATION_FAILED)
        (asserts! (>= license-duration u1) ERR_INVALID_MODEL_DATA)
        
        ;; Create license record
        (map-set model-licenses
            { model-id: model-id, licensee: tx-sender }
            {
                license-type: (get license-type model),
                expires-at: expires-at,
                payment-amount: license-cost,
                licensed-at: stacks-block-height
            }
        )
        
        ;; Update model download count
        (map-set models model-id
            (merge model
                {
                    download-count: (+ (get download-count model) u1),
                    updated-at: stacks-block-height
                }
            )
        )
        
        ;; Update revenue tracking for model owner
        (let ((current-revenue (default-to { total-earned: u0, total-licenses-sold: u0, last-withdrawal: u0 }
                                           (get-revenue-info (get owner model)))))
            (map-set revenue-tracking (get owner model)
                {
                    total-earned: (+ (get total-earned current-revenue) license-cost),
                    total-licenses-sold: (+ (get total-licenses-sold current-revenue) u1),
                    last-withdrawal: (get last-withdrawal current-revenue)
                }
            )
        )
        
        (ok true)
    )
)

;; Rate a model
(define-public (rate-model (model-id uint) (rating uint) (comment (optional (string-ascii 200))))
    (let
        (
            (model (unwrap! (get-model model-id) ERR_MODEL_NOT_FOUND))
            (license-info (get-model-license model-id tx-sender))
        )
        (asserts! (is-some license-info) ERR_NOT_AUTHORIZED)
        (asserts! (and (>= rating u1) (<= rating u5)) ERR_INVALID_RATING)
        
        ;; Check if user already rated this model
        (match (get-model-rating model-id tx-sender)
            existing-rating
            ;; Update existing rating
            (let
                (
                    (old-rating (get rating existing-rating))
                    (new-rating-sum (+ (- (get rating-sum model) old-rating) rating))
                )
                (map-set model-ratings
                    { model-id: model-id, rater: tx-sender }
                    {
                        rating: rating,
                        comment: comment,
                        rated-at: stacks-block-height
                    }
                )
                (map-set models model-id
                    (merge model { rating-sum: new-rating-sum, updated-at: stacks-block-height })
                )
            )
            ;; New rating
            (begin
                (map-set model-ratings
                    { model-id: model-id, rater: tx-sender }
                    {
                        rating: rating,
                        comment: comment,
                        rated-at: stacks-block-height
                    }
                )
                (map-set models model-id
                    (merge model
                        {
                            rating-sum: (+ (get rating-sum model) rating),
                            rating-count: (+ (get rating-count model) u1),
                            updated-at: stacks-block-height
                        }
                    )
                )
            )
        )
        
        (ok true)
    )
)

;; Admin functions

;; Update platform fee (owner only)
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (var-set platform-fee new-fee)
        (ok true)
    )
)

;; Update verification fee (owner only)
(define-public (set-verification-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (var-set verification-fee new-fee)
        (ok true)
    )
)
