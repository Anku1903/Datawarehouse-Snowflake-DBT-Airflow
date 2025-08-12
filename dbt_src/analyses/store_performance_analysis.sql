-- Analysis: Store Performance
-- Ranks stores by total sales, average transaction value, and performance score

with store_data as (
    select
        store_id,
        store_name,
        city,
        state,
        total_sales,
        avg_transaction_value,
        performance_score
    from {{ ref('dim_stores') }}
    left join {{ ref('core_store_analytics') }} using (store_id)
)

select
    store_id,
    store_name,
    city,
    state,
    total_sales,
    avg_transaction_value,
    performance_score,
    rank() over (order by total_sales desc) as sales_rank,
    rank() over (order by performance_score desc) as performance_rank
from store_data
order by sales_rank;
