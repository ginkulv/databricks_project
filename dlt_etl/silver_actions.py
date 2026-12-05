from pyspark import pipelines as dp
from pyspark.sql.functions import col

dp.create_streaming_table("silver_actions")

# История по action_id. Новая версия только если меняется name.
dp.create_auto_cdc_flow(
    target="silver_actions",
    source="bronze_actions",
    keys=["action_id"],
    sequence_by=col("ingested_at"),
    stored_as_scd_type=2,
    track_history_except_column_list=["ingested_at"],
)
