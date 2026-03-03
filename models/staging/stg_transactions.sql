-- Staging model: clean and standardize raw transaction data
-- This is the first layer -- raw data comes in, clean data goes out

WITH source AS (

    SELECT * FROM raw_transactions

),

cleaned AS (

    SELECT
        transaction_id,
        account_id,

        -- Standardize amount to 2 decimal places
        ROUND(CAST(amount AS DECIMAL), 2)     AS amount,

        -- Standardize currency to uppercase
        UPPER(TRIM(currency))                  AS currency,

        -- Standardize status to uppercase
        UPPER(TRIM(status))                    AS status,

        -- Cast date properly
        CAST(transaction_date AS DATE)         AS transaction_date,

        -- Standardize region to uppercase
        UPPER(TRIM(region))                    AS region,

        -- Add a loaded timestamp
        CURRENT_TIMESTAMP                      AS loaded_at

    FROM source

)

SELECT * FROM cleaned
