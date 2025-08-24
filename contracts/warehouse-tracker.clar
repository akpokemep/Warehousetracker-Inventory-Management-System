;; WarehouseTracker - Decentralized Inventory Management
;; Track inventory levels, movements, and warehouse operations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-stock (err u102))
(define-constant err-invalid-quantity (err u103))

;; Data Variables
(define-data-var warehouse-count uint u0)

;; Data Maps
(define-map warehouses
    { warehouse-id: uint }
    {
        name: (string-ascii 50),
        location: (string-ascii 100),
        manager: principal,
        active: bool
    }
)

(define-map inventory
    { warehouse-id: uint, product-sku: (string-ascii 20) }
    {
        quantity: uint,
        min-threshold: uint,
        last-updated: uint
    }
)

(define-map inventory-movements
    { movement-id: uint }
    {
        warehouse-id: uint,
        product-sku: (string-ascii 20),
        movement-type: (string-ascii 10),
        quantity: uint,
        timestamp: uint,
        operator: principal
    }
)

(define-data-var movement-counter uint u0)

;; Public Functions

(define-public (create-warehouse (name (string-ascii 50)) (location (string-ascii 100)) (manager principal))
    (let
        (
            (new-id (+ (var-get warehouse-count) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set warehouses
            { warehouse-id: new-id }
            {
                name: name,
                location: location,
                manager: manager,
                active: true
            }
        )
        (var-set warehouse-count new-id)
        (ok new-id)
    )
)

(define-public (add-inventory (warehouse-id uint) (product-sku (string-ascii 20)) (quantity uint) (min-threshold uint))
    (let
        (
            (warehouse-data (unwrap! (map-get? warehouses { warehouse-id: warehouse-id }) err-not-found))
            (current-inventory (default-to { quantity: u0, min-threshold: u0, last-updated: u0 }
                               (map-get? inventory { warehouse-id: warehouse-id, product-sku: product-sku })))
        )
        (asserts! (> quantity u0) err-invalid-quantity)
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager warehouse-data))) err-owner-only)
        (map-set inventory
            { warehouse-id: warehouse-id, product-sku: product-sku }
            {
                quantity: (+ (get quantity current-inventory) quantity),
                min-threshold: min-threshold,
                last-updated: stacks-block-height
            }
        )
        (record-movement warehouse-id product-sku "IN" quantity)
        (ok true)
    )
)

(define-public (remove-inventory (warehouse-id uint) (product-sku (string-ascii 20)) (quantity uint))
    (let
        (
            (warehouse-data (unwrap! (map-get? warehouses { warehouse-id: warehouse-id }) err-not-found))
            (current-inventory (unwrap! (map-get? inventory { warehouse-id: warehouse-id, product-sku: product-sku }) err-not-found))
        )
        (asserts! (>= (get quantity current-inventory) quantity) err-insufficient-stock)
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager warehouse-data))) err-owner-only)
        (map-set inventory
            { warehouse-id: warehouse-id, product-sku: product-sku }
            {
                quantity: (- (get quantity current-inventory) quantity),
                min-threshold: (get min-threshold current-inventory),
                last-updated: stacks-block-height
            }
        )
        (record-movement warehouse-id product-sku "OUT" quantity)
        (ok true)
    )
)

;; Private Functions

(define-private (record-movement (warehouse-id uint) (product-sku (string-ascii 20)) (movement-type (string-ascii 10)) (quantity uint))
    (let
        (
            (movement-id (+ (var-get movement-counter) u1))
        )
        (map-set inventory-movements
            { movement-id: movement-id }
            {
                warehouse-id: warehouse-id,
                product-sku: product-sku,
                movement-type: movement-type,
                quantity: quantity,
                timestamp: stacks-block-height,
                operator: tx-sender
            }
        )
        (var-set movement-counter movement-id)
        movement-id
    )
)

;; Read Only Functions

(define-read-only (get-warehouse (warehouse-id uint))
    (map-get? warehouses { warehouse-id: warehouse-id })
)

(define-read-only (get-inventory (warehouse-id uint) (product-sku (string-ascii 20)))
    (map-get? inventory { warehouse-id: warehouse-id, product-sku: product-sku })
)

(define-read-only (get-movement (movement-id uint))
    (map-get? inventory-movements { movement-id: movement-id })
)

(define-read-only (get-warehouse-count)
    (var-get warehouse-count)
)

(define-read-only (check-low-stock (warehouse-id uint) (product-sku (string-ascii 20)))
    (match (map-get? inventory { warehouse-id: warehouse-id, product-sku: product-sku })
        inventory-data (< (get quantity inventory-data) (get min-threshold inventory-data))
        false
    )
)