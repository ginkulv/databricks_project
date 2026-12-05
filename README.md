# Databricks pet project

A small project for learning Databricks. The same medallion pipeline is implemented twice: first as procedural notebooks, then as a Delta Live Tables pipeline. Both load generated files incrementally and keep slowly changing dimensions as SCD Type 2.

## Data

`files_generator.ipynb` writes synthetic files to the volume `/Volumes/databricks_project/generated_files/files`:

- `event_*.json` — events with an id, user, action, amount, and timestamp
- `users_*.csv` — full user snapshots (`user_id`, `name`, `changing_value`)
- `actions_*.csv` — full action snapshots (`action_id`, `name`)

User and action attributes change between files, so the silver layer has versions to keep.

## Procedural pipeline

Notebooks in `procedural_etl/`. Tables live in the `databricks_project.bronze`, `silver`, and `gold` schemas. `migrations.ipynb` creates them.

Incrementality is handled by `bronze.file_audit`. Each bronze notebook lists the volume, skips paths that are already recorded, and loads only the new files. User loads replace the bronze snapshot. Action and event loads append.

Silver:

- `silver_users` and `silver_actions` are SCD Type 2. The open row (`date_to` is null) is closed and a new row is inserted only when the tracked attributes change. `date_from` is the ingestion time.
- `silver_events` keeps one current row per `event_id`: the latest ingestion.

`gold_user_events_by_day` merges a daily aggregate. Each event is joined to the user and action version that was valid at the event timestamp.

## DLT pipeline

Files in `dlt_etl/` are a single Lakeflow Declarative Pipeline. There is no bundle: in the workspace, create a pipeline, add this folder as source code, and set the catalog to `databricks_project` plus a target schema. Dataset names in the files are unqualified, so the pipeline settings choose where the tables are published.

The pipeline creates and updates the tables. There is no migration notebook and no file audit. Streaming `read_files` checkpoints the volume and picks up new files on the next refresh.

- `bronze_*.sql` — streaming tables over the same file patterns
- `silver_users.py` and `silver_actions.py` — `AUTO CDC` stored as SCD Type 2. History is kept in `__START_AT` and `__END_AT`. A new version is written only when `name` or `changing_value` changes for a user, or when `name` changes for an action.
- `silver_events.py` — `AUTO CDC` as SCD Type 1, one current row per `event_id`
- `gold_user_events_by_day.sql` — a materialized view with the same daily aggregate and point-in-time joins

One pipeline refresh updates every dataset in dependency order.

## Layout

```text
files_generator.ipynb    synthetic files in a Unity Catalog volume
procedural_etl/          notebooks: migrations, bronze, silver, gold
dlt_etl/                 the same flow as one DLT pipeline
```
