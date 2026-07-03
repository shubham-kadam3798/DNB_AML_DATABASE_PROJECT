{{ config (materialized='table',
           schema = 'shared') }}

WITH cases AS (
    SELECT * FROM {{ ref('int_aml_cases') }}
),

outcomes AS (
    SELECT 
       risk_level,
       case_type,
       outcome,
       COUNT(*) AS outcome_count
    FROM cases
    GROUP BY risk_level, case_type, outcome
)

SELECT 
   risk_level,
   case_type,
   outcome,
   outcome_count,
   CASE 
        WHEN risk_level = 'High' and outcome in ('ACCOUNT_BLOCKED','CUSTOMER_EXITED','ESCALATED_TO_LEGAL')
        THEN 'Aggressive Action'
        else 'Standard Action'
    END AS program_response_category
FROM outcomes
        