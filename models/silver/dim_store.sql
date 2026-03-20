-- Silver: Store dimension — conformed with business unit alignment

with stores as (
    select * from {{ ref('stores') }}
),

conformed as (
    select
        store_id,
        store_name,
        city,
        region,
        business_unit,
        current_timestamp as _updated_at
    from stores
)

select * from conformed
