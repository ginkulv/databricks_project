%python
from pyspark import pipelines as dp
from pyspark.sql.functions import col

dp.create_streaming_table("databricks_project.dlt.silver_events")

dp.create_auto_cdc_flow(
    target="databricks_project.dlt.silver_events",
    source="databricks_project.dlt.bronze_events",
    keys=["event_id"],
    sequence_by="timestamp",
    stored_as_scd_type=2
)