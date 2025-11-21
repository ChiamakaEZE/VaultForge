;; VaultForge - A Bitcoin-native achievement and incentive platform on Stacks
;; This contract manages builder credentials, task completion records, and incentive distributions

(define-constant PLATFORM-ADMIN tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INSUFFICIENT-PROGRESS (err u402))
(define-constant ERR-INVALID-TASK (err u403))
(define-constant ERR-DUPLICATE-COMPLETION (err u404))
(define-constant ERR-TASK-LOCKED (err u405))

;; Data structures
(define-map builders
  { builder: principal }
  {
    credibility-rating: uint,
    experience-tokens: uint,
    incentive-balance: uint,
    tasks-finished: uint,
    recent-activity: uint
  }
)

(define-map tasks
  { task-id: uint }
  {
    summary: (string-ascii 50),
    incentive-amount: uint,
    complexity-rating: uint,
    is-active: bool
  }
)

(define-map builder-task-records
  { builder: principal, task-id: uint }
  {
    progress-metric: uint,
    completion-verified: bool,
    timestamp-block: uint
  }
)

(define-data-var task-counter uint u0)
(define-data-var platform-incentives-distributed uint u0)

;; Initialize a new builder
(define-public (register-builder)
  (let ((builder-record (map-get? builders { builder: tx-sender })))
    (if (is-some builder-record)
      (err u406) ;; Builder already registered
      (ok (map-set builders
        { builder: tx-sender }
        {
          credibility-rating: u1,
          experience-tokens: u0,
          incentive-balance: u0,
          tasks-finished: u0,
          recent-activity: u0
        }
      ))
    )
  )
)

;; Create a new task (admin only)
(define-public (publish-task (summary (string-ascii 50)) (incentive-amount uint) (complexity-rating uint))
  (if (is-eq tx-sender PLATFORM-ADMIN)
    (let ((new-task-id (var-get task-counter)))
      (map-set tasks
        { task-id: new-task-id }
        {
          summary: summary,
          incentive-amount: incentive-amount,
          complexity-rating: complexity-rating,
          is-active: true
        }
      )
      (var-set task-counter (+ new-task-id u1))
      (ok new-task-id)
    )
    ERR-UNAUTHORIZED
  )
)

;; Start working toward task
(define-public (initiate-task (task-id uint))
  (let ((task-data (map-get? tasks { task-id: task-id })))
    (if (is-none task-data)
      ERR-INVALID-TASK
      (if (not (get is-active (unwrap! task-data ERR-INVALID-TASK)))
        ERR-TASK-LOCKED
        (ok (map-set builder-task-records
          { builder: tx-sender, task-id: task-id }
          {
            progress-metric: u0,
            completion-verified: false,
            timestamp-block: u0
          }
        ))
      )
    )
  )
)

;; Complete task and earn incentives
(define-public (finalize-task (task-id uint) (effort-level uint))
  (let (
    (task-data (map-get? tasks { task-id: task-id }))
    (builder-profile (map-get? builders { builder: tx-sender }))
    (task-record (map-get? builder-task-records { builder: tx-sender, task-id: task-id }))
  )
    (if (is-none task-data)
      ERR-INVALID-TASK
      (if (is-none builder-profile)
        (err u407) ;; Builder not registered
        (if (is-none task-record)
          (err u408) ;; Task not initiated
          (if (get completion-verified (unwrap! task-record ERR-TASK-LOCKED))
            ERR-DUPLICATE-COMPLETION
            (let (
              (payout (get incentive-amount (unwrap! task-data ERR-INVALID-TASK)))
              (current-profile (unwrap! builder-profile (err u407)))
              (updated-experience (+ (get experience-tokens current-profile) u35))
              (updated-balance (+ (get incentive-balance current-profile) payout))
              (updated-credibility (/ updated-experience u100))
            )
              (map-set builder-task-records
                { builder: tx-sender, task-id: task-id }
                {
                  progress-metric: u100,
                  completion-verified: true,
                  timestamp-block: u1
                }
              )
              (map-set builders
                { builder: tx-sender }
                {
                  credibility-rating: (if (> updated-credibility (get credibility-rating current-profile)) updated-credibility (get credibility-rating current-profile)),
                  experience-tokens: updated-experience,
                  incentive-balance: updated-balance,
                  tasks-finished: (+ (get tasks-finished current-profile) u1),
                  recent-activity: u0
                }
              )
              (var-set platform-incentives-distributed (+ (var-get platform-incentives-distributed) payout))
              (ok { payout: payout, updated-credibility: updated-credibility })
            )
          )
        )
      )
    )
  )
)

;; Claim accumulated incentives
(define-public (withdraw-incentives)
  (let ((builder-profile (map-get? builders { builder: tx-sender })))
    (if (is-none builder-profile)
      (err u407)
      (let ((available-balance (get incentive-balance (unwrap! builder-profile (err u407)))))
        (if (> available-balance u0)
          (ok {
            withdrawn-amount: available-balance,
            remaining-balance: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-builder-profile (builder principal))
  (map-get? builders { builder: builder })
)

(define-read-only (get-task-info (task-id uint))
  (map-get? tasks { task-id: task-id })
)

(define-read-only (get-builder-task-record (builder principal) (task-id uint))
  (map-get? builder-task-records { builder: builder, task-id: task-id })
)

(define-read-only (get-platform-incentives-distributed)
  (var-get platform-incentives-distributed)
)