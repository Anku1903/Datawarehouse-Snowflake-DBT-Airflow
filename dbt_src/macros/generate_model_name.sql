-- Macro to generate model name with prefix based on layer
{% macro generate_model_name(layer, name) %}
    {{ return(layer ~ '_' ~ name) }}
{% endmacro %}
