-- Singular test: margin_pct must be between -1.0 and 1.0
-- A value outside this range indicates a data quality issue in cost_of_goods or refund_amount.
-- Returns rows that FAIL the test (dbt fails the test if any rows are returned).

select
    store_id,
    category,
    order_date,
    kpi_margin_pct,
    'margin_pct out of bounds (-1 to 1)' as failure_reason
from {{ ref('kpi_margin') }}
where kpi_margin_pct < -1.0
   or kpi_margin_pct > 1.0
