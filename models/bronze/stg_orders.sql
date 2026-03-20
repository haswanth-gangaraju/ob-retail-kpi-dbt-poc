-- Bronze staging: source-aligned view with type casting and light cleaning
-- No business logic — this layer mirrors the source with safe types

with source as (
    select * from {{ ref('orders') }}
),

staged as (
    select
        order_id,
        store_id,
        product_id,
        cast(order_date as date)           as order_date,
        cast(quantity as integer)          as quantity,
        cast(unit_price as decimal(10, 2)) as unit_price,
        cast(cost_of_goods as decimal(10, 2)) as cost_of_goods,
        cast(refund_amount as decimal(10, 2)) as refund_amount,

        -- Derived staging fields (no KPI logic — just safe expressions)
        cast(quantity as decimal) * cast(unit_price as decimal(10, 2)) as gross_line_value,

        -- Audit columns
        current_timestamp as _loaded_at
    from source
    where order_id is not null
      and quantity > 0
)

select * from staged
