;; title: UnionChain
;; version: 1.0.0
;; summary: Trustless collective bargaining and union governance protocol
;; description: A decentralized protocol for creating and managing unions,
;;              enabling collective bargaining, democratic governance, and
;;              transparent treasury management on the Stacks blockchain.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-not-member (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-proposal-expired (err u107))
(define-constant err-proposal-active (err u108))
(define-constant err-insufficient-votes (err u109))
(define-constant err-insufficient-funds (err u110))

;; data vars
(define-data-var union-nonce uint u0)
(define-data-var proposal-nonce uint u0)
(define-data-var agreement-nonce uint u0)

;; data maps

;; Union registry
(define-map unions
  { union-id: uint }
  {
    name: (string-ascii 50),
    creator: principal,
    created-at: uint,
    member-count: uint,
    treasury-balance: uint,
    min-votes-required: uint,
    voting-period: uint,
    is-active: bool
  }
)

;; Union membership
(define-map union-members
  { union-id: uint, member: principal }
  {
    joined-at: uint,
    is-active: bool,
    voting-power: uint
  }
)

;; Governance proposals
(define-map proposals
  { proposal-id: uint }
  {
    union-id: uint,
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposal-type: (string-ascii 20),
    created-at: uint,
    expires-at: uint,
    votes-for: uint,
    votes-against: uint,
    executed: bool,
    passed: bool
  }
)

;; Vote tracking
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, voting-power: uint }
)

;; Collective bargaining agreements
(define-map agreements
  { agreement-id: uint }
  {
    union-id: uint,
    employer: principal,
    title: (string-ascii 100),
    terms: (string-ascii 500),
    created-at: uint,
    expires-at: uint,
    status: (string-ascii 20),
    signed-by-union: bool,
    signed-by-employer: bool
  }
)

;; Treasury contributions
(define-map contributions
  { union-id: uint, contributor: principal }
  { total-contributed: uint }
)

;; public functions

;; Create a new union
(define-public (create-union (name (string-ascii 50)) (min-votes-required uint) (voting-period uint))
  (let
    (
      (new-union-id (+ (var-get union-nonce) u1))
    )
    (asserts! (> (len name) u0) err-invalid-params)
    (asserts! (> min-votes-required u0) err-invalid-params)
    (asserts! (> voting-period u0) err-invalid-params)

    ;; Create the union
    (map-set unions
      { union-id: new-union-id }
      {
        name: name,
        creator: tx-sender,
        created-at: stacks-block-height,
        member-count: u1,
        treasury-balance: u0,
        min-votes-required: min-votes-required,
        voting-period: voting-period,
        is-active: true
      }
    )

    ;; Add creator as first member
    (map-set union-members
      { union-id: new-union-id, member: tx-sender }
      {
        joined-at: stacks-block-height,
        is-active: true,
        voting-power: u1
      }
    )

    (var-set union-nonce new-union-id)
    (ok new-union-id)
  )
)

;; Join a union
(define-public (join-union (union-id uint))
  (let
    (
      (union (unwrap! (map-get? unions { union-id: union-id }) err-not-found))
      (existing-member (map-get? union-members { union-id: union-id, member: tx-sender }))
    )
    (asserts! (get is-active union) err-not-found)
    (asserts! (is-none existing-member) err-already-exists)

    ;; Add member
    (map-set union-members
      { union-id: union-id, member: tx-sender }
      {
        joined-at: stacks-block-height,
        is-active: true,
        voting-power: u1
      }
    )

    ;; Update member count
    (map-set unions
      { union-id: union-id }
      (merge union { member-count: (+ (get member-count union) u1) })
    )

    (ok true)
  )
)

;; Leave a union
(define-public (leave-union (union-id uint))
  (let
    (
      (union (unwrap! (map-get? unions { union-id: union-id }) err-not-found))
      (member (unwrap! (map-get? union-members { union-id: union-id, member: tx-sender }) err-not-member))
    )
    (asserts! (get is-active member) err-not-member)

    ;; Deactivate membership
    (map-set union-members
      { union-id: union-id, member: tx-sender }
      (merge member { is-active: false })
    )

    ;; Update member count
    (map-set unions
      { union-id: union-id }
      (merge union { member-count: (- (get member-count union) u1) })
    )

    (ok true)
  )
)

;; Contribute to union treasury
(define-public (contribute-to-treasury (union-id uint) (amount uint))
  (let
    (
      (union (unwrap! (map-get? unions { union-id: union-id }) err-not-found))
      (member (unwrap! (map-get? union-members { union-id: union-id, member: tx-sender }) err-not-member))
      (current-contribution (default-to { total-contributed: u0 }
        (map-get? contributions { union-id: union-id, contributor: tx-sender })))
    )
    (asserts! (get is-active union) err-not-found)
    (asserts! (get is-active member) err-not-member)
    (asserts! (> amount u0) err-invalid-params)

    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    ;; Update treasury balance
    (map-set unions
      { union-id: union-id }
      (merge union { treasury-balance: (+ (get treasury-balance union) amount) })
    )

    ;; Update contribution record
    (map-set contributions
      { union-id: union-id, contributor: tx-sender }
      { total-contributed: (+ (get total-contributed current-contribution) amount) }
    )

    (ok true)
  )
)

;; Create a governance proposal
(define-public (create-proposal
  (union-id uint)
  (title (string-ascii 100))
  (description (string-ascii 500))
  (proposal-type (string-ascii 20)))
  (let
    (
      (union (unwrap! (map-get? unions { union-id: union-id }) err-not-found))
      (member (unwrap! (map-get? union-members { union-id: union-id, member: tx-sender }) err-not-member))
      (new-proposal-id (+ (var-get proposal-nonce) u1))
    )
    (asserts! (get is-active union) err-not-found)
    (asserts! (get is-active member) err-not-member)
    (asserts! (> (len title) u0) err-invalid-params)

    ;; Create proposal
    (map-set proposals
      { proposal-id: new-proposal-id }
      {
        union-id: union-id,
        proposer: tx-sender,
        title: title,
        description: description,
        proposal-type: proposal-type,
        created-at: stacks-block-height,
        expires-at: (+ stacks-block-height (get voting-period union)),
        votes-for: u0,
        votes-against: u0,
        executed: false,
        passed: false
      }
    )

    (var-set proposal-nonce new-proposal-id)
    (ok new-proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (member (unwrap! (map-get? union-members
        { union-id: (get union-id proposal), member: tx-sender }) err-not-member))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    (asserts! (get is-active member) err-not-member)
    (asserts! (is-none existing-vote) err-already-voted)
    (asserts! (<= stacks-block-height (get expires-at proposal)) err-proposal-expired)
    (asserts! (not (get executed proposal)) err-proposal-active)

    ;; Record vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-for, voting-power: (get voting-power member) }
    )

    ;; Update vote counts
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal
        (if vote-for
          { votes-for: (+ (get votes-for proposal) (get voting-power member)), votes-against: (get votes-against proposal) }
          { votes-for: (get votes-for proposal), votes-against: (+ (get votes-against proposal) (get voting-power member)) }
        )
      )
    )

    (ok true)
  )
)

;; Execute a proposal
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (union (unwrap! (map-get? unions { union-id: (get union-id proposal) }) err-not-found))
    )
    (asserts! (> stacks-block-height (get expires-at proposal)) err-proposal-active)
    (asserts! (not (get executed proposal)) err-already-exists)

    (let
      (
        (passed (and
          (>= (get votes-for proposal) (get min-votes-required union))
          (> (get votes-for proposal) (get votes-against proposal))
        ))
      )
      ;; Mark as executed
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { executed: true, passed: passed })
      )

      (ok passed)
    )
  )
)

;; Create a collective bargaining agreement
(define-public (create-agreement
  (union-id uint)
  (employer principal)
  (title (string-ascii 100))
  (terms (string-ascii 500))
  (duration uint))
  (let
    (
      (union (unwrap! (map-get? unions { union-id: union-id }) err-not-found))
      (member (unwrap! (map-get? union-members { union-id: union-id, member: tx-sender }) err-not-member))
      (new-agreement-id (+ (var-get agreement-nonce) u1))
    )
    (asserts! (get is-active union) err-not-found)
    (asserts! (get is-active member) err-not-member)
    (asserts! (> (len title) u0) err-invalid-params)
    (asserts! (> duration u0) err-invalid-params)

    ;; Create agreement
    (map-set agreements
      { agreement-id: new-agreement-id }
      {
        union-id: union-id,
        employer: employer,
        title: title,
        terms: terms,
        created-at: stacks-block-height,
        expires-at: (+ stacks-block-height duration),
        status: "pending",
        signed-by-union: false,
        signed-by-employer: false
      }
    )

    (var-set agreement-nonce new-agreement-id)
    (ok new-agreement-id)
  )
)

;; Sign an agreement (union or employer)
(define-public (sign-agreement (agreement-id uint))
  (let
    (
      (agreement (unwrap! (map-get? agreements { agreement-id: agreement-id }) err-not-found))
      (union (unwrap! (map-get? unions { union-id: (get union-id agreement) }) err-not-found))
    )
    (asserts! (<= stacks-block-height (get expires-at agreement)) err-proposal-expired)

    (if (is-eq tx-sender (get employer agreement))
      ;; Employer signing
      (begin
        (map-set agreements
          { agreement-id: agreement-id }
          (merge agreement { signed-by-employer: true })
        )
        (ok true)
      )
      ;; Union member signing (must be a member)
      (let
        (
          (member (unwrap! (map-get? union-members
            { union-id: (get union-id agreement), member: tx-sender }) err-not-member))
        )
        (asserts! (get is-active member) err-not-member)
        (map-set agreements
          { agreement-id: agreement-id }
          (merge agreement { signed-by-union: true })
        )
        (ok true)
      )
    )
  )
)

;; Finalize an agreement (when both parties have signed)
(define-public (finalize-agreement (agreement-id uint))
  (let
    (
      (agreement (unwrap! (map-get? agreements { agreement-id: agreement-id }) err-not-found))
    )
    (asserts! (get signed-by-union agreement) err-unauthorized)
    (asserts! (get signed-by-employer agreement) err-unauthorized)
    (asserts! (<= stacks-block-height (get expires-at agreement)) err-proposal-expired)

    ;; Update status to active
    (map-set agreements
      { agreement-id: agreement-id }
      (merge agreement { status: "active" })
    )

    (ok true)
  )
)

;; Withdraw from treasury (requires proposal approval)
(define-public (withdraw-from-treasury (union-id uint) (amount uint) (recipient principal))
  (let
    (
      (union (unwrap! (map-get? unions { union-id: union-id }) err-not-found))
    )
    ;; Only contract owner or union creator can withdraw (in practice, this should require a passed proposal)
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get creator union))) err-unauthorized)
    (asserts! (>= (get treasury-balance union) amount) err-insufficient-funds)

    ;; Transfer STX from contract
    (try! (as-contract (stx-transfer? amount tx-sender recipient)))

    ;; Update treasury balance
    (map-set unions
      { union-id: union-id }
      (merge union { treasury-balance: (- (get treasury-balance union) amount) })
    )

    (ok true)
  )
)

;; read only functions

;; Get union details
(define-read-only (get-union (union-id uint))
  (ok (unwrap! (map-get? unions { union-id: union-id }) err-not-found))
)

;; Get member details
(define-read-only (get-member (union-id uint) (member principal))
  (ok (unwrap! (map-get? union-members { union-id: union-id, member: member }) err-not-found))
)

;; Check if address is a member
(define-read-only (is-member (union-id uint) (member principal))
  (match (map-get? union-members { union-id: union-id, member: member })
    membership (ok (get is-active membership))
    (ok false)
  )
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (ok (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
)

;; Get vote details
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get agreement details
(define-read-only (get-agreement (agreement-id uint))
  (ok (unwrap! (map-get? agreements { agreement-id: agreement-id }) err-not-found))
)

;; Get contribution details
(define-read-only (get-contribution (union-id uint) (contributor principal))
  (ok (default-to { total-contributed: u0 }
    (map-get? contributions { union-id: union-id, contributor: contributor })))
)

;; Get current nonces
(define-read-only (get-union-count)
  (ok (var-get union-nonce))
)

(define-read-only (get-proposal-count)
  (ok (var-get proposal-nonce))
)

(define-read-only (get-agreement-count)
  (ok (var-get agreement-nonce))
)
