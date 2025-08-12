-- Test: Ensure all monetary amounts are positive in fact_sales
{{
  config(
    severity='warn'
  )
}}

select *
from {{ ref('fact_sales') }}
where final_amount < 0
   or original_amount < 0
   or discount_applied < 0
