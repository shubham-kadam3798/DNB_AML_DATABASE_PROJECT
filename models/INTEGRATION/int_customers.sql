
WITH deduplicated_customers AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY created_at DESC) AS row_num
    FROM 
        {{ ref('raw_customers') }}
)
SELECT 
    customer_id,
    full_name,
    date_of_birth,
    nationality,
    country_of_residence,
    customer_type,
    onboarding_date,
    kyc_status,
    risk_level,
    pep_flag,
    sanctions_flag,
    source_of_funds,
    annual_income_usd,
    last_review_date,
    status,
    created_at
FROM
    deduplicated_customers
WHERE
    row_num = 1