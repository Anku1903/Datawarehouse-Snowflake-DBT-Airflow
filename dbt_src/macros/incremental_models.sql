-- Macro for incremental model logic
{% macro incremental_models(unique_key) %}
    {% if is_incremental() %}
        where {{ unique_key }} not in (select {{ unique_key }} from {{ this }})
    {% endif %}
{% endmacro %}
