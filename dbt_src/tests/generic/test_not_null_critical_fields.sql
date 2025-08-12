-- Test: Ensure critical fields are not null in fact_sales
{{
  config(
    severity='error'
  )
}}

select *
from {{ ref('fact_sales') }}
where transaction_id is null
   or store_id is null
   or user_id is null
   or final_amount is null
