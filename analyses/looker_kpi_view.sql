-- LOOKER-READY KPI VIEW
-- ======================
-- This analysis documents the LookML view definition that would be created in
-- a production Looker instance consuming the gold_daily_kpis dbt model.
--
-- In production: this SQL maps to a LookML view file (looker/views/retail_kpis.view.lkml)
-- with dimensions and measures consuming kpi_* columns from gold_daily_kpis.
--
-- Demonstrates the Looker integration layer referenced in the Oliver Bernard JD.

/*
LookML view (production reference — not executed by dbt):

view: retail_kpis {
  sql_table_name: {{ schema }}.gold_daily_kpis ;;

  dimension: store_id {
    type: string
    sql: ${TABLE}.store_id ;;
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
  }

  dimension_group: order {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.order_date ;;
  }

  measure: gross_revenue {
    type: sum
    sql: ${TABLE}.kpi_gross_revenue ;;
    value_format_name: gbp
  }

  measure: net_revenue {
    type: sum
    sql: ${TABLE}.kpi_net_revenue ;;
    value_format_name: gbp
  }

  measure: margin_pct {
    type: average
    sql: ${TABLE}.kpi_margin_pct ;;
    value_format: "0.0%"
  }

  measure: basket_size {
    type: average
    sql: ${TABLE}.kpi_basket_size ;;
    value_format_name: gbp
  }

  measure: transaction_count {
    type: sum
    sql: ${TABLE}.kpi_transaction_count ;;
  }
}
*/

-- Executable SQL preview (for validation and stakeholder demos):
select
    store_id,
    region,
    business_unit,
    category,
    category_group,
    order_date,

    -- All KPIs available to Looker via kpi_* column convention
    kpi_gross_revenue,
    kpi_net_revenue,
    kpi_total_refunds,
    round(kpi_refund_rate * 100, 2) as kpi_refund_rate_pct,
    kpi_gross_margin,
    round(kpi_margin_pct * 100, 2)  as kpi_margin_pct_display,
    kpi_transaction_count,
    kpi_basket_size,
    kpi_units_per_transaction

from {{ ref('gold_daily_kpis') }}
order by order_date, store_id, category
