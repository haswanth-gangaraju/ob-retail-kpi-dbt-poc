-- KPI LIBRARY: Conversion & Basket Metrics
-- ==========================================
-- Centralised conversion KPI definitions using the calculate_conversion macro.
-- Basket size and units-per-transaction are the single source of truth —
-- commercial and trading teams cannot diverge from this definition.
--
-- Grain: one row per store × category × order_date

with fct as (
    select * from {{ ref('fct_orders') }}
),

conversion_kpis as (
    select
        store_id,
        region,
        business_unit,
        category,
        category_group,
        order_date,
        order_month,

        -- Conversion KPIs — basket size and UPT calculated once via macro
        {{ calculate_conversion(
            order_id_col='order_id',
            quantity_col='quantity',
            gross_line_value_col='gross_line_value',
            refund_amount_col='refund_amount'
        ) }}

    from fct
    group by
        store_id, region, business_unit,
        category, category_group,
        order_date, order_month
)

select * from conversion_kpis
