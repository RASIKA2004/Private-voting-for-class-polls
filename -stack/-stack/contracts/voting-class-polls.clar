;; Private Voting for Class Polls
;; Author: Anita's AI Partner :)

;; Contract Owner (Teacher)
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-already-voted (err u101))
(define-constant err-poll-not-open (err u102))

;; Poll state variables
(define-data-var poll-question (string-ascii 100) "")
(define-data-var poll-open bool false)
(define-map votes principal (buff 32)) ;; stores hashed vote for privacy

;; Function 1: Create or open poll (only owner)
(define-public (open-poll (question (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set poll-question question)
    (var-set poll-open true)
    (ok true)
  )
)

;; Function 2: Submit a vote (hashed for privacy)
(define-public (cast-vote (vote-hash (buff 32)))
  (begin
    (asserts! (var-get poll-open) err-poll-not-open)
    (asserts! (is-none (map-get? votes tx-sender)) err-already-voted)
    (map-set votes tx-sender vote-hash)
    (ok true)
  )
)
