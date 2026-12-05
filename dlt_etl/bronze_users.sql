CREATE OR REFRESH STREAMING TABLE bronze_users
AS SELECT
  user_id,
  name,
  changing_value,
  current_timestamp() AS ingested_at
FROM STREAM read_files(
  '/Volumes/databricks_project/generated_files/files',
  format => 'csv',
  header => true,
  schema => 'user_id BIGINT, name STRING, changing_value INT',
  pathGlobFilter => 'users_*.csv'
);
