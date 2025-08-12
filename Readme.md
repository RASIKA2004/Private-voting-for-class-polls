# Private Voting for Class Polls – Clarity Smart Contract

## 1. Project Title

**Private Voting for Class Polls – Clarity Smart Contract**

---

## 2. Project Description

This project implements a **secure and private voting system** for classroom polls using the Clarity programming language (Stacks smart contracts).

Key features:

* Each student can **vote only once**.
* Individual votes are stored privately (no public disclosure of who voted for whom).
* Only the teacher (contract owner) can view the aggregated poll results.

The contract intentionally provides **only two public functions**: `vote` and `get-results`.

---

## 3. Project Vision

To provide a **simple, auditable, and privacy-preserving** voting mechanism for classrooms that:

* Protects students' voting choices.
* Ensures one-person-one-vote.
* Allows the teacher to obtain final tallies without revealing individual ballots.

---

## 4. Future Scope

* Add poll lifecycle controls (start time, end time, auto-close).
* Support multiple concurrent polls.
* Add zero-knowledge or encrypted ballots so even the teacher can't see per-voter choices (only totals).
* Provide front-end integration (web UI) for students and teachers.
* Allow result publishing (anonymous) after poll closes.

---

## 5. Contract Add (Address)

(To be filled after deployment)

Example format after deployment:
`ST3W725294KH5J20TWDRM9HW0828ZZ53T4FYEF9K7.voting-class-polls`

-<img width="805" height="564" alt="image" src="https://github.com/user-attachments/assets/64837bbd-4b2d-4b9e-8f93-f95fc111bd36" />
--

## Contract: Clarity source (2 public functions)

> Save this file as `private-voting.clar` before deployment.

```clarity
;; Private Voting for Class Polls
;; Only two public functions: vote and get-results

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-already-voted (err u101))
(define-constant err-invalid-candidate (err u102))

;; Allowed candidates list (adjust names as needed)
(define-constant candidates-list (list "Alice" "Bob" "Charlie"))

;; Map: voter principal -> candidate (private mapping)
(define-map votes principal (string-ascii 50))

;; Map: candidate -> vote count
(define-map vote-counts (string-ascii 50) uint)

;; Function 1: vote (students call this once)
(define-public (vote (candidate (string-ascii 50)))
  (begin
    ;; Validate candidate exists in the allowed list
    (asserts! (is-some (element-index candidates-list candidate)) err-invalid-candidate)
    ;; Ensure voter hasn't already voted
    (asserts! (is-none (map-get? votes tx-sender)) err-already-voted)
    ;; Record the voter's choice privately
    (map-set votes tx-sender candidate)
    ;; Increment total for the candidate
    (map-set vote-counts candidate
             (+ (default-to u0 (map-get? vote-counts candidate)) u1))
    (ok true)))

;; Function 2: get-results (only contract owner / teacher)
(define-public (get-results)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    ;; Return the entire vote-counts map (candidate => count)
    (ok vote-counts)))
```

---

## Quick Deployment Notes

1. Put `private-voting.clar` into your Stacks deployment flow (e.g., via the Stacks CLI or a web IDE that supports Clarity).
2. Set the `contract-owner` at deployment by calling functions from the teacher account.
3. After deployment, update the `Contract Add` section above with the deployed contract address.

---

## Usage

* Students call `(vote "Alice")` (or other candidate name) from their wallet account.
* The teacher calls `(get-results)` to fetch the candidate tallies.

---

If you want this as separate files (README.md and private-voting.clar) or packaged for GitHub, tell me and I will create them for you.
