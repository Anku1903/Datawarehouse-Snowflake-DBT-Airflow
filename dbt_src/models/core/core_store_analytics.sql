-- Store-level analytics: total sales, avg transaction value, top products
-- Uses fact_sales, dim_stores, fact_product_performance

with store_sales as (
    select
        fs.store_id,
        sum(fs.final_amount) as total_sales,
        avg(fs.final_amount) as avg_transaction_value,
        count(distinct fs.transaction_id) as total_transactions
    from {{ ref('fact_sales') }} fs
    group by fs.store_id
),

store_top_products as (
    select
        fpp.store_id,
        fpp.item_id,
        sum(fpp.quantity) as total_quantity,
        rank() over (partition by fpp.store_id order by sum(fpp.quantity) desc) as product_rank
    from {{ ref('fact_product_performance') }} fpp
    group by fpp.store_id, fpp.item_id
)

select
    ds.store_id,
    ds.store_name,
    ss.total_sales,
    ss.avg_transaction_value,
    ss.total_transactions,
    stp.item_id as top_product_id,
    stp.total_quantity as top_product_quantity
from store_sales ss
left join {{ ref('dim_stores') }} ds on ss.store_id = ds.store_id
left join store_top_products stp on ss.store_id = stp.store_id and stp.product_rank = 1
