{{ config (materialized='incremental', 
             unique_key='case_id',
             incremental_strategy = 'merge') }}

SELECT * FROM {{ ref('int_aml_cases') }}

{% if is_incremental() %}
  WHERE last_updated > (SELECT COALESCE(MAX(last_updated), '1900-01-01') FROM {{ this }})
{% endif %}