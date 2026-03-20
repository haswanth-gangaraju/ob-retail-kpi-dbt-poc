-- KPI LIBRARY: Revenue Metrics
-- =============================
-- Centralised revenue KPI definitions using the calculate_revenue macro.
-- All downstream Gold models and Looker explores reference this table —
-- no per-dashboard revenue SQL overrides permitted.
--
-- Grain: one row per store × category × order_date

with fct as (
    select * from {{ ref('fct_orders') }}
),

revenue_kpis as (
    select
        store_id,
        region,
        business_unit,
        category,
        category_group,
        order_date,
        order_month,

        -- Revenue KPIs — defined once via macro, used everywhere
        {{ calculate_revenue(
            gross_line_value_col='gross_line_value',
            refund_amount_col='refund_amount'
        ) }}

    from fct
    group by
        store_id, region, business_unit,
        category, category_group,
        order_date, order_month
)

select * from revenue_kpis
