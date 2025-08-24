
;; title: TokenVote
;; version: 1.0.0
;; summary: A token-weighted governance voting system
;; description: Allows token holders to create and vote on proposals with voting power proportional to their token balance

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-proposal-ended (err u103))
(define-constant err-proposal-not-ended (err u104))
(define-constant err-insufficient-tokens (err u105))
(define-constant err-invalid-end-block (err u106))

;; data vars
(define-data-var next-proposal-id uint u1)
(define-data-var min-proposal-tokens uint u1000000) ;; 1 STX minimum to create proposal

;; data maps
(define-map proposals 
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    executed: bool
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { 
    vote: bool,  ;; true = for, false = against
    tokens: uint
  }
)

;; public functions

;; Create a new proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (duration uint))
  (let 
    (
      (proposal-id (var-get next-proposal-id))
      (voter-balance (stx-get-balance tx-sender))
    )
    ;; Check if proposer has minimum tokens
    (asserts! (>= voter-balance (var-get min-proposal-tokens)) err-insufficient-tokens)
    ;; Check if duration is valid (at least 1 block, max 52560 blocks ~ 1 year)
    (asserts! (and (> duration u0) (<= duration u52560)) err-invalid-end-block)
    
    ;; Create the proposal
    (map-set proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        start-block: block-height,
        end-block: (+ block-height duration),
        votes-for: u0,
        votes-against: u0,
        executed: false
      }
    )
    
    ;; Increment next proposal ID
    (var-set next-proposal-id (+ proposal-id u1))
    
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
  (let 
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (voter-balance (stx-get-balance tx-sender))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    ;; Check if proposal exists and is still active
    (asserts! (<= block-height (get end-block proposal)) err-proposal-ended)
    ;; Check if user hasn't voted already
    (asserts! (is-none existing-vote) err-already-voted)
    ;; Check if voter has tokens
    (asserts! (> voter-balance u0) err-insufficient-tokens)
    
    ;; Record the vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-for, tokens: voter-balance }
    )
    
    ;; Update proposal vote counts
    (if vote-for
      ;; Vote for
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) voter-balance) })
      )
      ;; Vote against
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) voter-balance) })
      )
    )
    
    (ok true)
  )
)

;; Execute a proposal (placeholder - in practice would perform the proposed action)
(define-public (execute-proposal (proposal-id uint))
  (let 
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
    )
    ;; Check if proposal has ended
    (asserts! (> block-height (get end-block proposal)) err-proposal-not-ended)
    ;; Check if proposal hasn't been executed yet
    (asserts! (not (get executed proposal)) err-proposal-ended)
    ;; Check if proposal passed (more votes for than against)
    (asserts! (> (get votes-for proposal) (get votes-against proposal)) (err u107))
    
    ;; Mark as executed
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { executed: true })
    )
    
    (ok true)
  )
)

;; Admin function to set minimum proposal tokens
(define-public (set-min-proposal-tokens (new-min uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set min-proposal-tokens new-min)
    (ok true)
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get user's vote on a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get current proposal ID
(define-read-only (get-current-proposal-id)
  (- (var-get next-proposal-id) u1)
)

;; Get minimum proposal tokens
(define-read-only (get-min-proposal-tokens)
  (var-get min-proposal-tokens)
)

;; Check if proposal is active
(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (<= block-height (get end-block proposal))
    false
  )
)

;; Get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (ok {
      votes-for: (get votes-for proposal),
      votes-against: (get votes-against proposal),
      total-votes: (+ (get votes-for proposal) (get votes-against proposal)),
      passed: (> (get votes-for proposal) (get votes-against proposal)),
      executed: (get executed proposal)
    })
    err-not-found
  )
)

