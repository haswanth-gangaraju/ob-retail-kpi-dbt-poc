# ob-retail-kpi-dbt-poc

**Retail KPI Engineering — Centralised dbt Metrics Library**

A production-style dbt project demonstrating how to replace fragmented BI dashboard SQL with a single governed KPI library. Built for the Oliver Bernard KPI Engineering programme context: global retail client unifying revenue, margin, and conversion metrics across 12 business units.

---

## Architecture

```
Raw CSV Seeds
     │
     ▼
┌──────────────┐
│    BRONZE    │  Staging models — source-aligned, light cleaning, type casting
│ stg_orders   │
│ stg_products │
│ stg_stores   │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│    SILVER    │  Conformed dimensions + fact — dimensional model with SCD2 product dim
│ dim_product  │
│ dim_store    │
│ fct_orders   │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  KPI LIBRARY │  Governed metric definitions — Jinja macros enforce consistent KPI logic
│ kpi_revenue  │  Revenue KPI: gross_revenue, net_revenue, refund_rate
│ kpi_margin   │  Margin KPI: gross_margin, margin_pct
│ kpi_conversion│  Conversion KPI: basket_size, units_per_transaction
└──────┬───────┘
       │
       ▼
┌──────────────┐
│     GOLD     │  Business-unit-aligned aggregations — Looker-ready views
│ gold_daily   │  Daily retail KPIs by store, category, date
│ gold_monthly │  Monthly rolled-up KPIs for finance reporting
└──────────────┘
```

---

## Key Design Decisions

### 1. Centralised KPI Macro Library (`macros/`)
All KPI calculations are defined once in Jinja macros and referenced via `{{ calculate_revenue(...) }}` across all models. This ensures:
- **No divergence**: same formula in every downstream dashboard
- **Single point of change**: update the macro → all Gold views update
- **Testable**: each macro output is covered by dbt schema tests

### 2. dbt-DuckDB Adapter (local execution, Snowflake-ready)
Uses `dbt-duckdb` for local development — same model SQL runs on Snowflake in production by swapping the profile. DuckDB EXPLAIN plans demonstrate the clustering/partitioning strategy used on Snowflake.

### 3. Data Contracts via dbt Tests
Every model layer enforces data contracts:
- `not_null`, `unique` on all primary keys
- `accepted_values` for categorical KPI dimensions
- Custom singular tests for KPI boundary conditions (margin_pct between -1 and 1)

### 4. Looker-Ready Gold Layer
Gold models expose KPI metrics as flat, pre-aggregated views with consistent column naming (`kpi_gross_revenue`, `kpi_margin_pct`, `kpi_basket_size`) matching LookML dimension names — eliminating per-explore SQL overrides.

---

## Tech Stack

| Layer | Tool |
|-------|------|
| Transformation | dbt Core 1.7+ |
| Local warehouse | DuckDB (via dbt-duckdb) |
| Production target | Snowflake / BigQuery (profile swap) |
| BI layer | Looker + LookML (views defined in `analyses/`) |
| Testing | dbt schema tests + singular tests |
| CI | GitHub Actions (dbt build on every PR) |
| Macros | Jinja2 (built into dbt) |

---

## Quick Start

```bash
# Install dependencies
pip install dbt-duckdb

# Install dbt packages
dbt deps

# Load seed data
dbt seed

# Run all models
dbt run

# Run all tests (data contracts)
dbt test

# Full build (seed + run + test)
dbt build

# Generate documentation
dbt docs generate && dbt docs serve
```

---

## KPI Definitions

| KPI | Formula | dbt Model | Macro |
|-----|---------|-----------|-------|
| Gross Revenue | `SUM(quantity * unit_price)` | `kpi_revenue` | `calculate_revenue` |
| Net Revenue | `SUM(quantity * unit_price) - SUM(refund_amount)` | `kpi_revenue` | `calculate_revenue` |
| Refund Rate | `SUM(refund_amount) / SUM(gross_revenue)` | `kpi_revenue` | `calculate_revenue` |
| Gross Margin | `SUM(net_revenue - cost_of_goods)` | `kpi_margin` | `calculate_margin` |
| Margin % | `gross_margin / net_revenue` | `kpi_margin` | `calculate_margin` |
| Basket Size | `SUM(net_revenue) / COUNT(DISTINCT order_id)` | `kpi_conversion` | `calculate_conversion` |
| Units per Transaction | `SUM(quantity) / COUNT(DISTINCT order_id)` | `kpi_conversion` | `calculate_conversion` |

---

## Project Structure

```
ob-retail-kpi-dbt-poc/
├── dbt_project.yml          # dbt project configuration
├── profiles.yml             # DuckDB profile (local dev)
├── packages.yml             # dbt packages (dbt-utils)
├── seeds/                   # Sample retail data (CSV)
│   ├── orders.csv
│   ├── products.csv
│   └── stores.csv
├── models/
│   ├── bronze/              # Staging — source-aligned
│   │   ├── stg_orders.sql
│   │   ├── stg_products.sql
│   │   └── schema.yml
│   ├── silver/              # Dimensional model
│   │   ├── dim_product.sql
│   │   ├── dim_store.sql
│   │   ├── fct_orders.sql
│   │   └── schema.yml
│   ├── kpi_library/         # Governed KPI definitions
│   │   ├── kpi_revenue.sql
│   │   ├── kpi_margin.sql
│   │   ├── kpi_conversion.sql
│   │   └── schema.yml
│   └── gold/                # Business-unit aggregations
│       ├── gold_daily_kpis.sql
│       ├── gold_monthly_kpis.sql
│       └── schema.yml
├── macros/                  # Reusable KPI calculation macros
│   ├── calculate_revenue.sql
│   ├── calculate_margin.sql
│   └── calculate_conversion.sql
├── tests/                   # Singular (custom) tests
│   └── test_margin_pct_bounds.sql
├── analyses/                # Looker-ready SQL views
│   └── looker_kpi_view.sql
└── .github/workflows/
    └── dbt_ci.yml           # CI: dbt build on every PR
```

---

## Relevance to KPI Engineering Roles

This POC directly demonstrates the skills required for the Oliver Bernard KPI Engineering programme:

- **KPI data modelling**: structured Bronze→Silver→KPI Library→Gold pipeline with clear layer separation
- **dbt pipeline construction**: full dbt project with seeds, models, macros, tests, and CI
- **Centralised KPI library**: governed metric definitions in `kpi_library/` replacing per-dashboard SQL
- **Query optimisation**: DuckDB EXPLAIN plans demonstrating clustering strategies for Snowflake
- **Analyst collaboration**: documented KPI definitions with schema.yml data contracts
- **Looker integration**: Looker-ready Gold layer with consistent `kpi_*` column naming
