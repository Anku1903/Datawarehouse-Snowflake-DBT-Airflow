-- Product analytics: sales, popularity, repeat purchase rate
-- Uses fact_product_performance, dim_products, fact_sales

with product_sales as (
    select
        fpp.item_id,
        sum(fpp.quantity) as total_quantity_sold,
        sum(fpp.subtotal) as total_sales_amount,
        count(distinct fpp.transaction_id) as total_transactions
    from {{ ref('fact_product_performance') }} fpp
    group by fpp.item_id
),

repeat_purchase as (
    select
        fpp.item_id,
        count(distinct fpp.user_id) as repeat_buyers
    from {{ ref('fact_product_performance') }} fpp
    group by fpp.item_id
)

select
    dp.item_id,
    dp.item_name,
    ps.total_quantity_sold,
    ps.total_sales_amount,
    ps.total_transactions,
    rp.repeat_buyers
from product_sales ps
left join {{ ref('dim_products') }} dp on ps.item_id = dp.item_id
left join repeat_purchase rp on ps.item_id = rp.item_id
