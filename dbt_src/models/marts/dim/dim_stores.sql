{{
  config(
    materialized='table',
    indexes=[
      {'columns': ['store_key'], 'type': 'btree'},
      {'columns': ['store_id'], 'type': 'btree'},
      {'columns': ['state'], 'type': 'btree'},
      {'columns': ['city'], 'type': 'btree'},
      {'columns': ['store_area_category'], 'type': 'btree'},
      {'columns': ['performance_score'], 'type': 'btree'}
    ]
  )
}}

with store_base as (
    select * from {{ ref('stg_stores') }}
),

store_performance as (
    select * from {{ ref('int_store_performance') }}
),

final as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['store_id']) }} as store_key,
        
        -- Business keys
        store_id,
        
        -- Store attributes
        store_name,
        address,
        city,
        state,
        state_abbreviation,
        postal_code,
        country,
        phone,
        email,
        
        -- Geographic attributes
        latitude,
        longitude,
        has_coordinates,
        valid_coordinates_flag,
        store_area_category,
        
        -- Performance metrics (from intermediate layer)
        coalesce(sp.total_revenue, 0) as total_revenue,
        coalesce(sp.total_transactions, 0) as total_transactions,
        coalesce(sp.unique_customers, 0) as unique_customers,
        coalesce(sp.avg_daily_revenue, 0) as avg_daily_revenue,
        coalesce(sp.avg_daily_transactions, 0) as avg_daily_transactions,
        coalesce(sp.avg_transaction_value, 0) as avg_transaction_value,
        
        -- Customer breakdown
        coalesce(sp.new_customer_transactions, 0) as new_customer_transactions,
        coalesce(sp.returning_customer_transactions, 0) as returning_customer_transactions,
        coalesce(sp.new_customer_revenue, 0) as new_customer_revenue,
        coalesce(sp.returning_customer_revenue, 0) as returning_customer_revenue,
        
        -- Payment breakdown
        coalesce(sp.cash_transactions, 0) as cash_transactions,
        coalesce(sp.card_transactions, 0) as card_transactions,
        coalesce(sp.digital_transactions, 0) as digital_transactions,
        coalesce(sp.cash_revenue, 0) as cash_revenue,
        coalesce(sp.card_revenue, 0) as card_revenue,
        coalesce(sp.digital_revenue, 0) as digital_revenue,
        
        -- Product breakdown
        coalesce(sp.coffee_transactions, 0) as coffee_transactions,
        coalesce(sp.food_transactions, 0) as food_transactions,
        coalesce(sp.merchandise_transactions, 0) as merchandise_transactions,
        coalesce(sp.coffee_revenue, 0) as coffee_revenue,
        coalesce(sp.food_revenue, 0) as food_revenue,
        coalesce(sp.merchandise_revenue, 0) as merchandise_revenue,
        
        -- Time breakdown
        coalesce(sp.weekday_transactions, 0) as weekday_transactions,
        coalesce(sp.weekend_transactions, 0) as weekend_transactions,
        coalesce(sp.morning_transactions, 0) as morning_transactions,
        coalesce(sp.afternoon_transactions, 0) as afternoon_transactions,
        coalesce(sp.evening_transactions, 0) as evening_transactions,
        coalesce(sp.weekday_revenue, 0) as weekday_revenue,
        coalesce(sp.weekend_revenue, 0) as weekend_revenue,
        coalesce(sp.morning_revenue, 0) as morning_revenue,
        coalesce(sp.afternoon_revenue, 0) as afternoon_revenue,
        coalesce(sp.evening_revenue, 0) as evening_revenue,
        
        -- Segmentation
        coalesce(sp.revenue_segment, 'Unknown') as revenue_segment,
        coalesce(sp.volume_segment, 'Unknown') as volume_segment,
        coalesce(sp.customer_segment, 'Unknown') as customer_segment,
        coalesce(sp.payment_segment, 'Unknown') as payment_segment,
        coalesce(sp.product_segment, 'Unknown') as product_segment,
        coalesce(sp.schedule_segment, 'Unknown') as schedule_segment,
        coalesce(sp.efficiency_segment, 'Unknown') as efficiency_segment,
        
        -- Performance scores
        coalesce(sp.performance_score, 0) as performance_score,
        coalesce(sp.store_health_status, 'Unknown') as store_health_status,
        
        -- Data quality flags
        valid_coordinates_flag,
        
        -- Metadata
        _dbt_run_id,
        _loaded_at
    from store_base sb
    left join store_performance sp
        on sb.store_id = sp.store_id
)

select * from final
