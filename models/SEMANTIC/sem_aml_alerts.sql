{{ config (materialized='incremental', 
            unique_key='alert_id',
            incremental_strategy = 'merge'
            ) }}

SELECT * FROM {{ ref('int_aml_alerts') }}

{% if is_incremental() %}
  WHERE updated_at > (SELECT COALESCE(MAX(updated_at), '1900-01-01') FROM {{ this }})
{% endif %}