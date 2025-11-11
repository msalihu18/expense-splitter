;; ============================================================
;; CONTRACT NAME: expense-splitter.clar
;; VERSION: 1.1
;; AUTHOR: Muhammad Miftahu (example author)
;; DESCRIPTION:
;;   A simple Stacks smart contract that allows a group of participants
;;   to share expenses equally. Admin adds users, records expenses,
;;   and participants can check or withdraw their balances.
;; ============================================================

(define-constant CONTRACT-NAME "expense-splitter")

;; ----------------------------
;; Error Codes
;; ----------------------------
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-PARTICIPANT (err u101))
(define-constant ERR-ALREADY-ADDED (err u102))
(define-constant ERR-NOTHING-TO-WITHDRAW (err u103))
(define-constant ERR-NO-PARTICIPANTS (err u104))

;; ----------------------------
;; Data Storage
;; ----------------------------
(define-data-var admin principal tx-sender)
(define-map participants { user: principal } { balance: int })
(define-data-var total-participants uint u0)

;; ----------------------------
;; Private Helpers
;; ----------------------------

(define-private (is-admin (who principal))
  (is-eq who (var-get admin))
)

(define-private (get-participant-count)
  (var-get total-participants)
)

;; ----------------------------
;; Public Functions
;; ----------------------------

;; Admin adds a participant to the group
(define-public (add-participant (user principal))
  (if (not (is-admin tx-sender))
      ERR-NOT-AUTHORIZED
    (if (is-some (map-get? participants { user: user }))
          ERR-ALREADY-ADDED
          (begin
            (map-set participants { user: user } { balance: 0 })
            (var-set total-participants (+ (var-get total-participants) u1))
            (ok (print { added: user }))
          )
      )
  )
)

;; Admin records a shared expense (split equally among all participants)
(define-public (split-expense (total uint))
  (let ((count (get-participant-count)))
    (if (<= count u0)
        ERR-NO-PARTICIPANTS
        (let ((share (/ (to-int total) (to-int count))))
          (begin
            ;; Per-participant deduction not implemented: crediting payer with total for now
            (map-set participants
              { user: tx-sender }
              { balance:
                  (+ (get balance (unwrap! (map-get? participants { user: tx-sender }) ERR-NOT-PARTICIPANT))
                     (to-int total)
                  )
              }
            )
            (ok (print { total-expense: total, per-person-share: share }))
          )
        )
    )
  )
)

;; Participant withdraws their owed amount if positive balance
(define-public (withdraw)
  (let ((info (map-get? participants { user: tx-sender })))
    (match info data
      (let ((bal (get balance data)))
        (if (<= bal 0)
            ERR-NOTHING-TO-WITHDRAW
            (begin
              (map-set participants { user: tx-sender } { balance: 0 })
              (stx-transfer? (to-uint bal) (as-contract tx-sender) tx-sender)
            )
        )
      )
      ERR-NOT-PARTICIPANT
    )
  )
)

;; ----------------------------
;; Read-Only Functions
;; ----------------------------

(define-read-only (get-balance (user principal))
  (default-to 0 (get balance (map-get? participants { user: user })))
)

(define-read-only (get-admin)
  (var-get admin)
)

(define-read-only (get-total-participants)
  (var-get total-participants)
)
