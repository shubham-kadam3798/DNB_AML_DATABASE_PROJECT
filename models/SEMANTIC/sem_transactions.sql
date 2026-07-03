{{
  config(
    materialized = 'incremental',
    unique_key = 'transaction_id',
    incremental_strategy = 'delete+insert',
    partition_by = {'field': 'updated_at'}
    )
}}

with source as (

    SELECT * FROM {{ ref('int_transactions') }}
    -- Always reprocess the trailing 90 days
    where updated_at >= current_date - interval '90 days'

)
SELECT * FROM source
{% if is_incremental() %}
  WHERE updated_at > (SELECT COALESCE(MAX(updated_at), '1900-01-01') FROM {{ this }})
{% endif %}



