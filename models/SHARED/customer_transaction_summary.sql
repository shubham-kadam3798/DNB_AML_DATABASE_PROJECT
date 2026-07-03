{{ config(
    materialized = 'incremental',
    unique_key = 'customer_id',
    incremental_strategy = 'merge'
) }}

with txns as (
    select
        customer_id,
        count(*) as txn_count,
        sum(amount) as total_amount,
        max(updated_at) as last_txn_date
    from {{ ref('int_transactions') }}
    group by customer_id
),

alerts as (
    select
        customer_id,
        count(*) as alert_count,
        max(updated_at) as last_alert_update
    from {{ ref('int_aml_alerts') }}
    group by customer_id
),

cases as (
    select
        customer_id,
        count(*) as case_count,
        max(last_updated) as last_case_update
    from {{ ref('int_aml_cases') }}
    group by customer_id
),

sars as (
    select
        customer_id,
        count(*) as sar_count,
        max(created_at) as last_sar_update
    from {{ ref('int_sar_reports') }}
    group by customer_id
)

select
    c.customer_id,
    c.full_name,
    c.risk_level,
    c.kyc_status,
    c.pep_flag,
    c.sanctions_flag,
    c.status,
    txns.txn_count,
    txns.total_amount,
    txns.last_txn_date,
    alerts.alert_count,
    cases.case_count,
    sars.sar_count
from {{ ref('int_customers') }} c
left join txns on c.customer_id = txns.customer_id
left join alerts on c.customer_id = alerts.customer_id
left join cases on c.customer_id = cases.customer_id
left join sars on c.customer_id = sars.customer_id