-- Analysis: Product Popularity
-- Identifies top-selling products and repeat purchase rates

with product_data as (
    select
        item_id,
        item_name,
        category,
        total_quantity_sold,
        total_sales_amount,
        repeat_buyers
    from {{ ref('core_product_analytics') }}
)

select
    item_id,
    item_name,
    category,
    total_quantity_sold,
    total_sales_amount,
    repeat_buyers,
    rank() over (order by total_quantity_sold desc) as popularity_rank
from product_data
order by popularity_rank;
