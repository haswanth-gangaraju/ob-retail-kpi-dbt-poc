{% macro calculate_margin(
    gross_line_value_col='gross_line_value',
    cost_of_goods_col='cost_of_goods',
    refund_amount_col='refund_amount',
    quantity_col='quantity'
) %}
{#
    KPI MACRO: Margin Calculations
    ================================
    Single source of truth for gross margin KPIs.
    Margin is calculated on net revenue (after refunds) minus cost of goods.

    Args:
        gross_line_value_col: Column for quantity * unit_price
        cost_of_goods_col: Column for unit cost of goods sold
        refund_amount_col: Column for refund amount
        quantity_col: Column for order quantity

    NOTE: cost_of_goods in fct_orders is the unit cost (not line total).
          We multiply by quantity to get the total COGS per line.
#}
    -- KPI: Total Cost of Goods Sold (line-level COGS)
    sum({{ quantity_col }} * {{ cost_of_goods_col }})          as kpi_total_cogs,

    -- KPI: Gross Margin — net revenue minus COGS
    (sum({{ gross_line_value_col }}) - sum({{ refund_amount_col }}))
        - sum({{ quantity_col }} * {{ cost_of_goods_col }})    as kpi_gross_margin,

    -- KPI: Margin Percentage — gross margin as proportion of net revenue
    case
        when (sum({{ gross_line_value_col }}) - sum({{ refund_amount_col }})) = 0 then 0
        else (
            (sum({{ gross_line_value_col }}) - sum({{ refund_amount_col }}))
            - sum({{ quantity_col }} * {{ cost_of_goods_col }})
        ) / (sum({{ gross_line_value_col }}) - sum({{ refund_amount_col }}))
    end                                                        as kpi_margin_pct
{% endmacro %}
