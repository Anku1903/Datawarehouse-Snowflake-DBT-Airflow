{{
  config(
    materialized='table'
  )
}}

with enriched_transactions as (
    select * from {{ ref('int_transactions_enriched') }}
),

stores as (
    select * from {{ ref('stg_stores') }}
),

-- Daily store performance aggregations
daily_store_performance as (
    select
        store_id,
        transaction_date,
        count(*) as daily_transactions,
        count(distinct user_id) as daily_unique_customers,
        sum(final_amount) as daily_revenue,
        sum(original_amount) as daily_original_amount,
        sum(discount_applied) as daily_discounts_given,
        avg(final_amount) as daily_avg_transaction_value,
        sum(total_items) as daily_items_sold,
        sum(total_quantity) as daily_quantity_sold,
        
        -- Customer type breakdown
        count(case when customer_type = 'Member' then 1 end) as daily_member_transactions,
        count(case when customer_type = 'Non-Member' then 1 end) as daily_non_member_transactions,
        
        -- Payment method breakdown
        count(case when payment_channel = 'Digital' then 1 end) as daily_digital_payments,
        count(case when payment_channel = 'Physical' then 1 end) as daily_cash_payments,
        
        -- Voucher usage
        count(case when voucher_usage_status = 'Voucher Used' then 1 end) as daily_voucher_transactions,
        
        -- Product category breakdown
        sum(coffee_items_quantity) as daily_coffee_items,
        sum(non_coffee_items_quantity) as daily_non_coffee_items,
        sum(budget_items_quantity) as daily_budget_items,
        sum(standard_items_quantity) as daily_standard_items,
        sum(premium_items_quantity) as daily_premium_items,
        
        -- Time-based metrics
        count(case when time_of_day = 'Morning' then 1 end) as daily_morning_transactions,
        count(case when time_of_day = 'Afternoon' then 1 end) as daily_afternoon_transactions,
        count(case when time_of_day = 'Evening' then 1 end) as daily_evening_transactions,
        count(case when time_of_day = 'Late Night' then 1 end) as daily_late_night_transactions,
        count(case when day_type = 'Weekend' then 1 end) as daily_weekend_transactions,
        count(case when day_type = 'Weekday' then 1 end) as daily_weekday_transactions
        
    from enriched_transactions
    group by store_id, transaction_date
),

-- Monthly store performance aggregations
monthly_store_performance as (
    select
        store_id,
        date_part('year', transaction_date) as year,
        date_part('month', transaction_date) as month,
        count(*) as monthly_transactions,
        count(distinct user_id) as monthly_unique_customers,
        count(distinct transaction_date) as monthly_trading_days,
        sum(final_amount) as monthly_revenue,
        sum(original_amount) as monthly_original_amount,
        sum(discount_applied) as monthly_discounts_given,
        avg(final_amount) as monthly_avg_transaction_value,
        sum(total_items) as monthly_items_sold,
        sum(total_quantity) as monthly_quantity_sold,
        
        -- Customer type breakdown
        count(case when customer_type = 'Member' then 1 end) as monthly_member_transactions,
        count(case when customer_type = 'Non-Member' then 1 end) as monthly_non_member_transactions,
        
        -- Payment method breakdown
        count(case when payment_channel = 'Digital' then 1 end) as monthly_digital_payments,
        count(case when payment_channel = 'Physical' then 1 end) as monthly_cash_payments,
        
        -- Voucher usage
        count(case when voucher_usage_status = 'Voucher Used' then 1 end) as monthly_voucher_transactions,
        
        -- Product category breakdown
        sum(coffee_items_quantity) as monthly_coffee_items,
        sum(non_coffee_items_quantity) as monthly_non_coffee_items,
        sum(budget_items_quantity) as monthly_budget_items,
        sum(standard_items_quantity) as monthly_standard_items,
        sum(premium_items_quantity) as monthly_premium_items,
        
        -- Time-based metrics
        count(case when time_of_day = 'Morning' then 1 end) as monthly_morning_transactions,
        count(case when time_of_day = 'Afternoon' then 1 end) as monthly_afternoon_transactions,
        count(case when time_of_day = 'Evening' then 1 end) as monthly_evening_transactions,
        count(case when time_of_day = 'Late Night' then 1 end) as monthly_late_night_transactions,
        count(case when day_type = 'Weekend' then 1 end) as monthly_weekend_transactions,
        count(case when day_type = 'Weekday' then 1 end) as monthly_weekday_transactions
        
    from enriched_transactions
    group by store_id, date_part('year', transaction_date), date_part('month', transaction_date)
),

-- Overall store performance aggregations
overall_store_performance as (
    select
        store_id,
        count(*) as total_transactions,
        count(distinct user_id) as total_unique_customers,
        count(distinct transaction_date) as total_trading_days,
        sum(final_amount) as total_revenue,
        sum(original_amount) as total_original_amount,
        sum(discount_applied) as total_discounts_given,
        avg(final_amount) as overall_avg_transaction_value,
        sum(total_items) as total_items_sold,
        sum(total_quantity) as total_quantity_sold,
        
        -- Customer type breakdown
        count(case when customer_type = 'Member' then 1 end) as total_member_transactions,
        count(case when customer_type = 'Non-Member' then 1 end) as total_non_member_transactions,
        
        -- Payment method breakdown
        count(case when payment_channel = 'Digital' then 1 end) as total_digital_payments,
        count(case when payment_channel = 'Physical' then 1 end) as total_cash_payments,
        
        -- Voucher usage
        count(case when voucher_usage_status = 'Voucher Used' then 1 end) as total_voucher_transactions,
        
        -- Product category breakdown
        sum(coffee_items_quantity) as total_coffee_items,
        sum(non_coffee_items_quantity) as total_non_coffee_items,
        sum(budget_items_quantity) as total_budget_items,
        sum(standard_items_quantity) as total_standard_items,
        sum(premium_items_quantity) as total_premium_items,
        
        -- Time-based metrics
        count(case when time_of_day = 'Morning' then 1 end) as total_morning_transactions,
        count(case when time_of_day = 'Afternoon' then 1 end) as total_afternoon_transactions,
        count(case when time_of_day = 'Evening' then 1 end) as total_evening_transactions,
        count(case when time_of_day = 'Late Night' then 1 end) as total_late_night_transactions,
        count(case when day_type = 'Weekend' then 1 end) as total_weekend_transactions,
        count(case when day_type = 'Weekday' then 1 end) as total_weekday_transactions,
        
        -- First and last transaction dates
        min(transaction_date) as first_transaction_date,
        max(transaction_date) as last_transaction_date,
        
        -- Peak performance metrics
        max(daily_revenue) as peak_daily_revenue,
        max(daily_transactions) as peak_daily_transactions,
        max(daily_unique_customers) as peak_daily_customers
        
    from enriched_transactions
    group by store_id
),

-- Store performance calculations
store_performance_calculated as (
    select
        osp.*,
        s.store_name,
        s.city as store_city,
        s.state as store_state,
        s.state_abbreviation as store_state_abbr,
        s.store_area_category,
        s.latitude as store_latitude,
        s.longitude as store_longitude,
        
        -- Performance metrics
        case 
            when osp.total_trading_days > 0 then 
                osp.total_revenue / osp.total_trading_days
            else 0 
        end as daily_avg_revenue,
        
        case 
            when osp.total_trading_days > 0 then 
                osp.total_transactions / osp.total_trading_days
            else 0 
        end as daily_avg_transactions,
        
        case 
            when osp.total_trading_days > 0 then 
                osp.total_unique_customers / osp.total_trading_days
            else 0 
        end as daily_avg_customers,
        
        case 
            when osp.total_transactions > 0 then 
                osp.total_revenue / osp.total_transactions
            else 0 
        end as revenue_per_transaction,
        
        case 
            when osp.total_transactions > 0 then 
                osp.total_items_sold / osp.total_transactions
            else 0 
        end as items_per_transaction,
        
        case 
            when osp.total_transactions > 0 then 
                osp.total_quantity_sold / osp.total_transactions
            else 0 
        end as quantity_per_transaction,
        
        -- Customer metrics
        case 
            when osp.total_transactions > 0 then 
                (osp.total_member_transactions / osp.total_transactions) * 100
            else 0 
        end as member_transaction_percentage,
        
        case 
            when osp.total_transactions > 0 then 
                (osp.total_unique_customers / osp.total_transactions) * 100
            else 0 
        end as customer_retention_rate,
        
        -- Payment metrics
        case 
            when osp.total_transactions > 0 then 
                (osp.total_digital_payments / osp.total_transactions) * 100
            else 0 
        end as digital_payment_percentage,
        
        -- Discount metrics
        case 
            when osp.total_original_amount > 0 then 
                (osp.total_discounts_given / osp.total_original_amount) * 100
            else 0 
        end as discount_percentage,
        
        case 
            when osp.total_transactions > 0 then 
                (osp.total_voucher_transactions / osp.total_transactions) * 100
            else 0 
        end as voucher_usage_percentage,
        
        -- Product metrics
        case 
            when osp.total_items_sold > 0 then 
                (osp.total_coffee_items / osp.total_items_sold) * 100
            else 0 
        end as coffee_sales_percentage,
        
        case 
            when osp.total_items_sold > 0 then 
                (osp.total_premium_items / osp.total_items_sold) * 100
            else 0 
        end as premium_sales_percentage,
        
        -- Time-based metrics
        case 
            when osp.total_transactions > 0 then 
                (osp.total_morning_transactions / osp.total_transactions) * 100
            else 0 
        end as morning_transaction_percentage,
        
        case 
            when osp.total_transactions > 0 then 
                (osp.total_weekend_transactions / osp.total_transactions) * 100
            else 0 
        end as weekend_transaction_percentage,
        
        -- Store age
        datediff('day', osp.first_transaction_date, osp.last_transaction_date) as store_operating_days,
        
        -- Performance ratios
        case 
            when osp.peak_daily_revenue > 0 then 
                osp.daily_avg_revenue / osp.peak_daily_revenue
            else 0 
        end as revenue_efficiency_ratio,
        
        case 
            when osp.peak_daily_transactions > 0 then 
                osp.daily_avg_transactions / osp.peak_daily_transactions
            else 0 
        end as transaction_efficiency_ratio
        
    from overall_store_performance osp
    left join stores s on osp.store_id = s.store_id
),

-- Store performance segmentation
store_performance_segmented as (
    select
        spc.*,
        
        -- Revenue-based segmentation
        case 
            when spc.total_revenue >= 100000 then 'High Revenue'
            when spc.total_revenue >= 50000 then 'Medium Revenue'
            else 'Low Revenue'
        end as revenue_segment,
        
        -- Transaction volume segmentation
        case 
            when spc.total_transactions >= 5000 then 'High Volume'
            when spc.total_transactions >= 2000 then 'Medium Volume'
            else 'Low Volume'
        end as volume_segment,
        
        -- Customer engagement segmentation
        case 
            when spc.member_transaction_percentage >= 70 then 'Member Focused'
            when spc.member_transaction_percentage >= 40 then 'Balanced'
            else 'Non-Member Focused'
        end as customer_segment,
        
        -- Payment preference segmentation
        case 
            when spc.digital_payment_percentage >= 80 then 'Digital Preferred'
            when spc.digital_payment_percentage >= 50 then 'Mixed Payment'
            else 'Cash Preferred'
        end as payment_segment,
        
        -- Product preference segmentation
        case 
            when spc.coffee_sales_percentage >= 80 then 'Coffee Focused'
            when spc.coffee_sales_percentage <= 40 then 'Non-Coffee Focused'
            else 'Balanced Menu'
        end as product_segment,
        
        -- Time preference segmentation
        case 
            when spc.morning_transaction_percentage >= 50 then 'Morning Peak'
            when spc.weekend_transaction_percentage >= 60 then 'Weekend Peak'
            else 'Balanced Schedule'
        end as schedule_segment,
        
        -- Performance efficiency segmentation
        case 
            when spc.revenue_efficiency_ratio >= 0.8 then 'High Efficiency'
            when spc.revenue_efficiency_ratio >= 0.6 then 'Medium Efficiency'
            else 'Low Efficiency'
        end as efficiency_segment,
        
        -- Overall performance score (0-100)
        case 
            when spc.total_trading_days > 0 then
                least(100, (
                    (spc.daily_avg_revenue / 1000) * 30 +
                    (spc.daily_avg_transactions / 100) * 25 +
                    (spc.member_transaction_percentage) * 0.2 +
                    (spc.digital_payment_percentage) * 0.1 +
                    (spc.revenue_efficiency_ratio * 50)
                ))
            else 0 
        end as performance_score,
        
        -- Store health indicator
        case 
            when spc.days_since_last_transaction <= 7 then 'Very Active'
            when spc.days_since_last_transaction <= 30 then 'Active'
            when spc.days_since_last_transaction <= 90 then 'Moderate'
            else 'Inactive'
        end as store_health_status
        
    from store_performance_calculated spc
),

-- Final store performance model
store_performance as (
    select
        sps.*,
        
        -- Additional calculated fields
        case 
            when sps.total_revenue > 0 and sps.total_transactions > 0 then
                sps.total_revenue / sps.total_transactions
            else 0 
        end as average_order_value,
        
        case 
            when sps.total_unique_customers > 0 then
                sps.total_transactions / sps.total_unique_customers
            else 0 
        end as transactions_per_customer,
        
        case 
            when sps.total_revenue > 0 and sps.total_unique_customers > 0 then
                sps.total_revenue / sps.total_unique_customers
            else 0 
        end as revenue_per_customer,
        
        -- Metadata
        current_timestamp() as _analyzed_at
        
    from store_performance_segmented sps
)

select * from store_performance
