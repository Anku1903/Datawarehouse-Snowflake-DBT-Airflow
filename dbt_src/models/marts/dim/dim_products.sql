{{
  config(
    materialized='table',
    indexes=[
      {'columns': ['product_key'], 'type': 'btree'},
      {'columns': ['item_id'], 'type': 'btree'},
      {'columns': ['category'], 'type': 'btree'},
      {'columns': ['product_type'], 'type': 'btree'},
      {'columns': ['price_tier'], 'type': 'btree'},
      {'columns': ['is_seasonal'], 'type': 'btree'}
    ]
  )
}}

with product_base as (
    select * from {{ ref('stg_menu_items') }}
),

product_performance as (
    select * from {{ ref('int_product_analytics') }}
),

final as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['item_id']) }} as product_key,
        
        -- Business keys
        item_id,
        
        -- Product attributes
        item_name,
        category,
        price,
        is_seasonal,
        available_from,
        available_to,
        
        -- Product classifications
        product_type,
        price_tier,
        availability_status,
        
        -- Seasonal attributes
        has_seasonal_dates,
        seasonal_duration_days,
        
        -- Performance metrics (from intermediate layer)
        coalesce(pa.total_quantity_sold, 0) as total_quantity_sold,
        coalesce(pa.total_revenue, 0) as total_revenue,
        coalesce(pa.unique_customers, 0) as unique_customers,
        coalesce(pa.unique_stores, 0) as unique_stores,
        coalesce(pa.avg_daily_quantity, 0) as avg_daily_quantity,
        coalesce(pa.avg_daily_revenue, 0) as avg_daily_revenue,
        
        -- Performance segmentation
        coalesce(pa.revenue_segment, 'Unknown') as revenue_segment,
        coalesce(pa.volume_segment, 'Unknown') as volume_segment,
        coalesce(pa.customer_segment, 'Unknown') as customer_segment,
        coalesce(pa.payment_segment, 'Unknown') as payment_segment,
        coalesce(pa.time_segment, 'Unknown') as time_segment,
        coalesce(pa.basket_segment, 'Unknown') as basket_segment,
        
        -- Performance scores
        coalesce(pa.performance_score, 0) as performance_score,
        coalesce(pa.product_health_status, 'Unknown') as product_health_status,
        
        -- Category context
        coalesce(pa.category_performance_rank, 0) as category_performance_rank,
        coalesce(pa.price_tier_performance_rank, 0) as price_tier_performance_rank,
        
        -- Data quality flags
        price_accuracy_flag,
        seasonal_dates_accuracy_flag,
        
        -- Metadata
        _dbt_run_id,
        _loaded_at
    from product_base pb
    left join product_performance pa
        on pb.item_id = pa.item_id
)

select * from final
