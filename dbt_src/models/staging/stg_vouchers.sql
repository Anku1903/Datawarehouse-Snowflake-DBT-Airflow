{{
  config(
    materialized='view'
  )
}}

with source as (
    select * from {{ source('raw_data', 'vouchers') }}
),

renamed as (
    select
        -- Primary Key
        cast(voucher_id as integer) as voucher_id,
        
        -- Voucher Information
        trim(voucher_code) as voucher_code,
        lower(trim(discount_type)) as discount_type,
        cast(discount_value as decimal(10,2)) as discount_value,
        
        -- Validity Period
        cast(valid_from as date) as valid_from,
        cast(valid_to as date) as valid_to,
        
        -- Calculated Fields
        case 
            when discount_type = 'percentage' then 'Percentage Discount'
            when discount_type = 'fixed' then 'Fixed Amount Discount'
            else 'Unknown Discount Type'
        end as discount_type_description,
        
        case 
            when discount_type = 'percentage' then concat(discount_value, '%')
            when discount_type = 'fixed' then concat('RM ', discount_value)
            else 'Unknown'
        end as discount_display_value,
        
        case 
            when valid_from is not null and valid_to is not null then
                datediff('day', valid_from, valid_to)
            else null 
        end as validity_duration_days,
        
        -- Voucher Status
        case 
            when current_date() < valid_from then 'Future'
            when current_date() between valid_from and valid_to then 'Active'
            when current_date() > valid_to then 'Expired'
            else 'Unknown'
        end as voucher_status,
        
        -- Voucher Classification
        case 
            when discount_value >= 50 then 'High Value'
            when discount_value between 10 and 49 then 'Medium Value'
            when discount_value < 10 then 'Low Value'
            else 'Unknown'
        end as voucher_value_category,
        
        case 
            when voucher_code like 'SALES%' then 'Sales Promotion'
            when voucher_code like 'MERDEKA%' then 'Holiday Special'
            else 'General Promotion'
        end as voucher_campaign_type,
        
        -- Data Quality Flags
        case 
            when discount_value > 0 then true
            else false 
        end as valid_discount_value_flag,
        
        case 
            when valid_from is not null and valid_to is not null then
                case when valid_from <= valid_to then true else false end
            else false 
        end as valid_date_range_flag,
        
        case 
            when discount_type in ('percentage', 'fixed') then true
            else false 
        end as valid_discount_type_flag,
        
        -- Metadata
        '{{ invocation_id }}' as _dbt_run_id,
        current_timestamp() as _loaded_at
        
    from source
)

select * from renamed
