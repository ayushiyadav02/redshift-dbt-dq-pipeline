# Telecom Network Telemetry ELT & Data Quality Pipeline (`dbt` + `DuckDB`)

An end-to-end ELT transformation and automated data quality pipeline built with **dbt** and **DuckDB** for zero-credential local execution, with automated validation via **GitHub Actions CI**.

## Architecture & Lineage

1. **Raw ingestion** (`seeds/raw_network_events.csv`): Sample network telemetry with duplicate event IDs and a null node identifier.
2. **Staging** (`models/staging/stg_network_events.sql`): Casts source columns to explicit types, filters invalid null node IDs, and deduplicates events using `ROW_NUMBER()`.
3. **Incremental mart** (`models/marts/fct_regional_latency.sql`): Builds hourly regional latency aggregates with `unique_key='region_hour_key'` and a **3-day lookback window** for late-arriving telemetry.
4. **Automated data quality gates**: Checks uniqueness, nullability, accepted region values, and regional volume SLAs on each build.

## Amazon Redshift Production Mapping

This repository uses DuckDB for local development and CI. The warehouse design concepts can be adapted for Amazon Redshift with the Redshift dbt adapter and adapter-specific configuration:

- **Distribution strategy**: High-cardinality event tables could use `DISTKEY(node_id)` to colocate joins; smaller regional rollups could use `DISTSTYLE ALL`.
- **Sort keys**: A compound `SORTKEY(region, event_hour)` can help time-series queries and lookback scans through zone-map pruning.
- **Incremental strategy**: The unique-key incremental model illustrates idempotent processing of late-arriving data; a Redshift deployment can use an appropriate `DELETE + INSERT` strategy.

These are production mapping considerations, not settings exercised by this DuckDB project.

## Quickstart

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install dbt-duckdb
dbt debug --profiles-dir .
dbt build --profiles-dir .
```

The local `profiles.yml` writes the DuckDB database to `telecom_warehouse.duckdb`. That generated file, along with dbt artifacts and the virtual environment, is excluded from version control.

## Continuous Integration

The GitHub Actions workflow in `.github/workflows/dbt_ci.yml` runs `dbt debug`, `dbt build`, and `dbt docs generate --static` for pushes and pull requests targeting `main`.
