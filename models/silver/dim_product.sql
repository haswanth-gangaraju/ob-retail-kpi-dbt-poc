-- Silver: Product dimension — conformed, enriched with category groupings

with products as (
    select * from {{ ref('stg_products') }}
),

enriched as (
    select
        product_id,
        product_name,
        category,
        brand,
        is_active,

        -- Category groupings for KPI rollup
        case
            when category in ('CLOTHING', 'ACCESSORIES') then 'Apparel & Accessories'
            when category in ('FOOTWEAR') then 'Footwear'
            when category in ('OUTERWEAR') then 'Outerwear'
            else 'Other'
        end as category_group,

        current_timestamp as _updated_at
    from products
)

select * from enriched
