-- Macro to pivot columns for dynamic reporting
{% macro pivot_columns(column_list) %}
    {% set columns = column_list.split(',') %}
    {% for col in columns %}
        max(case when column_name = '{{ col }}' then value end) as {{ col }}
        {% if not loop.last %}, {% endif %}
    {% endfor %}
{% endmacro %}
