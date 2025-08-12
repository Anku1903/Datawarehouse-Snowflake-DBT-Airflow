{{
  config(
    materialized='table'
  )
}}

with enriched_transactions as (
    select * from {{ ref('int_transactions_enriched') }}
),

transaction_items as (
    select * from {{ ref('stg_transaction_items') }}
),

menu_items as (
    select * from {{ ref('stg_menu_items') }}
),

-- Product transaction aggregations
product_transactions as (
    select
        ti.item_id,
        mi.item_name,
        mi.category,
        mi.product_type,
        mi.price_tier,
        mi.is_seasonal,
        mi.availability_status,
        
        -- Transaction metrics
        count(*) as total_transactions,
        count(distinct ti.transaction_id) as unique_transaction_count,
        count(distinct et.user_id) as unique_customers,
        count(distinct et.store_id) as unique_stores_sold,
        
        -- Quantity and revenue metrics
        sum(ti.quantity) as total_quantity_sold,
        sum(ti.subtotal) as total_revenue,
        avg(ti.quantity) as avg_quantity_per_transaction,
        avg(ti.unit_price) as avg_unit_price,
        avg(ti.subtotal) as avg_revenue_per_transaction,
        min(ti.unit_price) as min_unit_price,
        max(ti.unit_price) as max_unit_price,
        
        -- Time-based metrics
        count(distinct et.transaction_date) as days_sold,
        min(et.transaction_date) as first_sale_date,
        max(et.transaction_date) as last_sale_date,
        
        -- Customer type breakdown
        count(case when et.customer_type = 'Member' then 1 end) as member_transactions,
        count(case when et.customer_type = 'Non-Member' then 1 end) as non_member_transactions,
        
        -- Payment method breakdown
        count(case when et.payment_channel = 'Digital' then 1 end) as digital_payment_transactions,
        count(case when et.payment_channel = 'Physical' then 1 end) as cash_payment_transactions,
        
        -- Voucher usage
        count(case when et.voucher_usage_status = 'Voucher Used' then 1 end) as voucher_transactions,
        
        -- Time of day breakdown
        count(case when et.time_of_day = 'Morning' then 1 end) as morning_transactions,
        count(case when et.time_of_day = 'Afternoon' then 1 end) as afternoon_transactions,
        count(case when et.time_of_day = 'Evening' then 1 end) as evening_transactions,
        count(case when et.time_of_day = 'Late Night' then 1 end) as late_night_transactions,
        
        -- Day type breakdown
        count(case when et.day_type = 'Weekend' then 1 end) as weekend_transactions,
        count(case when et.day_type = 'Weekday' then 1 end) as weekday_transactions,
        
        -- Basket analysis
        count(case when et.basket_size_category = 'Small Basket' then 1 end) as small_basket_transactions,
        count(case when et.basket_size_category = 'Medium Basket' then 1 end) as medium_basket_transactions,
        count(case when et.basket_size_category = 'Large Basket' then 1 end) as large_basket_transactions
        
    from transaction_items ti
    left join menu_items mi on ti.item_id = mi.item_id
    left join enriched_transactions et on ti.transaction_id = et.transaction_id
    group by 
        ti.item_id, 
        mi.item_name, 
        mi.category, 
        mi.product_type, 
        mi.price_tier, 
        mi.is_seasonal, 
        mi.availability_status
),

-- Product performance calculations
product_performance as (
    select
        pt.*,
        
        -- Performance metrics
        case 
            when pt.days_sold > 0 then 
                pt.total_quantity_sold / pt.days_sold
            else 0 
        end as daily_avg_quantity_sold,
        
        case 
            when pt.days_sold > 0 then 
                pt.total_revenue / pt.days_sold
            else 0 
        end as daily_avg_revenue,
        
        case 
            when pt.total_transactions > 0 then 
                pt.total_revenue / pt.total_transactions
            else 0 
        end as revenue_per_transaction,
        
        case 
            when pt.total_transactions > 0 then 
                pt.total_quantity_sold / pt.total_transactions
            else 0 
        end as quantity_per_transaction,
        
        -- Customer metrics
        case 
            when pt.total_transactions > 0 then 
                (pt.member_transactions / pt.total_transactions) * 100
            else 0 
        end as member_transaction_percentage,
        
        case 
            when pt.total_transactions > 0 then 
                (pt.unique_customers / pt.total_transactions) * 100
            else 0 
        end as customer_penetration_rate,
        
        -- Payment metrics
        case 
            when pt.total_transactions > 0 then 
                (pt.digital_payment_transactions / pt.total_transactions) * 100
            else 0 
        end as digital_payment_percentage,
        
        -- Voucher metrics
        case 
            when pt.total_transactions > 0 then 
                (pt.voucher_transactions / pt.total_transactions) * 100
            else 0 
        end as voucher_usage_percentage,
        
        -- Time-based metrics
        case 
            when pt.total_transactions > 0 then 
                (pt.morning_transactions / pt.total_transactions) * 100
            else 0 
        end as morning_transaction_percentage,
        
        case 
            when pt.total_transactions > 0 then 
                (pt.weekend_transactions / pt.total_transactions) * 100
            else 0 
        end as weekend_transaction_percentage,
        
        -- Product lifecycle
        datediff('day', pt.first_sale_date, pt.last_sale_date) as product_lifecycle_days,
        
        -- Store penetration
        case 
            when pt.unique_stores_sold > 0 then 
                pt.unique_stores_sold / 10  -- Assuming 10 total stores
            else 0 
        end as store_penetration_rate,
        
        -- Price stability
        case 
            when pt.max_unit_price > 0 and pt.min_unit_price > 0 then 
                ((pt.max_unit_price - pt.min_unit_price) / pt.avg_unit_price) * 100
            else 0 
        end as price_volatility_percentage
        
    from product_transactions pt
),

-- Product segmentation
product_segmented as (
    select
        pp.*,
        
        -- Revenue-based segmentation
        case 
            when pp.total_revenue >= 10000 then 'High Revenue'
            when pp.total_revenue >= 5000 then 'Medium Revenue'
            else 'Low Revenue'
        end as revenue_segment,
        
        -- Volume-based segmentation
        case 
            when pp.total_quantity_sold >= 1000 then 'High Volume'
            when pp.total_quantity_sold >= 500 then 'Medium Volume'
            else 'Low Volume'
        end as volume_segment,
        
        -- Customer preference segmentation
        case 
            when pp.member_transaction_percentage >= 70 then 'Member Preferred'
            when pp.member_transaction_percentage >= 40 then 'Balanced'
            else 'Non-Member Preferred'
        end as customer_segment,
        
        -- Payment preference segmentation
        case 
            when pp.digital_payment_percentage >= 80 then 'Digital Preferred'
            when pp.digital_payment_percentage >= 50 then 'Mixed Payment'
            else 'Cash Preferred'
        end as payment_segment,
        
        -- Time preference segmentation
        case 
            when pp.morning_transaction_percentage >= 50 then 'Morning Product'
            when pp.weekend_transaction_percentage >= 60 then 'Weekend Product'
            else 'All Day Product'
        end as time_segment,
        
        -- Basket analysis segmentation
        case 
            when pp.large_basket_transactions > pp.small_basket_transactions then 'Basket Builder'
            when pp.small_basket_transactions > pp.large_basket_transactions then 'Quick Purchase'
            else 'Mixed Basket'
        end as basket_segment,
        
        -- Product performance score (0-100)
        case 
            when pp.days_sold > 0 then
                least(100, (
                    (pp.daily_avg_revenue / 100) * 30 +
                    (pp.daily_avg_quantity_sold / 10) * 25 +
                    (pp.customer_penetration_rate) * 0.2 +
                    (pp.store_penetration_rate * 100) * 0.15 +
                    (case when pp.product_lifecycle_days >= 365 then 10 else pp.product_lifecycle_days / 36.5 end)
                ))
            else 0 
        end as performance_score,
        
        -- Product health indicator
        case 
            when pp.days_since_last_sale <= 7 then 'Very Active'
            when pp.days_since_last_sale <= 30 then 'Active'
            when pp.days_since_last_sale <= 90 then 'Moderate'
            else 'Inactive'
        end as product_health_status
        
    from product_performance pp
),

-- Product category performance
category_performance as (
    select
        category,
        product_type,
        count(*) as total_products,
        sum(total_quantity_sold) as category_total_quantity,
        sum(total_revenue) as category_total_revenue,
        avg(avg_unit_price) as category_avg_price,
        avg(performance_score) as category_avg_performance,
        
        -- Category market share
        sum(total_quantity_sold) / sum(sum(total_quantity_sold)) over () as quantity_market_share,
        sum(total_revenue) / sum(sum(total_revenue)) over () as revenue_market_share
        
    from product_segmented
    group by category, product_type
),

-- Price tier performance
price_tier_performance as (
    select
        price_tier,
        count(*) as total_products,
        sum(total_quantity_sold) as tier_total_quantity,
        sum(total_revenue) as tier_total_revenue,
        avg(avg_unit_price) as tier_avg_price,
        avg(performance_score) as tier_avg_performance,
        
        -- Tier market share
        sum(total_quantity_sold) / sum(sum(total_quantity_sold)) over () as quantity_market_share,
        sum(total_revenue) / sum(sum(total_revenue)) over () as revenue_market_share
        
    from product_segmented
    group by price_tier
),

-- Final product analytics model
product_analytics as (
    select
        ps.*,
        
        -- Category performance context
        cp.category_total_quantity,
        cp.category_total_revenue,
        cp.category_avg_price,
        cp.category_avg_performance,
        cp.quantity_market_share as category_quantity_share,
        cp.revenue_market_share as category_revenue_share,
        
        -- Price tier performance context
        ptp.tier_total_quantity,
        ptp.tier_total_revenue,
        ptp.tier_avg_price,
        ptp.tier_avg_performance,
        ptp.quantity_market_share as tier_quantity_share,
        ptp.revenue_market_share as tier_revenue_share,
        
        -- Additional calculated fields
        case 
            when ps.total_revenue > 0 and ps.total_quantity_sold > 0 then
                ps.total_revenue / ps.total_quantity_sold
            else 0 
        end as revenue_per_unit,
        
        case 
            when ps.unique_customers > 0 then
                ps.total_quantity_sold / ps.unique_customers
            else 0 
        end as quantity_per_customer,
        
        case 
            when ps.unique_customers > 0 then
                ps.total_revenue / ps.unique_customers
            else 0 
        end as revenue_per_customer,
        
        case 
            when ps.unique_stores_sold > 0 then
                ps.total_quantity_sold / ps.unique_stores_sold
            else 0 
        end as quantity_per_store,
        
        case 
            when ps.unique_stores_sold > 0 then
                ps.total_revenue / ps.unique_stores_sold
            else 0 
        end as revenue_per_store,
        
        -- Product efficiency metrics
        case 
            when ps.days_sold > 0 then
                ps.total_transactions / ps.days_sold
            else 0 
        end as daily_transaction_frequency,
        
        case 
            when ps.product_lifecycle_days > 0 then
                ps.total_transactions / ps.product_lifecycle_days
            else 0 
        end as lifecycle_transaction_frequency,
        
        -- Metadata
        current_timestamp() as _analyzed_at
        
    from product_segmented ps
    left join category_performance cp on ps.category = cp.category and ps.product_type = cp.product_type
    left join price_tier_performance ptp on ps.price_tier = ptp.price_tier
)

select * from product_analytics
