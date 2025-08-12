{{
  config(
    materialized='table',
    indexes=[
      {'columns': ['payment_method_key'], 'type': 'btree'},
      {'columns': ['payment_method_id'], 'type': 'btree'},
      {'columns': ['payment_type'], 'type': 'btree'},
      {'columns': ['payment_channel'], 'type': 'btree'},
      {'columns': ['payment_method_group'], 'type': 'btree'}
    ]
  )
}}

with payment_base as (
    select * from {{ ref('stg_payment_methods') }}
),

payment_usage_stats as (
    select
        payment_method_id,
        count(*) as total_transactions,
        sum(final_amount) as total_revenue,
        avg(final_amount) as avg_transaction_value,
        count(distinct user_id) as unique_customers,
        count(distinct store_id) as unique_stores,
        count(distinct date(created_at)) as unique_days,
        min(created_at) as first_usage_date,
        max(created_at) as last_usage_date
    from {{ ref('stg_transactions') }}
    where payment_method_id is not null
    group by payment_method_id
),

final as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['payment_method_id']) }} as payment_method_key,
        
        -- Business keys
        payment_method_id,
        
        -- Payment attributes
        payment_method_name,
        payment_method_category,
        
        -- Payment classifications
        payment_type,
        payment_channel,
        payment_method_group,
        
        -- Usage statistics
        coalesce(pus.total_transactions, 0) as total_transactions,
        coalesce(pus.total_revenue, 0) as total_revenue,
        coalesce(pus.avg_transaction_value, 0) as avg_transaction_value,
        coalesce(pus.unique_customers, 0) as unique_customers,
        coalesce(pus.unique_stores, 0) as unique_stores,
        coalesce(pus.unique_days, 0) as unique_days,
        coalesce(pus.first_usage_date, '1900-01-01'::date) as first_usage_date,
        coalesce(pus.last_usage_date, '1900-01-01'::date) as last_usage_date,
        
        -- Calculated metrics
        case 
            when pus.total_transactions > 0 
            then round(pus.total_revenue / pus.total_transactions, 2)
            else 0 
        end as revenue_per_transaction,
        
        case 
            when pus.unique_customers > 0 
            then round(pus.total_transactions::float / pus.unique_customers, 2)
            else 0 
        end as transactions_per_customer,
        
        case 
            when pus.unique_stores > 0 
            then round(pus.total_transactions::float / pus.unique_stores, 2)
            else 0 
        end as transactions_per_store,
        
        case 
            when pus.unique_days > 0 
            then round(pus.total_transactions::float / pus.unique_days, 2)
            else 0 
        end as avg_daily_transactions,
        
        -- Usage status
        case 
            when pus.last_usage_date >= current_date - interval '30 days' then 'Active'
            when pus.last_usage_date >= current_date - interval '90 days' then 'Recently Used'
            when pus.last_usage_date >= current_date - interval '365 days' then 'Occasionally Used'
            when pus.last_usage_date is not null then 'Rarely Used'
            else 'Never Used'
        end as usage_status,
        
        -- Data quality flags
        name_accuracy_flag,
        category_accuracy_flag,
        
        -- Metadata
        _dbt_run_id,
        _loaded_at
    from payment_base pb
    left join payment_usage_stats pus
        on pb.payment_method_id = pus.payment_method_id
)

select * from final
