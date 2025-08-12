-- Snapshot for SCD Type 2 on products
{% snapshot snap_products %}
    {{
        config(
            target_schema='snapshots',
            unique_key='item_id',
            strategy='timestamp',
            updated_at='last_updated_at'
        )
    }}
    select
        item_id,
        item_name,
        category,
        price,
        is_seasonal,
        available_from,
        available_to,
        product_type,
        price_tier,
        performance_score,
        product_health_status,
        last_updated_at
    from {{ ref('dim_products') }}
{% endsnapshot %}
