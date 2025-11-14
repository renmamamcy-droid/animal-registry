;; Animal Registry Smart Contract
;; A comprehensive blockchain-based system for tracking animal ownership, medical records, and breeding history

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-animal (err u104))
(define-constant err-not-owner (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-not-veterinarian (err u107))
(define-constant err-invalid-input (err u108))

;; Data Variables
(define-data-var animal-id-nonce uint u0)
(define-data-var medical-record-nonce uint u0)
(define-data-var breeding-record-nonce uint u0)

;; Data Maps
(define-map animals
    uint
    {
        owner: principal,
        species: (string-ascii 50),
        breed: (string-ascii 50),
        name: (string-ascii 50),
        birth-date: uint,
        gender: (string-ascii 10),
        color: (string-ascii 50),
        microchip: (string-ascii 50),
        weight: uint,
        height: uint,
        status: (string-ascii 20),
        registered-at: uint
    }
)

(define-map owner-animals
    principal
    (list 100 uint)
)

(define-map medical-records
    uint
    {
        animal-id: uint,
        record-type: (string-ascii 50),
        description: (string-ascii 200),
        veterinarian: principal,
        treatment-date: uint,
        next-checkup: uint,
        notes: (string-ascii 200)
    }
)

(define-map animal-medical-history
    uint
    (list 50 uint)
)

(define-map breeding-records
    uint
    {
        animal-id: uint,
        partner-id: uint,
        breeding-date: uint,
        offspring-count: uint,
        offspring-ids: (list 10 uint),
        notes: (string-ascii 200)
    }
)

(define-map animal-breeding-history
    uint
    (list 20 uint)
)

(define-map veterinarians
    principal
    {
        name: (string-ascii 100),
        license: (string-ascii 50),
        authorized: bool,
        registered-at: uint
    }
)

(define-map ownership-history
    uint
    (list 20 {
        previous-owner: principal,
        new-owner: principal,
        transfer-date: uint
    })
)

;; Private Functions
(define-private (add-animal-to-owner (animal-id uint) (owner principal))
    (let
        (
            (current-animals (default-to (list) (map-get? owner-animals owner)))
        )
        (map-set owner-animals owner (unwrap-panic (as-max-len? (append current-animals animal-id) u100)))
        true
    )
)

(define-private (remove-animal-from-owner (animal-id uint) (owner principal))
    (let
        (
            (current-animals (default-to (list) (map-get? owner-animals owner)))
            (filtered-animals (filter is-not-animal-id current-animals))
        )
        (map-set owner-animals owner filtered-animals)
        true
    )
)

(define-private (is-not-animal-id (id uint))
    (not (is-eq id (var-get animal-id-nonce)))
)

;; Public Functions

;; Register a new animal
(define-public (register-animal 
    (species (string-ascii 50))
    (breed (string-ascii 50))
    (name (string-ascii 50))
    (birth-date uint)
    (gender (string-ascii 10))
    (color (string-ascii 50))
    (microchip (string-ascii 50))
    (weight uint)
    (height uint)
    )
    (let
        (
            (new-animal-id (+ (var-get animal-id-nonce) u1))
        )
        (asserts! (> (len species) u0) err-invalid-input)
        (asserts! (> (len breed) u0) err-invalid-input)
        (asserts! (> (len name) u0) err-invalid-input)
        
        (map-set animals new-animal-id
            {
                owner: tx-sender,
                species: species,
                breed: breed,
                name: name,
                birth-date: birth-date,
                gender: gender,
                color: color,
                microchip: microchip,
                weight: weight,
                height: height,
                status: "active",
                registered-at: burn-block-height
            }
        )
        
        (add-animal-to-owner new-animal-id tx-sender)
        (var-set animal-id-nonce new-animal-id)
        (ok new-animal-id)
    )
)

;; Transfer ownership of an animal
(define-public (transfer-ownership (animal-id uint) (new-owner principal))
    (let
        (
            (animal (unwrap! (map-get? animals animal-id) err-not-found))
            (current-history (default-to (list) (map-get? ownership-history animal-id)))
        )
        (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
        (asserts! (not (is-eq tx-sender new-owner)) err-invalid-input)
        
        (map-set animals animal-id (merge animal { owner: new-owner }))
        
        (remove-animal-from-owner animal-id tx-sender)
        (add-animal-to-owner animal-id new-owner)
        
        (map-set ownership-history animal-id
            (unwrap-panic (as-max-len? 
                (append current-history {
                    previous-owner: tx-sender,
                    new-owner: new-owner,
                    transfer-date: burn-block-height
                }) 
                u20
            ))
        )
        
        (ok true)
    )
)

;; Register a veterinarian
(define-public (register-veterinarian 
    (vet-address principal)
    (vet-name (string-ascii 100))
    (license (string-ascii 50))
    )
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? veterinarians vet-address)) err-already-exists)
        
        (map-set veterinarians vet-address
            {
                name: vet-name,
                license: license,
                authorized: true,
                registered-at: burn-block-height
            }
        )
        (ok true)
    )
)

;; Add medical record
(define-public (add-medical-record
    (animal-id uint)
    (record-type (string-ascii 50))
    (description (string-ascii 200))
    (treatment-date uint)
    (next-checkup uint)
    (notes (string-ascii 200))
    )
    (let
        (
            (animal (unwrap! (map-get? animals animal-id) err-not-found))
            (vet (unwrap! (map-get? veterinarians tx-sender) err-not-veterinarian))
            (new-record-id (+ (var-get medical-record-nonce) u1))
            (current-history (default-to (list) (map-get? animal-medical-history animal-id)))
        )
        (asserts! (get authorized vet) err-not-veterinarian)
        (asserts! (> (len record-type) u0) err-invalid-input)
        
        (map-set medical-records new-record-id
            {
                animal-id: animal-id,
                record-type: record-type,
                description: description,
                veterinarian: tx-sender,
                treatment-date: treatment-date,
                next-checkup: next-checkup,
                notes: notes
            }
        )
        
        (map-set animal-medical-history animal-id
            (unwrap-panic (as-max-len? (append current-history new-record-id) u50))
        )
        
        (var-set medical-record-nonce new-record-id)
        (ok new-record-id)
    )
)

;; Add breeding record
(define-public (add-breeding-record
    (animal-id uint)
    (partner-id uint)
    (breeding-date uint)
    (offspring-count uint)
    (offspring-ids (list 10 uint))
    (notes (string-ascii 200))
    )
    (let
        (
            (animal (unwrap! (map-get? animals animal-id) err-not-found))
            (partner (unwrap! (map-get? animals partner-id) err-invalid-animal))
            (new-record-id (+ (var-get breeding-record-nonce) u1))
            (current-history (default-to (list) (map-get? animal-breeding-history animal-id)))
        )
        (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
        (asserts! (not (is-eq animal-id partner-id)) err-invalid-input)
        
        (map-set breeding-records new-record-id
            {
                animal-id: animal-id,
                partner-id: partner-id,
                breeding-date: breeding-date,
                offspring-count: offspring-count,
                offspring-ids: offspring-ids,
                notes: notes
            }
        )
        
        (map-set animal-breeding-history animal-id
            (unwrap-panic (as-max-len? (append current-history new-record-id) u20))
        )
        
        (var-set breeding-record-nonce new-record-id)
        (ok new-record-id)
    )
)

;; Update animal status
(define-public (update-animal-status (animal-id uint) (new-status (string-ascii 20)))
    (let
        (
            (animal (unwrap! (map-get? animals animal-id) err-not-found))
        )
        (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
        (asserts! (> (len new-status) u0) err-invalid-input)
        
        (map-set animals animal-id (merge animal { status: new-status }))
        (ok true)
    )
)

;; Update physical attributes
(define-public (update-physical-attributes
    (animal-id uint)
    (weight uint)
    (height uint)
    (color (string-ascii 50))
    )
    (let
        (
            (animal (unwrap! (map-get? animals animal-id) err-not-found))
        )
        (asserts! (is-eq (get owner animal) tx-sender) err-not-owner)
        
        (map-set animals animal-id (merge animal {
            weight: weight,
            height: height,
            color: color
        }))
        (ok true)
    )
)

;; Revoke veterinarian authorization
(define-public (revoke-veterinarian (vet-address principal))
    (let
        (
            (vet (unwrap! (map-get? veterinarians vet-address) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set veterinarians vet-address (merge vet { authorized: false }))
        (ok true)
    )
)

;; Read-Only Functions

;; Get animal information
(define-read-only (get-animal-info (animal-id uint))
    (ok (map-get? animals animal-id))
)

;; Get owner's animals
(define-read-only (get-owner-animals (owner principal))
    (ok (map-get? owner-animals owner))
)

;; Get medical history
(define-read-only (get-medical-history (animal-id uint))
    (ok (map-get? animal-medical-history animal-id))
)

;; Get specific medical record
(define-read-only (get-medical-record (record-id uint))
    (ok (map-get? medical-records record-id))
)

;; Get breeding history
(define-read-only (get-breeding-history (animal-id uint))
    (ok (map-get? animal-breeding-history animal-id))
)

;; Get specific breeding record
(define-read-only (get-breeding-record (record-id uint))
    (ok (map-get? breeding-records record-id))
)

;; Check if address is veterinarian
(define-read-only (is-veterinarian (address principal))
    (match (map-get? veterinarians address)
        vet (ok (get authorized vet))
        (ok false)
    )
)

;; Get veterinarian info
(define-read-only (get-veterinarian-info (address principal))
    (ok (map-get? veterinarians address))
)

;; Get animal status
(define-read-only (get-animal-status (animal-id uint))
    (match (map-get? animals animal-id)
        animal (ok (some (get status animal)))
        (ok none)
    )
)

;; Verify ownership
(define-read-only (verify-ownership (animal-id uint) (claimed-owner principal))
    (match (map-get? animals animal-id)
        animal (ok (is-eq (get owner animal) claimed-owner))
        (ok false)
    )
)

;; Get ownership history
(define-read-only (get-ownership-history (animal-id uint))
    (ok (map-get? ownership-history animal-id))
)

;; Get current animal ID nonce
(define-read-only (get-animal-count)
    (ok (var-get animal-id-nonce))
)

;; Get total medical records
(define-read-only (get-medical-record-count)
    (ok (var-get medical-record-nonce))
)

;; Get total breeding records
(define-read-only (get-breeding-record-count)
    (ok (var-get breeding-record-nonce))
)

;; title: animal-registry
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

