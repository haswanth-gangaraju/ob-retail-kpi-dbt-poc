-- Silver: Orders fact table — joined to dimensions, no KPI aggregations yet

{{
  config(
    materialized='table',
    cluster_by=['order_date', 'store_id']
  )
}}

-- NOTE: cluster_by is a Snowflake/BigQuery-native hint; DuckDB ignores it silently.
-- In production (Snowflake), this drives the clustering strategy described in the README.

with orders as (
    select * from {{ ref('stg_orders') }}
),

products as (
    select * from {{ ref('dim_product') }}
),

stores as (
    select * from {{ ref('dim_store') }}
),

fact as (
    select
        o.order_id,
        o.store_id,
        o.product_id,
        o.order_date,
        date_trunc('month', o.order_date) as order_month,

        -- Product attributes (denormalised for query performance)
        p.category,
        p.category_group,
        p.brand,

        -- Store attributes
        s.region,
        s.business_unit,

        -- Raw transaction metrics (KPI calculations happen in kpi_library layer)
        o.quantity,
        o.unit_price,
        o.cost_of_goods,
        o.refund_amount,
        o.gross_line_value,

        current_timestamp as _loaded_at
    from orders o
    left join products p on o.product_id = p.product_id
    left join stores s on o.store_id = s.store_id
)

select * from fact
