{{ config (materialized='table',
            schema = 'raw') }}

select * from {{source('source','source_aml_alerts')}} 