{% test minimum_adult_age(model, column_name, dob_column, min_age=18, customer_type_column=none, customer_type_value='INDIVIDUAL', customer_id_column='customer_id') %}

WITH calculated as (

    select
        {{ customer_id_column }} as record_id,
        {{ dob_column }} as date_of_birth,
        {{ column_name }} as reference_date,
        {% if customer_type_column %}{{ customer_type_column }}{% else %}null{% endif %} as filtered_type,
        datediff('year', {{ dob_column }}, {{ column_name }})
            - case
                when to_char({{ dob_column }}, 'MMDD') > to_char({{ column_name }}, 'MMDD') then 1
                else 0
              end as age_at_reference_date
    from {{ model }}
    where {{ dob_column }} is not null
      and {{ column_name }} is not null
      {% if customer_type_column %}
      and {{ customer_type_column }} = '{{ customer_type_value }}'
      {% endif %}

)

select *
from calculated
where age_at_reference_date < {{ min_age }}

{% endtest %}