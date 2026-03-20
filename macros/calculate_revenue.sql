{% macro calculate_revenue(
    gross_line_value_col='gross_line_value',
    refund_amount_col='refund_amount'
) %}
{#
    KPI MACRO: Revenue Calculations
    ================================
    Single source of truth for all revenue KPIs across the centralised library.
    Used in kpi_revenue.sql — any change here propagates to all downstream Gold views.

    Args:
        gross_line_value_col: Column name for quantity * unit_price
        refund_amount_col: Column name for refund amount (0 if no refund)

    Returns SQL expression for a struct-style revenue block (individual columns
    selected in the model to support Looker LookML dimension alignment).
#}
    -- KPI: Gross Revenue — total order value before refunds
    sum({{ gross_line_value_col }})                             as kpi_gross_revenue,

    -- KPI: Total Refunds
    sum({{ refund_amount_col }})                               as kpi_total_refunds,

    -- KPI: Net Revenue — gross revenue minus refunds
    sum({{ gross_line_value_col }}) - sum({{ refund_amount_col }}) as kpi_net_revenue,

    -- KPI: Refund Rate — refunds as proportion of gross revenue
    case
        when sum({{ gross_line_value_col }}) = 0 then 0
        else sum({{ refund_amount_col }}) / sum({{ gross_line_value_col }})
    end                                                        as kpi_refund_rate
{% endmacro %}
