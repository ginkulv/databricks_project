CREATE OR REFRESH STREAMING TABLE bronze_actions
AS SELECT
  action_id,
  name,
  current_timestamp() AS ingested_at
FROM STREAM read_files(
  '/Volumes/databricks_project/generated_files/files',
  format => 'csv',
  header => true,
  schema => 'action_id BIGINT, name STRING',
  pathGlobFilter => 'actions_*.csv'
);
