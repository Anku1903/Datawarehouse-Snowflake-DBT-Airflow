-- Snapshot for SCD Type 2 on customers
{% snapshot snap_customers %}
    {{
        config(
            target_schema='snapshots',
            unique_key='user_id',
            strategy='timestamp',
            updated_at='last_visit_date'
        )
    }}
    select
        user_id,
        gender,
        birthdate,
        registered_at,
        first_visit_date,
        last_visit_date,
        customer_lifecycle_stage,
        total_transactions,
        total_spent,
        avg_transaction_value
    from {{ ref('dim_customers') }}
{% endsnapshot %}
