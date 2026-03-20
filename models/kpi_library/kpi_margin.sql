-- KPI LIBRARY: Margin Metrics
-- =============================
-- Centralised margin KPI definitions using the calculate_margin macro.
-- Margin calculations are owned here — the business unit cannot override
-- margin_pct logic in their own dashboards.
--
-- Grain: one row per store × category × order_date

with fct as (
    select * from {{ ref('fct_orders') }}
),

margin_kpis as (
    select
        store_id,
        region,
        business_unit,
        category,
        category_group,
        order_date,
        order_month,

        -- Margin KPIs — gross margin and margin % calculated once via macro
        {{ calculate_margin(
            gross_line_value_col='gross_line_value',
            cost_of_goods_col='cost_of_goods',
            refund_amount_col='refund_amount',
            quantity_col='quantity'
        ) }}

    from fct
    group by
        store_id, region, business_unit,
        category, category_group,
        order_date, order_month
)

select * from margin_kpis
