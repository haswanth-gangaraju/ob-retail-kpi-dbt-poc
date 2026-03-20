-- Bronze staging: products source with type normalisation

with source as (
    select * from {{ ref('products') }}
),

staged as (
    select
        product_id,
        product_name,
        upper(category) as category,
        brand,
        case
            when lower(cast(is_active as varchar)) in ('true', '1', 'yes') then true
            else false
        end as is_active,
        current_timestamp as _loaded_at
    from source
    where product_id is not null
)

select * from staged
