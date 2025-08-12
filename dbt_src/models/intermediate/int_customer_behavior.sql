{{
  config(
    materialized='table'
  )
}}

with enriched_transactions as (
    select * from {{ ref('int_transactions_enriched') }}
),

users as (
    select * from {{ ref('stg_users') }}
),

-- Customer transaction aggregations
customer_transactions as (
    select
        user_id,
        count(*) as total_transactions,
        count(distinct transaction_date) as unique_visit_days,
        count(distinct store_id) as unique_stores_visited,
        count(distinct payment_method_id) as unique_payment_methods_used,
        count(distinct voucher_id) as unique_vouchers_used,
        
        -- Monetary metrics
        sum(final_amount) as total_spent,
        avg(final_amount) as avg_transaction_value,
        min(final_amount) as min_transaction_value,
        max(final_amount) as max_transaction_value,
        sum(original_amount) as total_original_amount,
        sum(discount_applied) as total_discounts_received,
        
        -- Item metrics
        sum(total_items) as total_items_purchased,
        sum(total_quantity) as total_quantity_purchased,
        avg(total_items) as avg_items_per_transaction,
        avg(total_quantity) as avg_quantity_per_transaction,
        
        -- Product preferences
        sum(coffee_items_quantity) as total_coffee_items,
        sum(non_coffee_items_quantity) as total_non_coffee_items,
        sum(budget_items_quantity) as total_budget_items,
        sum(standard_items_quantity) as total_standard_items,
        sum(premium_items_quantity) as total_premium_items,
        
        -- Time patterns
        count(case when time_of_day = 'Morning' then 1 end) as morning_visits,
        count(case when time_of_day = 'Afternoon' then 1 end) as afternoon_visits,
        count(case when time_of_day = 'Evening' then 1 end) as evening_visits,
        count(case when time_of_day = 'Late Night' then 1 end) as late_night_visits,
        count(case when day_type = 'Weekend' then 1 end) as weekend_visits,
        count(case when day_type = 'Weekday' then 1 end) as weekday_visits,
        
        -- First and last visit
        min(transaction_timestamp) as first_visit_date,
        max(transaction_timestamp) as last_visit_date,
        
        -- Voucher usage
        count(case when voucher_usage_status = 'Voucher Used' then 1 end) as transactions_with_vouchers,
        
        -- Store preferences
        mode(store_id) as most_frequent_store_id,
        mode(store_city) as most_frequent_city,
        mode(store_state) as most_frequent_state,
        
        -- Payment preferences
        mode(payment_method_id) as most_frequent_payment_method,
        mode(payment_channel) as most_frequent_payment_channel,
        
        -- Product preferences
        mode(product_preference) as most_frequent_product_preference,
        mode(price_preference) as most_frequent_price_preference,
        mode(basket_size_category) as most_frequent_basket_size,
        mode(transaction_value_category) as most_frequent_transaction_value
        
    from enriched_transactions
    where user_id is not null  -- Only include member transactions
    group by user_id
),

-- Customer lifecycle and frequency analysis
customer_frequency as (
    select
        ct.*,
        
        -- Visit frequency
        datediff('day', ct.first_visit_date, ct.last_visit_date) as customer_lifetime_days,
        case 
            when ct.customer_lifetime_days > 0 then 
                ct.total_transactions / ct.customer_lifetime_days
            else 0 
        end as daily_visit_frequency,
        
        case 
            when ct.unique_visit_days > 0 then 
                ct.total_transactions / ct.unique_visit_days
            else 0 
        end as visits_per_day_when_visiting,
        
        -- Recency metrics
        datediff('day', ct.last_visit_date, current_timestamp()) as days_since_last_visit,
        
        -- Customer value metrics
        case 
            when ct.customer_lifetime_days > 0 then 
                ct.total_spent / ct.customer_lifetime_days
            else 0 
        end as daily_customer_value,
        
        case 
            when ct.total_transactions > 0 then 
                ct.total_spent / ct.total_transactions
            else 0 
        end as customer_lifetime_value_per_transaction,
        
        -- Discount affinity
        case 
            when ct.total_original_amount > 0 then 
                (ct.total_discounts_received / ct.total_original_amount) * 100
            else 0 
        end as discount_affinity_percentage,
        
        -- Product preference ratios
        case 
            when ct.total_items_purchased > 0 then 
                (ct.total_coffee_items / ct.total_items_purchased) * 100
            else 0 
        end as coffee_preference_percentage,
        
        case 
            when ct.total_items_purchased > 0 then 
                (ct.total_premium_items / ct.total_items_purchased) * 100
            else 0 
        end as premium_preference_percentage,
        
        -- Time preference ratios
        case 
            when ct.total_transactions > 0 then 
                (ct.morning_visits / ct.total_transactions) * 100
            else 0 
        end as morning_visit_percentage,
        
        case 
            when ct.total_transactions > 0 then 
                (ct.weekend_visits / ct.total_transactions) * 100
            else 0 
        end as weekend_visit_percentage
        
    from customer_transactions ct
),

-- Customer segmentation
customer_segments as (
    select
        cf.*,
        
        -- RFM Segmentation
        case 
            when cf.days_since_last_visit <= 30 then 'Recent'
            when cf.days_since_last_visit <= 90 then 'Active'
            when cf.days_since_last_visit <= 365 then 'At Risk'
            else 'Churned'
        end as recency_segment,
        
        case 
            when cf.total_transactions >= 20 then 'High'
            when cf.total_transactions >= 10 then 'Medium'
            else 'Low'
        end as frequency_segment,
        
        case 
            when cf.total_spent >= 500 then 'High'
            when cf.total_spent >= 200 then 'Medium'
            else 'Low'
        end as monetary_segment,
        
        -- Combined RFM Score
        case 
            when cf.days_since_last_visit <= 30 and cf.total_transactions >= 20 and cf.total_spent >= 500 then 'Champions'
            when cf.days_since_last_visit <= 90 and cf.total_transactions >= 10 and cf.total_spent >= 200 then 'Loyal Customers'
            when cf.days_since_last_visit <= 30 and cf.total_transactions >= 5 then 'Recent Customers'
            when cf.days_since_last_visit <= 90 and cf.total_transactions >= 5 then 'Promising'
            when cf.days_since_last_visit <= 365 and cf.total_transactions >= 5 then 'At Risk'
            when cf.days_since_last_visit > 365 then 'Churned'
            else 'New Customers'
        end as rfm_segment,
        
        -- Value-based segmentation
        case 
            when cf.total_spent >= 1000 then 'VIP'
            when cf.total_spent >= 500 then 'High Value'
            when cf.total_spent >= 200 then 'Medium Value'
            else 'Low Value'
        end as value_segment,
        
        -- Behavior-based segmentation
        case 
            when cf.coffee_preference_percentage >= 80 then 'Coffee Enthusiast'
            when cf.coffee_preference_percentage <= 20 then 'Non-Coffee Lover'
            else 'Mixed Preference'
        end as product_segment,
        
        case 
            when cf.premium_preference_percentage >= 50 then 'Premium Buyer'
            when cf.premium_preference_percentage <= 10 then 'Budget Conscious'
            else 'Mixed Price Preference'
        end as price_segment,
        
        case 
            when cf.weekend_visit_percentage >= 70 then 'Weekend Customer'
            when cf.weekend_visit_percentage <= 30 then 'Weekday Customer'
            else 'Flexible Schedule'
        end as schedule_segment,
        
        case 
            when cf.discount_affinity_percentage >= 20 then 'Discount Seeker'
            when cf.discount_affinity_percentage <= 5 then 'Full Price Buyer'
            else 'Moderate Discount User'
        end as discount_segment
        
    from customer_frequency cf
),

-- Final customer behavior model
customer_behavior as (
    select
        cs.*,
        u.gender,
        u.age,
        u.age_group,
        u.customer_lifecycle_stage,
        u.days_since_registration,
        
        -- Customer engagement score (0-100)
        case 
            when cs.customer_lifetime_days > 0 then
                least(100, (
                    (cs.total_transactions * 10) + 
                    (cs.unique_stores_visited * 5) + 
                    (cs.unique_visit_days * 3) +
                    (case when cs.days_since_last_visit <= 30 then 20 else 0 end) +
                    (case when cs.total_spent >= 500 then 30 else cs.total_spent / 20 end)
                ))
            else 0 
        end as engagement_score,
        
        -- Customer health score (0-100)
        case 
            when cs.customer_lifetime_days > 0 then
                least(100, (
                    (case when cs.days_since_last_visit <= 30 then 40 else 0 end) +
                    (case when cs.days_since_last_visit <= 90 then 20 else 0 end) +
                    (case when cs.total_transactions >= 10 then 20 else cs.total_transactions * 2 end) +
                    (case when cs.total_spent >= 200 then 20 else cs.total_spent / 10 end)
                ))
            else 0 
        end as health_score,
        
        -- Metadata
        current_timestamp() as _analyzed_at
        
    from customer_segments cs
    left join users u on cs.user_id = u.user_id
)

select * from customer_behavior
