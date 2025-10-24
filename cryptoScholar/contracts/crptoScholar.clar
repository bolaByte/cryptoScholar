;; CryptoScholar - Learn and Earn Rewards System
;; A smart contract for solving math problems and logic puzzles to earn tokens

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-solved (err u102))
(define-constant err-incorrect-answer (err u103))
(define-constant err-insufficient-balance (err u104))

;; Data Variables
(define-data-var total-problems uint u0)
(define-data-var token-name (string-ascii 32) "CryptoScholar Token")
(define-data-var token-symbol (string-ascii 10) "SCHOLAR")

;; Data Maps
(define-map problems
  uint
  {
    question: (string-utf8 256),
    answer-hash: (buff 32),
    reward: uint,
    difficulty: uint,
    active: bool,
    solver-count: uint
  }
)

(define-map user-balances principal uint)

(define-map user-solved-problems
  {user: principal, problem-id: uint}
  {solved: bool, timestamp: uint}
)

(define-map user-stats
  principal
  {
    total-solved: uint,
    total-earned: uint,
    level: uint
  }
)

;; Read-only functions
(define-read-only (get-balance (user principal))
  (default-to u0 (map-get? user-balances user))
)

(define-read-only (get-problem (problem-id uint))
  (map-get? problems problem-id)
)

(define-read-only (get-user-stats (user principal))
  (default-to 
    {total-solved: u0, total-earned: u0, level: u1}
    (map-get? user-stats user)
  )
)

(define-read-only (has-solved (user principal) (problem-id uint))
  (default-to 
    false
    (get solved (map-get? user-solved-problems {user: user, problem-id: problem-id}))
  )
)

(define-read-only (get-total-problems)
  (var-get total-problems)
)

(define-read-only (get-token-info)
  {
    name: (var-get token-name),
    symbol: (var-get token-symbol)
  }
)

;; Private functions
(define-private (calculate-level (total-solved uint))
  (+ u1 (/ total-solved u5))
)

;; Public functions
(define-public (create-problem 
  (question (string-utf8 256))
  (answer-hash (buff 32))
  (reward uint)
  (difficulty uint)
)
  (let
    (
      (problem-id (+ (var-get total-problems) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set problems problem-id
      {
        question: question,
        answer-hash: answer-hash,
        reward: reward,
        difficulty: difficulty,
        active: true,
        solver-count: u0
      }
    )
    
    (var-set total-problems problem-id)
    (ok problem-id)
  )
)

(define-public (solve-problem (problem-id uint) (answer (string-utf8 128)))
  (let
    (
      (problem (unwrap! (map-get? problems problem-id) err-not-found))
      (user-solved (has-solved tx-sender problem-id))
      (answer-hash-input (sha256 (unwrap-panic (to-consensus-buff? answer))))
      (current-balance (get-balance tx-sender))
      (current-stats (get-user-stats tx-sender))
    )
    (asserts! (get active problem) err-not-found)
    (asserts! (not user-solved) err-already-solved)
    (asserts! (is-eq answer-hash-input (get answer-hash problem)) err-incorrect-answer)
    
    ;; Mark as solved
    (map-set user-solved-problems
      {user: tx-sender, problem-id: problem-id}
      {solved: true, timestamp: stacks-block-height}
    )
    
    ;; Update problem solver count
    (map-set problems problem-id
      (merge problem {solver-count: (+ (get solver-count problem) u1)})
    )
    
    ;; Award tokens
    (map-set user-balances tx-sender
      (+ current-balance (get reward problem))
    )
    
    ;; Update user stats
    (map-set user-stats tx-sender
      {
        total-solved: (+ (get total-solved current-stats) u1),
        total-earned: (+ (get total-earned current-stats) (get reward problem)),
        level: (calculate-level (+ (get total-solved current-stats) u1))
      }
    )
    
    (ok {
      reward: (get reward problem),
      new-balance: (+ current-balance (get reward problem)),
      new-level: (calculate-level (+ (get total-solved current-stats) u1))
    })
  )
)

(define-public (deactivate-problem (problem-id uint))
  (let
    (
      (problem (unwrap! (map-get? problems problem-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set problems problem-id
      (merge problem {active: false})
    )
    (ok true)
  )
)

(define-public (transfer (amount uint) (recipient principal))
  (let
    (
      (sender-balance (get-balance tx-sender))
      (recipient-balance (get-balance recipient))
    )
    (asserts! (>= sender-balance amount) err-insufficient-balance)
    
    (map-set user-balances tx-sender (- sender-balance amount))
    (map-set user-balances recipient (+ recipient-balance amount))
    
    (ok true)
  )
)

;; Initialize contract with sample problems
(map-set problems u1
  {
    question: u"What is 15 + 27?",
    answer-hash: 0x5c3c89c644e1b1e8c8e5e8a5c5e5e5e5c8e5e8a5c5e5e5e5c8e5e8a5c5e5e5e5,
    reward: u10,
    difficulty: u1,
    active: true,
    solver-count: u0
  }
)

(var-set total-problems u1)