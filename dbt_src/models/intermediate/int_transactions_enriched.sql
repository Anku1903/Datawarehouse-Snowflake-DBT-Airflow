{{
  config(
    materialized='table'
  )
}}

with transactions as (
    select * from {{ ref('stg_transactions') }}
),

transaction_items as (
    select * from {{ ref('stg_transaction_items') }}
),

stores as (
    select * from {{ ref('stg_stores') }}
),

payment_methods as (
    select * from {{ ref('stg_payment_methods') }}
),

vouchers as (
    select * from {{ ref('stg_vouchers') }}
),

users as (
    select * from {{ ref('stg_users') }}
),

menu_items as (
    select * from {{ ref('stg_menu_items') }}
),

-- Aggregate transaction items to get item-level metrics
transaction_items_agg as (
    select
        transaction_id,
        count(*) as total_items,
        sum(quantity) as total_quantity,
        sum(subtotal) as calculated_total,
        avg(unit_price) as avg_unit_price,
        max(unit_price) as max_unit_price,
        min(unit_price) as min_unit_price,
        count(distinct item_id) as unique_items_count,
        -- Product category breakdown
        sum(case when mi.category = 'coffee' then quantity else 0 end) as coffee_items_quantity,
        sum(case when mi.category = 'non-coffee' then quantity else 0 end) as non_coffee_items_quantity,
        -- Price tier breakdown
        sum(case when mi.price_tier = 'Budget' then quantity else 0 end) as budget_items_quantity,
        sum(case when mi.price_tier = 'Standard' then quantity else 0 end) as standard_items_quantity,
        sum(case when mi.price_tier = 'Premium' then quantity else 0 end) as premium_items_quantity
    from transaction_items ti
    left join menu_items mi on ti.item_id = mi.item_id
    group by transaction_id
),

enriched_transactions as (
    select
        -- Transaction Details
        t.transaction_id,
        t.transaction_timestamp,
        date(t.transaction_timestamp) as transaction_date,
        date_part('year', t.transaction_timestamp) as transaction_year,
        date_part('month', t.transaction_timestamp) as transaction_month,
        date_part('day', t.transaction_timestamp) as transaction_day,
        date_part('hour', t.transaction_timestamp) as transaction_hour,
        date_part('dow', t.transaction_timestamp) as transaction_day_of_week,
        
        -- Store Information
        t.store_id,
        s.store_name,
        s.city as store_city,
        s.state as store_state,
        s.state_abbreviation as store_state_abbr,
        s.store_area_category,
        s.latitude as store_latitude,
        s.longitude as store_longitude,
        
        -- Payment Information
        t.payment_method_id,
        pm.method_name as payment_method_name,
        pm.category as payment_category,
        pm.payment_type,
        pm.payment_channel,
        pm.payment_method_group,
        
        -- Voucher Information
        t.voucher_id,
        v.voucher_code,
        v.discount_type,
        v.discount_value,
        v.discount_type_description,
        v.discount_display_value,
        v.voucher_status,
        v.voucher_value_category,
        v.voucher_campaign_type,
        
        -- Customer Information
        t.user_id,
        u.gender as customer_gender,
        u.age as customer_age,
        u.age_group as customer_age_group,
        u.customer_lifecycle_stage,
        u.days_since_registration,
        
        -- Monetary Fields
        t.original_amount,
        t.discount_applied,
        t.final_amount,
        t.discount_percentage,
        
        -- Item-level Aggregations
        coalesce(tia.total_items, 0) as total_items,
        coalesce(tia.total_quantity, 0) as total_quantity,
        coalesce(tia.calculated_total, 0) as calculated_total,
        coalesce(tia.avg_unit_price, 0) as avg_unit_price,
        coalesce(tia.max_unit_price, 0) as max_unit_price,
        coalesce(tia.min_unit_price, 0) as min_unit_price,
        coalesce(tia.unique_items_count, 0) as unique_items_count,
        
        -- Product Category Breakdown
        coalesce(tia.coffee_items_quantity, 0) as coffee_items_quantity,
        coalesce(tia.non_coffee_items_quantity, 0) as non_coffee_items_quantity,
        coalesce(tia.budget_items_quantity, 0) as budget_items_quantity,
        coalesce(tia.standard_items_quantity, 0) as standard_items_quantity,
        coalesce(tia.premium_items_quantity, 0) as premium_items_quantity,
        
        -- Calculated Business Metrics
        case 
            when t.user_id is not null then 'Member'
            else 'Non-Member'
        end as customer_type,
        
        case 
            when t.voucher_id is not null then 'Voucher Used'
            else 'No Voucher'
        end as voucher_usage_status,
        
        case 
            when t.final_amount >= 50 then 'High Value'
            when t.final_amount >= 25 then 'Medium Value'
            else 'Low Value'
        end as transaction_value_category,
        
        case 
            when tia.total_items >= 5 then 'Large Basket'
            when tia.total_items >= 3 then 'Medium Basket'
            else 'Small Basket'
        end as basket_size_category,
        
        case 
            when tia.coffee_items_quantity > tia.non_coffee_items_quantity then 'Coffee Dominant'
            when tia.non_coffee_items_quantity > tia.coffee_items_quantity then 'Non-Coffee Dominant'
            when tia.coffee_items_quantity = tia.non_coffee_items_quantity and tia.coffee_items_quantity > 0 then 'Mixed'
            else 'Unknown'
        end as product_preference,
        
        case 
            when tia.premium_items_quantity > 0 then 'Premium Items'
            when tia.standard_items_quantity > 0 then 'Standard Items'
            else 'Budget Items'
        end as price_preference,
        
        -- Time-based Classifications
        case 
            when date_part('hour', t.transaction_timestamp) between 6 and 11 then 'Morning'
            when date_part('hour', t.transaction_timestamp) between 12 and 17 then 'Afternoon'
            when date_part('hour', t.transaction_timestamp) between 18 and 23 then 'Evening'
            else 'Late Night'
        end as time_of_day,
        
        case 
            when date_part('dow', t.transaction_timestamp) in (0, 6) then 'Weekend'
            else 'Weekday'
        end as day_type,
        
        -- Data Quality Flags
        case 
            when abs(t.final_amount - coalesce(tia.calculated_total, 0)) < 0.01 then true
            else false 
        end as amount_accuracy_flag,
        
        case 
            when t.user_id is not null and u.user_id is null then false
            else true 
        end as valid_customer_flag,
        
        case 
            when t.voucher_id is not null and v.voucher_id is null then false
            else true 
        end as valid_voucher_flag,
        
        -- Metadata
        t._dbt_run_id,
        t._loaded_at,
        current_timestamp() as _enriched_at
        
    from transactions t
    left join stores s on t.store_id = s.store_id
    left join payment_methods pm on t.payment_method_id = pm.method_id
    left join vouchers v on t.voucher_id = v.voucher_id
    left join users u on t.user_id = u.user_id
    left join transaction_items_agg tia on t.transaction_id = tia.transaction_id
)

select * from enriched_transactions
