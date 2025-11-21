;; title: WorkFlow
;; version: 1.0.0
;; summary: Remote work infrastructure oracle aggregating collaboration tech adoption and distributed workforce trends
;; description: This contract enables authorized oracles to submit workforce metrics, aggregates the data,
;;              and creates synthetic trading positions based on remote work trends.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-invalid-data (err u102))
(define-constant err-position-not-found (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-already-authorized (err u105))
(define-constant err-not-authorized (err u106))

;; Data Variables
(define-data-var total-data-points uint u0)
(define-data-var position-counter uint u0)
(define-data-var min-oracle-count uint u3)

;; Data Maps

;; Authorized oracle providers
(define-map authorized-oracles principal bool)

;; Collaboration tool adoption metrics (tool-name -> adoption-data)
(define-map collaboration-metrics
    { tool-name: (string-ascii 50), submission-id: uint }
    {
        adoption-rate: uint,  ;; Percentage * 100 (e.g., 7550 = 75.50%)
        active-users: uint,
        data-provider: principal,
        timestamp: uint
    }
)

;; Distributed workforce trends (category -> trend-data)
(define-map workforce-trends
    { category: (string-ascii 50), submission-id: uint }
    {
        trend-score: uint,    ;; Score 0-10000
        geographic-spread: uint, ;; Number of countries
        remote-percentage: uint, ;; Percentage * 100
        data-provider: principal,
        timestamp: uint
    }
)

;; Synthetic trading positions
(define-map trading-positions
    { position-id: uint }
    {
        position-type: (string-ascii 20), ;; "LONG" or "SHORT"
        underlying-metric: (string-ascii 50),
        entry-value: uint,
        current-value: uint,
        creator: principal,
        is-active: bool,
        created-at: uint
    }
)

;; Aggregated metrics for decision making
(define-map aggregated-data
    { metric-key: (string-ascii 50) }
    {
        total-submissions: uint,
        average-value: uint,
        last-updated: uint
    }
)

;; User position holdings
(define-map user-positions
    { user: principal, position-id: uint }
    { shares: uint }
)

;; Public Functions

;; Administrative function to authorize oracle providers
(define-public (authorize-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? authorized-oracles oracle)) err-already-authorized)
        (ok (map-set authorized-oracles oracle true))
    )
)

;; Administrative function to revoke oracle authorization
(define-public (revoke-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some (map-get? authorized-oracles oracle)) err-not-authorized)
        (ok (map-delete authorized-oracles oracle))
    )
)

;; Submit collaboration tool metrics (oracle only)
(define-public (submit-collaboration-metric
    (tool-name (string-ascii 50))
    (adoption-rate uint)
    (active-users uint))
    (let
        (
            (submission-id (var-get total-data-points))
        )
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (<= adoption-rate u10000) err-invalid-data)

        (map-set collaboration-metrics
            { tool-name: tool-name, submission-id: submission-id }
            {
                adoption-rate: adoption-rate,
                active-users: active-users,
                data-provider: tx-sender,
                timestamp: stacks-block-height
            }
        )

        (var-set total-data-points (+ submission-id u1))
        (update-aggregated-metric tool-name adoption-rate)
        (ok submission-id)
    )
)

;; Submit workforce trend data (oracle only)
(define-public (submit-workforce-trend
    (category (string-ascii 50))
    (trend-score uint)
    (geographic-spread uint)
    (remote-percentage uint))
    (let
        (
            (submission-id (var-get total-data-points))
        )
        (asserts! (is-authorized tx-sender) err-unauthorized)
        (asserts! (<= trend-score u10000) err-invalid-data)
        (asserts! (<= remote-percentage u10000) err-invalid-data)

        (map-set workforce-trends
            { category: category, submission-id: submission-id }
            {
                trend-score: trend-score,
                geographic-spread: geographic-spread,
                remote-percentage: remote-percentage,
                data-provider: tx-sender,
                timestamp: stacks-block-height
            }
        )

        (var-set total-data-points (+ submission-id u1))
        (update-aggregated-metric category trend-score)
        (ok submission-id)
    )
)

;; Create a synthetic trading position based on aggregated metrics
(define-public (create-trading-position
    (position-type (string-ascii 20))
    (underlying-metric (string-ascii 50))
    (shares uint))
    (let
        (
            (position-id (+ (var-get position-counter) u1))
            (metric-data (unwrap! (map-get? aggregated-data { metric-key: underlying-metric }) err-invalid-data))
            (entry-value (get average-value metric-data))
        )
        (asserts! (> shares u0) err-invalid-data)
        (asserts! (>= (get total-submissions metric-data) (var-get min-oracle-count)) err-invalid-data)

        (map-set trading-positions
            { position-id: position-id }
            {
                position-type: position-type,
                underlying-metric: underlying-metric,
                entry-value: entry-value,
                current-value: entry-value,
                creator: tx-sender,
                is-active: true,
                created-at: stacks-block-height
            }
        )

        (map-set user-positions
            { user: tx-sender, position-id: position-id }
            { shares: shares }
        )

        (var-set position-counter position-id)
        (ok position-id)
    )
)

;; Update position current value (can be called by anyone, uses latest aggregated data)
(define-public (update-position-value (position-id uint))
    (let
        (
            (position (unwrap! (map-get? trading-positions { position-id: position-id }) err-position-not-found))
            (metric-key (get underlying-metric position))
            (metric-data (unwrap! (map-get? aggregated-data { metric-key: metric-key }) err-invalid-data))
            (new-value (get average-value metric-data))
        )
        (asserts! (get is-active position) err-invalid-data)

        (ok (map-set trading-positions
            { position-id: position-id }
            (merge position { current-value: new-value })
        ))
    )
)

;; Close a trading position (only position creator)
(define-public (close-position (position-id uint))
    (let
        (
            (position (unwrap! (map-get? trading-positions { position-id: position-id }) err-position-not-found))
        )
        (asserts! (is-eq tx-sender (get creator position)) err-unauthorized)
        (asserts! (get is-active position) err-invalid-data)

        (ok (map-set trading-positions
            { position-id: position-id }
            (merge position { is-active: false })
        ))
    )
)

;; Set minimum oracle count required for position creation
(define-public (set-min-oracle-count (new-min uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set min-oracle-count new-min))
    )
)

;; Read-only Functions

;; Check if an address is an authorized oracle
(define-read-only (is-authorized (oracle principal))
    (default-to false (map-get? authorized-oracles oracle))
)

;; Get collaboration metric by tool and submission ID
(define-read-only (get-collaboration-metric (tool-name (string-ascii 50)) (submission-id uint))
    (map-get? collaboration-metrics { tool-name: tool-name, submission-id: submission-id })
)

;; Get workforce trend by category and submission ID
(define-read-only (get-workforce-trend (category (string-ascii 50)) (submission-id uint))
    (map-get? workforce-trends { category: category, submission-id: submission-id })
)

;; Get aggregated data for a metric
(define-read-only (get-aggregated-data (metric-key (string-ascii 50)))
    (map-get? aggregated-data { metric-key: metric-key })
)

;; Get trading position details
(define-read-only (get-trading-position (position-id uint))
    (map-get? trading-positions { position-id: position-id })
)

;; Get user's position holdings
(define-read-only (get-user-position (user principal) (position-id uint))
    (map-get? user-positions { user: user, position-id: position-id })
)

;; Calculate position profit/loss
(define-read-only (calculate-position-pnl (position-id uint))
    (match (map-get? trading-positions { position-id: position-id })
        position
        (let
            (
                (entry (get entry-value position))
                (current (get current-value position))
                (is-long (is-eq (get position-type position) "LONG"))
            )
            (if is-long
                (ok (if (>= current entry)
                    {
                        pnl: (- current entry),
                        pnl-percentage: (/ (* (- current entry) u10000) entry),
                        is-profit: true
                    }
                    {
                        pnl: (- entry current),
                        pnl-percentage: (/ (* (- entry current) u10000) entry),
                        is-profit: false
                    }
                ))
                (ok (if (>= entry current)
                    {
                        pnl: (- entry current),
                        pnl-percentage: (/ (* (- entry current) u10000) entry),
                        is-profit: true
                    }
                    {
                        pnl: (- current entry),
                        pnl-percentage: (/ (* (- current entry) u10000) entry),
                        is-profit: false
                    }
                ))
            )
        )
        err-position-not-found
    )
)

;; Get total data points submitted
(define-read-only (get-total-data-points)
    (ok (var-get total-data-points))
)

;; Get current position counter
(define-read-only (get-position-counter)
    (ok (var-get position-counter))
)

;; Get minimum oracle count
(define-read-only (get-min-oracle-count)
    (ok (var-get min-oracle-count))
)

;; Private Functions

;; Update aggregated metric with new data point
(define-private (update-aggregated-metric (metric-key (string-ascii 50)) (new-value uint))
    (let
        (
            (current-data (default-to
                { total-submissions: u0, average-value: u0, last-updated: u0 }
                (map-get? aggregated-data { metric-key: metric-key })
            ))
            (submissions (get total-submissions current-data))
            (current-avg (get average-value current-data))
            (new-total (+ submissions u1))
            (new-avg (/ (+ (* current-avg submissions) new-value) new-total))
        )
        (map-set aggregated-data
            { metric-key: metric-key }
            {
                total-submissions: new-total,
                average-value: new-avg,
                last-updated: stacks-block-height
            }
        )
    )
)
