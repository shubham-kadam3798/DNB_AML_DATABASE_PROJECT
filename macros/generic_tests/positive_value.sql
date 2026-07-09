{% test positive_value(model, column_name, min_value=0, additional_columns=[]) %}

with validation as (
 
    select
        {% for col in additional_columns %}
        {{ col }},
        {% endfor %}
        {{ column_name }} as value_to_check
    from {{ model }}
 
)

select *
from validation
where value_to_check is null
   or value_to_check <= {{ min_value }}
 
{% endtest %}