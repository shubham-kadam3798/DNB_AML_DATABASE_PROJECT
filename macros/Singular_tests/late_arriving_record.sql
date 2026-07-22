{% test late_arriving_record(model, column_name, business_date_column, threshold_days=1, additional_columns=[]) %}

 
-- Generic dbt test: late_arriving_record
-- Purpose : Flag records where the gap between a business event date and the
--           timestamp it actually landed in the pipeline exceeds a configurable
--           threshold -- the late-arriving-fact / late-arriving-dimension pattern.
--
-- This is a MONITORING test, not a correctness test -- a late-arriving record
-- isn't necessarily invalid data, it's a signal that downstream aggregates for
-- that historical period may need reprocessing. Wire it with severity='warn'.
--
-- Reusable across every business-date / arrival-timestamp pair in the pipeline:
--   transactions.created_at   vs  transaction_date
--   aml_alerts.created_at     vs  alert_date
--   aml_cases.created_at      vs  case_open_date
--   sar_reports.created_at    vs  filing_date
--
-- Args:
--   column_name           -> the arrival/landed timestamp column (auto-passed by dbt,
--                            e.g. created_at)
--   business_date_column   -> the business event date the record represents
--                            (e.g. transaction_date, alert_date, case_open_date)
--   threshold_days         -> how many days of lag counts as "late" (default 1)
--   additional_columns     -> optional extra columns for easier debugging (e.g. PK)
 
with validation as (
 
    select
        {% for col in additional_columns %}
        {{ col }},
        {% endfor %}
        {{ business_date_column }} as business_date,
        {{ column_name }} as arrival_timestamp,
        datediff('day', {{ business_date_column }}, {{ column_name }}) as arrival_lag_days
    from {{ model }}
    where {{ business_date_column }} is not null
      and {{ column_name }} is not null
 
)
 
select *
from validation
where arrival_lag_days > {{ threshold_days }}
order by arrival_lag_days desc
 
{% endtest %}