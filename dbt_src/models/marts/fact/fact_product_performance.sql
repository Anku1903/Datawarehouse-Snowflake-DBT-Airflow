{{
  config(
    materialized='incremental',
    unique_key='product_performance_key',
    indexes=[
      {'columns': ['product_performance_key'], 'type': 'btree'},
      {'columns': ['product_key'], 'type': 'btree'},
      {'columns': ['time_key'], 'type': 'btree'},
      {'columns': ['performance_date'], 'type': 'btree'},
      {'columns': ['category'], 'type': 'btree'}
    ],
    partition_by={
      "field": "performance_date",
      "data_type": "date",
      "granularity": "month"
    }
  )
}}

with product_analytics as (
    select * from {{ ref('int_product_analytics') }}
),

dim_products as (
    select 
        product_key,
        item_id,
        item_name,
        category,
        product_type,
        price_tier,
        is_seasonal,
        performance_score,
        product_health_status
    from {{ ref('dim_products') }}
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

daily_product_performance as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['pa.item_id', 'dt.performance_date', 'pa.performance_type']) }} as product_performance_key,
        
        -- Business keys
        pa.item_id,
        
        -- Dimension keys
        dp.product_key,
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
        
        -- Product attributes
        dp.item_name,
        dp.category,
        dp.product_type,
        dp.price_tier,
        dp.is_seasonal,
        dp.performance_score,
        dp.product_health_status,
        
        -- Sales metrics
        pa.total_quantity_sold,
        pa.total_revenue,
        pa.avg_daily_quantity,
        pa.avg_daily_revenue,
        
        -- Customer metrics
        pa.unique_customers,
        pa.unique_stores,
        
        -- Performance segmentation
        pa.revenue_segment,
        pa.volume_segment,
        pa.customer_segment,
        pa.payment_segment,
        pa.time_segment,
        pa.basket_segment,
        
        -- Performance scores
        pa.performance_score as daily_performance_score,
        pa.product_health_status as daily_health_status,
        
        -- Category context
        pa.category_performance_rank,
        pa.price_tier_performance_rank,
        
        -- Calculated metrics
        case 
            when pa.total_quantity_sold > 0 
            then pa.total_revenue / pa.total_quantity_sold
            else 0 
        end as avg_unit_price,
        
        case 
            when pa.unique_customers > 0 
            then pa.total_quantity_sold::float / pa.unique_customers
            else 0 
        end as quantity_per_customer,
        
        case 
            when pa.unique_customers > 0 
            then pa.total_revenue / pa.unique_customers
            else 0 
        end as revenue_per_customer,
        
        case 
            when pa.unique_stores > 0 
            then pa.total_quantity_sold::float / pa.unique_stores
            else 0 
        end as quantity_per_store,
        
        case 
            when pa.unique_stores > 0 
            then pa.total_revenue / pa.unique_stores
            else 0 
        end as revenue_per_store,
        
        case 
            when pa.avg_daily_quantity > 0 
            then pa.avg_daily_revenue / pa.avg_daily_quantity
            else 0 
        end as avg_daily_unit_price,
        
        -- Performance indicators
        case 
            when pa.performance_score >= 80 then 'Excellent'
            when pa.performance_score >= 60 then 'Good'
            when pa.performance_score >= 40 then 'Fair'
            else 'Poor'
        end as performance_level,
        
        case 
            when pa.total_revenue >= 10000 then 'High Revenue'
            when pa.total_revenue >= 5000 then 'Medium Revenue'
            else 'Low Revenue'
        end as revenue_level,
        
        case 
            when pa.total_quantity_sold >= 1000 then 'High Volume'
            when pa.total_quantity_sold >= 500 then 'Medium Volume'
            else 'Low Volume'
        end as volume_level,
        
        case 
            when pa.unique_customers >= 100 then 'High Reach'
            when pa.unique_customers >= 50 then 'Medium Reach'
            else 'Low Reach'
        end as customer_reach_level,
        
        case 
            when pa.unique_stores >= 20 then 'Wide Distribution'
            when pa.unique_stores >= 10 then 'Medium Distribution'
            else 'Limited Distribution'
        end as distribution_level,
        
        -- Category performance context
        case 
            when pa.category_performance_rank <= 3 then 'Top Performer'
            when pa.category_performance_rank <= 10 then 'Good Performer'
            else 'Average Performer'
        end as category_performance_level,
        
        case 
            when pa.price_tier_performance_rank <= 3 then 'Top Price Tier'
            when pa.price_tier_performance_rank <= 10 then 'Good Price Tier'
            else 'Average Price Tier'
        end as price_tier_performance_level,
        
        -- Seasonal performance
        case 
            when dp.is_seasonal = true and pa.performance_score >= 70 then 'Strong Seasonal'
            when dp.is_seasonal = true and pa.performance_score >= 50 then 'Moderate Seasonal'
            when dp.is_seasonal = true then 'Weak Seasonal'
            when pa.performance_score >= 70 then 'Strong Regular'
            when pa.performance_score >= 50 then 'Moderate Regular'
            else 'Weak Regular'
        end as seasonal_performance_type,
        
        -- Metadata
        current_timestamp as performance_timestamp,
        pa._dbt_run_id,
        pa._loaded_at
    from product_analytics pa
    inner join dim_products dp
        on pa.item_id = dp.item_id
    inner join dim_time dt
        on pa.performance_date = dt.performance_date
)

{% if is_incremental() %}
    select * from daily_product_performance
    where performance_date >= (select max(performance_date) from {{ this }})
{% else %}
    select * from daily_product_performance
{% endif %}
