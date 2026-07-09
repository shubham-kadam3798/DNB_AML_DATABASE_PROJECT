{% test value_in_range(model, column_name, min_value, max_value, inclusive=true, additional_columns=[]) %}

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
   {% if inclusive %}
   or value_to_check < {{ min_value }}
   or value_to_check > {{ max_value }}
   {% else %}
   or value_to_check <= {{ min_value }}
   or value_to_check >= {{ max_value }}
   {% endif %}
 
{% endtest %}
 