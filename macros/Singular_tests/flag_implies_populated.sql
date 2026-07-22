{% test flag_implies_populated(model, column_name, flag_column, flag_true_value='Y', flag_false_value='N', additional_columns=[]) %}

with validation as (
 
    select
        {% for col in additional_columns %}
        {{ col }},
        {% endfor %}
        {{ flag_column }} as flag_value,
        {{ column_name }} as dependent_value,
        case
            when {{ flag_column }} = '{{ flag_true_value }}'
                 and ({{ column_name }} is null or trim({{ column_name }}) = '')
                then 'FLAG_TRUE_BUT_FIELD_MISSING'
            when {{ flag_column }} = '{{ flag_false_value }}'
                 and {{ column_name }} is not null
                 and trim({{ column_name }}) != ''
                then 'FLAG_FALSE_BUT_FIELD_POPULATED'
        end as mismatch_type
    from {{ model }}
 
)

select *
from validation
where mismatch_type is not null
 
{% endtest %}