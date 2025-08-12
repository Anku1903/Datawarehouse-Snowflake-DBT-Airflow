-- Snapshot for SCD Type 2 on stores
{% snapshot snap_stores %}
    {{
        config(
            target_schema='snapshots',
            unique_key='store_id',
            strategy='timestamp',
            updated_at='last_updated_at'
        )
    }}
    select
        store_id,
        store_name,
        city,
        state,
        state_abbreviation,
        postal_code,
        latitude,
        longitude,
        store_area_category,
        performance_score,
        store_health_status,
        last_updated_at
    from {{ ref('dim_stores') }}
{% endsnapshot %}
