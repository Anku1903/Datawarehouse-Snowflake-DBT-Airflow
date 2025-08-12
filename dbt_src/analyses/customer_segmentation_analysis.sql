-- Analysis: Customer Segmentation
-- Groups customers by lifecycle stage, age group, and spending

with customer_data as (
    select
        user_id,
        customer_lifecycle_stage,
        age_group,
        total_spent,
        total_transactions,
        avg_transaction_value
    from {{ ref('dim_customers') }}
)

select
    customer_lifecycle_stage,
    age_group,
    count(user_id) as customer_count,
    avg(total_spent) as avg_spent,
    avg(total_transactions) as avg_transactions,
    avg(avg_transaction_value) as avg_transaction_value
from customer_data
group by customer_lifecycle_stage, age_group
order by customer_lifecycle_stage, age_group;
