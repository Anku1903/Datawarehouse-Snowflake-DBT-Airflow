{{
  config(
    materialized='table',
    indexes=[
      {'columns': ['customer_key'], 'type': 'btree'},
      {'columns': ['user_id'], 'type': 'btree'},
      {'columns': ['effective_date'], 'type': 'btree'},
      {'columns': ['is_current'], 'type': 'btree'}
    ]
  )
}}

with customer_snapshot as (
    select * from {{ ref('int_customer_behavior') }}
),

final as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['user_id', 'effective_date']) }} as customer_key,
        
        -- Business keys
        user_id,
        
        -- Customer attributes
        gender,
        birthdate,
        age,
        age_group,
        registered_at,
        days_since_registration,
        customer_lifecycle_stage,
        
        -- Behavioral attributes
        total_transactions,
        total_spent,
        avg_transaction_value,
        first_visit_date,
        last_visit_date,
        days_since_last_visit,
        
        -- RFM Segmentation
        recency_score,
        frequency_score,
        monetary_score,
        rfm_score,
        rfm_segment,
        
        -- Value-based segmentation
        value_segment,
        value_tier,
        
        -- Product preferences
        product_preference,
        favorite_category,
        category_diversity_score,
        
        -- Price preferences
        price_preference,
        avg_basket_value,
        price_sensitivity_score,
        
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
        
        -- SCD Type 2 fields
        effective_date,
        expiry_date,
        is_current,
        
        -- Metadata
        _dbt_run_id,
        _loaded_at
    from customer_snapshot
)

select * from final
