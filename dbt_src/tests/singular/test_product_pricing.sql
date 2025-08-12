-- Test: Ensure product pricing in fact_product_performance matches dim_products
{{
  config(
    severity='warn'
  )
}}

select fpp.item_id, fpp.unit_price, dp.price
from {{ ref('fact_product_performance') }} fpp
left join {{ ref('dim_products') }} dp on fpp.item_id = dp.item_id
where abs(fpp.unit_price - dp.price) > 0.01
