{{
  config(
    materialized='view'
  )
}}

with source as (
    select * from {{ source('raw_data', 'transactions') }}
),

renamed as (
    select
        -- Primary Key
        transaction_id,
        
        -- Foreign Keys
        store_id,
        payment_method_id,
        voucher_id,
        user_id,
        
        -- Monetary Fields
        cast(original_amount as decimal(10,2)) as original_amount,
        cast(discount_applied as decimal(10,2)) as discount_applied,
        cast(final_amount as decimal(10,2)) as final_amount,
        
        -- Timestamps
        cast(created_at as timestamp) as transaction_timestamp,
        
        -- Calculated Fields
        case 
            when original_amount > 0 then (discount_applied / original_amount) * 100
            else 0 
        end as discount_percentage,
        
        -- Metadata
        '{{ invocation_id }}' as _dbt_run_id,
        current_timestamp() as _loaded_at
        
    from source
)

select * from renamed
