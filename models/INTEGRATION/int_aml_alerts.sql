{{ config(
    transient=false,
    post_hook="alter table {{ this }} set data_retention_time_in_days = 10"
) }}

WITH deduplicated_alerts AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY alert_id ORDER BY updated_at DESC) AS row_num
    FROM 
        {{ ref('raw_aml_alerts') }}
)
SELECT
    alert_id,
    transaction_id,
    customer_id,
    account_id,
    alert_date,
    alert_type,
    alert_status,
    risk_score,
    threshold_amount,
    actual_amount,
    currency,
    assigned_analyst,
    priority,
    escalated_to_case,
    case_id,
    resolution_date,
    resolution_notes,
    created_at,
    updated_at
FROM
    deduplicated_alerts
WHERE
    row_num = 1