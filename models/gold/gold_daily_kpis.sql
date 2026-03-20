-- GOLD: Daily Retail KPIs — Looker-ready aggregation
-- =====================================================
-- Joins all three KPI library models into a single Looker-ready view.
-- Column names follow the kpi_* convention to align with LookML dimension names.
-- Grain: one row per store × category × order_date

with revenue as (
    select * from {{ ref('kpi_revenue') }}
),

margin as (
    select * from {{ ref('kpi_margin') }}
),

conversion as (
    select * from {{ ref('kpi_conversion') }}
),

combined as (
    select
        r.store_id,
        r.region,
        r.business_unit,
        r.category,
        r.category_group,
        r.order_date,
        r.order_month,

        -- Revenue KPIs
        r.kpi_gross_revenue,
        r.kpi_net_revenue,
        r.kpi_total_refunds,
        r.kpi_refund_rate,

        -- Margin KPIs
        m.kpi_total_cogs,
        m.kpi_gross_margin,
        m.kpi_margin_pct,

        -- Conversion KPIs
        c.kpi_transaction_count,
        c.kpi_total_units,
        c.kpi_basket_size,
        c.kpi_units_per_transaction

    from revenue r
    inner join margin m
        on  r.store_id    = m.store_id
        and r.category    = m.category
        and r.order_date  = m.order_date
    inner join conversion c
        on  r.store_id    = c.store_id
        and r.category    = c.category
        and r.order_date  = c.order_date
)

select * from combined
