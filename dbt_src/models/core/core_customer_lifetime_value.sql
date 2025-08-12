-- Calculates Customer Lifetime Value (CLV) for each customer
-- Uses fact_sales and dim_customers

with customer_sales as (
    select
        fs.user_id,
        sum(fs.final_amount) as total_revenue,
        min(fs.created_at) as first_purchase,
        max(fs.created_at) as last_purchase,
        count(distinct fs.transaction_id) as total_transactions
    from {{ ref('fact_sales') }} fs
    group by fs.user_id
)

select
    dc.user_id,
    dc.gender,
    dc.birthdate,
    dc.registered_at,
    cs.total_revenue,
    cs.total_transactions,
    datediff('day', cs.first_purchase, cs.last_purchase) as active_days,
    -- Simple CLV: total revenue per customer
    cs.total_revenue as customer_lifetime_value
from customer_sales cs
left join {{ ref('dim_customers') }} dc
    on cs.user_id = dc.user_id
