{{ config (materialized='incremental', 
            unique_key='sar_id',
            incremental_strategy = 'merge') }}

SELECT * FROM {{ ref('int_sar_reports') }}

{% if is_incremental() %}
  WHERE created_at > (SELECT COALESCE(MAX(created_at), '1900-01-01') FROM {{ this }})
{% endif %}