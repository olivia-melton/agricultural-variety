
;; title: agricultural-variety
;; version: 1.0.0
;; summary: IP registry for plant breeding and agricultural variety development rights
;; description: This contract manages intellectual property rights for agricultural varieties,
;;              including registration, ownership transfer, and licensing of plant breeding rights.

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-VARIETY-NOT-FOUND (err u101))
(define-constant ERR-VARIETY-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-VARIETY-ID (err u103))
(define-constant ERR-TRANSFER-FAILED (err u104))
(define-constant ERR-LICENSE-NOT-FOUND (err u105))
(define-constant ERR-LICENSE-EXPIRED (err u106))
(define-constant ERR-INVALID-PARAMETERS (err u107))

;; data vars
(define-data-var variety-id-nonce uint u0)
(define-data-var license-id-nonce uint u0)

;; data maps

;; Main variety registry - stores all registered agricultural varieties
(define-map varieties
    { variety-id: uint }
    {
        owner: principal,
        variety-name: (string-ascii 100),
        species: (string-ascii 50),
        description: (string-utf8 500),
        registration-date: uint,
        breeder: principal,
        is-active: bool
    }
)

;; Variety metadata - stores additional technical information
(define-map variety-metadata
    { variety-id: uint }
    {
        genetic-traits: (string-utf8 300),
        cultivation-requirements: (string-utf8 300),
        yield-characteristics: (string-utf8 200),
        disease-resistance: (string-utf8 200)
    }
)

;; License registry - tracks licenses issued for varieties
(define-map licenses
    { license-id: uint }
    {
        variety-id: uint,
        licensee: principal,
        licensor: principal,
        issue-date: uint,
        expiry-date: uint,
        license-type: (string-ascii 50),
        is-active: bool
    }
)

;; Track varieties owned by each principal
(define-map owner-varieties
    { owner: principal, variety-id: uint }
    { registered: bool }
)

;; Track licenses held by each principal
(define-map licensee-licenses
    { licensee: principal, license-id: uint }
    { active: bool }
)

;; public functions

;; Register a new agricultural variety
(define-public (register-variety
    (variety-name (string-ascii 100))
    (species (string-ascii 50))
    (description (string-utf8 500))
    (genetic-traits (string-utf8 300))
    (cultivation-requirements (string-utf8 300))
    (yield-characteristics (string-utf8 200))
    (disease-resistance (string-utf8 200)))
    (let
        (
            (new-variety-id (+ (var-get variety-id-nonce) u1))
        )
        ;; Validate inputs
        (asserts! (> (len variety-name) u0) ERR-INVALID-PARAMETERS)
        (asserts! (> (len species) u0) ERR-INVALID-PARAMETERS)

        ;; Store variety information
        (map-set varieties
            { variety-id: new-variety-id }
            {
                owner: tx-sender,
                variety-name: variety-name,
                species: species,
                description: description,
                registration-date: block-height,
                breeder: tx-sender,
                is-active: true
            }
        )

        ;; Store variety metadata
        (map-set variety-metadata
            { variety-id: new-variety-id }
            {
                genetic-traits: genetic-traits,
                cultivation-requirements: cultivation-requirements,
                yield-characteristics: yield-characteristics,
                disease-resistance: disease-resistance
            }
        )

        ;; Track owner relationship
        (map-set owner-varieties
            { owner: tx-sender, variety-id: new-variety-id }
            { registered: true }
        )

        ;; Increment nonce
        (var-set variety-id-nonce new-variety-id)

        (ok new-variety-id)
    )
)

;; Transfer variety ownership
(define-public (transfer-variety (variety-id uint) (new-owner principal))
    (let
        (
            (variety (unwrap! (map-get? varieties { variety-id: variety-id }) ERR-VARIETY-NOT-FOUND))
        )
        ;; Check authorization
        (asserts! (is-eq tx-sender (get owner variety)) ERR-NOT-AUTHORIZED)
        (asserts! (get is-active variety) ERR-VARIETY-NOT-FOUND)

        ;; Update variety ownership
        (map-set varieties
            { variety-id: variety-id }
            (merge variety { owner: new-owner })
        )

        ;; Update owner tracking
        (map-delete owner-varieties { owner: tx-sender, variety-id: variety-id })
        (map-set owner-varieties
            { owner: new-owner, variety-id: variety-id }
            { registered: true }
        )

        (ok true)
    )
)

;; Issue a license for a variety
(define-public (issue-license
    (variety-id uint)
    (licensee principal)
    (expiry-date uint)
    (license-type (string-ascii 50)))
    (let
        (
            (variety (unwrap! (map-get? varieties { variety-id: variety-id }) ERR-VARIETY-NOT-FOUND))
            (new-license-id (+ (var-get license-id-nonce) u1))
        )
        ;; Check authorization - only owner can issue licenses
        (asserts! (is-eq tx-sender (get owner variety)) ERR-NOT-AUTHORIZED)
        (asserts! (get is-active variety) ERR-VARIETY-NOT-FOUND)
        (asserts! (> expiry-date block-height) ERR-INVALID-PARAMETERS)

        ;; Create license
        (map-set licenses
            { license-id: new-license-id }
            {
                variety-id: variety-id,
                licensee: licensee,
                licensor: tx-sender,
                issue-date: block-height,
                expiry-date: expiry-date,
                license-type: license-type,
                is-active: true
            }
        )

        ;; Track licensee relationship
        (map-set licensee-licenses
            { licensee: licensee, license-id: new-license-id }
            { active: true }
        )

        ;; Increment nonce
        (var-set license-id-nonce new-license-id)

        (ok new-license-id)
    )
)

;; Revoke a license
(define-public (revoke-license (license-id uint))
    (let
        (
            (license (unwrap! (map-get? licenses { license-id: license-id }) ERR-LICENSE-NOT-FOUND))
        )
        ;; Check authorization - only licensor can revoke
        (asserts! (is-eq tx-sender (get licensor license)) ERR-NOT-AUTHORIZED)
        (asserts! (get is-active license) ERR-LICENSE-NOT-FOUND)

        ;; Deactivate license
        (map-set licenses
            { license-id: license-id }
            (merge license { is-active: false })
        )

        ;; Update licensee tracking
        (map-set licensee-licenses
            { licensee: (get licensee license), license-id: license-id }
            { active: false }
        )

        (ok true)
    )
)

;; Update variety metadata
(define-public (update-variety-metadata
    (variety-id uint)
    (genetic-traits (string-utf8 300))
    (cultivation-requirements (string-utf8 300))
    (yield-characteristics (string-utf8 200))
    (disease-resistance (string-utf8 200)))
    (let
        (
            (variety (unwrap! (map-get? varieties { variety-id: variety-id }) ERR-VARIETY-NOT-FOUND))
        )
        ;; Check authorization
        (asserts! (is-eq tx-sender (get owner variety)) ERR-NOT-AUTHORIZED)
        (asserts! (get is-active variety) ERR-VARIETY-NOT-FOUND)

        ;; Update metadata
        (map-set variety-metadata
            { variety-id: variety-id }
            {
                genetic-traits: genetic-traits,
                cultivation-requirements: cultivation-requirements,
                yield-characteristics: yield-characteristics,
                disease-resistance: disease-resistance
            }
        )

        (ok true)
    )
)

;; Deactivate a variety (soft delete)
(define-public (deactivate-variety (variety-id uint))
    (let
        (
            (variety (unwrap! (map-get? varieties { variety-id: variety-id }) ERR-VARIETY-NOT-FOUND))
        )
        ;; Check authorization
        (asserts! (is-eq tx-sender (get owner variety)) ERR-NOT-AUTHORIZED)
        (asserts! (get is-active variety) ERR-VARIETY-NOT-FOUND)

        ;; Deactivate variety
        (map-set varieties
            { variety-id: variety-id }
            (merge variety { is-active: false })
        )

        (ok true)
    )
)

;; read only functions

;; Get variety details
(define-read-only (get-variety (variety-id uint))
    (ok (unwrap! (map-get? varieties { variety-id: variety-id }) ERR-VARIETY-NOT-FOUND))
)

;; Get variety metadata
(define-read-only (get-variety-metadata (variety-id uint))
    (ok (unwrap! (map-get? variety-metadata { variety-id: variety-id }) ERR-VARIETY-NOT-FOUND))
)

;; Get license details
(define-read-only (get-license (license-id uint))
    (ok (unwrap! (map-get? licenses { license-id: license-id }) ERR-LICENSE-NOT-FOUND))
)

;; Check if a principal owns a specific variety
(define-read-only (is-variety-owner (owner principal) (variety-id uint))
    (match (map-get? varieties { variety-id: variety-id })
        variety (ok (is-eq owner (get owner variety)))
        ERR-VARIETY-NOT-FOUND
    )
)

;; Check if a license is valid (active and not expired)
(define-read-only (is-license-valid (license-id uint))
    (match (map-get? licenses { license-id: license-id })
        license (ok (and
            (get is-active license)
            (> (get expiry-date license) block-height)
        ))
        ERR-LICENSE-NOT-FOUND
    )
)

;; Check if a principal has a valid license for a variety
(define-read-only (has-valid-license (licensee principal) (variety-id uint) (license-id uint))
    (match (map-get? licenses { license-id: license-id })
        license (ok (and
            (is-eq (get licensee license) licensee)
            (is-eq (get variety-id license) variety-id)
            (get is-active license)
            (> (get expiry-date license) block-height)
        ))
        ERR-LICENSE-NOT-FOUND
    )
)

;; Get current variety ID nonce
(define-read-only (get-variety-nonce)
    (ok (var-get variety-id-nonce))
)

;; Get current license ID nonce
(define-read-only (get-license-nonce)
    (ok (var-get license-id-nonce))
)

;; Get variety owner
(define-read-only (get-variety-owner (variety-id uint))
    (match (map-get? varieties { variety-id: variety-id })
        variety (ok (get owner variety))
        ERR-VARIETY-NOT-FOUND
    )
)

;; Check if variety is active
(define-read-only (is-variety-active (variety-id uint))
    (match (map-get? varieties { variety-id: variety-id })
        variety (ok (get is-active variety))
        ERR-VARIETY-NOT-FOUND
    )
)
