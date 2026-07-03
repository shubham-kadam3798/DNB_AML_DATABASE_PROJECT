

WITH deduplicated_sar_reports AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY sar_id ORDER BY created_at DESC) AS row_num
    FROM 
        {{ ref('raw_sar_reports') }}
)
SELECT
    sar_id,
    case_id,
    customer_id,
    account_id,
    filing_date,
    reporting_period_start,
    reporting_period_end,
    sar_status,
    total_suspicious_amount,
    currency,
    num_transactions,
    primary_aml_typology,
    secondary_aml_typology,
    countries_involved,
    filing_officer,
    regulatory_ref_number,
    submitted_to_authority,
    authority_name,
    feedback_received,
    created_at
FROM
    deduplicated_sar_reports
WHERE
    row_num = 1