-- Mart model: final reconciliation report
-- This is what stakeholders consume
-- Shows data quality status per account

WITH account_summary AS (

    SELECT * FROM {{ ref('int_account_summary') }}

),

transaction_detail AS (

    SELECT * FROM {{ ref('stg_transactions') }}

),

reconciliation AS (

    SELECT
        a.account_id,
        a.currency,
        a.total_transactions,
        a.total_amount,
        a.avg_amount,
        a.min_amount,
        a.max_amount,
        a.first_transaction_date,
        a.last_transaction_date,
        a.anomaly_flag,

        -- Data quality scoring
        CASE
            WHEN a.anomaly_flag != 'NORMAL'     THEN 'REVIEW_REQUIRED'
            WHEN a.total_transactions = 1        THEN 'SINGLE_TRANSACTION'
            ELSE                                      'CLEAN'
        END                                     AS dq_status,

        -- Count failed transactions for this account
        COUNT(CASE
            WHEN t.status = 'FAILED'
            THEN 1 END)                         AS failed_transaction_count,

        -- Count pending transactions
        COUNT(CASE
            WHEN t.status = 'PENDING'
            THEN 1 END)                         AS pending_transaction_count,

        a.loaded_at

    FROM account_summary a
    LEFT JOIN transaction_detail t
        ON a.account_id = t.account_id
        AND a.currency  = t.currency
    GROUP BY
        a.account_id,
        a.currency,
        a.total_transactions,
        a.total_amount,
        a.avg_amount,
        a.min_amount,
        a.max_amount,
        a.first_transaction_date,
        a.last_transaction_date,
        a.anomaly_flag,
        a.loaded_at

)

SELECT * FROM reconciliation
ORDER BY
    CASE dq_status
        WHEN 'REVIEW_REQUIRED'   THEN 1
        WHEN 'SINGLE_TRANSACTION' THEN 2
        WHEN 'CLEAN'             THEN 3
    END,
    total_amount DESC
