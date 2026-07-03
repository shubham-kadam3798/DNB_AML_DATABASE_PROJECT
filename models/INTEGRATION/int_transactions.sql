
WITH deduplicated_transactions AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY transaction_id ORDER BY updated_at DESC) AS row_num
    FROM 
        {{ ref('raw_transactions') }}
)
SELECT 
    transaction_id,
    account_id,
    customer_id,
    transaction_date,
    transaction_type,
    amount,
    currency,
    originating_country,
    destination_country,
    channel,
    risk_score,
    is_flagged,
    aml_flag_reason,
    processing_bank,
    created_at,
    updated_at
FROM
    deduplicated_transactions
WHERE
    row_num = 1