{{ config(
    materialized = 'table'
) }}

with structuring as (
    select * from {{ ref('int_structuring_pattern') }}
),
alerts as (
    select customer_id, account_id, count(*) as alert_count
    from {{ ref('int_aml_alerts') }}
    group by customer_id, account_id
)

select
    s.customer_id,
    s.account_id,
    s.txn_count_under_threshold,
    s.total_amount_under_threshold,
    s.first_txn_date,
    s.last_txn_date,
    coalesce(a.alert_count,0) as existing_alerts,
    case when coalesce(a.alert_count,0) = 0 then 1 else 0 end as coverage_gap_flag
from structuring s
left join alerts a
  on s.customer_id = a.customer_id
 and s.account_id = a.account_id
