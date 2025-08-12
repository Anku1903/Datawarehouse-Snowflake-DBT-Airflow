{{
  config(
    materialized='view'
  )
}}

with source as (
    select * from {{ source('raw_data', 'payment_methods') }}
),

renamed as (
    select
        -- Primary Key
        cast(method_id as integer) as method_id,
        
        -- Payment Information
        trim(method_name) as method_name,
        lower(trim(category)) as category,
        
        -- Calculated Fields
        case 
            when category = 'cash' then 'Cash'
            when category = 'card' then 'Card'
            when category = 'ewallet' then 'E-Wallet'
            else 'Other'
        end as payment_type,
        
        case 
            when category = 'cash' then 'Physical'
            when category in ('card', 'ewallet') then 'Digital'
            else 'Unknown'
        end as payment_channel,
        
        case 
            when method_name in ('credit_card', 'debit_card') then 'Card Payment'
            when method_name in ('tng', 'grabpay') then 'E-Wallet'
            when method_name = 'cash' then 'Cash Payment'
            else 'Other Payment'
        end as payment_method_group,
        
        -- Data Quality Flags
        case 
            when method_name is not null and length(trim(method_name)) > 0 then true
            else false 
        end as valid_method_name_flag,
        
        case 
            when category in ('cash', 'card', 'ewallet') then true
            else false 
        end as valid_category_flag,
        
        -- Metadata
        '{{ invocation_id }}' as _dbt_run_id,
        current_timestamp() as _loaded_at
        
    from source
)

select * from renamed
