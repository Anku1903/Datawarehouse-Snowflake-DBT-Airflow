{{
  config(
    materialized='incremental',
    unique_key='behavior_key',
    indexes=[
      {'columns': ['behavior_key'], 'type': 'btree'},
      {'columns': ['customer_key'], 'type': 'btree'},
      {'columns': ['time_key'], 'type': 'btree'},
      {'columns': ['behavior_date'], 'type': 'btree'},
      {'columns': ['behavior_type'], 'type': 'btree'}
    ],
    partition_by={
      "field": "behavior_date",
      "data_type": "date",
      "granularity": "month"
    }
  )
}}

with customer_behavior as (
    select * from {{ ref('int_customer_behavior') }}
),

dim_customers as (
    select 
        customer_key,
        user_id,
        rfm_segment,
        value_segment,
        age_group,
        customer_lifecycle_stage,
        is_current
    from {{ ref('dim_customers') }}
    where is_current = true
),

dim_time as (
    select 
        time_key,
        date as behavior_date,
        year,
        month,
        quarter,
        day_of_week,
        is_weekend,
        is_holiday,
        is_business_day
    from {{ ref('dim_time') }}
),

behavior_events as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['cb.user_id', 'dt.behavior_date', 'cb.behavior_type']) }} as behavior_key,
        
        -- Business keys
        cb.user_id,
        
        -- Dimension keys
        dc.customer_key,
        dt.time_key,
        
        -- Date attributes
        dt.behavior_date,
        dt.year,
        dt.month,
        dt.quarter,
        dt.day_of_week,
        dt.is_weekend,
        dt.is_holiday,
        dt.is_business_day,
        
        -- Behavior type
        cb.behavior_type,
        
        -- Customer attributes
        dc.rfm_segment,
        dc.value_segment,
        dc.age_group,
        dc.customer_lifecycle_stage,
        
        -- Behavioral metrics
        cb.total_transactions,
        cb.total_spent,
        cb.avg_transaction_value,
        cb.first_visit_date,
        cb.last_visit_date,
        cb.days_since_last_visit,
        
        -- RFM metrics
        cb.recency_score,
        cb.frequency_score,
        cb.monetary_score,
        cb.rfm_score,
        
        -- Value metrics
        cb.avg_basket_value,
        cb.price_sensitivity_score,
        
        -- Product preferences
        cb.product_preference,
        cb.favorite_category,
        cb.category_diversity_score,
        
        -- Schedule preferences
        cb.schedule_preference,
        cb.preferred_time_of_day,
        cb.preferred_day_type,
        cb.visit_frequency,
        
        -- Discount behavior
        cb.discount_preference,
        cb.voucher_usage_rate,
        cb.avg_discount_percentage,
        
        -- Engagement metrics
        cb.engagement_score,
        cb.health_score,
        
        -- Calculated metrics
        case 
            when cb.days_since_last_visit <= 30 then 'Active'
            when cb.days_since_last_visit <= 90 then 'At Risk'
            when cb.days_since_last_visit <= 365 then 'Inactive'
            else 'Lost'
        end as activity_status,
        
        case 
            when cb.engagement_score >= 80 then 'High'
            when cb.engagement_score >= 60 then 'Medium'
            else 'Low'
        end as engagement_level,
        
        case 
            when cb.health_score >= 80 then 'Excellent'
            when cb.health_score >= 60 then 'Good'
            when cb.health_score >= 40 then 'Fair'
            else 'Poor'
        end as customer_health,
        
        -- Metadata
        current_timestamp as behavior_timestamp,
        cb._dbt_run_id,
        cb._loaded_at
    from customer_behavior cb
    inner join dim_customers dc
        on cb.user_id = dc.user_id
    inner join dim_time dt
        on cb.last_visit_date = dt.behavior_date
),

daily_behavior as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['user_id', 'behavior_date', 'behavior_type']) }} as behavior_key,
        
        -- Business keys
        user_id,
        
        -- Dimension keys
        customer_key,
        time_key,
        
        -- Date attributes
        behavior_date,
        year,
        month,
        quarter,
        day_of_week,
        is_weekend,
        is_holiday,
        is_business_day,
        
        -- Behavior type
        'daily_activity' as behavior_type,
        
        -- Customer attributes
        rfm_segment,
        value_segment,
        age_group,
        customer_lifecycle_stage,
        
        -- Daily metrics
        1 as daily_visits,
        total_spent as daily_spend,
        avg_transaction_value as avg_daily_transaction,
        
        -- Behavioral metrics
        total_transactions,
        total_spent,
        avg_transaction_value,
        first_visit_date,
        last_visit_date,
        days_since_last_visit,
        
        -- RFM metrics
        recency_score,
        frequency_score,
        monetary_score,
        rfm_score,
        
        -- Value metrics
        avg_basket_value,
        price_sensitivity_score,
        
        -- Product preferences
        product_preference,
        favorite_category,
        category_diversity_score,
        
        -- Schedule preferences
        schedule_preference,
        preferred_time_of_day,
        preferred_day_type,
        visit_frequency,
        
        -- Discount behavior
        discount_preference,
        voucher_usage_rate,
        avg_discount_percentage,
        
        -- Engagement metrics
        engagement_score,
        health_score,
        
        -- Calculated metrics
        activity_status,
        engagement_level,
        customer_health,
        
        -- Metadata
        behavior_timestamp,
        _dbt_run_id,
        _loaded_at
    from behavior_events
)

{% if is_incremental() %}
    select * from daily_behavior
    where behavior_date >= (select max(behavior_date) from {{ this }})
{% else %}
    select * from daily_behavior
{% endif %}
