;; ScholarHub - Decentralized Academic Research Collaboration Protocol
;; A smart contract for managing research funding and peer review through token staking

;; Constants
(define-constant dean-address tx-sender)
(define-constant err-dean-only (err u300))
(define-constant err-scholar-missing (err u301))
(define-constant err-insufficient-tokens (err u302))
(define-constant err-scholar-registered (err u303))
(define-constant err-invalid-token-amount (err u304))
(define-constant err-research-concluded (err u305))
(define-constant err-review-submitted (err u306))
(define-constant err-not-qualified-scholar (err u307))

;; Data Variables
(define-data-var total-research-tokens uint u0)
(define-data-var research-proposal-counter uint u0)
(define-data-var peer-review-threshold uint u85) ;; 85% peer approval threshold

;; Data Maps
(define-map academic-scholars 
    principal 
    {
        research-tokens: uint,
        reputation-score: uint,
        last-publication-block: uint,
        is-verified: bool
    }
)

(define-map research-proposals 
    uint 
    {
        principal-investigator: principal,
        research-title: (string-ascii 100),
        abstract: (string-utf8 500),
        positive-reviews: uint,
        negative-reviews: uint,
        review-deadline: uint,
        funded: bool,
        research-field: (string-ascii 20)
    }
)

(define-map peer-reviews 
    {proposal-id: uint, reviewer: principal}
    {recommendation: bool, academic-weight: uint}
)

(define-map reputation-metrics
    principal
    {
        score: uint,
        last-evaluation: uint,
        publications: uint
    }
)

;; Read-only functions
(define-read-only (get-scholar-details (scholar principal))
    (map-get? academic-scholars scholar)
)

(define-read-only (get-research-proposal (proposal-id uint))
    (map-get? research-proposals proposal-id)
)

(define-read-only (get-peer-review (proposal-id uint) (reviewer principal))
    (map-get? peer-reviews {proposal-id: proposal-id, reviewer: reviewer})
)

(define-read-only (get-reputation-score (scholar principal))
    (map-get? reputation-metrics scholar)
)

(define-read-only (get-total-research-tokens)
    (var-get total-research-tokens)
)

(define-read-only (get-proposal-count)
    (var-get research-proposal-counter)
)

(define-read-only (calculate-academic-weight (scholar principal))
    (let ((scholar-data (unwrap! (map-get? academic-scholars scholar) u0))
          (reputation-data (default-to {score: u50, last-evaluation: u0, publications: u0} 
                                    (map-get? reputation-metrics scholar))))
        (* (get research-tokens scholar-data) (get score reputation-data))
    )
)

(define-read-only (is-research-active (proposal-id uint))
    (match (map-get? research-proposals proposal-id)
        proposal (< stacks-block-height (get review-deadline proposal))
        false
    )
)

;; Public functions
(define-public (contribute-research-tokens (tokens uint))
    (let ((current-balance (stx-get-balance tx-sender))
          (existing-scholar (default-to {research-tokens: u0, reputation-score: u50, last-publication-block: stacks-block-height, is-verified: false}
                                    (map-get? academic-scholars tx-sender))))
        (asserts! (>= current-balance tokens) err-insufficient-tokens)
        (asserts! (> tokens u0) err-invalid-token-amount)
        
        (try! (stx-transfer? tokens tx-sender (as-contract tx-sender)))
        
        (map-set academic-scholars tx-sender 
            {
                research-tokens: (+ (get research-tokens existing-scholar) tokens),
                reputation-score: (get reputation-score existing-scholar),
                last-publication-block: stacks-block-height,
                is-verified: true
            }
        )
        
        (var-set total-research-tokens (+ (var-get total-research-tokens) tokens))
        
        ;; Initialize reputation if new scholar
        (if (is-eq (get research-tokens existing-scholar) u0)
            (map-set reputation-metrics tx-sender 
                {score: u50, last-evaluation: stacks-block-height, publications: u0})
            true
        )
        
        (ok tokens)
    )
)

(define-public (withdraw-research-tokens (tokens uint))
    (let ((scholar-data (unwrap! (map-get? academic-scholars tx-sender) err-scholar-missing)))
        (asserts! (>= (get research-tokens scholar-data) tokens) err-insufficient-tokens)
        (asserts! (> tokens u0) err-invalid-token-amount)
        
        (try! (as-contract (stx-transfer? tokens tx-sender tx-sender)))
        
        (let ((remaining-tokens (- (get research-tokens scholar-data) tokens)))
            (if (is-eq remaining-tokens u0)
                (map-delete academic-scholars tx-sender)
                (map-set academic-scholars tx-sender 
                    (merge scholar-data {research-tokens: remaining-tokens})
                )
            )
        )
        
        (var-set total-research-tokens (- (var-get total-research-tokens) tokens))
        (ok tokens)
    )
)

(define-public (submit-research-proposal (research-title (string-ascii 100)) 
                               (abstract (string-utf8 500))
                               (research-field (string-ascii 20))
                               (review-period uint))
    (let ((proposal-id (+ (var-get research-proposal-counter) u1))
          (scholar-data (unwrap! (map-get? academic-scholars tx-sender) err-not-qualified-scholar)))
        
        (asserts! (get is-verified scholar-data) err-not-qualified-scholar)
        (asserts! (> (get research-tokens scholar-data) u750) err-insufficient-tokens) ;; Minimum tokens to propose
        
        (map-set research-proposals proposal-id 
            {
                principal-investigator: tx-sender,
                research-title: research-title,
                abstract: abstract,
                positive-reviews: u0,
                negative-reviews: u0,
                review-deadline: (+ stacks-block-height review-period),
                funded: false,
                research-field: research-field
            }
        )
        
        (var-set research-proposal-counter proposal-id)
        (ok proposal-id)
    )
)

(define-public (submit-peer-review (proposal-id uint) (recommend bool))
    (let ((proposal-data (unwrap! (map-get? research-proposals proposal-id) err-scholar-missing))
          (scholar-data (unwrap! (map-get? academic-scholars tx-sender) err-not-qualified-scholar))
          (academic-weight (calculate-academic-weight tx-sender))
          (review-key {proposal-id: proposal-id, reviewer: tx-sender}))
        
        (asserts! (get is-verified scholar-data) err-not-qualified-scholar)
        (asserts! (< stacks-block-height (get review-deadline proposal-data)) err-research-concluded)
        (asserts! (is-none (map-get? peer-reviews review-key)) err-review-submitted)
        
        (map-set peer-reviews review-key {recommendation: recommend, academic-weight: academic-weight})
        
        (if recommend
            (map-set research-proposals proposal-id 
                (merge proposal-data {positive-reviews: (+ (get positive-reviews proposal-data) academic-weight)}))
            (map-set research-proposals proposal-id 
                (merge proposal-data {negative-reviews: (+ (get negative-reviews proposal-data) academic-weight)}))
        )
        
        ;; Update reputation for peer review participation
        (boost-reputation tx-sender u4)
        (ok true)
    )
)

(define-public (finalize-funding-decision (proposal-id uint))
    (let ((proposal-data (unwrap! (map-get? research-proposals proposal-id) err-scholar-missing)))
        (asserts! (>= stacks-block-height (get review-deadline proposal-data)) err-research-concluded)
        (asserts! (not (get funded proposal-data)) err-scholar-registered)
        
        (let ((total-reviews (+ (get positive-reviews proposal-data) (get negative-reviews proposal-data)))
              (approval-rate (if (> total-reviews u0) 
                               (/ (* (get positive-reviews proposal-data) u100) total-reviews) 
                               u0)))
            
            (map-set research-proposals proposal-id 
                (merge proposal-data {funded: true}))
            
            ;; If proposal approved, boost PI reputation
            (if (>= approval-rate (var-get peer-review-threshold))
                (begin
                    (boost-reputation (get principal-investigator proposal-data) u12)
                    (ok {approved: true, approval-rate: approval-rate})
                )
                (ok {approved: false, approval-rate: approval-rate})
            )
        )
    )
)

(define-public (claim-research-incentives)
    (let ((scholar-data (unwrap! (map-get? academic-scholars tx-sender) err-not-qualified-scholar))
          (blocks-since-publication (- stacks-block-height (get last-publication-block scholar-data)))
          (reputation-data (default-to {score: u50, last-evaluation: u0, publications: u0} 
                                    (map-get? reputation-metrics tx-sender)))
          (incentive-amount (/ (* (get research-tokens scholar-data) (get score reputation-data) blocks-since-publication) u12000)))
        
        (asserts! (get is-verified scholar-data) err-not-qualified-scholar)
        (asserts! (> incentive-amount u0) err-invalid-token-amount)
        
        (map-set academic-scholars tx-sender 
            (merge scholar-data {last-publication-block: stacks-block-height}))
        
        (ok incentive-amount)
    )
)

(define-public (modify-peer-review-threshold (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender dean-address) err-dean-only)
        (asserts! (and (>= new-threshold u1) (<= new-threshold u100)) err-invalid-token-amount)
        (var-set peer-review-threshold new-threshold)
        (ok new-threshold)
    )
)

;; Private functions
(define-private (boost-reputation (scholar principal) (points uint))
    (let ((current-data (default-to {score: u50, last-evaluation: u0, publications: u0} 
                          (map-get? reputation-metrics scholar)))
          (boosted-score (+ (get score current-data) points))
          (final-score (if (<= boosted-score u100) boosted-score u100)))
        (map-set reputation-metrics scholar 
            {
                score: final-score,
                last-evaluation: stacks-block-height,
                publications: (+ (get publications current-data) u1)
            }
        )
    )
)

;; Contract initialization
(begin
    (map-set reputation-metrics dean-address 
        {score: u100, last-evaluation: stacks-block-height, publications: u0})
)