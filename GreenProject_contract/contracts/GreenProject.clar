
;; title: GreenProject
;; version: 1.0.0
;; summary: A voting system for environmental project funding decisions
;; description: This contract allows users to propose environmental projects and vote on them for funding

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROJECT_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_VOTED (err u102))
(define-constant ERR_VOTING_CLOSED (err u103))
(define-constant ERR_INSUFFICIENT_FUNDS (err u104))
(define-constant MIN_VOTING_PERIOD u144) ;; ~24 hours in blocks

;; data vars
(define-data-var next-project-id uint u1)
(define-data-var contract-balance uint u0)

;; data maps
(define-map projects 
  uint 
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    funding-goal: uint,
    votes-for: uint,
    votes-against: uint,
    voting-end-block: uint,
    funded: bool
  }
)

(define-map votes 
  {project-id: uint, voter: principal} 
  {vote: bool, amount: uint}
)

(define-map user-voting-power principal uint)

;; public functions

;; Function to set voting power for users (only contract owner)
(define-public (set-voting-power (user principal) (power uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set user-voting-power user power))
  )
)

;; Function to propose a new environmental project
(define-public (propose-project 
  (title (string-ascii 100)) 
  (description (string-ascii 500)) 
  (funding-goal uint))
  (let
    (
      (project-id (var-get next-project-id))
      (voting-end (+ block-height MIN_VOTING_PERIOD))
    )
    (map-set projects project-id
      {
        proposer: tx-sender,
        title: title,
        description: description,
        funding-goal: funding-goal,
        votes-for: u0,
        votes-against: u0,
        voting-end-block: voting-end,
        funded: false
      }
    )
    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

;; Function to vote on a project
(define-public (vote-on-project (project-id uint) (support bool))
  (let
    (
      (project (unwrap! (map-get? projects project-id) ERR_PROJECT_NOT_FOUND))
      (voter-power (default-to u1 (map-get? user-voting-power tx-sender)))
    )
    ;; Check if voting period is still active
    (asserts! (< block-height (get voting-end-block project)) ERR_VOTING_CLOSED)
    ;; Check if user has already voted
    (asserts! (is-none (map-get? votes {project-id: project-id, voter: tx-sender})) ERR_ALREADY_VOTED)
    
    ;; Record the vote
    (map-set votes {project-id: project-id, voter: tx-sender} {vote: support, amount: voter-power})
    
    ;; Update project vote counts
    (if support
      (map-set projects project-id 
        (merge project {votes-for: (+ (get votes-for project) voter-power)}))
      (map-set projects project-id 
        (merge project {votes-against: (+ (get votes-against project) voter-power)}))
    )
    (ok true)
  )
)

;; Function to fund a project (only if voting passed)
(define-public (fund-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) ERR_PROJECT_NOT_FOUND))
    )
    ;; Check if voting period has ended
    (asserts! (>= block-height (get voting-end-block project)) ERR_VOTING_CLOSED)
    ;; Check if project hasn't been funded yet
    (asserts! (not (get funded project)) ERR_UNAUTHORIZED)
    ;; Check if votes-for > votes-against
    (asserts! (> (get votes-for project) (get votes-against project)) ERR_UNAUTHORIZED)
    ;; Check if contract has sufficient balance
    (asserts! (>= (var-get contract-balance) (get funding-goal project)) ERR_INSUFFICIENT_FUNDS)
    
    ;; Mark project as funded and transfer funds
    (map-set projects project-id (merge project {funded: true}))
    (var-set contract-balance (- (var-get contract-balance) (get funding-goal project)))
    
    ;; Transfer funds to project proposer
    (try! (stx-transfer? (get funding-goal project) (as-contract tx-sender) (get proposer project)))
    (ok true)
  )
)

;; Function to deposit funds to contract (for funding projects)
(define-public (deposit-funds (amount uint))
  (begin
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set contract-balance (+ (var-get contract-balance) amount))
    (ok amount)
  )
)

;; read only functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects project-id)
)

;; Get user's vote on a specific project
(define-read-only (get-user-vote (project-id uint) (user principal))
  (map-get? votes {project-id: project-id, voter: user})
)

;; Get user's voting power
(define-read-only (get-voting-power (user principal))
  (default-to u1 (map-get? user-voting-power user))
)

;; Get contract balance
(define-read-only (get-contract-balance)
  (var-get contract-balance)
)

;; Get next project ID
(define-read-only (get-next-project-id)
  (var-get next-project-id)
)

;; Check if project voting is active
(define-read-only (is-voting-active (project-id uint))
  (match (map-get? projects project-id)
    project (< block-height (get voting-end-block project))
    false
  )
)

;; private functions
;;

