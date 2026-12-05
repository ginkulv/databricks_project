CREATE OR REFRESH STREAMING TABLE bronze_events
AS SELECT
  event_id,
  user_id,
  action_id,
  amount,
  timestamp,
  current_timestamp() AS ingested_at
FROM STREAM read_files(
  '/Volumes/databricks_project/generated_files/files',
  format => 'json',
  schema => 'event_id STRING, user_id BIGINT, action_id BIGINT, amount DOUBLE, timestamp TIMESTAMP',
  pathGlobFilter => 'event_*.json'
);
