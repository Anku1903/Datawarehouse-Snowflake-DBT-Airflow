-- Macro to generate a date spine for time series models
{% macro date_spine(start_date, end_date) %}
    select dateadd(day, seq4(), '{{ start_date }}') as date
    from table(generator(rowcount => datediff(day, '{{ start_date }}', '{{ end_date }}') + 1))
{% endmacro %}
