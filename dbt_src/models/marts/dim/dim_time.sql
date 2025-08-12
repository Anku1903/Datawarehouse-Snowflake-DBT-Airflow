{{
  config(
    materialized='table',
    indexes=[
      {'columns': ['time_key'], 'type': 'btree'},
      {'columns': ['date'], 'type': 'btree'},
      {'columns': ['year'], 'type': 'btree'},
      {'columns': ['month'], 'type': 'btree'},
      {'columns': ['day_of_week'], 'type': 'btree'},
      {'columns': ['is_business_day'], 'type': 'btree'},
      {'columns': ['is_holiday'], 'type': 'btree'},
      {'columns': ['is_promotional_period'], 'type': 'btree'}
    ]
  )
}}

with time_dimension as (
    select * from {{ ref('int_time_dimension') }}
),

final as (
    select
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['date']) }} as time_key,
        
        -- Date attributes
        date,
        year,
        month,
        month_name,
        month_abbreviation,
        day,
        day_of_week,
        day_name,
        day_abbreviation,
        day_of_year,
        
        -- Week attributes
        week_of_year,
        week_start_date,
        week_end_date,
        is_weekend,
        
        -- Quarter attributes
        quarter,
        quarter_name,
        quarter_start_date,
        quarter_end_date,
        
        -- Fiscal attributes
        fiscal_year,
        fiscal_quarter,
        fiscal_month,
        fiscal_week,
        
        -- Business day attributes
        is_business_day,
        business_day_of_week,
        business_day_of_month,
        business_day_of_quarter,
        business_day_of_year,
        
        -- Holiday attributes
        is_holiday,
        holiday_name,
        holiday_type,
        days_to_holiday,
        days_from_holiday,
        
        -- Promotional periods
        is_promotional_period,
        promotional_period_name,
        promotional_period_type,
        days_to_promotion,
        days_from_promotion,
        
        -- Seasonal attributes
        season,
        season_start_date,
        season_end_date,
        is_season_start,
        is_season_end,
        
        -- Business periods
        business_period,
        business_period_type,
        is_period_start,
        is_period_end,
        
        -- Time intelligence
        is_month_start,
        is_month_end,
        is_quarter_start,
        is_quarter_end,
        is_year_start,
        is_year_end,
        is_fiscal_year_start,
        is_fiscal_year_end,
        
        -- Relative dates
        days_ago,
        weeks_ago,
        months_ago,
        quarters_ago,
        years_ago,
        
        -- Future dates
        days_ahead,
        weeks_ahead,
        months_ahead,
        quarters_ahead,
        years_ahead,
        
        -- Metadata
        _dbt_run_id,
        _loaded_at
    from time_dimension
)

select * from final
