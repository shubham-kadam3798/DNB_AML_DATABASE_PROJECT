{{
  config(
    unique_key = 'transaction_id',
    incremental_strategy = 'merge',
    partition_by = {'field': 'updated_at'}
    )
}}

with source as (

    SELECT * FROM {{ ref('int_transactions') }}
    -- Always reprocess the trailing 90 days ( Late arriving data)
    where updated_at >= current_date - interval '90 days'

)
select * from source



