;; Digital Asset Marketplace & NFT Royalty Management Smart Contract
;; 
;; A comprehensive blockchain-based digital asset marketplace that provides
;; automated NFT trading, royalty distribution, and creator earnings management
;; across decentralized networks. The system employs advanced pricing algorithms for
;; market analysis, automated royalty calculations, and transparent revenue
;; sharing to protect creators and collectors in the digital asset ecosystem.

(define-constant marketplace-owner tx-sender)

;; System error codes and validation responses
(define-constant ERR-UNAUTHORIZED-USER (err u100))
(define-constant ERR-ASSET-NOT-FOUND (err u101))
(define-constant ERR-DUPLICATE-LISTING (err u102))
(define-constant ERR-INVALID-PARAMS (err u103))
(define-constant ERR-INSUFFICIENT-PAYMENT (err u104))
(define-constant ERR-TRANSACTION-BLOCKED (err u105))
(define-constant ERR-ASSET-UNAVAILABLE (err u106))
(define-constant ERR-SALE-COMPLETED (err u107))
(define-constant ERR-INVALID-CREATOR (err u108))
(define-constant ERR-OWNERSHIP-DISPUTE (err u109))

;; Market analysis thresholds for pricing evaluation
(define-constant underpriced-threshold-multiplier u50)        ;; 50% below market average
(define-constant fair-price-threshold-multiplier u150)       ;; Within 50% of market average  
(define-constant overpriced-threshold-multiplier u300)       ;; 200% above market average

;; Marketplace fee structure for different transaction types (basis points)
(define-constant basic-marketplace-fee u250)      ;; 2.5%
(define-constant premium-marketplace-fee u500)    ;; 5%
(define-constant luxury-marketplace-fee u1000)    ;; 10%

;; System operational limits and boundaries
(define-constant max-asset-title-length u100)
(define-constant min-listing-price u1000000)    ;; 1 STX minimum
(define-constant max-asset-id u999999)
(define-constant max-transaction-id u999999)

;; GLOBAL STATE VARIABLES

(define-data-var total-listed-assets uint u0)
(define-data-var total-marketplace-volume uint u0)
(define-data-var marketplace-treasury-balance uint u0)
(define-data-var next-asset-id uint u1)
(define-data-var next-transaction-id uint u1)

;; DATA STRUCTURES AND STORAGE MAPS

;; Primary digital asset registry
(define-map asset-registry
  { asset-id: uint }
  {
    creator-address: principal,
    asset-title: (string-ascii 100),
    floor-price-microstx: uint,
    current-price-microstx: uint,
    last-sale-block-height: uint,
    total-sales-count: uint,
    is-asset-active: bool,
    price-volatility-events: uint
  }
)

;; Historical transaction archive
(define-map transaction-history
  { asset-id: uint, transaction-sequence: uint }
  {
    sale-price-microstx: uint,
    sold-at-block-height: uint,
    transaction-timestamp: uint,
    price-variance-percentage: uint
  }
)

;; Market manipulation investigation database
(define-map market-investigations
  { investigation-id: uint }
  {
    flagged-asset-id: uint,
    opened-at-block-height: uint,
    manipulation-type: (string-ascii 10),
    estimated-loss-microstx: uint,
    is-investigation-closed: bool,
    closed-at-block-height: (optional uint)
  }
)

;; Curator and marketplace moderator registry
(define-map authorized-curators
  { curator-address: principal }
  { has-curation-rights: bool }
)

;; Creator asset portfolio management
(define-map creator-portfolios
  { creator-address: principal }
  { total-assets-created: uint }
)

;; INPUT VALIDATION AND SECURITY FUNCTIONS

;; Validate principal address format and authenticity
(define-private (is-valid-address (address principal))
  (not (is-eq address 'SP000000000000000000002Q6VF78))
)

;; Validate asset identifier within acceptable range
(define-private (is-valid-asset-id (asset-id uint))
  (and 
    (> asset-id u0)
    (<= asset-id max-asset-id)
  )
)

;; Validate transaction identifier
(define-private (is-valid-transaction-id (tx-id uint))
  (and 
    (> tx-id u0)
    (<= tx-id max-transaction-id)
  )
)

;; Validate listing price parameters
(define-private (is-valid-price (price uint))
  (and 
    (>= price min-listing-price)
    (<= price u999999999999)
  )
)

;; Validate asset title format
(define-private (is-valid-title (title (string-ascii 100)))
  (and 
    (> (len title) u0)
    (<= (len title) max-asset-title-length)
  )
)

;; ACCESS CONTROL AND AUTHORIZATION

;; Check if caller has marketplace administration privileges
(define-private (has-marketplace-admin-rights)
  (is-eq tx-sender marketplace-owner)
)

;; Verify curator authorization status
(define-private (has-curator-privileges (curator-address principal))
  (default-to false 
    (get has-curation-rights 
      (map-get? authorized-curators { curator-address: curator-address })
    )
  )
)

;; Verify asset creator ownership rights
(define-private (is-asset-creator (asset-id uint) (caller principal))
  (match (map-get? asset-registry { asset-id: asset-id })
    asset-data (is-eq (get creator-address asset-data) caller)
    false
  )
)

;; Check if asset exists in marketplace
(define-private (asset-exists-in-marketplace (asset-id uint))
  (is-some (map-get? asset-registry { asset-id: asset-id }))
)

;; Check if investigation exists
(define-private (investigation-exists (investigation-id uint))
  (is-some (map-get? market-investigations { investigation-id: investigation-id }))
)

;; MARKET ANALYSIS AND PRICE DISCOVERY

;; Calculate price variance percentage from floor price
(define-private (calculate-price-variance (floor-price uint) (current-price uint))
  (if (is-eq floor-price u0)
    u100 ;; Default neutral score for new assets
    (/ (* current-price u100) floor-price)
  )
)

;; Determine market sentiment based on pricing anomalies
(define-private (assess-market-sentiment (variance-percentage uint))
  (if (<= variance-percentage underpriced-threshold-multiplier)
    "underpriced"
    (if (>= variance-percentage overpriced-threshold-multiplier)
      "overpriced"
      (if (>= variance-percentage fair-price-threshold-multiplier)
        "volatile"
        "stable"
      )
    )
  )
)

;; Calculate appropriate marketplace fee based on price tier
(define-private (calculate-marketplace-fee (sale-price uint))
  (if (>= sale-price u100000000)  ;; 100 STX+
    luxury-marketplace-fee
    (if (>= sale-price u10000000)  ;; 10 STX+
      premium-marketplace-fee
      basic-marketplace-fee
    )
  )
)

;; CURATOR MANAGEMENT SYSTEM

;; Grant curation rights to new marketplace curator
(define-public (authorize-curator (curator-address principal))
  (begin
    (asserts! (has-marketplace-admin-rights) ERR-UNAUTHORIZED-USER)
    (asserts! (is-valid-address curator-address) ERR-INVALID-CREATOR)
    (asserts! (not (is-eq curator-address marketplace-owner)) ERR-INVALID-PARAMS)
    
    (map-set authorized-curators 
      { curator-address: curator-address } 
      { has-curation-rights: true }
    )
    (ok true)
  )
)

;; Revoke curation rights from curator
(define-public (revoke-curator-rights (curator-address principal))
  (begin
    (asserts! (has-marketplace-admin-rights) ERR-UNAUTHORIZED-USER)
    (asserts! (is-valid-address curator-address) ERR-INVALID-CREATOR)
    
    (map-set authorized-curators 
      { curator-address: curator-address } 
      { has-curation-rights: false }
    )
    (ok true)
  )
)

;; DIGITAL ASSET LISTING AND MANAGEMENT

;; List new digital asset in the marketplace
(define-public (list-digital-asset (creator-address principal) (asset-title (string-ascii 100)))
  (let (
    (new-asset-id (var-get next-asset-id))
    (current-creator-portfolio (default-to { total-assets-created: u0 } 
      (map-get? creator-portfolios { creator-address: creator-address })
    ))
  )
    (asserts! (has-marketplace-admin-rights) ERR-UNAUTHORIZED-USER)
    (asserts! (is-valid-address creator-address) ERR-INVALID-CREATOR)
    (asserts! (is-valid-title asset-title) ERR-INVALID-PARAMS)
    
    ;; Create new asset listing entry
    (map-set asset-registry
      { asset-id: new-asset-id }
      {
        creator-address: creator-address,
        asset-title: asset-title,
        floor-price-microstx: u0,
        current-price-microstx: u0,
        last-sale-block-height: block-height,
        total-sales-count: u0,
        is-asset-active: true,
        price-volatility-events: u0
      }
    )
    
    ;; Update creator portfolio statistics
    (map-set creator-portfolios
      { creator-address: creator-address }
      { total-assets-created: (+ (get total-assets-created current-creator-portfolio) u1) }
    )
    
    ;; Update global marketplace counters
    (var-set next-asset-id (+ new-asset-id u1))
    (var-set total-listed-assets (+ (var-get total-listed-assets) u1))
    
    (ok new-asset-id)
  )
)

;; Remove asset from marketplace
(define-public (delist-asset (asset-id uint))
  (let (
    (asset-data (unwrap! (map-get? asset-registry { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
  )
    (asserts! (is-valid-asset-id asset-id) ERR-INVALID-PARAMS)
    (asserts! (or (has-marketplace-admin-rights) (is-asset-creator asset-id tx-sender)) ERR-UNAUTHORIZED-USER)
    
    (map-set asset-registry
      { asset-id: asset-id }
      (merge asset-data { is-asset-active: false })
    )
    
    (ok true)
  )
)

;; Relist previously delisted asset
(define-public (relist-asset (asset-id uint))
  (let (
    (asset-data (unwrap! (map-get? asset-registry { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
  )
    (asserts! (has-marketplace-admin-rights) ERR-UNAUTHORIZED-USER)
    (asserts! (is-valid-asset-id asset-id) ERR-INVALID-PARAMS)
    
    (map-set asset-registry
      { asset-id: asset-id }
      (merge asset-data { is-asset-active: true })
    )
    
    (ok true)
  )
)
