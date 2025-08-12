{{
  config(
    materialized='view'
  )
}}

with source as (
    select * from {{ source('raw_data', 'transaction_items') }}
),

renamed as (
    select
        -- Primary Key
        transaction_id,
        item_id,
        
        -- Quantity and Pricing
        cast(quantity as integer) as quantity,
        cast(unit_price as decimal(10,2)) as unit_price,
        cast(subtotal as decimal(10,2)) as subtotal,
        
        -- Timestamps
        cast(created_at as timestamp) as item_timestamp,
        
        -- Calculated Fields
        cast(quantity * unit_price as decimal(10,2)) as calculated_subtotal,
        
        -- Data Quality Flags
        case 
            when abs(subtotal - (quantity * unit_price)) < 0.01 then true
            else false 
        end as price_accuracy_flag,
        
        -- Metadata
        '{{ invocation_id }}' as _dbt_run_id,
        current_timestamp() as _loaded_at
        
    from source
)

select * from renamed
