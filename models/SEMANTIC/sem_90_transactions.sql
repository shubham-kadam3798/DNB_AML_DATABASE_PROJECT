{{ config(
    materialized = 'incremental',
    unique_key = 'transaction_id',
    incremental_strategy = 'delete+insert',
    partition_by = {'field': 'updated_at'}
) }}

with recent_txns as (
    select
        transaction_id,
        customer_id,
        account_id,
        amount,
        currency,
        created_at,
        updated_at
    from {{ ref('int_transactions') }}
    -- Always reprocess trailing 90 days
    where updated_at >= current_date - interval '90 days'
)

select *
from recent_txns

{% if is_incremental() %}
  -- On incremental runs, only keep rows newer than what’s already in target
  where updated_at > (
    select coalesce(max(updated_at), ('1900-01-01'))
    from {{ this }}
  )
{% endif %}
