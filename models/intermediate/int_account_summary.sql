-- Intermediate model: account-level business logic
-- Aggregates transactions per account
-- Flags anomalies using window functions

WITH transactions AS (

    SELECT * FROM {{ ref('stg_transactions') }}
    WHERE status = 'COMPLETED'
      AND account_id IS NOT NULL

),

account_summary AS (

    SELECT
        account_id,
        currency,

        -- Transaction counts
        COUNT(*)                           AS total_transactions,

        -- Financial aggregates
        SUM(amount)                        AS total_amount,
        AVG(amount)                        AS avg_amount,
        MIN(amount)                        AS min_amount,
        MAX(amount)                        AS max_amount,

        -- Date range
        MIN(transaction_date)              AS first_transaction_date,
        MAX(transaction_date)              AS last_transaction_date,

        CASE
            -- Rule 1: Negative amounts -- check first
            WHEN MIN(amount) < 0
            THEN 'NEGATIVE_AMOUNT_ANOMALY'

            -- Rule 2: Absolute high value threshold
            WHEN MAX(amount) > 500000
            THEN 'HIGH_VALUE_ANOMALY'

            -- Rule 3: Spike relative to account average
            WHEN MAX(amount) > AVG(amount) * 10
            THEN 'SPIKE_ANOMALY'

            ELSE 'NORMAL'
        END                                AS anomaly_flag,

        CURRENT_TIMESTAMP                  AS loaded_at

    FROM transactions
    GROUP BY account_id, currency

)

SELECT * FROM account_summary
