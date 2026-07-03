{{config (materialized='table') }}

WITH sar AS (
    SELECT * FROM {{ ref('int_sar_reports') }}
),

cases AS (
    SELECT * FROM {{ ref('int_aml_cases') }}
),

timeliness as (
    select
        s.sar_id,
        s.case_id,
        s.customer_id,
        s.reporting_period_start,
        s.reporting_period_end,
        s.filing_date,
        s.filing_officer,
        s.authority_name,
        datediff(day, s.reporting_period_end, s.filing_date) as days_to_filing
    from sar s
    left join cases c on s.case_id = c.case_id
)

select
    sar_id,
    case_id,
    customer_id,
    reporting_period_start,
    reporting_period_end,
    filing_date,
    filing_officer,
    authority_name,
    days_to_filing,
    case
        when days_to_filing <= 30 then 'On-Time'
        when days_to_filing between 31 and 45 then 'Late - Minor'
        when days_to_filing between 46 and 60 then 'Late - Moderate'
        when days_to_filing > 60 then 'Late - Severe'
    end as filing_timeliness_category
from timeliness