-- Macro to generate schema name based on environment
{% macro generate_schema_name(environment) %}
    {% if environment == 'prod' %}
        {{ return('coffee_dw_prod') }}
    {% elif environment == 'dev' %}
        {{ return('coffee_dw_dev') }}
    {% else %}
        {{ return('coffee_dw_staging') }}
    {% endif %}
{% endmacro %}
