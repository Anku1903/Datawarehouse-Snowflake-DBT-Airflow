-- Test: Ensure store_id in fact_sales exists in dim_stores
{{
  config(
    severity='error'
  )
}}

select fs.store_id
from {{ ref('fact_sales') }} fs
left join {{ ref('dim_stores') }} ds on fs.store_id = ds.store_id
where ds.store_id is null
