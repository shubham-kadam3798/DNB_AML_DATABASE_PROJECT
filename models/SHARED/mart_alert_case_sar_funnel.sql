{{ config(
    materialized = 'table'
) }}

with alerts as (
    select * from {{ ref('int_aml_alerts') }}
),
cases as (
    select * from {{ ref('int_aml_cases') }}
),
sars as (
    select * from {{ ref('int_sar_reports') }}
),

funnel as (
    select
        a.alert_id,
        a.customer_id,
        a.created_at as alert_created_at,
        a.updated_at as alert_updated_at,
        a.alert_status,
        a.priority,
        a.assigned_analyst,

        c.case_id,
        c.case_open_date,
        c.case_close_date,
        c.case_status,
        c.risk_level,
        c.assigned_investigator,

        s.sar_id,
        s.filing_date,
        s.sar_status,
        s.total_suspicious_amount,

        -- SLA metrics
        datediff(day, a.created_at, c.case_open_date) as days_to_case_escalation,
        datediff(day, c.case_open_date, s.filing_date) as days_to_sar_filing,

        -- SLA breach flags
        case when datediff(day, a.created_at, c.case_open_date) > 7 then 1 else 0 end as sla_breach_alert_to_case,
        case when datediff(day, c.case_open_date, s.filing_date) > 30 then 1 else 0 end as sla_breach_case_to_sar
    from alerts a
    left join cases c on a.case_id = c.case_id
    left join sars s on c.case_id = s.case_id
)

select
    *,
    -- Funnel conversion flags
    case when case_id is not null then 1 else 0 end as converted_to_case,
    case when sar_id is not null then 1 else 0 end as converted_to_sar
from funnel
