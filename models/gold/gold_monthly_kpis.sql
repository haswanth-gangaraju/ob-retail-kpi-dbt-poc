-- GOLD: Monthly Retail KPIs — Finance & Commercial Reporting
-- ============================================================
-- Monthly rollup of all KPIs for month-end finance reporting.
-- Business units reference this table — not raw data — for board packs.
-- Grain: one row per business_unit × category_group × order_month

with daily as (
    select * from {{ ref('gold_daily_kpis') }}
),

monthly as (
    select
        business_unit,
        category_group,
        order_month,

        -- Revenue KPIs (re-aggregated from daily — sums and weighted rates)
        sum(kpi_gross_revenue)                                          as kpi_gross_revenue,
        sum(kpi_net_revenue)                                            as kpi_net_revenue,
        sum(kpi_total_refunds)                                          as kpi_total_refunds,
        case
            when sum(kpi_gross_revenue) = 0 then 0
            else sum(kpi_total_refunds) / sum(kpi_gross_revenue)
        end                                                             as kpi_refund_rate,

        -- Margin KPIs
        sum(kpi_total_cogs)                                             as kpi_total_cogs,
        sum(kpi_gross_margin)                                           as kpi_gross_margin,
        case
            when sum(kpi_net_revenue) = 0 then 0
            else sum(kpi_gross_margin) / sum(kpi_net_revenue)
        end                                                             as kpi_margin_pct,

        -- Conversion KPIs
        sum(kpi_transaction_count)                                      as kpi_transaction_count,
        sum(kpi_total_units)                                            as kpi_total_units,
        case
            when sum(kpi_transaction_count) = 0 then 0
            else sum(kpi_net_revenue) / sum(kpi_transaction_count)
        end                                                             as kpi_basket_size,
        case
            when sum(kpi_transaction_count) = 0 then 0
            else cast(sum(kpi_total_units) as decimal)
                 / sum(kpi_transaction_count)
        end                                                             as kpi_units_per_transaction

    from daily
    group by business_unit, category_group, order_month
)

select * from monthly
