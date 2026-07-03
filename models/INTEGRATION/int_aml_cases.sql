
WITH deduplicated_cases AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY case_id ORDER BY last_updated DESC) AS row_num
    FROM 
        {{ ref('raw_aml_cases') }}
)
SELECT
    case_id,
    customer_id,
    account_id,
    case_open_date,
    case_close_date,
    case_status,
    case_type,
    risk_level,
    total_exposure_amount,
    currency,
    num_alerts_linked,
    num_transactions_reviewed,
    assigned_investigator,
    team,
    escalated_to_legal,
    legal_referral_date,
    outcome,
    sar_filed,
    sar_id,
    account_blocked,
    customer_exited,
    created_at,
    last_updated
FROM
    deduplicated_cases
WHERE
    row_num = 1