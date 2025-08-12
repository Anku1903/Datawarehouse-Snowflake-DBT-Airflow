-- Test: Ensure customer_id in fact_sales exists in dim_customers
{{
  config(
    severity='error'
  )
}}

select fs.user_id
from {{ ref('fact_sales') }} fs
left join {{ ref('dim_customers') }} dc on fs.user_id = dc.user_id
where dc.user_id is null
