;; title: AcademicDAO
;; version: 1.0.0
;; summary: University communities fund bounties for curriculum change proposals that pass faculty senate votes
;; description: This contract manages curriculum change proposals with community-funded bounties
;; that are distributed upon approval by faculty senate votes.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-already-voted (err u105))
(define-constant err-proposal-closed (err u106))
(define-constant err-insufficient-votes (err u107))
(define-constant err-proposal-not-approved (err u108))
(define-constant err-already-claimed (err u109))
(define-constant err-invalid-status (err u110))

;; data vars
(define-data-var proposal-nonce uint u0)
(define-data-var minimum-quorum uint u5) ;; Minimum number of faculty votes required
(define-data-var voting-period uint u1440) ;; Voting period in blocks (~10 days)

;; data maps
;; Store proposal details
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    bounty-amount: uint,
    status: (string-ascii 20), ;; "active", "approved", "rejected", "claimed"
    created-at: uint,
    voting-ends-at: uint,
    yes-votes: uint,
    no-votes: uint
  }
)

;; Track faculty members
(define-map faculty-members
  { member: principal }
  { is-active: bool }
)

;; Track votes for each proposal
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool } ;; true = yes, false = no
)

;; Track bounty contributions
(define-map contributions
  { proposal-id: uint, contributor: principal }
  { amount: uint }
)

;; public functions

;; Add or remove faculty members (only contract owner can do this)
(define-public (add-faculty-member (member principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set faculty-members { member: member } { is-active: true }))
  )
)

(define-public (remove-faculty-member (member principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set faculty-members { member: member } { is-active: false }))
  )
)

;; Create a new curriculum change proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (proposal-id (+ (var-get proposal-nonce) u1))
    )
    (asserts! (> (len title) u0) err-invalid-amount)
    (map-set proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        bounty-amount: u0,
        status: "active",
        created-at: stacks-block-height,
        voting-ends-at: (+ stacks-block-height (var-get voting-period)),
        yes-votes: u0,
        no-votes: u0
      }
    )
    (var-set proposal-nonce proposal-id)
    (ok proposal-id)
  )
)

;; Fund a proposal bounty
(define-public (fund-proposal (proposal-id uint) (amount uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (current-contribution (default-to u0 (get amount (map-get? contributions { proposal-id: proposal-id, contributor: tx-sender }))))
    )
    (asserts! (is-eq (get status proposal) "active") err-proposal-closed)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    ;; Update contribution record
    (map-set contributions
      { proposal-id: proposal-id, contributor: tx-sender }
      { amount: (+ current-contribution amount) }
    )

    ;; Update proposal bounty amount
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { bounty-amount: (+ (get bounty-amount proposal) amount) })
    )

    (ok true)
  )
)

;; Faculty vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-yes bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (faculty-status (unwrap! (map-get? faculty-members { member: tx-sender }) err-unauthorized))
    )
    ;; Verify voter is active faculty
    (asserts! (get is-active faculty-status) err-unauthorized)

    ;; Verify proposal is still active
    (asserts! (is-eq (get status proposal) "active") err-proposal-closed)

    ;; Verify voting period hasn't ended
    (asserts! (<= stacks-block-height (get voting-ends-at proposal)) err-proposal-closed)

    ;; Verify hasn't already voted
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) err-already-voted)

    ;; Record vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-yes }
    )

    ;; Update vote counts
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        yes-votes: (if vote-yes (+ (get yes-votes proposal) u1) (get yes-votes proposal)),
        no-votes: (if vote-yes (get no-votes proposal) (+ (get no-votes proposal) u1))
      })
    )

    (ok true)
  )
)

;; Finalize proposal voting and determine outcome
(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
    )
    ;; Verify proposal is active
    (asserts! (is-eq (get status proposal) "active") err-invalid-status)

    ;; Verify voting period has ended
    (asserts! (> stacks-block-height (get voting-ends-at proposal)) err-proposal-closed)

    ;; Verify minimum quorum met
    (asserts! (>= total-votes (var-get minimum-quorum)) err-insufficient-votes)

    ;; Determine outcome
    (if (> (get yes-votes proposal) (get no-votes proposal))
      ;; Proposal approved
      (begin
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { status: "approved" })
        )
        (ok "approved")
      )
      ;; Proposal rejected - return funds to contributors
      (begin
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { status: "rejected" })
        )
        (ok "rejected")
      )
    )
  )
)

;; Claim bounty (only proposer can claim if approved)
(define-public (claim-bounty (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
    )
    ;; Verify caller is proposer
    (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)

    ;; Verify proposal is approved
    (asserts! (is-eq (get status proposal) "approved") err-proposal-not-approved)

    ;; Verify bounty hasn't been claimed
    (asserts! (> (get bounty-amount proposal) u0) err-already-claimed)

    ;; Transfer bounty to proposer
    (try! (as-contract (stx-transfer? (get bounty-amount proposal) tx-sender (get proposer proposal))))

    ;; Update proposal status
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        status: "claimed",
        bounty-amount: u0
      })
    )

    (ok true)
  )
)

;; Refund contributor if proposal is rejected
(define-public (claim-refund (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (contribution (unwrap! (map-get? contributions { proposal-id: proposal-id, contributor: tx-sender }) err-not-found))
      (refund-amount (get amount contribution))
    )
    ;; Verify proposal is rejected
    (asserts! (is-eq (get status proposal) "rejected") err-invalid-status)

    ;; Verify contribution exists and hasn't been refunded
    (asserts! (> refund-amount u0) err-already-claimed)

    ;; Transfer refund to contributor
    (try! (as-contract (stx-transfer? refund-amount tx-sender tx-sender)))

    ;; Mark as refunded
    (map-set contributions
      { proposal-id: proposal-id, contributor: tx-sender }
      { amount: u0 }
    )

    (ok true)
  )
)

;; Admin function to update minimum quorum
(define-public (set-minimum-quorum (new-quorum uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set minimum-quorum new-quorum))
  )
)

;; Admin function to update voting period
(define-public (set-voting-period (new-period uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set voting-period new-period))
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals { proposal-id: proposal-id }))
)

;; Check if address is faculty member
(define-read-only (is-faculty-member (member principal))
  (ok (default-to false (get is-active (map-get? faculty-members { member: member }))))
)

;; Get vote for a specific voter on a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get contribution amount
(define-read-only (get-contribution (proposal-id uint) (contributor principal))
  (ok (map-get? contributions { proposal-id: proposal-id, contributor: contributor }))
)

;; Get current proposal nonce
(define-read-only (get-proposal-count)
  (ok (var-get proposal-nonce))
)

;; Get minimum quorum
(define-read-only (get-minimum-quorum)
  (ok (var-get minimum-quorum))
)

;; Get voting period
(define-read-only (get-voting-period)
  (ok (var-get voting-period))
)
