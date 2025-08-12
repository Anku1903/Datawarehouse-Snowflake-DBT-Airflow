{{
  config(
    materialized='table',
    indexes=[
      {'columns': ['voucher_key'], 'type': 'btree'},
      {'columns': ['voucher_id'], 'type': 'btree'},
      {'columns': ['discount_type'], 'type': 'btree'},
      {'columns': ['voucher_status'], 'type': 'btree'},
      {'columns': ['voucher_campaign_type'], 'type': 'btree'}
    ]
  )
}}

with voucher_base as (
    select * from {{ ref('stg_vouchers') }}
),

voucher_usage_stats as (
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
        max(created_at) as last_redemption_date
    from {{ ref('stg_transactions') }}
    where voucher_id is not null
    group by voucher_id
),

final as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['voucher_id']) }} as voucher_key,
        
        -- Business keys
        voucher_id,
        
        -- Voucher attributes
        voucher_code,
        discount_type,
        discount_value,
        minimum_purchase_amount,
        maximum_discount_amount,
        valid_from,
        valid_to,
        usage_limit,
        
        -- Voucher classifications
        discount_type_description,
        discount_display_value,
        voucher_status,
        voucher_value_category,
        voucher_campaign_type,
        
        -- Calculated attributes
        validity_duration_days,
        
        -- Usage statistics
        coalesce(vus.total_redemptions, 0) as total_redemptions,
        coalesce(vus.total_revenue_with_voucher, 0) as total_revenue_with_voucher,
        coalesce(vus.total_original_amount, 0) as total_original_amount,
        coalesce(vus.total_discount_given, 0) as total_discount_given,
        coalesce(vus.avg_transaction_value, 0) as avg_transaction_value,
        coalesce(vus.avg_discount_applied, 0) as avg_discount_applied,
        coalesce(vus.unique_customers, 0) as unique_customers,
        coalesce(vus.unique_stores, 0) as unique_stores,
        coalesce(vus.unique_days, 0) as unique_days,
        coalesce(vus.first_redemption_date, '1900-01-01'::date) as first_redemption_date,
        coalesce(vus.last_redemption_date, '1900-01-01'::date) as last_redemption_date,
        
        -- Calculated metrics
        case 
            when vus.total_redemptions > 0 
            then round(vus.total_discount_given / vus.total_redemptions, 2)
            else 0 
        end as avg_discount_per_redemption,
        
        case 
            when vus.total_original_amount > 0 
            then round((vus.total_discount_given / vus.total_original_amount) * 100, 2)
            else 0 
        end as effective_discount_percentage,
        
        case 
            when vus.unique_customers > 0 
            then round(vus.total_redemptions::float / vus.unique_customers, 2)
            else 0 
        end as redemptions_per_customer,
        
        case 
            when vus.unique_stores > 0 
            then round(vus.total_redemptions::float / vus.unique_stores, 2)
            else 0 
        end as redemptions_per_store,
        
        case 
            when vus.unique_days > 0 
            then round(vus.total_redemptions::float / vus.unique_days, 2)
            else 0 
        end as avg_daily_redemptions,
        
        -- Redemption rate
        case 
            when usage_limit > 0 
            then round((vus.total_redemptions::float / usage_limit) * 100, 2)
            else null 
        end as redemption_rate_percentage,
        
        -- ROI metrics
        case 
            when vus.total_discount_given > 0 
            then round(vus.total_revenue_with_voucher / vus.total_discount_given, 2)
            else 0 
        end as revenue_per_discount_ringgit,
        
        -- Usage status
        case 
            when current_date < valid_from then 'Not Yet Active'
            when current_date > valid_to then 'Expired'
            when vus.total_redemptions >= usage_limit then 'Fully Redeemed'
            when vus.last_redemption_date >= current_date - interval '30 days' then 'Recently Used'
            when vus.total_redemptions > 0 then 'Active'
            else 'Unused'
        end as current_usage_status,
        
        -- Data quality flags
        discount_accuracy_flag,
        dates_accuracy_flag,
        
        -- Metadata
        _dbt_run_id,
        _loaded_at
    from voucher_base vb
    left join voucher_usage_stats vus
        on vb.voucher_id = vus.voucher_id
)

select * from final
