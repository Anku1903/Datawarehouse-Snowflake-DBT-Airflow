{{
  config(
    materialized='incremental',
    unique_key='sales_key',
    indexes=[
      {'columns': ['sales_key'], 'type': 'btree'},
      {'columns': ['transaction_id'], 'type': 'btree'},
      {'columns': ['customer_key'], 'type': 'btree'},
      {'columns': ['store_key'], 'type': 'btree'},
      {'columns': ['product_key'], 'type': 'btree'},
      {'columns': ['time_key'], 'type': 'btree'},
      {'columns': ['payment_method_key'], 'type': 'btree'},
      {'columns': ['voucher_key'], 'type': 'btree'},
      {'columns': ['sale_date'], 'type': 'btree'}
    ],
    partition_by={
      "field": "sale_date",
      "data_type": "date",
      "granularity": "month"
    }
  )
}}

with enriched_transactions as (
    select * from {{ ref('int_transactions_enriched') }}
),

transaction_items as (
    select * from {{ ref('stg_transaction_items') }}
),

dim_customers as (
    select 
        customer_key,
        user_id,
        is_current
    from {{ ref('dim_customers') }}
    where is_current = true
),

dim_stores as (
    select 
        store_key,
        store_id
    from {{ ref('dim_stores') }}
),

dim_products as (
    select 
        product_key,
        item_id
    from {{ ref('dim_products') }}
),

dim_time as (
    select 
        time_key,
        date as sale_date
    from {{ ref('dim_time') }}
),

dim_payment_methods as (
    select 
        payment_method_key,
        payment_method_id
    from {{ ref('dim_payment_methods') }}
),

dim_vouchers as (
    select 
        voucher_key,
        voucher_id
    from {{ ref('dim_vouchers') }}
),

sales_facts as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['ti.transaction_id', 'ti.item_id', 'ti.created_at']) }} as sales_key,
        
        -- Business keys
        ti.transaction_id,
        ti.item_id,
        
        -- Dimension keys
        dc.customer_key,
        ds.store_key,
        dp.product_key,
        dt.time_key,
        dpm.payment_method_key,
        dv.voucher_key,
        
        -- Date attributes
        dt.sale_date,
        date_trunc('month', dt.sale_date) as sale_month,
        date_trunc('quarter', dt.sale_date) as sale_quarter,
        date_trunc('year', dt.sale_date) as sale_year,
        
        -- Sales metrics
        ti.quantity,
        ti.unit_price,
        ti.subtotal,
        ti.calculated_subtotal,
        
        -- Transaction-level metrics (from enriched transactions)
        et.original_amount,
        et.final_amount,
        et.discount_applied,
        et.discount_percentage,
        
        -- Customer context
        et.customer_type,
        et.transaction_value_category,
        et.basket_size_category,
        
        -- Store context
        et.store_area_category,
        
        -- Product context
        et.product_preference,
        et.price_preference,
        
        -- Time context
        et.time_of_day,
        et.day_type,
        
        -- Payment context
        et.payment_type,
        et.payment_channel,
        
        -- Voucher context
        et.voucher_usage_status,
        et.voucher_campaign_type,
        
        -- Calculated metrics
        case 
            when ti.subtotal > 0 and ti.calculated_subtotal > 0 
            then abs(ti.subtotal - ti.calculated_subtotal) / ti.subtotal
            else 0 
        end as price_accuracy_score,
        
        case 
            when et.final_amount > 0 
            then et.discount_applied / et.final_amount
            else 0 
        end as effective_discount_rate,
        
        -- Data quality flags
        ti.price_accuracy_flag,
        et.data_quality_score,
        
        -- Metadata
        ti.created_at as sale_timestamp,
        et._dbt_run_id,
        et._loaded_at
    from transaction_items ti
    inner join enriched_transactions et
        on ti.transaction_id = et.transaction_id
    inner join dim_customers dc
        on et.user_id = dc.user_id
    inner join dim_stores ds
        on et.store_id = ds.store_id
    inner join dim_products dp
        on ti.item_id = dp.item_id
    inner join dim_time dt
        on date(et.created_at) = dt.sale_date
    inner join dim_payment_methods dpm
        on et.payment_method_id = dpm.payment_method_id
    left join dim_vouchers dv
        on et.voucher_id = dv.voucher_id
    where ti.quantity > 0
      and ti.unit_price > 0
)

{% if is_incremental() %}
    select * from sales_facts
    where sale_date >= (select max(sale_date) from {{ this }})
{% else %}
    select * from sales_facts
{% endif %}
