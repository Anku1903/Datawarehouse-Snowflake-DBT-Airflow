{{
  config(
    materialized='incremental',
    unique_key='campaign_performance_key',
    indexes=[
      {'columns': ['campaign_performance_key'], 'type': 'btree'},
      {'columns': ['voucher_key'], 'type': 'btree'},
      {'columns': ['time_key'], 'type': 'btree'},
      {'columns': ['performance_date'], 'type': 'btree'},
      {'columns': ['campaign_type'], 'type': 'btree'}
    ],
    partition_by={
      "field": "performance_date",
      "data_type": "date",
      "granularity": "month"
    }
  )
}}

with voucher_usage as (
    select
        voucher_id,
        count(*) as total_redemptions,
        sum(final_amount) as total_revenue_with_voucher,
        sum(original_amount) as total_original_amount,
        sum(discount_applied) as total_discount_given,
        avg(final_amount) as avg_transaction_value,
        avg(discount_applied) as avg_discount_applied,
        count(distinct user_id) as unique_customers,
        count(distinct store_id) as unique_stores,
        count(distinct date(created_at)) as unique_days,
        min(created_at) as first_redemption_date,
        max(created_at) as last_redemption_date,
        date_trunc('day', created_at) as redemption_date
    from {{ ref('stg_transactions') }}
    where voucher_id is not null
    group by voucher_id, date_trunc('day', created_at)
),

dim_vouchers as (
    select 
        voucher_key,
        voucher_id,
        voucher_code,
        discount_type,
        discount_value,
        minimum_purchase_amount,
        maximum_discount_amount,
        valid_from,
        valid_to,
        usage_limit,
        voucher_campaign_type,
        voucher_status,
        current_usage_status
    from {{ ref('dim_vouchers') }}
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

daily_campaign_performance as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['vu.voucher_id', 'dt.performance_date', 'vu.campaign_type']) }} as campaign_performance_key,
        
        -- Business keys
        vu.voucher_id,
        
        -- Dimension keys
        dv.voucher_key,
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
        
        -- Campaign type
        'daily_campaign' as campaign_type,
        
        -- Voucher attributes
        dv.voucher_code,
        dv.discount_type,
        dv.discount_value,
        dv.minimum_purchase_amount,
        dv.maximum_discount_amount,
        dv.valid_from,
        dv.valid_to,
        dv.usage_limit,
        dv.voucher_campaign_type,
        dv.voucher_status,
        dv.current_usage_status,
        
        -- Daily performance metrics
        vu.total_redemptions,
        vu.total_revenue_with_voucher,
        vu.total_original_amount,
        vu.total_discount_given,
        vu.avg_transaction_value,
        vu.avg_discount_applied,
        vu.unique_customers,
        vu.unique_stores,
        vu.unique_days,
        vu.first_redemption_date,
        vu.last_redemption_date,
        
        -- Calculated metrics
        case 
            when vu.total_redemptions > 0 
            then vu.total_discount_given / vu.total_redemptions
            else 0 
        end as avg_discount_per_redemption,
        
        case 
            when vu.total_original_amount > 0 
            then (vu.total_discount_given / vu.total_original_amount) * 100
            else 0 
        end as effective_discount_percentage,
        
        case 
            when vu.unique_customers > 0 
            then vu.total_redemptions::float / vu.unique_customers
            else 0 
        end as redemptions_per_customer,
        
        case 
            when vu.unique_stores > 0 
            then vu.total_redemptions::float / vu.unique_stores
            else 0 
        end as redemptions_per_store,
        
        case 
            when vu.unique_days > 0 
            then vu.total_redemptions::float / vu.unique_days
            else 0 
        end as avg_daily_redemptions,
        
        case 
            when vu.total_discount_given > 0 
            then vu.total_revenue_with_voucher / vu.total_discount_given
            else 0 
        end as revenue_per_discount_ringgit,
        
        case 
            when dv.usage_limit > 0 
            then (vu.total_redemptions::float / dv.usage_limit) * 100
            else null 
        end as daily_redemption_rate_percentage,
        
        -- Campaign effectiveness metrics
        case 
            when vu.total_redemptions > 0 and vu.unique_customers > 0 
            then (vu.total_redemptions::float / vu.unique_customers) * 100
            else 0 
        end as customer_redemption_rate,
        
        case 
            when vu.total_revenue_with_voucher > 0 and vu.total_discount_given > 0 
            then (vu.total_revenue_with_voucher - vu.total_discount_given) / vu.total_discount_given
            else 0 
        end as campaign_roi,
        
        case 
            when vu.avg_transaction_value > 0 and vu.avg_discount_applied > 0 
            then (vu.avg_transaction_value - vu.avg_discount_applied) / vu.avg_discount_applied
            else 0 
        end as avg_transaction_roi,
        
        -- Performance indicators
        case 
            when vu.total_redemptions >= 10 then 'High Volume'
            when vu.total_redemptions >= 5 then 'Medium Volume'
            else 'Low Volume'
        end as redemption_volume_level,
        
        case 
            when vu.total_revenue_with_voucher >= 1000 then 'High Revenue'
            when vu.total_revenue_with_voucher >= 500 then 'Medium Revenue'
            else 'Low Revenue'
        end as revenue_level,
        
        case 
            when vu.unique_customers >= 5 then 'High Reach'
            when vu.unique_customers >= 2 then 'Medium Reach'
            else 'Low Reach'
        end as customer_reach_level,
        
        case 
            when vu.unique_stores >= 3 then 'Wide Distribution'
            when vu.unique_stores >= 1 then 'Medium Distribution'
            else 'Limited Distribution'
        end as distribution_level,
        
        case 
            when campaign_roi >= 3 then 'Excellent ROI'
            when campaign_roi >= 2 then 'Good ROI'
            when campaign_roi >= 1 then 'Fair ROI'
            else 'Poor ROI'
        end as roi_level,
        
        -- Campaign status indicators
        case 
            when dt.performance_date < dv.valid_from then 'Not Yet Active'
            when dt.performance_date > dv.valid_to then 'Expired'
            when vu.total_redemptions >= dv.usage_limit then 'Fully Redeemed'
            when vu.last_redemption_date >= current_date - interval '7 days' then 'Recently Active'
            when vu.total_redemptions > 0 then 'Active'
            else 'Unused'
        end as daily_campaign_status,
        
        -- Seasonal performance
        case 
            when dt.is_holiday = true and vu.total_redemptions > 0 then 'Holiday Performance'
            when dt.is_weekend = true and vu.total_redemptions > 0 then 'Weekend Performance'
            when dt.is_business_day = true and vu.total_redemptions > 0 then 'Weekday Performance'
            else 'No Activity'
        end as temporal_performance_type,
        
        -- Metadata
        current_timestamp as performance_timestamp,
        vu.redemption_date,
        'voucher_campaign' as data_source,
        current_timestamp as _loaded_at
    from voucher_usage vu
    inner join dim_vouchers dv
        on vu.voucher_id = dv.voucher_id
    inner join dim_time dt
        on vu.redemption_date = dt.performance_date
)

{% if is_incremental() %}
    select * from daily_campaign_performance
    where performance_date >= (select max(performance_date) from {{ this }})
{% else %}
    select * from daily_campaign_performance
{% endif %}
