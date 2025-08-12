{{
  config(
    materialized='view'
  )
}}

with source as (
    select * from {{ source('raw_data', 'users') }}
),

renamed as (
    select
        -- Primary Key
        cast(user_id as integer) as user_id,
        
        -- Demographics
        lower(trim(gender)) as gender,
        cast(birthdate as date) as birthdate,
        cast(registered_at as timestamp) as registered_at,
        
        -- Calculated Fields
        date_part('year', current_date()) - date_part('year', birthdate) as age,
        
        case 
            when age < 18 then 'Under 18'
            when age between 18 and 25 then '18-25'
            when age between 26 and 35 then '26-35'
            when age between 36 and 50 then '36-50'
            when age > 50 then 'Over 50'
            else 'Unknown'
        end as age_group,
        
        case 
            when gender in ('male', 'female') then gender
            else 'other'
        end as standardized_gender,
        
        -- Customer Lifecycle
        datediff('day', registered_at, current_timestamp()) as days_since_registration,
        
        case 
            when days_since_registration <= 30 then 'New Customer'
            when days_since_registration <= 90 then 'Recent Customer'
            when days_since_registration <= 365 then 'Established Customer'
            else 'Long-term Customer'
        end as customer_lifecycle_stage,
        
        -- Metadata
        '{{ invocation_id }}' as _dbt_run_id,
        current_timestamp() as _loaded_at
        
    from source
)

select * from renamed
