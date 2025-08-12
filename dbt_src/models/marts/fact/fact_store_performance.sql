{{
  config(
    materialized='incremental',
    unique_key='performance_key',
    indexes=[
      {'columns': ['performance_key'], 'type': 'btree'},
      {'columns': ['store_key'], 'type': 'btree'},
      {'columns': ['time_key'], 'type': 'btree'},
      {'columns': ['performance_date'], 'type': 'btree'},
      {'columns': ['performance_type'], 'type': 'btree'}
    ],
    partition_by={
      "field": "performance_date",
      "data_type": "date",
      "granularity": "month"
    }
  )
}}

with store_performance as (
    select * from {{ ref('int_store_performance') }}
),

dim_stores as (
    select 
        store_key,
        store_id,
        store_name,
        city,
        state,
        store_area_category,
        performance_score,
        store_health_status
    from {{ ref('dim_stores') }}
),

dim_time as (
    select 
        time_key,
        date as performance_date,
        year,
        month,
        quarter,
        day_of_week,
        is_weekend,
        is_holiday,
        is_business_day,
        week_of_year
    from {{ ref('dim_time') }}
),

daily_performance as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['sp.store_id', 'dt.performance_date', 'sp.performance_type']) }} as performance_key,
        
        -- Business keys
        sp.store_id,
        
        -- Dimension keys
        ds.store_key,
        dt.time_key,
        
        -- Date attributes
        dt.performance_date,
        dt.year,
        dt.month,
        dt.quarter,
        dt.day_of_week,
        dt.is_weekend,
        dt.is_holiday,
        dt.is_business_day,
        dt.week_of_year,
        
        -- Performance type
        'daily_performance' as performance_type,
        
        -- Store attributes
        ds.store_name,
        ds.city,
        ds.state,
        ds.store_area_category,
        ds.performance_score,
        ds.store_health_status,
        
        -- Revenue metrics
        sp.total_revenue,
        sp.avg_daily_revenue,
        sp.avg_transaction_value,
        
        -- Transaction metrics
        sp.total_transactions,
        sp.avg_daily_transactions,
        
        -- Customer metrics
        sp.unique_customers,
        sp.new_customer_transactions,
        sp.returning_customer_transactions,
        sp.new_customer_revenue,
        sp.returning_customer_revenue,
        
        -- Payment breakdown
        sp.cash_transactions,
        sp.card_transactions,
        sp.digital_transactions,
        sp.cash_revenue,
        sp.card_revenue,
        sp.digital_revenue,
        
        -- Product breakdown
        sp.coffee_transactions,
        sp.food_transactions,
        sp.merchandise_transactions,
        sp.coffee_revenue,
        sp.food_revenue,
        sp.merchandise_revenue,
        
        -- Time breakdown
        sp.weekday_transactions,
        sp.weekend_transactions,
        sp.morning_transactions,
        sp.afternoon_transactions,
        sp.evening_transactions,
        sp.weekday_revenue,
        sp.weekend_revenue,
        sp.morning_revenue,
        sp.afternoon_revenue,
        sp.evening_revenue,
        
        -- Segmentation
        sp.revenue_segment,
        sp.volume_segment,
        sp.customer_segment,
        sp.payment_segment,
        sp.product_segment,
        sp.schedule_segment,
        sp.efficiency_segment,
        
        -- Performance scores
        sp.performance_score as daily_performance_score,
        sp.store_health_status as daily_health_status,
        
        -- Calculated metrics
        case 
            when sp.total_transactions > 0 
            then sp.total_revenue / sp.total_transactions
            else 0 
        end as revenue_per_transaction,
        
        case 
            when sp.unique_customers > 0 
            then sp.total_transactions::float / sp.unique_customers
            else 0 
        end as transactions_per_customer,
        
        case 
            when sp.unique_customers > 0 
            then sp.total_revenue / sp.unique_customers
            else 0 
        end as revenue_per_customer,
        
        case 
            when sp.total_transactions > 0 
            then (sp.new_customer_transactions::float / sp.total_transactions) * 100
            else 0 
        end as new_customer_percentage,
        
        case 
            when sp.total_revenue > 0 
            then (sp.coffee_revenue / sp.total_revenue) * 100
            else 0 
        end as coffee_revenue_percentage,
        
        case 
            when sp.total_revenue > 0 
            then (sp.food_revenue / sp.total_revenue) * 100
            else 0 
        end as food_revenue_percentage,
        
        case 
            when sp.total_revenue > 0 
            then (sp.merchandise_revenue / sp.total_revenue) * 100
            else 0 
        end as merchandise_revenue_percentage,
        
        case 
            when sp.total_transactions > 0 
            then (sp.weekend_transactions::float / sp.total_transactions) * 100
            else 0 
        end as weekend_transaction_percentage,
        
        case 
            when sp.total_revenue > 0 
            then (sp.weekend_revenue / sp.total_revenue) * 100
            else 0 
        end as weekend_revenue_percentage,
        
        -- Performance indicators
        case 
            when sp.performance_score >= 80 then 'Excellent'
            when sp.performance_score >= 60 then 'Good'
            when sp.performance_score >= 40 then 'Fair'
            else 'Poor'
        end as performance_level,
        
        case 
            when sp.avg_daily_revenue >= 1000 then 'High Revenue'
            when sp.avg_daily_revenue >= 500 then 'Medium Revenue'
            else 'Low Revenue'
        end as revenue_level,
        
        case 
            when sp.avg_daily_transactions >= 50 then 'High Volume'
            when sp.avg_daily_transactions >= 25 then 'Medium Volume'
            else 'Low Volume'
        end as volume_level,
        
        -- Metadata
        current_timestamp as performance_timestamp,
        sp._dbt_run_id,
        sp._loaded_at
    from store_performance sp
    inner join dim_stores ds
        on sp.store_id = ds.store_id
    inner join dim_time dt
        on sp.performance_date = dt.performance_date
)

{% if is_incremental() %}
    select * from daily_performance
    where performance_date >= (select max(performance_date) from {{ this }})
{% else %}
    select * from daily_performance
{% endif %}
