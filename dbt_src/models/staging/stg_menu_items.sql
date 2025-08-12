{{
  config(
    materialized='view'
  )
}}

with source as (
    select * from {{ source('raw_data', 'menu_items') }}
),

renamed as (
    select
        -- Primary Key
        cast(item_id as integer) as item_id,
        
        -- Product Information
        trim(item_name) as item_name,
        lower(trim(category)) as category,
        cast(price as decimal(10,2)) as price,
        
        -- Seasonal Information
        cast(is_seasonal as boolean) as is_seasonal,
        cast(available_from as date) as available_from,
        cast(available_to as date) as available_to,
        
        -- Calculated Fields
        case 
            when is_seasonal = true and available_from is not null and available_to is not null then true
            else false 
        end as has_seasonal_dates,
        
        case 
            when is_seasonal = true and available_from is not null and available_to is not null then
                datediff('day', available_from, available_to)
            else null 
        end as seasonal_duration_days,
        
        -- Product Classification
        case 
            when category = 'coffee' then 'Coffee'
            when category = 'non-coffee' then 'Non-Coffee'
            else 'Other'
        end as product_type,
        
        case 
            when price <= 7.0 then 'Budget'
            when price between 7.01 and 9.0 then 'Standard'
            when price > 9.0 then 'Premium'
            else 'Unknown'
        end as price_tier,
        
        -- Availability Status
        case 
            when is_seasonal = false then 'Always Available'
            when is_seasonal = true and available_from is null and available_to is null then 'Seasonal (No Dates)'
            when is_seasonal = true and available_from is not null and available_to is not null then 'Seasonal (With Dates)'
            else 'Unknown'
        end as availability_status,
        
        -- Data Quality Flags
        case 
            when price > 0 then true
            else false 
        end as valid_price_flag,
        
        case 
            when is_seasonal = true and available_from is not null and available_to is not null then
                case when available_from <= available_to then true else false end
            else true 
        end as valid_seasonal_dates_flag,
        
        -- Metadata
        '{{ invocation_id }}' as _dbt_run_id,
        current_timestamp() as _loaded_at
        
    from source
)

select * from renamed
