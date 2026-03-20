{% macro calculate_conversion(
    order_id_col='order_id',
    quantity_col='quantity',
    gross_line_value_col='gross_line_value',
    refund_amount_col='refund_amount'
) %}
{#
    KPI MACRO: Conversion & Basket Calculations
    =============================================
    Single source of truth for basket size and units-per-transaction KPIs.
    Used by analysts to measure customer purchasing behaviour.

    Args:
        order_id_col: Column for unique order identifier
        quantity_col: Column for units purchased per order line
        gross_line_value_col: Column for line gross value
        refund_amount_col: Column for refund amount
#}
    -- KPI: Transaction Count — distinct orders in the period
    count(distinct {{ order_id_col }})                         as kpi_transaction_count,

    -- KPI: Total Units Sold
    sum({{ quantity_col }})                                    as kpi_total_units,

    -- KPI: Basket Size — net revenue per transaction
    case
        when count(distinct {{ order_id_col }}) = 0 then 0
        else (sum({{ gross_line_value_col }}) - sum({{ refund_amount_col }}))
             / count(distinct {{ order_id_col }})
    end                                                        as kpi_basket_size,

    -- KPI: Units per Transaction
    case
        when count(distinct {{ order_id_col }}) = 0 then 0
        else cast(sum({{ quantity_col }}) as decimal)
             / count(distinct {{ order_id_col }})
    end                                                        as kpi_units_per_transaction
{% endmacro %}
