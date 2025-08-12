{{
  config(
    materialized='view'
  )
}}

with source as (
    select * from {{ source('raw_data', 'stores') }}
),

renamed as (
    select
        -- Primary Key
        cast(store_id as integer) as store_id,
        
        -- Store Information
        trim(store_name) as store_name,
        trim(street) as street,
        trim(postal_code) as postal_code,
        trim(city) as city,
        trim(state) as state,
        
        -- Geographic Coordinates
        cast(latitude as decimal(10,6)) as latitude,
        cast(longitude as decimal(10,6)) as longitude,
        
        -- Calculated Fields
        case 
            when latitude is not null and longitude is not null then true
            else false 
        end as has_coordinates,
        
        -- Location Hierarchy
        case 
            when state = 'Kuala Lumpur' then 'KL'
            when state = 'Selangor Darul Ehsan' then 'Selangor'
            when state = 'Putrajaya' then 'Putrajaya'
            else state
        end as state_abbreviation,
        
        -- Store Classification
        case 
            when store_name like '%USJ%' then 'USJ Area'
            when store_name like '%Damansara%' then 'Damansara Area'
            when store_name like '%Bandar%' then 'Bandar Area'
            when store_name like '%Kampung%' then 'Kampung Area'
            when store_name like '%Seksyen%' then 'Seksyen Area'
            when store_name like '%Taman%' then 'Taman Area'
            when store_name like '%Alam%' then 'Alam Area'
            else 'Other Areas'
        end as store_area_category,
        
        -- Data Quality Flags
        case 
            when latitude between -90 and 90 and longitude between -180 and 180 then true
            else false 
        end as valid_coordinates_flag,
        
        -- Metadata
        '{{ invocation_id }}' as _dbt_run_id,
        current_timestamp() as _loaded_at
        
    from source
)

select * from renamed
