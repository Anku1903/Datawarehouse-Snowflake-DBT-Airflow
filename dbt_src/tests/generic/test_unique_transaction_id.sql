-- Test: Ensure transaction_id is unique in fact_sales
{{
  config(
    severity='error'
  )
}}

select transaction_id
from {{ ref('fact_sales') }}
group by transaction_id
having count(*) > 1
