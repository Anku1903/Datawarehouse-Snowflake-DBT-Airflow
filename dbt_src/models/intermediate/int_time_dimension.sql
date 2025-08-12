{{
  config(
    materialized='table'
  )
}}

-- Generate date spine from 2023-01-01 to 2025-12-31
with date_spine as (
    select 
        dateadd(day, seq, '2023-01-01'::date) as date_value
    from table(flatten(sequence(0, 1095)))  -- 3 years (1095 days)
),

-- Malaysian holidays and special dates
malaysian_holidays as (
    select * from (values
        ('2023-01-01', 'New Year Day'),
        ('2023-01-24', 'Chinese New Year'),
        ('2023-01-25', 'Chinese New Year'),
        ('2023-04-21', 'Good Friday'),
        ('2023-04-23', 'Easter Sunday'),
        ('2023-05-01', 'Labour Day'),
        ('2023-05-04', 'Wesak Day'),
        ('2023-06-05', 'Agong Birthday'),
        ('2023-06-28', 'Hari Raya Aidiladha'),
        ('2023-07-19', 'Islamic New Year'),
        ('2023-08-31', 'National Day'),
        ('2023-09-16', 'Malaysia Day'),
        ('2023-09-28', 'Prophet Muhammad Birthday'),
        ('2023-10-24', 'Deepavali'),
        ('2023-12-25', 'Christmas Day'),
        
        ('2024-01-01', 'New Year Day'),
        ('2024-02-10', 'Chinese New Year'),
        ('2024-02-11', 'Chinese New Year'),
        ('2024-04-05', 'Good Friday'),
        ('2024-04-07', 'Easter Sunday'),
        ('2024-05-01', 'Labour Day'),
        ('2024-05-22', 'Wesak Day'),
        ('2024-06-03', 'Agong Birthday'),
        ('2024-06-17', 'Hari Raya Aidiladha'),
        ('2024-07-08', 'Islamic New Year'),
        ('2024-08-31', 'National Day'),
        ('2024-09-16', 'Malaysia Day'),
        ('2024-09-16', 'Prophet Muhammad Birthday'),
        ('2024-11-01', 'Deepavali'),
        ('2024-12-25', 'Christmas Day'),
        
        ('2025-01-01', 'New Year Day'),
        ('2025-01-29', 'Chinese New Year'),
        ('2025-01-30', 'Chinese New Year'),
        ('2025-04-18', 'Good Friday'),
        ('2025-04-20', 'Easter Sunday'),
        ('2025-05-01', 'Labour Day'),
        ('2025-05-12', 'Wesak Day'),
        ('2025-06-02', 'Agong Birthday'),
        ('2025-06-07', 'Hari Raya Aidiladha'),
        ('2025-06-28', 'Islamic New Year'),
        ('2025-08-31', 'National Day'),
        ('2025-09-16', 'Malaysia Day'),
        ('2025-09-05', 'Prophet Muhammad Birthday'),
        ('2025-10-21', 'Deepavali'),
        ('2025-12-25', 'Christmas Day')
    ) as t(holiday_date, holiday_name)
),

-- Coffee shop specific promotional periods
promotional_periods as (
    select * from (values
        ('2023-07-07', '2023-07-09', 'SALES77'),
        ('2023-08-08', '2023-08-10', 'SALES88'),
        ('2023-09-09', '2023-09-11', 'SALES99'),
        ('2023-10-10', '2023-10-12', 'SALES10'),
        ('2023-11-11', '2023-11-13', 'SALES11'),
        ('2023-08-31', '2023-09-02', 'MERDEKA'),
        ('2024-06-06', '2024-06-08', 'SALES66'),
        ('2024-07-07', '2024-07-09', 'SALES77'),
        ('2024-08-08', '2024-08-10', 'SALES88'),
        ('2024-09-09', '2024-09-11', 'SALES99'),
        ('2024-10-10', '2024-10-12', 'SALES10'),
        ('2024-11-11', '2024-11-13', 'SALES11'),
        ('2024-08-31', '2024-09-02', 'MERDEKA'),
        ('2024-05-01', '2024-05-01', 'SALES50'),
        ('2025-06-06', '2025-06-08', 'SALES66'),
        ('2025-05-01', '2025-05-01', 'SALES50')
    ) as t(promo_start, promo_end, promo_name)
),

-- Time dimension with comprehensive attributes
time_dimension as (
    select
        ds.date_value,
        
        -- Basic date attributes
        date_part('year', ds.date_value) as year,
        date_part('month', ds.date_value) as month,
        date_part('day', ds.date_value) as day,
        date_part('doy', ds.date_value) as day_of_year,
        date_part('dow', ds.date_value) as day_of_week,
        date_part('quarter', ds.date_value) as quarter,
        date_part('week', ds.date_value) as week_of_year,
        
        -- Date formatting
        to_char(ds.date_value, 'YYYY-MM-DD') as date_string,
        to_char(ds.date_value, 'YYYY-MM') as year_month,
        to_char(ds.date_value, 'YYYY-Q') || date_part('quarter', ds.date_value) as year_quarter,
        to_char(ds.date_value, 'YYYY') as year_string,
        to_char(ds.date_value, 'MM') as month_string,
        to_char(ds.date_value, 'DD') as day_string,
        
        -- Month names
        to_char(ds.date_value, 'Month') as month_name,
        to_char(ds.date_value, 'Mon') as month_abbreviation,
        
        -- Day names
        to_char(ds.date_value, 'Day') as day_name,
        to_char(ds.date_value, 'Dy') as day_abbreviation,
        
        -- Quarter names
        'Q' || date_part('quarter', ds.date_value) as quarter_name,
        'Quarter ' || date_part('quarter', ds.date_value) as quarter_description,
        
        -- Fiscal periods (assuming fiscal year starts in July)
        case 
            when date_part('month', ds.date_value) >= 7 then 
                date_part('year', ds.date_value) + 1
            else date_part('year', ds.date_value)
        end as fiscal_year,
        
        case 
            when date_part('month', ds.date_value) >= 7 then 
                date_part('month', ds.date_value) - 6
            else date_part('month', ds.date_value) + 6
        end as fiscal_month,
        
        case 
            when date_part('month', ds.date_value) >= 7 then 
                case 
                    when date_part('month', ds.date_value) between 7 and 9 then 1
                    when date_part('month', ds.date_value) between 10 and 12 then 2
                    when date_part('month', ds.date_value) between 1 and 3 then 3
                    when date_part('month', ds.date_value) between 4 and 6 then 4
                end
            else 
                case 
                    when date_part('month', ds.date_value) between 1 and 3 then 3
                    when date_part('month', ds.date_value) between 4 and 6 then 4
                    when date_part('month', ds.date_value) between 7 and 9 then 1
                    when date_part('month', ds.date_value) between 10 and 12 then 2
                end
        end as fiscal_quarter,
        
        -- Business day indicators
        case 
            when date_part('dow', ds.date_value) in (0, 6) then false
            else true 
        end as is_weekday,
        
        case 
            when date_part('dow', ds.date_value) in (0, 6) then true
            else false 
        end as is_weekend,
        
        case 
            when date_part('dow', ds.date_value) = 1 then true
            else false 
        end as is_monday,
        
        case 
            when date_part('dow', ds.date_value) = 5 then true
            else false 
        end as is_friday,
        
        case 
            when date_part('day', ds.date_value) = 1 then true
            else false 
        end as is_first_day_of_month,
        
        case 
            when date_part('day', ds.date_value) = date_part('day', last_day(ds.date_value)) then true
            else false 
        end as is_last_day_of_month,
        
        case 
            when date_part('day', ds.date_value) <= 7 then true
            else false 
        end as is_first_week_of_month,
        
        case 
            when date_part('day', ds.date_value) >= date_part('day', last_day(ds.date_value)) - 6 then true
            else false 
        end as is_last_week_of_month,
        
        -- Holiday indicators
        case 
            when mh.holiday_date is not null then true
            else false 
        end as is_holiday,
        
        mh.holiday_name,
        
        -- Promotional period indicators
        case 
            when pp.promo_start is not null then true
            else false 
        end as is_promotional_period,
        
        pp.promo_name,
        
        -- Season indicators
        case 
            when date_part('month', ds.date_value) in (12, 1, 2) then 'Summer'
            when date_part('month', ds.date_value) in (3, 4, 5) then 'Autumn'
            when date_part('month', ds.date_value) in (6, 7, 8) then 'Winter'
            else 'Spring'
        end as australian_season,
        
        case 
            when date_part('month', ds.date_value) in (6, 7, 8) then 'Summer'
            when date_part('month', ds.date_value) in (9, 10, 11) then 'Autumn'
            when date_part('month', ds.date_value) in (12, 1, 2) then 'Winter'
            else 'Spring'
        end as northern_season,
        
        -- Coffee shop specific periods
        case 
            when date_part('month', ds.date_value) = 12 and date_part('day', ds.date_value) >= 15 then 'Holiday Season'
            when date_part('month', ds.date_value) = 1 and date_part('day', ds.date_value) <= 15 then 'Holiday Season'
            else 'Regular Season'
        end as business_season,
        
        case 
            when date_part('month', ds.date_value) in (1, 2) then 'New Year Period'
            when date_part('month', ds.date_value) in (6, 7, 8) then 'Mid-Year Period'
            when date_part('month', ds.date_value) in (11, 12) then 'Year-End Period'
            else 'Standard Period'
        end as business_period,
        
        -- Academic calendar (assuming Malaysian academic year)
        case 
            when date_part('month', ds.date_value) in (1, 2, 3, 4, 5, 6) then 'Academic Year'
            when date_part('month', ds.date_value) in (7, 8, 9, 10, 11, 12) then 'Academic Break'
            else 'Academic Break'
        end as academic_period,
        
        -- Weather patterns (general for Malaysia)
        case 
            when date_part('month', ds.date_value) in (3, 4, 5, 9, 10, 11) then 'Dry Season'
            else 'Wet Season'
        end as weather_season,
        
        -- Business day count
        row_number() over (partition by date_part('year', ds.date_value) order by ds.date_value) as day_of_year_business,
        
        -- Week numbering
        date_part('week', ds.date_value) as week_number,
        'Week ' || date_part('week', ds.date_value) as week_description,
        
        -- Month numbering
        date_part('month', ds.date_value) as month_number,
        'Month ' || date_part('month', ds.date_value) as month_description,
        
        -- Quarter numbering
        date_part('quarter', ds.date_value) as quarter_number,
        'Quarter ' || date_part('quarter', ds.date_value) as quarter_description,
        
        -- Year numbering
        date_part('year', ds.date_value) as year_number,
        'Year ' || date_part('year', ds.date_value) as year_description,
        
        -- Relative date indicators
        case 
            when ds.date_value = current_date() then 'Today'
            when ds.date_value = current_date() - 1 then 'Yesterday'
            when ds.date_value = current_date() + 1 then 'Tomorrow'
            when ds.date_value < current_date() then 'Past'
            when ds.date_value > current_date() then 'Future'
            else 'Unknown'
        end as relative_date,
        
        datediff('day', ds.date_value, current_date()) as days_from_today,
        
        -- Business logic flags
        case 
            when date_part('dow', ds.date_value) in (0, 6) or mh.holiday_date is not null then false
            else true 
        end as is_business_day,
        
        case 
            when pp.promo_start is not null or mh.holiday_date is not null then true
            else false 
        end as is_special_day,
        
        -- Metadata
        current_timestamp() as _created_at
        
    from date_spine ds
    left join malaysian_holidays mh on ds.date_value = mh.holiday_date::date
    left join promotional_periods pp on ds.date_value between pp.promo_start::date and pp.promo_end::date
)

select * from time_dimension
