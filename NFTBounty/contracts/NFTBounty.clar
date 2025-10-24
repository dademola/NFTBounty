;; NFTBounty - Commission Marketplace for Digital Creators
;; Where art meets opportunity in the decentralized world

;; Constants
(define-constant contract-admin tx-sender)
(define-constant err-commission-missing (err u501))
(define-constant err-forbidden (err u502))
(define-constant err-completed (err u503))
(define-constant err-funds-low (err u504))
(define-constant err-bad-data (err u505))
(define-constant err-time-up (err u506))

;; Data variables
(define-data-var commission-id uint u0)
(define-data-var platform-cut uint u250) ;; 2.5%

;; Commission board
(define-map art-commissions
  uint
  {
    patron: principal,
    brief: (string-ascii 100),
    payment: uint,
    cutoff: uint,
    status: (string-ascii 12), ;; "active", "claimed", "void"
    artist: (optional principal)
  }
)

;; Artist portfolios
(define-map creator-stats
  principal
  {
    works-completed: uint,
    prestige: uint,
    total-earned: uint
  }
)

;; Read-only functions
(define-read-only (view-commission (id uint))
  (map-get? art-commissions id)
)

(define-read-only (view-creator (artist principal))
  (map-get? creator-stats artist)
)

(define-read-only (commission-count)
  (var-get commission-id)
)

(define-read-only (calculate-cut (amount uint))
  (/ (* amount (var-get platform-cut)) u10000)
)

;; Private functions
(define-private (upgrade-creator (artist principal) (payment uint))
  (let ((stats (default-to {works-completed: u0, prestige: u75, total-earned: u0} (map-get? creator-stats artist))))
    (map-set creator-stats artist {
      works-completed: (+ (get works-completed stats) u1),
      prestige: (+ (get prestige stats) u25),
      total-earned: (+ (get total-earned stats) payment)
    })
  )
)

;; Public functions

;; Open commission
(define-public (open-commission 
  (brief (string-ascii 100))
  (payment-offer uint)
  (timeframe uint))
  (let ((id (+ (var-get commission-id) u1))
        (cutoff (+ block-height timeframe)))
    
    (asserts! (and (>= (len brief) u1) (<= (len brief) u100)) err-bad-data)
    (asserts! (> payment-offer u0) err-bad-data)
    (asserts! (> timeframe u0) err-bad-data)
    (asserts! (>= (stx-get-balance tx-sender) payment-offer) err-funds-low)
    
    (try! (stx-transfer? payment-offer tx-sender (as-contract tx-sender)))
    
    (map-set art-commissions id {
      patron: tx-sender,
      brief: brief,
      payment: payment-offer,
      cutoff: cutoff,
      status: "active",
      artist: none
    })
    
    (var-set commission-id id)
    (ok id)
  )
)

;; Accept commission
(define-public (accept-commission (id uint))
  (let ((commission (unwrap! (map-get? art-commissions id) err-commission-missing)))
    (asserts! (is-eq (get status commission) "active") err-completed)
    (asserts! (<= block-height (get cutoff commission)) err-time-up)
    (asserts! (not (is-eq tx-sender (get patron commission))) err-forbidden)
    
    (let ((payment (get payment commission))
          (cut (calculate-cut payment))
          (artist-pay (- payment cut)))
      
      (map-set art-commissions id (merge commission {
        status: "claimed",
        artist: (some tx-sender)
      }))
      
      (try! (as-contract (stx-transfer? artist-pay tx-sender tx-sender)))
      (upgrade-creator tx-sender artist-pay)
      
      (ok artist-pay)
    )
  )
)

;; Revoke commission
(define-public (revoke-commission (id uint))
  (let ((commission (unwrap! (map-get? art-commissions id) err-commission-missing)))
    (asserts! (is-eq tx-sender (get patron commission)) err-forbidden)
    (asserts! (is-eq (get status commission) "active") err-completed)
    
    (map-set art-commissions id (merge commission {status: "void"}))
    (try! (as-contract (stx-transfer? (get payment commission) tx-sender (get patron commission))))
    
    (ok id)
  )
)

;; Extend timeframe
(define-public (extend-time (id uint) (additional uint))
  (let ((commission (unwrap! (map-get? art-commissions id) err-commission-missing)))
    (asserts! (is-eq tx-sender (get patron commission)) err-forbidden)
    (asserts! (is-eq (get status commission) "active") err-completed)
    
    (map-set art-commissions id (merge commission {
      cutoff: (+ (get cutoff commission) additional)
    }))
    
    (ok (+ (get cutoff commission) additional))
  )
)

;; Bonus payment
(define-public (bonus-artist (artist principal) (bonus uint))
  (begin
    (asserts! (not (is-eq (as-contract tx-sender) artist)) err-bad-data)
    (asserts! (> bonus u0) err-bad-data)
    (asserts! (>= (stx-get-balance tx-sender) bonus) err-funds-low)
    (asserts! (not (is-eq tx-sender artist)) err-forbidden)
    
    (try! (stx-transfer? bonus tx-sender artist))
    
    (let ((stats (default-to {works-completed: u0, prestige: u75, total-earned: u0} (map-get? creator-stats artist))))
      (map-set creator-stats artist (merge stats {
        prestige: (+ (get prestige stats) u10),
        total-earned: (+ (get total-earned stats) bonus)
      }))
    )
    
    (ok bonus)
  )
)

;; Admin function
(define-public (set-platform-cut (new-cut uint))
  (begin
    (asserts! (is-eq tx-sender contract-admin) err-forbidden)
    (asserts! (<= new-cut u1200) err-bad-data)
    (var-set platform-cut new-cut)
    (ok new-cut)
  )
)

(print "NFTBounty live - Commission your dreams!")