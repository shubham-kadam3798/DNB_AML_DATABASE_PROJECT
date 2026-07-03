{{ config (materialized='table') }}

WITH txns AS (
    SELECT * FROM {{ ref('int_transactions') }}
),

cust AS (
    SELECT * FROM {{ ref('int_customers') }}
),

corridor AS (
    SELECT 
       t.originating_country,
       t.destination_country,
       t.customer_id,
       t.currency,
       sum(t.amount) as total_value,
       count(*) as txn_count,
       min(t.transaction_date) as first_txn_date,
       max(t.transaction_date) as last_txn_date,
       c.nationality,
       c.risk_level,
       c.pep_flag,
       c.sanctions_flag
    FROM txns t
    LEFT JOIN cust c ON t.customer_id = c.customer_id
    GROUP BY 
       t.originating_country,
       t.destination_country,
       t.customer_id,
       t.currency,
       c.nationality,
       c.country_of_residence,
       c.risk_level,
       c.pep_flag,
       c.sanctions_flag
)

SELECT 
   *,
    case
      WHEN sanctions_flag = true then 'Sanctions Exposure'
      WHEN risk_level = 'High' then 'High-Risk Corridor'
      WHEN pep_flag = true then 'PEP Exposure'
      ELSE 'Standard Corridor'
    end as corridor_risk_category
FROM corridor